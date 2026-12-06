# Plan [FND-NNN | NEG-NNN]: [Nome]

Spec: ./spec.md · **Status**: Rascunho | Aprovado

> **Fundação:** a "Estratégia de testes" mapeia cada `CA-Txx` para um teste automatizado no CI; as partes afetadas costumam ser `platform`, arquivo de build raiz, CI e a estrutura dos serviços. Use só as seções que se aplicam.
> **Feature:** é aqui (e não na spec) que se decide quais serviços participam, quem coordena os passos e como eles se integram. Mapeie cada `CA-xx` e o `CA-E2E` para testes.

## ⚠️ Decisões que precisam de aprovação
[Dependências novas, mudanças que quebram contrato, serviço novo (`/new-service`), integração com sistema externo, ADR necessário. Vazio se não houver.]

## Abordagem
[Visão geral em 3–6 linhas. Feature existente usada como referência de padrão.]

## Serviços envolvidos
Derivados das regras e dados que a feature usa. Cada regra fica no serviço responsável por ela.

| Serviço | Sistema | Interno/Externo | O que faz nesta feature | Regras/dados usados |
|---|---|---|---|---|
| [scheduling] | [Clínico] | interno | [cria e confirma a consulta] | [INV-01, RN-01] |
| [patients] | [Clínico] | interno | [informa se o paciente está ativo] | [INV-03] |
| [payment] | [Financeiro] | externo | [processa o pagamento] | [contrato v2] |

## Coordenação
Quem encadeia os passos quando a feature usa mais de um serviço. Vazio se só um serviço participa.
- **Escolhida:** [o frontend chama cada serviço | um serviço chama os outros pela API | coreografia por eventos]
- **Por quê:** ...
- **Alternativas descartadas:** ...
- **Consistência e falhas:** [o que acontece se um passo falhar no meio; compensação, se houver]

## Integrações
| De → Para | Tipo (API/evento) | Contrato | Timeout / retentativa | Se falhar | Porta e adapter |
|---|---|---|---|---|---|
| [scheduling → patients] | API síncrona | `GET /api/v1/patients/{id}/status` | [2s, sem retentativa] | [recusa o agendamento com 503] | `PatientDirectory` (porta no domain) / `PatientDirectoryApiAdapter` (infrastructure) |
| [scheduling → payment (externo)] | evento | [link do contrato] | — | [consulta fica pendente] | `PaymentGateway` / adapter de tradução |

> Chamada síncrona entre serviços exige a fundação de comunicação entre serviços `Implementada`. Integração com sistema externo exige o contrato acordado e referenciado na tabela "Sistemas" do `overview.md`.

## Backend: um bloco por serviço interno
Base: `backend/services/<servico>/` (camadas → agregados; nomes de arquivo conforme a stack)

### Serviço `<servico>` · agregado(s) `<agregado>`
- **Domínio:** métodos de negócio / invariantes novas: ... · portas novas ou alteradas: ...
- **Banco (schema do serviço):** migration `V{n}__...sql`: ... · entidades afetadas: ...
- **Contrato da API:**

| Método | Rota | Request | Response | Erros |
|---|---|---|---|---|
| POST | /api/v1/... | `XRequest` | 201 `XResponse` | 400, 409, 422 |

| Camada | Arquivos |
|---|---|
| domain/<agregado> | `+ ...` (agregado, value objects, portas, exceções) |
| application/<agregado> | `+ ...Service`, `+ ...Command` |
| infrastructure/persistence/<agregado> | `~ ...Record` (modelo de persistência), `~ ...RepositoryAdapter` |
| infrastructure/<integracao> | `+ ...ApiAdapter` ou adapter de evento (se chama outro serviço) |
| presentation/<agregado> | `+ ...Controller`, `+ dto/...Request`, `+ dto/...Response` |
| resources/db/migration | `+ V{n}__...sql` |

*(repita o bloco para cada serviço interno envolvido)*

## Frontend: arquivos
- `+ frontend/src/features/<feature>/api` (usa o client de cada serviço chamado)
- `+ frontend/src/features/<feature>/pages/...`
- `~ frontend/src/app/` (arquivo de rotas)

## Estratégia de testes
| Critério | Teste | Serviço / camada |
|---|---|---|
| CA-01 | teste do application service `..._CA01` | scheduling / application |
| CA-02 | teste de integração do `PatientDirectoryApiAdapter` | scheduling / infrastructure |
| CA-E2E | e2e em `frontend/e2e/` | front + serviços |

## Riscos e alternativas
- Risco: ... → mitigação: ...
- Alternativa descartada: ... porque ...
