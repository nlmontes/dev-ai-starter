# Domínio: [serviço]

- **Serviço**: `backend/services/[servico]/` · **Pacote do domínio**: `[base].[servico].domain`
- **Status**: Esboço | Aprovado *(Aprovado = detalhado pelo `/domain <servico> detalhar` e aprovado por você)*
- **Specs que usam este domínio**: [001, 004...]

> Este documento descreve REGRAS DE NEGÓCIO, não o desenho do código.
> Cada serviço é um contexto de negócio, e este arquivo é o "livro de regras" dele.
> As invariantes daqui são implementadas nos **agregados da camada `domain`** (sem framework),
> testadas com testes puros, e, quando possível, reforçadas por constraint no banco.
> Classes, DTOs e endpoints são decididos no plan.md de cada feature.

## Responsabilidade
[O que este serviço faz, em 2–3 frases.]

**Não é responsabilidade deste serviço:**
- [Ex.: cobrança (é do billing), envio de notificações (é do notification)]

## Agregados
| Agregado | Pacote | Descrição | Entidades/VOs internos |
|---|---|---|---|
| [Appointment] | `domain.appointment` | [reserva de um paciente com um médico em data/hora] | [AppointmentId, TimeSlot] |

> Um agregado é o responsável por um conjunto de dados: só ele altera o próprio estado, sempre por métodos de negócio.
> Outros agregados são referenciados apenas pelo ID.

---

## Agregado: [Appointment]

### Invariantes (regras que NUNCA podem ser quebradas)
| ID | Regra | Onde é garantida |
|---|---|---|
| INV-01 | [Um médico não tem duas consultas ativas no mesmo horário.] | [application (consulta a porta) + índice único parcial no banco] |
| INV-02 | [Não se agenda consulta no passado.] | [agregado: `Appointment.schedule`] |
| INV-03 | [Paciente cancela só até 24h antes.] | [agregado: `Appointment.cancel`] |

### Ciclo de vida
```mermaid
stateDiagram-v2
  [*] --> SCHEDULED
  SCHEDULED --> CONFIRMED: paciente confirma
  SCHEDULED --> CANCELLED: paciente (até 24h antes) ou recepção
  CONFIRMED --> DONE: médico finaliza
  CONFIRMED --> NO_SHOW: 30 min após o horário sem check-in
```
| Transição | Método de negócio | Quem pode | Condição |
|---|---|---|---|
| SCHEDULED → CANCELLED | `cancel(by, now)` | paciente, recepção | paciente: até 24h antes |

### Contexto de tenant *(só se o projeto for multi-tenant)*
[Todo agregado pertence a um tenant. Alguma regra varia por tenant? Ex.: prazo de cancelamento configurável por tenant.]

---

## Fronteiras com outros serviços
| Serviço | Sistema | O que ele pode pedir a este (API/evento) | O que NÃO pode |
|---|---|---|---|
| [billing] | [Financeiro (externo)] | [consultar consultas DONE por período (API)] | [alterar consultas] |

Este serviço depende de: [patients (validar que o paciente existe, via API), doctors (grade de horários)]

> Serviços não compartilham código de domínio nem tabelas. Dados de outro serviço chegam por API ou evento e são referenciados só pelo ID.

## Questões em aberto
- [ ] ...
