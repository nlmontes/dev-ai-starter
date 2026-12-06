# Convenções de backend (onion architecture)

Resumo das regras e da estrutura em `backend/CLAUDE.md`. Aqui ficam os **exemplos de referência**, em **pseudocódigo neutro** (não é nenhuma linguagem real), usando um serviço `scheduling` e um agregado `appointment` como ilustração.

> **Etapa 11 (alinhar o harness):** quando o primeiro serviço real existir, substitua cada pseudocódigo abaixo por um trecho real do código, na linguagem da stack, mantendo um exemplo por camada.

Organização de cada serviço: primeiro nível = camada, segundo nível = agregado.

---

## domain: regras de negócio, sem framework

```
valor AppointmentId(numero)
  exige numero > 0

agregado Appointment
  campos: id, tenantId (se multi-tenant), patientId, doctorId, startsAt, status

  fabrica agendar(tenantId, patientId, doctorId, startsAt, agora)
    se startsAt <= agora: falha RegraDeNegocio("Não é possível agendar no passado.")      # INV-02
    retorna novo Appointment(status = AGENDADA)

  fabrica reconstruir(id, tenantId, patientId, doctorId, startsAt, status)                 # vindo da persistência
    retorna Appointment(...)                                                               # sem regras de criação

  metodo cancelar(por, agora)
    se status em [REALIZADA, FALTOU]: falha RegraDeNegocio("Consulta encerrada não pode ser cancelada.")
    se por = PACIENTE e (startsAt - agora) < 24h: falha RegraDeNegocio("Paciente cancela só até 24h antes.")  # INV-03
    status = CANCELADA

porta AppointmentRepository                     # o domínio define, a infraestrutura implementa
  buscarPorId(tenantId, id) -> Appointment opcional
  existeAtivaDoMedicoNoHorario(tenantId, doctorId, startsAt) -> booleano
  salvar(appointment) -> Appointment

erro AppointmentNaoEncontrado estende NaoEncontrado (de platform)
```

Sem setters: o estado só muda por `agendar`, `cancelar` e outros métodos de negócio.

---

## application: casos de uso

```
comando AgendarConsulta(patientId, doctorId, startsAt)

application service AppointmentService(repositorio: AppointmentRepository, contextoTenant, relogio)

  transacional agendar(cmd)
    tenant = contextoTenant.atual()
    se repositorio.existeAtivaDoMedicoNoHorario(tenant, cmd.doctorId, cmd.startsAt):   # INV-01
      falha Conflito("O médico já tem consulta neste horário.")
    consulta = Appointment.agendar(tenant, cmd.patientId, cmd.doctorId, cmd.startsAt, relogio.agora())
    retorna repositorio.salvar(consulta)

  transacional somente-leitura buscar(id)
    retorna repositorio.buscarPorId(contextoTenant.atual(), id) ou falha AppointmentNaoEncontrado(id)

  transacional cancelar(id, por)
    consulta = buscar(id)
    consulta.cancelar(por, relogio.agora())          # a regra está no domínio
    retorna repositorio.salvar(consulta)
```

O application service **orquestra**; regra de negócio fica no agregado. Se aparecer um "se" de regra de negócio aqui, mova-o para o domínio.

---

## infrastructure/persistence: a tecnologia de dados fica aqui

```
registro AppointmentRecord                     # espelha a tabela appointments
  id, tenant_id, patient_id, doctor_id, starts_at, status, created_at, updated_at

adapter AppointmentRepositoryAdapter implementa AppointmentRepository
  buscarPorId(tenantId, id)
    registro = acessoDados.buscar(onde id = id e tenant_id = tenantId)      # sempre filtra por tenant
    retorna paraDominio(registro)

  existeAtivaDoMedicoNoHorario(tenantId, doctorId, startsAt)
    retorna acessoDados.existe(onde tenant_id, doctor_id, starts_at e status em [AGENDADA, CONFIRMADA])

  salvar(consulta)
    registro = paraRegistro(consulta)
    retorna paraDominio(acessoDados.gravar(registro))

  paraDominio(registro) = Appointment.reconstruir(...)
```

O modelo de persistência e o acesso a dados ficam **visíveis só dentro deste pacote**. O resto do sistema só conhece a porta.

---

## presentation: HTTP e DTOs

```
request AgendarConsultaRequest                 # validação de entrada declarada aqui
  patientId: obrigatório, positivo
  doctorId: obrigatório, positivo
  startsAt: obrigatório, no futuro
  paraComando() = AgendarConsulta(patientId, doctorId, startsAt)

response AppointmentResponse(id, patientId, doctorId, startsAt, status)
  de(consulta) = AppointmentResponse(...)

controller AppointmentController  rota base "/api/v1/appointments"
  POST "/"            -> 201 + Location, corpo AppointmentResponse
                         documenta 409 (horário ocupado) e 422 (regra de negócio)
  GET  "/{id}"        -> 200 AppointmentResponse | 404
  POST "/{id}/cancel" -> 200 AppointmentResponse
```

O controller nunca devolve o agregado nem o modelo de persistência, e nunca acessa o repositório.

---

## platform: o que é compartilhado (técnico)

| Pacote | Conteúdo | Pode ser usado pelo domain? |
|---|---|---|
| `error` | erros-base: `ErroDeDominio`, `NaoEncontrado` (404), `Conflito` (409), `RegraDeNegocio` (422) | **sim** (sem framework) |
| `error` | tradutor de erros para o formato padrão da API (400 com erros por campo, 500 genérico) | não |
| `tenant` (opcional) | `TenantId` (sem framework) e o contexto que resolve o tenant da requisição | só o `TenantId` |
| `persistence` | base de persistência com `created_at`/`updated_at` | não |
| `paging` | consulta e resposta paginadas | não |
| `security`, `web` | autenticação, correlação, logs | não |

**O que NÃO vai para platform:** agregados, regras de negócio, enums de negócio, DTOs de serviços.

**Classes base proibidas:** serviço genérico, controller genérico, repositório genérico, CRUD genérico.

---

## Regra de dependência verificada por teste

O teste de arquitetura de cada serviço deve falhar quando:
1. uma classe de `domain` depende de framework web, de injeção, de persistência, de serialização ou de validação;
2. `presentation` acessa `infrastructure`;
3. `application` acessa `presentation` ou `infrastructure`;
4. `domain` usa partes de `platform` que não sejam os erros-base e o identificador de tenant;
5. o serviço depende de código de outro serviço, ou `platform` depende de algum serviço.

---

## Configuração
- Configuração de cada serviço lida de variáveis de ambiente, com valores padrão só para desenvolvimento local.
- Cada serviço usa o seu próprio esquema de dados; o mapeamento é validado contra o esquema ao subir.
- Porta por serviço, registrada na tabela de serviços do `docs/architecture/overview.md`.
- Um relógio injetado, para que o "agora" seja controlável nos testes.
