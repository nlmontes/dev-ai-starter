---
name: spec
description: Cria uma spec em docs/specs/. Fundação (garantia técnica transversal, FND-NNN) com --foundation, ou negocial (feature visível ao usuário, NEG-NNN) sem a flag. Use quando o usuário pedir uma nova funcionalidade, mudança de comportamento ou garantia técnica, sempre ANTES de qualquer código.
argument-hint: "[--foundation] <nome-em-kebab-case> [descrição livre]"
---

# Criar spec

Pedido do usuário: $ARGUMENTS

Uma spec descreve **o quê** e **por quê**, nunca **como**. Nada de classes, tabelas ou endpoints: isso é do plan. Os dois tipos e as regras estão em `docs/specs/README.md`: leia-o primeiro.

## 1. Defina o tipo
- Com `--foundation` → **fundação** (`FND-NNN`, pasta `docs/specs/foundations/`, template `_template/spec-foundation.md`).
- Sem a flag → **negocial** (`NEG-NNN`, pasta `docs/specs/features/`, template `_template/spec.md`).
- Se o pedido parecer do outro tipo (ex.: pediu feature, mas é uma garantia técnica que várias features vão usar), aponte e pergunte antes de seguir.

## 2. Confira o pré-requisito (se faltar, PARE e diga o que fazer)
- **Fundação:** existe um ADR `Aceita` sobre o assunto em `docs/architecture/adr/`? Pelo menos duas features (atuais ou previstas no PRD) vão depender dela? Se só uma feature precisa, o assunto entra na spec dessa feature.
- **Negocial:** a feature **não tem serviço dono** e a spec não define arquitetura. Identifique quais **regras do domínio** ela usa (glossário e `docs/domain/*.md`) e, a partir delas, de quais domínios depende. Cada domínio referenciado existe e está `Aprovado`? Se algum estiver só como `Esboço`, ou não existir, pare e mande rodar `/domain <servico> detalhar` para ele. Se a feature trouxer uma **regra permanente nova**, pergunte em qual domínio ela deve ficar e mande registrá-la lá antes de aprovar a spec.

## 3. Leia o contexto
- Sempre: `docs/product/vision.md`, `docs/product/prd.md`, `docs/architecture/overview.md`, `docs/specs/README.md` e as specs existentes do mesmo tipo (evite sobreposição).
- Fundação: os ADRs que motivam e as outras fundações (para o "Depende de").
- Negocial: `docs/domain/glossary.md`, os `docs/domain/<servico>.md` das regras referenciadas e as fundações (toda feature depende de pelo menos FND-001 e FND-003). Para capacidades de sistemas externos, a tabela "Sistemas" do `overview.md` (só para saber que existem; a spec fala delas em termos de negócio).

## 4. Defina o id
Maior número **do tipo** + 1, com três dígitos: `FND-006`, `NEG-002`. Pasta: `foundations/FND-NNN-nome-em-kebab-case/` ou `features/NEG-NNN-nome-em-kebab-case/`.

## 5. Entreviste antes de escrever
No máximo 5 perguntas por rodada. Não invente respostas: o que ficar em aberto vai para "Questões em aberto"; o que você inferir vira "⚠️ Suposição:" com a origem.
- **Fundação:** que risco técnico ela elimina, o que precisa ser verdade sempre (garantias), como provar cada garantia com teste automatizado, exceções do projeto.
- **Negocial:** quem usa e qual problema resolve, fluxo principal e de erro, regras de negócio e limites, o que fica fora do escopo.

## 6. Escreva
Copie o template do tipo e preencha tudo.
- **Fundação:** garantias `G-xx`, regras técnicas `RT-xx`, critérios `CA-Txx` em Dado / Quando / Então, **cada um automatizável no CI** (inclua casos negativos que provam que a violação é barrada). Corpo **neutro** (sem nome do produto, sem regra de negócio); o que é do projeto vai em "Vinculação ao projeto". Liste as dependências novas previstas, sem adicioná-las.
- **Negocial:** item do PRD, **regras de domínio referenciadas** (`INV-xx` com a fonte; referencie, não redefina), **regras novas para o domínio** (se houver), regras `RN-xx` próprias da feature, capacidades de outros sistemas **em termos de negócio**, critérios `CA-xx` com casos de erro e de borda, e um `CA-E2E` do fluxo principal. Use os termos do glossário. **Não escreva serviços, sistemas, classes, tabelas nem endpoints.**
- Onde fica cada requisito: capacidade do sistema → PRD; regra que vale para qualquer feature → domínio (`INV-xx`); regra só desta feature → `RN-xx`. Se uma `RN-xx` já aparece em outra spec, proponha promovê-la a invariante no domínio.
- Em ambos: preencha **Depende de** (ids) e status `Rascunho`.

## 7. Registre no índice
Adicione a linha em `docs/specs/README.md` na tabela do tipo, com status `Rascunho`, "Depende de" e ADR (fundação) ou item do PRD e domínios referenciados (negocial). A coluna "Serviços" das features fica em branco até o plan. Se a spec veio do "Backlog sugerido", atualize aquela linha.

## 8. Pare
Mostre um resumo (id, garantias ou fluxos, critérios, dependências, questões em aberto) e **pare**. Peça aprovação explícita. Quando o usuário aprovar, mude o status para `Aprovada` na spec e no índice. Só então sugira `/plan <id>`, e só se tudo em "Depende de" estiver `Implementada`; caso contrário, diga qual spec precisa ser implementada antes.
