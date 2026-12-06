# Tasks [FND-NNN | NEG-NNN]: [Nome]

Marque `[x]` ao concluir. Cada task termina com seus testes verdes e um commit.

> **Ordem quando há vários serviços:** primeiro o serviço **fornecedor** (quem expõe o dado ou o evento), depois o **consumidor** (quem chama ou reage), por último a coordenação e o front. Dentro de cada serviço, de dentro para fora pelas camadas.

## Backend: serviço `<fornecedor>` (de dentro para fora)
- [ ] T01: domain: agregado/método de negócio + invariantes (teste puro primeiro). **Verificação:** teste puro do agregado verde.
- [ ] T02: domain: porta `<Agregado>Repository` (métodos novos).
- [ ] T03: application: caso de uso + command (porta mockada). **Verificação:** teste do application service verde.
- [ ] T04: infrastructure: migration + modelo de persistência + adapter. **Verificação:** teste de integração do adapter verde (incluindo isolamento por tenant, se multi-tenant).
- [ ] T05: presentation: DTOs + controller. **Verificação:** teste da camada HTTP verde (2xx, 400, 404/409/422).
- [ ] T06: testes rápidos e de integração do serviço `<fornecedor>` verdes, com o teste de arquitetura.

## Backend: serviço `<consumidor>` (se a feature usa mais de um serviço)
- [ ] T07: domain: porta da integração (ex.: `PatientDirectory`) + regra que usa o dado. **Verificação:** teste puro verde.
- [ ] T08: infrastructure: adapter HTTP ou de evento da integração (timeout, falha, tradução do modelo). **Verificação:** teste de integração do adapter verde (sucesso, tempo esgotado, indisponível).
- [ ] T09: application + presentation do caso de uso. **Verificação:** testes do application service e da camada HTTP verdes.
- [ ] T10: testes rápidos e de integração do serviço `<consumidor>` verdes, com o teste de arquitetura.

## Contrato
- [ ] T11: regenerar os tipos/clients da API e conferir o diff em `shared/api/<servico>/` de cada serviço alterado.

## Frontend
- [ ] T12: consultas e mutações em `features/<feature>/api` (client de cada serviço chamado) + respostas simuladas da API.
- [ ] T13: página/listagem com loading/erro/vazio + testes.
- [ ] T14: formulário + erros de validação por campo + testes.
- [ ] T15: rota e navegação.

## Fechamento
- [ ] T16: e2e no navegador dos CAs críticos e do `CA-E2E`.
- [ ] T17: verificação de todos os CAs com o MCP de navegador + review (`code-reviewer`).
- [ ] T18: atualizar docs (data-model, domínio, overview se houve integração nova, ADR se houver).
