# [Nome do Projeto]

[Uma frase: o que o sistema faz e para quem.] Visão completa em docs/product/vision.md.

## Stack
<!-- Preencha na Etapa 0 (definir a stack). A decisão e o porquê ficam no ADR-0001. -->
- **frontend/**: [STACK FRONTEND: linguagem, framework de UI, roteamento, camada de dados do servidor, testes de componente, testes e2e]
- **backend/**: [STACK BACKEND: linguagem, framework, ferramenta de build, acesso a dados, testes, teste de arquitetura, formatador] · **onion architecture**: `platform/` (módulo de build técnico compartilhado) + `services/<servico>/` (um serviço implantável por pasta, camadas domain/application/infrastructure/presentation)
- **Banco de dados**: [BANCO DE DADOS] · um esquema de dados por serviço · migrations versionadas com [FERRAMENTA DE MIGRATION]
- **Contrato de API**: cada serviço publica seu contrato em [FORMATO DO CONTRATO], e o frontend gera os tipos/clients a partir dele com [GERADOR DE CLIENT]
- **Ambiente local**: [COMO SUBIR O BANCO E DEMAIS DEPENDÊNCIAS LOCAIS]

## Comandos
<!-- Preencha na Etapa 0 e confirme depois das fundações. Os hooks usam os mesmos comandos, configurados em .claude/harness.env. -->
| O quê | Comando |
|---|---|
| Subir o ambiente local (banco etc.) | `[comando]` |
| Backend: rodar um serviço | `[comando]` |
| Backend: testes rápidos (unitários + arquitetura) | `[comando]` |
| Backend: testes de integração | `[comando]` |
| Backend: formatar | `[comando]` |
| Frontend: rodar em desenvolvimento | `[comando]` → [URL local] |
| Frontend: tipos, lint e testes | `[comando]` |
| E2E | `[comando]` |
| Regenerar os tipos/clients da API | `[comando]` (com os serviços rodando) |

## Fluxo de trabalho obrigatório
1. Todo trabalho começa por uma spec aprovada pelo humano. Dois tipos (índice e regras em `docs/specs/README.md`):
   - **Fundação** `FND-NNN` (`docs/specs/foundations/`): garantia técnica transversal; `/spec --foundation <nome>`; exige ADR aceito.
   - **Negocial** `NEG-NNN` (`docs/specs/features/`): feature visível ao usuário; `/spec <nome>`. Sem arquitetura e **sem serviço dono**: referencia regras do domínio, e cada domínio referenciado precisa estar `Aprovado` (`/domain <servico> detalhar`). Serviços envolvidos, coordenação e integrações são decididos no plan.
   - Requisitos de negócio: capacidade → `docs/product/prd.md`; regra permanente → domínio (`INV-xx`); regra só da feature → spec (`RN-xx`).
2. Uma spec só vai para `/plan` quando tudo em "Depende de" estiver `Implementada`. O `plan.md` + `tasks.md` também precisam de aprovação.
3. A implementação segue task a task, com o teste escrito primeiro (skill `/implement`).
4. Se um endpoint mudar, atualize o contrato e regenere os tipos/clients do frontend. Nunca escreva tipos de API à mão no frontend.
5. Antes de dizer "pronto", testes, verificação de tipos e lint precisam estar verdes. O hook de Stop confere isso.

## Regras inegociáveis
- Respeite a regra de dependência da onion architecture (backend/CLAUDE.md). O domínio não depende de framework; o teste de arquitetura barra violações, e ele não pode ser alterado para passar.
- Código de domínio nunca vai para `backend/platform/`.
- Nunca edite uma migration já commitada. Crie uma nova (`/db-migration`).
- Não adicione dependências sem perguntar.
- Nada de segredos no código. Configuração vem de variáveis de ambiente.
- Não faça `git push`: o humano revisa e publica.
- Na dúvida sobre um requisito, pergunte. Não invente regra de negócio.

## Onde está o detalhe (leia quando for relevante)
- Arquitetura, serviços e sistemas: docs/architecture/overview.md · Modelo de dados: docs/architecture/data-model.md
- Decisões já tomadas (inclusive a stack): docs/architecture/adr/
- Termos de arquitetura (sistema, serviço, módulo de build, agregado, application service, feature): docs/architecture/overview.md, seção Terminologia. Não use "módulo" sozinho.
- Regras de negócio e vocabulário: docs/domain/ (um arquivo por serviço + glossary.md). Use os nomes do glossário no código.
- Backend: backend/CLAUDE.md e docs/conventions/backend.md
- Frontend: frontend/CLAUDE.md e docs/conventions/frontend.md
- API: docs/conventions/api.md · Testes: docs/conventions/testing.md

## Aprendizados
<!-- Quando a IA errar algo duas vezes, registre aqui em uma linha, ou transforme em hook/skill. -->
