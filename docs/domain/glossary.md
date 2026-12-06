# Glossário do domínio

> Linguagem comum entre negócio, código e IA. Se um termo aparece aqui, o código usa ESTE nome
> (agregado, enum, tabela, campo, rota e texto da tela). Termos ambíguos são resolvidos aqui, uma única vez.
> Mantido pela skill /domain.

| Termo (negócio) | Nome no código | Serviço responsável | Definição | Não confundir com |
|---|---|---|---|---|
| [Consulta] | `Appointment` (agregado) | scheduling | [Horário reservado de um paciente com um médico, em uma data e hora.] | [Atendimento: o registro clínico do que aconteceu] |
| [Tenant, se houver: ex. Clínica] | [`TenantId` (platform)] | — (contexto técnico) | [Cliente isolado a que todos os dados pertencem.] | ... |
| [Paciente] | `Patient` | [patients] | ... | ... |

> Termos de **arquitetura** (serviço, módulo de build, camada, agregado, application service) estão definidos em `docs/architecture/overview.md`, seção "Terminologia". Este glossário é só para termos de **negócio**.

## Termos proibidos ou evitados
- [Ex.: "Agenda" sozinho é ambíguo. Use "Grade de horários" (disponibilidade do médico) ou "Consulta".]

## Mesmo termo em serviços diferentes
[Quando dois serviços usam a mesma palavra com significados diferentes, registre aqui. Ex.: "Paciente" em scheduling é só o ID e o nome para exibição; em patients é o cadastro completo.]
