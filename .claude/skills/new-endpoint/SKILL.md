---
name: new-endpoint
description: Procedimento para criar ou alterar um endpoint num serviço do backend (onion architecture: domain, application, infrastructure, presentation) e propagar o contrato para o frontend. Use sempre que for adicionar ou mudar uma rota da API.
---

# Novo endpoint (serviço onion → frontend)

Leia antes: `backend/CLAUDE.md` (estrutura e regra de dependência), `docs/conventions/backend.md` (exemplos de cada camada) e `docs/conventions/api.md`. Sintaxe, nomes de arquivo e bibliotecas seguem a stack (ADR-0001).

## 0. Onde fica
- Descubra o **serviço responsável** pelo recurso na tabela de `docs/architecture/overview.md`. Se nenhum serviço for responsável, pare e pergunte (talvez seja preciso a skill `new-service`).
- Descubra o **agregado**: o subpacote que se repete nas quatro camadas (`domain/<agregado>`, `application/<agregado>`...).

Trabalhe **de dentro para fora**, com o teste antes do código em cada camada.

## 1. domain/<agregado> (sem framework)
- A regra de negócio entra no **agregado**, como método de negócio (ex.: `cancelar(por, agora)`) ou fábrica (ex.: `agendar(...)`). Nada de alterar estado por fora.
- Precisa de um dado novo da persistência? Acrescente uma operação à **porta** de repositório (interface no domain).
- Erro novo? Estenda os erros-base de `platform` (não encontrado, conflito, regra de negócio).
- Teste: unitário puro do agregado, sem framework e sem mocks.
- **Proibido aqui:** qualquer dependência de framework web, injeção, persistência, serialização ou validação.

## 2. application/<agregado>
- Caso de uso como operação do application service, transacional (leituras como somente leitura, se a stack permitir).
- Entrada como um command (estrutura de dados imutável). A saída pode ser o próprio agregado.
- Se o projeto for multi-tenant, obtenha o tenant pelo contexto da platform e passe para a porta. O "agora" vem do relógio injetado.
- O application service orquestra; a regra fica no domínio. Se aparecer um "se" de regra de negócio aqui, mova-o para o agregado.
- Teste: do application service, com a porta substituída por mock ou fake.

## 3. infrastructure/persistence/<agregado>
- Só se a porta mudou: implemente a operação nova no adapter de repositório, com a consulta no acesso a dados da stack.
- Se multi-tenant, **toda** consulta filtra pelo tenant.
- Coluna nova? Use a skill `db-migration` e ajuste o modelo de persistência e o mapeamento no adapter.
- Teste: integração do adapter com banco descartável, incluindo (se multi-tenant) o caso "não enxerga dados de outro tenant".

## 4. presentation/<agregado>
- DTOs em `presentation/<agregado>/dto`: request (com validação de entrada e conversão para command) e response (montado a partir do agregado).
- Controller na rota `/api/v1/<recurso-plural>`:
  - valida a entrada; converte para command; chama o application service; converte para response
  - criação → `201` + `Location`; ação → `POST /{id}/<acao>`
  - documenta no contrato os erros possíveis
- Nunca devolva agregado nem modelo de persistência. Nunca acesse o repositório no controller.
- Teste: da camada HTTP (2xx, 400 de validação, 404/409/422).

## 5. Verificação do backend
- Testes rápidos do serviço verdes, **incluindo o teste de arquitetura**. Se ele falhar, o código está na camada errada: mova o código, nunca altere o teste.
- Prefixo novo? Registre na tabela de serviços do `overview.md`.

## 6. Contrato → frontend
1. Suba o serviço e regenere os tipos/clients do frontend (comando no `CLAUDE.md`).
2. Prefixo novo? Adicione o encaminhamento no servidor de desenvolvimento do frontend, apontando para a porta do serviço.
3. Em `src/features/<feature>/api`, crie a consulta ou mutação com o client do serviço (`shared/api/<servico>/`): leitura → consulta com chave de cache; escrita → mutação que invalida as chaves afetadas.
4. Acrescente a resposta simulada da API usada nos testes de componente.
5. Verificação de tipos verde. Erro de tipo aqui indica contrato quebrado: corrija o backend, não force o tipo.
