# Passo a passo: do zero até a primeira feature, no starter de desenvolvimento com IA (onion, independente de stack)

Este documento responde a três perguntas:

1. **Em que ordem** se constrói um projeto com este starter, desde a ideia até o ponto em que o primeiro `/plan` pode rodar, e o que vem depois? (Partes 1 a 3)
2. **Como o ambiente de IA funciona** (quem faz o quê, quando cada arquivo é lido)? (Parte 4)
3. **Quem executa cada passo** de cada comando, na ordem em que acontece? (Parte 5)

Se você quer ver **quem faz cada passo** (você, o programa ou a IA) de cada comando, vá direto à **Parte 5**.

> **Este documento explica o processo**: leia uma vez para entender. No dia a dia, use a cola **[COMO-USAR.md](../COMO-USAR.md)** (formato dos comandos, a ordem em uma lista e os prompts prontos de cada etapa, com a mesma numeração deste documento). Status e dependências das specs: [índice de specs](specs/README.md).

Os prompts **não** são repetidos aqui: cada etapa aponta para o prompt da mesma etapa na cola. Os exemplos usam um sistema de agendamento para clínicas (serviço `scheduling`, agregado `appointment`); troque pelos do seu projeto.

## Índice

- [Parte 1: A ideia em uma página](#parte-1-a-ideia-em-uma-página)
  - [O princípio](#o-princípio)
  - [O fluxo](#o-fluxo)
  - [Resumo das etapas](#resumo-das-etapas)
  - [Regras que valem o tempo todo](#regras-que-valem-o-tempo-todo)
- [Parte 2: Etapa por etapa](#parte-2-etapa-por-etapa)
  - [Etapa 0: Brief e definição da stack](#etapa-0-brief-e-definição-da-stack)
  - [Etapa 1: Produto](#etapa-1-produto-visionmd--prdmd)
  - [Etapa 2: Forma da arquitetura](#etapa-2-forma-da-arquitetura-overviewmd--adrs-de-forma)
  - [Etapa 3: Domínio, em esboço](#etapa-3-domínio-em-esboço)
  - [Etapa 4: Dados](#etapa-4-dados-data-modelmd)
  - [Etapa 5: ADRs que as fundações exigem](#etapa-5-adrs-que-as-fundações-exigem)
  - [Etapa 6: Specs de fundação](#etapa-6-specs-de-fundação-fnd-nnn)
  - [Etapa 7: Domínios detalhados para a primeira feature](#etapa-7-domínios-detalhados-para-a-primeira-feature)
  - [Etapa 8: A primeira spec negocial](#etapa-8-a-primeira-spec-negocial-neg-001)
  - [Etapa 9: Portão "pronto para planejar"](#etapa-9-portão-pronto-para-planejar)
  - [Etapa 10: Plan e implementação, spec a spec](#etapa-10-plan-e-implementação-spec-a-spec)
  - [Etapa 11: Alinhar o harness ao código real](#etapa-11-alinhar-o-harness-ao-código-real)
  - [Etapa 12: Rotina por feature](#etapa-12-rotina-por-feature-fase-2)
- [Parte 3: Onde este projeto está](#parte-3-onde-este-projeto-está)
- [Parte 4: Como o ambiente de IA funciona](#parte-4-como-o-ambiente-de-ia-funciona)
  - [Três atores](#três-atores)
  - [O mapa do projeto](#o-mapa-do-projeto)
  - [O que acontece quando você digita `claude`](#o-que-acontece-quando-você-digita-claude)
  - [O ciclo de cada ação](#o-ciclo-de-cada-ação)
  - [Como uma feature atravessa as camadas (onion)](#como-uma-feature-atravessa-as-camadas-onion)
  - [Como passar argumentos](#como-passar-argumentos)
  - [Quem chama o quê](#quem-chama-o-quê)
  - [Tabela de referência: cada arquivo, quem usa e quando](#tabela-de-referência-cada-arquivo-quem-usa-e-quando)
  - [Manter o harness](#manter-o-harness)
  - [Personalizar o harness](#personalizar-o-harness)
  - [Terminologia](#terminologia)
  - [Vocabulário dos identificadores](#vocabulário-dos-identificadores)
  - [Em uma frase](#em-uma-frase)
- [Parte 5: Quem executa cada passo](#parte-5-quem-executa-cada-passo)
  - [Sempre que uma sessão começa (ou após `/clear`)](#sempre-que-uma-sessão-começa-ou-após-clear)
  - [Conversa livre da Fase 0](#conversa-livre-da-fase-0-produto-arquitetura-dados-e-adrs-não-usa-skill)
  - [`/domain`](#domain-servico-detalhar)
  - [`/spec` e `/spec --foundation`](#spec-nome-e-spec---foundation-nome)
  - [`/plan`](#plan-id)
  - [`/implement`](#implement-id)
  - [`/new-service`](#new-service-nome)
  - [`/update-harness`](#update-harness)
  - [Quando uma regra "tem que valer sempre"](#quando-uma-regra-tem-que-valer-sempre)

---

## Parte 1: A ideia em uma página

### O princípio
Cada etapa produz um documento que **a etapa seguinte lê**. Decide-se de fora para dentro (produto → forma da arquitetura → negócio → dados → garantias técnicas → primeira feature), e **só se escreve código depois que tudo o que a Fase 1 precisa está aprovado**. O erro é barato no texto e caro no código.

### O fluxo

```mermaid
flowchart TD
  E0[0. Brief e encaixe no starter] --> E1[1. vision.md + prd.md]
  E1 --> E2[2. overview.md + ADRs de forma]
  E2 --> E3[3. /domain: esboço de todos os serviços]
  E3 --> E4[4. data-model.md por schema de serviço]
  E4 --> E5[5. ADRs que as fundações exigem]
  E5 --> E6[6. Revisar e aprovar FND-001 a FND-005]
  E6 --> E7[7. /domain detalhar: domínios que a 1ª feature usa]
  E7 --> E8[8. Spec negocial NEG-001]
  E8 --> E9{9. Portão: pronto para planejar?}
  E9 -->|não| E9a[corrigir e voltar à etapa que falhou]
  E9a --> E9
  E9 -->|sim| E10[10. /plan → revisão → /implement, spec a spec, na ordem de dependência]
  E10 --> E11[11. Alinhar harness ao código real]
  E11 --> E12[12. Rotina por feature: /domain → /spec → /plan → /implement]
```

### Resumo das etapas

| # | Etapa | Entra | Sai | Quem aprova |
|---|---|---|---|---|
| 0 | Brief e definição da stack | ideia; starter | ADR-0001 (stack) proposto; marcadores de stack preenchidos; `harness.env` e permissões configurados; multi-tenant decidido; topo do `CLAUDE.md` | você |
| 1 | Produto | brief | `vision.md`, `prd.md` | você |
| 2 | Forma da arquitetura | PRD | `overview.md` com as tabelas de serviços e de sistemas; ADR-0001 e ADR-0002 aceitos | você |
| 3 | Domínio (esboço) | PRD, overview | `glossary.md`, uma página curta por serviço | você + quem conhece o negócio |
| 4 | Dados | domínio, ADRs | `data-model.md`, um schema por serviço | você |
| 5 | ADRs sob demanda | fundações do kit | ADRs que as fundações exigem, aceitos | você |
| 6 | Fundações | ADRs | `FND-001` a `FND-005` aprovadas (ajustadas ao projeto) | você |
| 7 | Domínios da 1ª feature | esboço | `docs/domain/<servico>.md` `Aprovado` para cada serviço cujas regras ela usa | você + negócio |
| 8 | 1ª feature | domínio, fundações | `NEG-001` aprovada | você |
| 9 | Portão | tudo acima | checklist verde; commit | você |
| 10 | Plan e implementação | specs aprovadas | código, testes, specs `Implementada` | você, a cada plan |
| 11 | Alinhar o harness | código real | `CLAUDE.md`, conventions e skills fiéis ao código | você |
| 12 | Rotina por feature | PRD | próximas features (e serviços, quando preciso) | você |

### Regras que valem o tempo todo
- **A IA não inventa regra de negócio.** Pergunta (no máximo 5 perguntas por rodada) e registra o que ficou em aberto. Inferência vira **⚠️ Suposição** com a origem.
- **Aprovação humana em cada saída.** A IA para e pede aprovação ao fim de cada spec, domínio, ADR e plan.
- **Uma sessão por etapa**, com `/clear` entre elas: contexto limpo rende melhor.
- **Commit ao fim de cada etapa**, com mensagem que diga o que foi decidido. O `git push` é seu.
- **Cada tipo de documento tem uma função**, sem sobreposição:

| Documento | Responde | Não contém |
|---|---|---|
| `docs/product/` | O quê e para quem; **capacidades** do sistema; decisões de produto | Como construir |
| ADR (`docs/architecture/adr/`) | Decisão **técnica** de arquitetura | Decisão de produto ou regra de negócio |
| `overview.md` | Terminologia, serviços, sistemas (internos e externos), portas, prefixos, camadas, fluxo de requisição | Regras de negócio |
| `docs/domain/` | Regras de negócio **permanentes** (`INV-xx`), agregados, vocabulário, estados (um arquivo por serviço; cada regra com um único serviço responsável) | Tecnologia |
| `data-model.md` | Estrutura de dados por schema de serviço | Regra de negócio (só aponta o `INV-xx`) |
| Spec de **fundação** (`FND-NNN`) | Garantia técnica verificável por teste no CI | Nome de produto no corpo (vai na "Vinculação ao projeto") |
| Spec **negocial** (`NEG-NNN`) | Comportamento visível a um perfil; regras só desta feature (`RN-xx`); referência às `INV-xx` que usa | Arquitetura: serviços, sistemas, classes, tabelas, endpoints. **A feature não tem serviço dono** |
| `plan.md` / `tasks.md` | **Como** implementar: serviços envolvidos, coordenação, integrações, arquivos por serviço e camada | Escopo novo |

- **Onde fica cada requisito de negócio:** capacidade do sistema → PRD; regra que vale para qualquer feature → domínio (`INV-xx`); regra só de uma feature → spec (`RN-xx`). Uma `RN-xx` que se repete em outra feature é promovida a `INV-xx`. O fio de rastreabilidade: PRD → `NEG` → `INV`/`RN` → `CA` → teste.

---

## Parte 2: Etapa por etapa

### Etapa 0: Brief e definição da stack
**Objetivo:** definir o que será construído, escolher a stack e adaptar o starter a ela.

O starter não traz nenhuma tecnologia: os lugares que dependem da stack estão marcados com `[STACK ...]`, `[BANCO DE DADOS]`, `[FERRAMENTA ...]`, `[FORMATO DO CONTRATO]`, `[comando]` etc., e os hooks leem os comandos de `.claude/harness.env`.

1. **Descreva o projeto em um parágrafo**: produto, público e a forma geral (frontend, backend, banco, se atende vários tenants, quantos serviços imagina).
2. **Confirme o estilo.** O starter assume:

   | O starter assume | Onde está | Se não servir |
   |---|---|---|
   | Onion architecture, `platform` + um módulo de build por serviço, um esquema de dados por serviço | ADR-0002, `backend/CLAUDE.md` | Reescreva o ADR-0002 e o `backend/CLAUDE.md` |
   | Cada serviço implantado separadamente | ADR-0002, seção "Implantação" | Para um único implantável (monólito modular), registre num ADR; a estrutura não muda |
   | Multi-tenant **opcional** | overview, `backend/CLAUDE.md`, ADR-0002 item 7, FND-001 | Se não for multi-tenant, remova as partes marcadas como opcionais |

3. **Defina a stack** com o prompt da Etapa 0 do COMO-USAR. A IA propõe opções para cada linha do ADR-0001 (frontend, backend, ferramenta de build com vários módulos, acesso a dados, testes de cada camada da pirâmide, teste de arquitetura, banco, migrations, contrato de API e gerador de client, ambiente local, CI), você escolhe, e ela:
   - escreve o ADR-0001 como **Proposta**;
   - substitui os marcadores de stack nos `CLAUDE.md`, no `overview.md`, no `data-model.md` e nas convenções;
   - preenche a seção "Comandos" do `CLAUDE.md` e o `.claude/harness.env` com os comandos **esperados** (marcados "a confirmar": o código ainda não existe);
   - libera os comandos de rotina da stack em `allow` e a instalação de dependências em `ask`, no `.claude/settings.json`;
   - acrescenta ao `.gitignore` as pastas de build e de dependências da stack.
4. **Prepare o repositório:** troque o topo do `CLAUDE.md` (`[Nome do Projeto]` e `[Uma frase...]`), torne os hooks executáveis (`chmod +x .claude/hooks/*.sh`) e faça o primeiro commit.
5. Confira os **pré-requisitos** na cola ([COMO-USAR.md](../COMO-USAR.md)).

**Pronto quando:** o ADR-0001 está proposto (aceito na Etapa 2, junto com o ADR-0002), não sobra nenhum marcador de stack (a cola tem o comando que procura) e o commit inicial existe.
**Armadilha:** escolher uma stack sem ferramenta para algum tipo de teste da pirâmide (principalmente o teste de arquitetura e o banco descartável para testes de integração). Sem eles, o hook de Stop e as fundações perdem a força.

### Etapa 1: Produto (`vision.md` + `prd.md`)
**Objetivo:** fixar o que é o produto, para quem, e o que entra no MVP.

**Prompt:** Etapa 1 do [COMO-USAR.md](../COMO-USAR.md). A IA entrevista (máx. 5 perguntas por rodada) e preenche os dois arquivos.

**O que deve existir:**
- `vision.md`: problema, público, proposta, métricas, escopo do MVP e o que fica fora.
- `prd.md`: tabela de capacidades com perfil e prioridade (MVP / Depois) e **requisitos transversais** (multi-clínica, autenticação, auditoria, LGPD, acessibilidade, idioma e fuso).
- As **pendências de produto** listadas, sem chute.

**Pronto quando:** todo item do PRD tem prioridade e perfil, e o que ninguém sabe ainda está marcado como pendência.
**Armadilha:** requisito transversal (multi-clínica, LGPD) escondido no meio do texto. Ele precisa de seção própria, porque dele nascem ADRs e fundações.

### Etapa 2: Forma da arquitetura (`overview.md` + ADRs de forma)
**Objetivo:** decidir a **forma** do sistema, antes de entrar em dados ou negócio.

**Prompt:** Etapa 2 do COMO-USAR. A IA preenche o `overview.md` (componentes, **tabela de serviços** com sistema, responsabilidade, agregados, porta e prefixos de API, **tabela de sistemas** com os internos e os externos com que o projeto se integra, fluxo de requisição, decisões transversais) e lista as decisões que faltam, com 2 a 3 opções e prós e contras.

**ADRs desta etapa:**
1. `0001` stack: já vem no kit; revise e mude para **Aceita**.
2. `0002` onion + serviços + schema por serviço + multi-tenant: já vem no kit; **confirme o modelo de implantação** e mude para **Aceita**.

**Regra:** ADR é só para **decisão técnica**. Decisão de produto fica no PRD; regra de negócio, no domínio (etapa 3).

**Pronto quando:** o `overview.md` descreve os serviços (sem dependências circulares entre eles) e os ADRs de forma estão aceitos.
**Armadilha:** decidir agora ADRs que nenhuma fundação da Fase 1 precisa (gateway, eventos entre serviços). Eles ficam no "Backlog sugerido" do [índice de specs](specs/README.md) e só nascem quando uma spec exigir.

### Etapa 3: Domínio, em esboço
**Objetivo:** escrever o negócio em um lugar só, antes de modelar os dados.

**Comando:** a forma completa é

```
/domain [servico] [esboco|detalhar] [agregado]
```

| Você digita | O que a skill faz |
|---|---|
| `/domain` | **sem argumentos:** esboça **todos** os serviços do overview e cria/atualiza o glossário (uso da Fase 0) |
| `/domain scheduling` ou `/domain scheduling esboco` | esboça **só** esse serviço (ex.: um serviço que entrou no overview depois) |
| `/domain scheduling detalhar` | **aprofunda** o serviço: estados, transições, invariantes, prazos; no fim, status `Aprovado` (antes da 1ª feature que usa regras desse serviço) |
| `/domain scheduling detalhar appointment` | aprofunda **só um agregado** do serviço (agregado novo ou regra nova) |

Nesta etapa use `/domain` **sem argumentos**. A skill cria `docs/domain/glossary.md` e **uma página curta por serviço** do overview, com:
- **Responsabilidade** do serviço e o que **não** é dele.
- **Agregados** principais (cada um será um subpacote nas quatro camadas).
- **Invariantes óbvias** (o que nunca pode ser falso).
- **Fronteiras**: o que o serviço oferece e o que precisa dos outros (por API ou evento).

Ela também aponta problemas: dois serviços responsáveis pelo mesmo conceito, dependência circular, regra de negócio que alguém quer pôr em `platform` (proibido).

**Por que antes do `data-model.md`:** as fronteiras definem de quem é cada dado e quais referências entre serviços existem (só por ID, sem FK); as invariantes viram constraints do banco.

**O que fica para depois:** ciclo de vida completo e invariantes detalhadas de cada serviço, pelo `/domain <servico> detalhar`, **quando chegar a primeira feature que usar as regras daquele serviço** (etapa 7).

**Pronto quando:** todos os serviços têm responsabilidade, agregados e fronteiras, e o glossário tem uma definição por termo com o serviço responsável.
**Sistemas simples (CRUD):** preencha pelo menos o glossário.

### Etapa 4: Dados (`data-model.md`)
**Objetivo:** estruturar os dados **a partir do domínio**.

**Prompt:** Etapa 4 do COMO-USAR. As convenções de banco já estão na skill `db-migration` (snake_case, tabelas no plural, `tenant_id` + índice se multi-tenant, `created_at`/`updated_at`, constraints com nome, sem chave estrangeira entre esquemas). Se o projeto quiser outras (tipo de chave, enums em tabela...), registre num ADR antes.

O `data-model.md` tem **uma seção por schema de serviço**: tabelas, colunas, constraints, marcação de dado pessoal (LGPD), referências a outros serviços (só o ID, validado por API). Cada invariante que o banco reforça aponta para o seu `INV-xx`.

**Pronto quando:** se multi-tenant, toda tabela de dado de tenant tem `tenant_id` (ou consta como exceção justificada), e o documento diz que o modelo **ainda não foi executado**.
**Armadilha:** modelar uma tabela por tela. A fronteira de serviço manda mais que a tela.

### Etapa 5: ADRs que as fundações exigem
**Objetivo:** aceitar só os ADRs de que **alguma fundação** depende.

Regra do starter: **uma spec de fundação só nasce com o ADR do assunto aceito.** As fundações do kit citam como "a criar":
- **autenticação** (e, se multi-tenant, a origem do tenant: FND-001);
- **estilo de UI** (FND-004: biblioteca de componentes, responsividade).

**Prompt:** Etapa 5 do COMO-USAR. A IA traz as opções, você escolhe, ela escreve como **Proposta** e você muda para **Aceita**. Cada ADR lista as dependências novas que o plan terá de pedir (por exemplo, a biblioteca de segurança), mas **não as adiciona**.

**Pronto quando:** cada fundação que você vai manter tem os seus ADRs aceitos.

### Etapa 6: Specs de fundação (`FND-NNN`)
**Objetivo:** fixar as **garantias técnicas verificáveis** que todas as features vão assumir.

O kit traz cinco fundações **rascunhadas, com corpo neutro**:

| Id | Garante | Depende de |
|---|---|---|
| FND-001 | Núcleo técnico (`platform`, módulo de build mínimo de serviço) e isolamento por tenant (opcional) | — |
| FND-002 | Saúde e rastreabilidade (health, correlação, logs JSON sem dado pessoal) | FND-001 |
| FND-003 | Erros padronizados (ProblemDetail), regra de dependência verificada por teste de arquitetura e fluxo de referência pelas quatro camadas | FND-001, FND-002 |
| FND-004 | Shell do frontend e contrato de API por serviço | FND-003 |
| FND-005 | Ambiente local reproduzível e CI | FND-001, FND-002 |

**Prompt:** Etapa 6 do COMO-USAR, uma fundação por sessão, na ordem de dependência. Para cada uma: ajuste aos ADRs, preencha a **Vinculação ao projeto** (nomes, primeiro serviço, exceções), resolva as **Questões em aberto** e aprove. Junte, divida ou apague fundações que não fizerem sentido no seu projeto.

**Para criar uma fundação nova:** `/spec --foundation <nome>`.

**Cada fundação tem:** garantias (`G-xx`), regras técnicas (`RT-xx`) e critérios técnicos (`CA-Txx`) em **Dado / Quando / Então**. Todo critério vira um teste automatizado que roda no CI, incluindo os negativos (por exemplo, o teste de arquitetura **falha** quando o `domain` depende de um framework).

**Pronto quando:** as fundações estão `Aprovada` no arquivo e no índice, sem "Questões em aberto".
**Armadilha:** criar fundação que só uma feature usa. Nesse caso o assunto fica dentro da spec dessa feature.

### Etapa 7: Domínios detalhados para a primeira feature
**Comando:** `/domain <servico> detalhar [agregado]` (por exemplo, `/domain scheduling detalhar`; para aprofundar só um agregado, `/domain scheduling detalhar appointment`). Sintaxe completa na [Etapa 3](#etapa-3-domínio-em-esboço).

A skill parte do esboço e entrevista sobre o que falta: **invariantes** (`INV-xx`, dizendo onde cada uma é garantida: no agregado, na application consultando a porta, numa constraint do banco), **ciclo de vida** (estados, o método de negócio de cada transição e quem pode), **fronteiras** e números e prazos (inclusive se variam por clínica). Nunca inventa regra; inferência fica como ⚠️.

**Regra do starter:** uma spec negocial só é aprovada quando **todos os domínios cujas regras ela referencia** estão `Aprovado`. O `/spec` confere e para se algum não estiver. Se a primeira feature usar regras de mais de um serviço, detalhe cada um.
**Pronto quando:** `docs/domain/<servico>.md` está `Aprovado`.

### Etapa 8: A primeira spec negocial (`NEG-001`)
**Comando:** `/spec <nome> <descrição>` (sem `--foundation`).

É a primeira **fatia vertical**: uma feature pequena que atravessa front, API e banco e **prova que as fundações funcionam juntas** (normalmente o login da equipe). Ela referencia o item do PRD e as regras do domínio (`INV-xx` e glossário), **não redefine regra** e **não fala de arquitetura**: quais serviços participam e como se coordenam é decidido no plan. Critérios em Dado / Quando / Então (`CA-xx`), com casos de erro e de borda, e um `CA-E2E` do fluxo principal.

**Pronto quando:** a spec está `Aprovada` e declara em "Depende de" as fundações de que precisa.

### Etapa 9: Portão "pronto para planejar"
**Por que escrever todas as specs da Fase 1 antes do primeiro plan:** as specs se influenciam. O login pode revelar uma exceção ao isolamento (por exemplo, a tabela de cadastro das próprias clínicas), e a necessidade de mostrar erros na tela pode mudar a FND-003. Quem planeja uma por uma descobre isso tarde.

**Checklist (tudo verde, ou não passa):**
- [ ] Todas as specs da Fase 1 estão `Aprovada` e sem "Questões em aberto" (exceto as que o plan resolve, nomeadas).
- [ ] Todo ADR citado por alguma fundação está `Aceita`.
- [ ] Todo domínio referenciado pela `NEG-001` está `Aprovado`.
- [ ] O [índice](specs/README.md) lista tudo, com dependências corretas e sem ciclos.
- [ ] Nenhum link quebrado; ids (`FND-`, `NEG-`, `INV-`) consistentes entre os arquivos.
- [ ] As dependências novas (bibliotecas) estão **listadas por spec**, para serem aprovadas no plan.
- [ ] O `CLAUDE.md` não tem marcadores de modelo.
- [ ] Commit feito (o push é seu).

### Etapa 10: Plan e implementação, spec a spec
**Regra:** uma spec só vai para `/plan` e `/implement` quando **todas** as de "Depende de" estiverem `Implementada`. Portanto os plans **não** são feitos de uma vez: cada um nasce quando a spec anterior termina.

**O laço**, na ordem de dependência (aqui: `FND-001` → `FND-002` → `FND-003` → `FND-004` → `FND-005` → `NEG-001`):

| Passo | Você digita | A IA produz | Você faz |
|---|---|---|---|
| 1 | `/plan FND-001` (de preferência no modo de plano, Shift+Tab) | `plan.md` + `tasks.md`; dependências novas no topo | **revisa** abordagem, riscos, tabela critério → teste; **aprova** (e as dependências, de uma vez) |
| 2 | `/implement FND-001` | código e testes task a task, com o teste escrito primeiro; commits; review do `code-reviewer`; resumo com cada critério ✅ ou ❌ | acompanha; revisa o diff |
| 3 | — | spec marcada `Implementada` no `spec.md` e no índice; aviso das specs liberadas | confirma, abre o PR e segue para a próxima |

**Onde prestar mais atenção:**
- `/plan FND-001`: estrutura do build com vários módulos, o que entra em `platform`, o módulo de build mínimo do serviço. É **a revisão de plano mais importante do projeto**.
- `/implement FND-003`: nasce o fluxo de referência `info` pelas quatro camadas e o `ArchitectureTest`. **Leia esse código**: ele vira o modelo de todas as features.
- `/implement NEG-001`: a primeira feature real, de dentro para fora (domain → application → infrastructure → presentation → front).

`/plan` e `/implement` só podem ser acionados por **você** (a skill é reservada a quem digita). Ao fim de cada implementação, o subagente `code-reviewer` revisa com olhar fresco e o hook de Stop confere testes (incluindo o de arquitetura), tipos e lint.

### Etapa 11: Alinhar o harness ao código real
Com as fundações implementadas, rode o prompt da Etapa 11 do COMO-USAR e depois `/update-harness`. `CLAUDE.md`, `backend/CLAUDE.md`, `frontend/CLAUDE.md`, `docs/conventions/` (inclusive os **exemplos de `scheduling/appointment`**, que passam a ser trechos do código real, um por camada) e as skills `new-endpoint`, `db-migration` e `new-service` passam a refletir os comandos, pastas e padrões **reais**. A partir daqui a IA tem código para imitar, e isso vale mais que qualquer instrução.

### Etapa 12: Rotina por feature (Fase 2)
Para cada feature nova, em sessões separadas:

| # | Você digita | Resultado |
|---|---|---|
| 1 | `/domain <servico> detalhar`, para cada domínio que a feature usa e que ainda não está `Aprovado` (ou quando ela trouxer regra, estado ou termo novo) | domínios atualizados e `Aprovado`s |
| 2 | `/spec <nome> <descrição>` | `NEG-NNN` `Aprovada` |
| 3 | `/plan NEG-NNN` | plan e tasks aprovados: serviços envolvidos, coordenação, integrações e um bloco por serviço |
| 3a | `/new-service <nome>` (só se o plan pedir um serviço que ainda não existe) | módulo de build criado, porta e prefixos no overview, client no front |
| 4 | `/implement NEG-NNN` | feature pronta, critérios ✅, spec `Implementada` |

Uma nova garantia técnica que várias features vão usar (gateway, comunicação entre serviços, eventos) vira `/spec --foundation <nome>`, depois do seu ADR.

---

## Parte 3: Onde este projeto está

> Esta parte é do projeto. Atualize ao fim de cada etapa; apague ou reescreva ao reutilizar o starter.

Estado em [AAAA-MM-DD]:

| Etapa | Situação |
|---|---|
| 0 Brief e encaixe | [ ] |
| 1 Produto | [ ] |
| 2 Forma da arquitetura (ADR-0001, ADR-0002 aceitos) | [ ] |
| 3 Domínio em esboço | [ ] |
| 4 Dados | [ ] |
| 5 ADRs sob demanda | [ ] |
| 6 Fundações aprovadas | [ ] |
| 7 Domínios da 1ª feature | [ ] |
| 8 1ª feature (`NEG-001`) | [ ] |
| 9 Portão | [ ] |
| **10 Plan e implementação** | **Próximo passo: [ ]** |

---

## Parte 4: Como o ambiente de IA funciona

### Três atores
Cada arquivo do projeto é usado por **um** deles.

| Ator | O que é | Arquivos que usa |
|---|---|---|
| **Você** | quem digita os pedidos e aprova | `COMO-USAR.md` (cola), este documento (explicação), e revisa os `docs/` |
| **O programa Claude Code** | o aplicativo que você abre no terminal com `claude`. Ele não "pensa": executa regras | `.claude/settings.json` (permissões e hooks), `.claude/hooks/*.sh`, `.mcp.json` |
| **A IA (o modelo)** | quem pensa, conversa e escreve o código | `CLAUDE.md`, `.claude/skills/`, `.claude/agents/`, `docs/` |

A IA **não "vai até os hooks"**: os hooks são disparados pelo programa, em volta de cada ação da IA, como um porteiro. A IA só lê **texto**; o programa executa as **regras**.

### O mapa do projeto

```
projeto/
├── COMO-USAR.md            ← VOCÊ: cola de comandos e prompts prontos
├── CLAUDE.md               ← IA: regras gerais, lido ao abrir a sessão
├── .mcp.json               ← PROGRAMA: ferramentas extras da IA (navegador, documentação de bibliotecas)
├── .claude/
│   ├── settings.json       ← PROGRAMA: permissões (allow/ask/deny) e hooks
│   ├── harness.env         ← PROGRAMA: comandos e caminhos da stack lidos pelos hooks
│   ├── hooks/              ← PROGRAMA: scripts automáticos (bash)
│   │   ├── guard-files.sh  ←   ANTES de editar: protege .env, arquivos gerados, lockfiles, wrappers e migrations já commitadas (caminhos do harness.env)
│   │   ├── format.sh       ←   DEPOIS de editar: formata e roda o lint (arquivos do frontend)
│   │   ├── verify.sh       ←   ao encerrar: testes (com o de arquitetura), tipos e lint do que mudou
│   │   └── lib.sh          ←   funções comuns dos hooks
│   ├── skills/             ← IA: receitas
│   │   ├── spec/  domain/                                  (você chama com /nome; a IA também pode usá-las)
│   │   ├── plan/  implement/  new-service/  update-harness/ (só você chama)
│   │   └── new-endpoint/  db-migration/  new-page/          (a IA usa quando a tarefa pede)
│   └── agents/             ← IA: subagentes com contexto isolado
│       └── code-reviewer.md  test-writer.md  security-auditor.md
├── docs/
│   ├── PASSO-A-PASSO.md    ← este documento
│   ├── product/            ← vision.md, prd.md
│   ├── architecture/       ← overview.md (serviços, camadas), data-model.md (schema por serviço), adr/
│   ├── domain/             ← glossary.md, <servico>.md, _template.md
│   ├── conventions/        ← api, backend (exemplos por camada), frontend, testing
│   └── specs/
│       ├── README.md       ← índice: fundações e features, status e dependências
│       ├── _template/      ← spec-foundation.md, spec.md (negocial), plan.md, tasks.md
│       ├── foundations/    ← FND-NNN-nome/ (spec.md, plan.md, tasks.md)
│       └── features/       ← NEG-NNN-nome/ (spec.md, plan.md, tasks.md)
├── backend/
│   ├── CLAUDE.md           ← IA: onion, regra de dependência; carregado quando ela mexe em backend/
│   ├── platform/           ← (nasce na FND-001) código técnico compartilhado
│   └── services/<servico>/ ← (nasce na FND-001 / new-service) domain, application, infrastructure, presentation
└── frontend/
    └── CLAUDE.md           ← IA: regras do frontend; carregado quando ela mexe em frontend/
```

No começo, `backend/` e `frontend/` têm só o `CLAUDE.md`: o código nasce nos plans da Fase 1.

### O que acontece quando você digita `claude`
Na pasta raiz, antes de você escrever qualquer coisa, o programa:
1. Lê o `.claude/settings.json` e guarda permissões e hooks.
2. Lê o `.mcp.json` e liga as ferramentas extras (na primeira vez, pergunta se você confia nelas).
3. Coloca o `CLAUDE.md` da raiz na memória da IA: stack, comandos, fluxo obrigatório (FND/NEG) e regras inegociáveis.
4. Mostra à IA a **lista** de skills e agentes (só nome e descrição, como um índice).

Ficam **de fora** por enquanto: `docs/`, os `CLAUDE.md` de `backend/` e `frontend/` e o conteúdo das skills. É proposital: a IA lê o que precisa quando precisa.

### O ciclo de cada ação

```
A IA decide: "vou editar o arquivo X"
   │
   ▼  ① PERMISSÃO (settings.json): liberado? pergunta a você? proibido?
   ▼  ② HOOK ANTES (guard-files.sh): X é protegido? se for, BLOQUEIA e explica à IA
   ▼  ③ a ação acontece
   ▼  ④ HOOK DEPOIS (format.sh): no frontend, formata e confere o lint; se houver erro, devolve à IA
   ▼  a IA continua; o ciclo repete a cada ação
   ▼  a IA vai dizer "terminei"
   ▼  ⑤ HOOK FINAL (verify.sh): backend → formatação + testes rápidos de todos os serviços (inclui o de arquitetura);
        frontend → typecheck, lint e testes. Se falhar, a IA NÃO termina: recebe o erro e corrige
```

A IA não escolhe passar por isso: o programa impõe, sempre. Por isso hook é a forma mais forte de garantir uma regra. Exemplos de permissão: `git push` e a instalação de dependências estão em `ask` (o programa pergunta a você); `git push --force`, `rm -rf` e a leitura de `.env` estão em `deny`.

Quando só há arquivos de `docs/` alterados, o `verify.sh` encerra sem rodar testes. Se nada mudou desde a última verificação verde, ele também não repete. Testes de integração (com banco descartável) e e2e ficam **fora** do hook por serem lentos: o `/implement` roda tudo no final, e o CI roda em todo PR.

### Como uma feature atravessa as camadas (onion)
Em cada serviço, o primeiro nível de pacote é a camada e o segundo é o agregado. O `/implement` de uma feature trabalha **de dentro para fora**, com o teste antes do código em cada passo:

| Ordem | Camada | O que nasce | Teste |
|---|---|---|---|
| 1 | `domain/<agregado>` | regra no agregado (sem framework), porta de repositório, erros | teste puro, sem framework |
| 2 | `application/<agregado>` | caso de uso no application service (transação, contexto de tenant se houver, relógio), command | porta substituída |
| 3 | `infrastructure/persistence/<agregado>` | migration, modelo de persistência, acesso a dados, adapter que implementa a porta (e filtra por tenant, se houver) | integração com banco descartável, incluindo isolamento |
| 4 | `presentation/<agregado>` | DTOs de request/response, controller | teste da camada HTTP |
| 5 | contrato | regenerar tipos/clients → `shared/api/<servico>/` | verificação de tipos |
| 6 | frontend | consultas e mutações, telas, respostas simuladas da API | componente + e2e |

A regra de dependência (`presentation → application → domain ← infrastructure`) é verificada pelo teste de arquitetura a cada rodada de testes rápidos, portanto também no hook de Stop. Se ele falhar, o código está na camada errada: a IA move o código, nunca altera o teste.

### Como passar argumentos
Tudo o que vem **depois do nome do comando, na mesma linha**, é repassado à skill como texto, e a skill o interpreta. Neste documento, `<algo>` é obrigatório e `[algo]` é opcional. A forma e um exemplo de cada comando estão na tabela "Formato dos comandos" da [cola](../COMO-USAR.md#formato-dos-comandos); os modos do `/domain` estão explicados na [Etapa 3](#etapa-3-domínio-em-esboço).

### Quem chama o quê

| Peça | Quem aciona | Observação |
|---|---|---|
| `/spec`, `/domain` | você digita; a IA também pode usá-las | entrevistam e **param** para aprovação |
| `/plan`, `/implement`, `/new-service`, `/update-harness` | **só você** | a skill é reservada a quem digita |
| `new-endpoint`, `db-migration`, `new-page` | a IA, quando a tarefa pede | pela descrição da skill |
| `code-reviewer`, `test-writer`, `security-auditor` | a IA delega, ou você pede pelo nome | começam do zero: só têm as instruções do agente e a tarefa |
| MCP de navegador / de documentação (Context7) | a IA | ver a tela / documentação atualizada de bibliotecas |

### Tabela de referência: cada arquivo, quem usa e quando

| Arquivo | Quem usa | Quando |
|---|---|---|
| `COMO-USAR.md` | você (e o time) | no dia a dia: o que digitar e os prompts prontos |
| `docs/PASSO-A-PASSO.md` | você (e o time) | uma vez, para entender o processo; quando tiver dúvida sobre uma etapa |
| `CLAUDE.md` (raiz) | IA | **sempre**, ao abrir a sessão |
| `backend/CLAUDE.md`, `frontend/CLAUDE.md` | IA | quando lê ou edita algo naquela pasta |
| `.claude/settings.json` | programa | ao abrir a sessão e **a cada ação** |
| `hooks/guard-files.sh` | programa | **antes** de toda edição de arquivo |
| `hooks/format.sh` | programa | **depois** de toda edição de arquivo |
| `hooks/verify.sh` | programa | quando a IA vai encerrar uma resposta |
| `.mcp.json` | programa | ao abrir a sessão |
| `skills/*` | IA | pelo comando `/nome` ou quando a tarefa pede |
| `agents/*.md` | IA (subagente) | quando delega, ou quando você pede pelo nome |
| `docs/product/*` | IA + você | criados na etapa 1; lidos em toda spec |
| `docs/architecture/*` | IA + você | criados nas etapas 2, 4 e 5; lidos em todo plan; atualizados quando algo muda |
| `docs/domain/*` | IA + você | criados nas etapas 3 e 7; lidos em toda spec negocial e em todo plan |
| `docs/conventions/*` | IA | ao escrever código |
| `docs/specs/README.md` | IA + você | lido por `/spec`, `/plan` e `/implement`; atualizado ao criar, aprovar e implementar |
| `docs/specs/_template/*` | IA | copiados a cada `/spec` e `/plan` |
| `docs/specs/foundations/*`, `features/*` | IA + você | uma pasta por spec: criada, aprovada, planejada e implementada |

### Manter o harness
O harness evolui com o projeto. Quando algo acontece, use o mecanismo mais forte possível:

| Situação | Ação |
|---|---|
| A IA errou a mesma coisa 2 vezes | uma linha em "Aprendizados" no `CLAUDE.md`, ou melhor, um hook, lint ou teste |
| Você repetiu um procedimento 3 vezes | peça para transformá-lo numa skill em `.claude/skills/` |
| Uma tarefa pede olhar especializado | novo subagente em `.claude/agents/` |
| A cada ~2 semanas, ou depois de mudanças grandes | `/update-harness` |
| O `CLAUDE.md` passou de ~100 linhas | mova o detalhe para `docs/conventions/` e deixe só o ponteiro |

**Regra de ouro:** hook > teste (de arquitetura, CI) ou lint > `CLAUDE.md` > nota em `docs/`. O que é determinístico sempre acontece; o que é instrução às vezes é ignorado.

### Personalizar o harness
- **Stack, estilo e modelo de implantação:** ver a Etapa 0.
- **Trocar uma ferramenta da stack:** atualize o ADR-0001 (ou crie um novo que o substitua), a seção "Comandos" do `CLAUDE.md`, o `.claude/harness.env` e as permissões do `settings.json`. Os hooks não precisam mudar.
- **Preferências pessoais** (ex.: liberar mais comandos sem perguntar): `.claude/settings.local.json`, que não é versionado.
- **MCPs extras** quando fizer sentido (GitHub, Sentry, Jira/Linear, Figma): `claude mcp add ...` ou no `.mcp.json`. Cada MCP ocupa contexto: só adicione o que for usar.

### Terminologia
Neste projeto, **sistema** é uma agregação arquitetural de serviços (pode haver vários, internos ou externos) e **feature** é a unidade negocial, independente da arquitetura: pode usar um serviço, vários, um sistema ou partes de vários, e **não tem serviço dono** (quem tem um único responsável é cada regra e cada dado). **Serviço** é a aplicação implantável (uma aplicação com porta, esquema e implantação próprios, responsável por uma área do negócio, como `scheduling`) e **módulo de build** é a unidade de build (`backend/platform/`, `backend/services/scheduling/`): cada serviço é um módulo de build, e `platform` é um módulo de build que não é serviço. A classe `AppointmentService` é um **application service**, não um serviço. A palavra "módulo" sozinha não é usada. Definições completas: [overview.md, Terminologia](architecture/overview.md#terminologia).

### Vocabulário dos identificadores

| Id | Significa | Onde |
|---|---|---|
| `ADR-NNNN` | decisão técnica de arquitetura | `docs/architecture/adr/` |
| `FND-NNN` | spec de fundação (numeração própria) | `docs/specs/foundations/` |
| `NEG-NNN` | spec negocial (numeração própria) | `docs/specs/features/` |
| `G-xx`, `RT-xx`, `CA-Txx` | garantia, regra técnica e critério técnico de uma **fundação** | dentro da spec `FND` |
| `RN-xx`, `CA-xx`, `CA-E2E` | regra de negócio, critério de aceite e critério ponta a ponta de uma **feature** | dentro da spec `NEG` |
| `INV-xx` | invariante de negócio de um agregado | `docs/domain/<servico>.md` |
| `T01`, `T02`... | task do plano | `tasks.md` de cada spec |

### Em uma frase
Ao abrir a sessão, a IA recebe o `CLAUDE.md` (as regras gerais). Conforme trabalha, ela puxa skills (as receitas), os `CLAUDE.md` das pastas e os `docs/` (o conhecimento). Enquanto isso, o **programa** vigia cada passo com permissões e hooks (os porteiros), e o teste de arquitetura garante as camadas. Você conduz com `/domain` → `/spec` → `/plan` → `/implement` e aprova nos pontos de parada.

---

## Parte 5: Quem executa cada passo

Cada comando mobiliza os três atores da Parte 4. Aqui está a sequência exata de cada um, na ordem em que acontece. Legenda:

- **Você**: a pessoa; digita e aprova.
- **Programa**: o aplicativo Claude Code, executando regras sem "pensar" (carregar skill, checar permissão, rodar hook, iniciar subagente).
- **IA**: o modelo; lê, pergunta, escreve, decide.

Em **toda** gravação de arquivo feita pela IA, o programa executa o ciclo da Parte 4: ① checa a permissão (pode perguntar a você), ② roda o `guard-files.sh` **antes** e ③ o `format.sh` **depois** (este só age em arquivos do `frontend/`). Para não repetir, abaixo aparece só onde muda algo.

### Sempre que uma sessão começa (ou após `/clear`)

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Abre o terminal na raiz e digita `claude` (ou digita `/clear` para limpar a conversa) |
| 2 | Programa | Lê `.claude/settings.json` e `.mcp.json`, liga os MCPs e carrega o `CLAUDE.md` da raiz na memória da IA |
| 3 | Programa | Entrega à IA a lista de skills e agentes (só nome e descrição) |

### Conversa livre da Fase 0 (produto, arquitetura, dados e ADRs; não usa skill)

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita o prompt da etapa (Etapas 1, 2, 4 ou 5 do COMO-USAR), por exemplo: "Me entreviste e preencha `vision.md` e `prd.md`" |
| 2 | IA | Lê os modelos e documentos anteriores e faz até 5 perguntas por rodada |
| 3 | Você | Responde. Repete até haver informação suficiente |
| 4 | IA | Escreve os arquivos e marca o que ficou em aberto, sem inventar. ADRs nascem como `Proposta` |
| 5 | Programa | Em cada gravação, aplica permissão e `guard-files.sh` (docs não são protegidos). Ao encerrar, o `verify.sh` vê só arquivos de `docs/` e **não roda testes** |
| 6 | Você | Revisa, aprova (ADR → `Aceita`) e faz o commit |

### `/domain [servico] [detalhar]`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/clear` e depois `/domain` (esboço de todos) ou `/domain scheduling detalhar` |
| 2 | Programa | Carrega `skills/domain/SKILL.md` e passa os argumentos |
| 3 | IA | Lê `vision`, `prd`, `overview` (tabela de serviços), `glossary` e, no modo detalhar, o esboço do serviço, as specs que o tocam e o código da camada `domain`, se existir |
| 4 | IA | Esboço: cria uma página curta por serviço e o glossário; aponta conceitos com dois serviços responsáveis, dependências circulares e regra de negócio indo para `platform` |
| 5 | IA | Detalhar: entrevista (máx. 5 perguntas por rodada) sobre estados e transições, invariantes, concorrência, prazos e variações por clínica |
| 6 | Você | Responde com o conhecimento do negócio. **A IA não decide regra de negócio** |
| 7 | IA | Escreve `docs/domain/<servico>.md` (invariantes `INV-xx` com onde são garantidas, diagrama de estados, transições com o método de negócio), atualiza o `glossary.md` e, se preciso, a seção do schema no `data-model.md` |
| 8 | IA | Mostra o resumo e as questões em aberto e **para** |
| 9 | Você | Aprova (no modo detalhar, o status vira `Aprovado`) e faz o commit |

### `/spec <nome>` e `/spec --foundation <nome>`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/clear` e depois `/spec <nome> <descrição>` (ou `/spec --foundation <nome> ...`) |
| 2 | Programa | Carrega `skills/spec/SKILL.md` |
| 3 | IA | Confirma o tipo. **Feature:** identifica as regras do domínio que a feature usa e confere se **cada domínio referenciado** está `Aprovado`; se não, **para** e manda rodar `/domain <servico> detalhar` para ele. Regra permanente nova: pergunta em qual domínio deve ficar. **Fundação:** confere se o ADR do assunto está `Aceita` e se pelo menos duas features vão depender dela |
| 4 | IA | Lê `vision`, `prd`, `overview`, o índice de specs, as specs do mesmo tipo e, conforme o tipo, o domínio e o glossário ou os ADRs |
| 5 | IA | Define o id pelo maior número do tipo (`FND-` ou `NEG-`) + 1 |
| 6 | IA | Entrevista (máx. 5 perguntas por rodada) |
| 7 | Você | Responde |
| 8 | IA | Copia o template certo e preenche. **Fundação:** `G-xx`, `RT-xx`, `CA-Txx` automatizáveis, corpo neutro e "Vinculação ao projeto". **Feature:** item do PRD, regras de domínio referenciadas (`INV-xx` com a fonte), regras novas para o domínio, `RN-xx`, capacidades de outros sistemas em termos de negócio, `CA-xx` e `CA-E2E`; sem arquitetura. Grava em `foundations/` ou `features/` e registra no `docs/specs/README.md` como `Rascunho` |
| 9 | IA | Mostra o resumo e **para** |
| 10 | Você | **Revisa com cuidado** (é onde o erro é mais barato) e aprova; a IA muda o status para `Aprovada` na spec e no índice. Você faz o commit |

### `/plan <id>`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/clear`, entra no modo de plano (Shift+Tab) e digita `/plan FND-001` |
| 2 | Programa | Só aceita porque foi **você** quem digitou (a skill tem `disable-model-invocation`). Carrega `skills/plan/SKILL.md`; no modo de plano, mantém a IA somente-leitura até você aprovar |
| 3 | IA | Encontra a spec em `foundations/` ou `features/` e confere os portões: status `Aprovada`; tudo em "Depende de" `Implementada`; sem "Questões em aberto"; todos os domínios referenciados `Aprovado` (feature) ou ADRs `Aceita` (fundação). Se algo falhar, **para e diz o que falta** |
| 4 | IA | Lê o índice, as specs de que depende, `backend/CLAUDE.md`, o `overview` (serviços e sistemas), os domínios referenciados, o `data-model`, as `conventions` e os ADRs |
| 5 | IA | Explora o código existente e, para APIs de bibliotecas, consulta o MCP **Context7** em vez de confiar na memória |
| 6 | IA | Escreve `plan.md`: **fundação** → onde vive cada garantia e qual teste prova cada `CA-Txx`; **feature** → **serviços envolvidos** (derivados das regras e dados; internos e externos), **coordenação** (quem encadeia os passos, se houver mais de um serviço), **integrações** (API ou evento, contrato, timeout, falha), e um bloco por serviço com domínio, casos de uso, banco, contrato da API e arquivos por camada; critério → teste. Chamada síncrona entre serviços exige a fundação de comunicação `Implementada` |
| 7 | IA | Escreve `tasks.md` (tasks de até ~30 min, com a verificação de cada uma; em feature, de dentro para fora pelas camadas) |
| 8 | IA | Destaca no topo as **dependências novas** e decisões que precisam de aprovação, e **para** |
| 9 | Você | Revisa abordagem, riscos e a tabela critério → teste; **aprova o plan e as dependências**. Faz o commit |

### `/implement <id>`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/clear` e depois `/implement FND-001` |
| 2 | Programa | Aceita (foi você) e carrega `skills/implement/SKILL.md` |
| 3 | IA | Lê `spec.md`, `plan.md` e `tasks.md`; confere "Depende de" (todas `Implementada`, senão para) |
| 4 | IA | Cria a branch (`found/FND-001-<nome>` para fundação, `feat/NEG-001-<nome>` para feature) e sobe o ambiente local (comando do `CLAUDE.md`) |
| 5 | Programa | Checa a permissão de cada comando: libera os de `allow` (comandos de rotina da stack, `git add`, `git commit`, `git switch`...) e **pergunta a você** os de `ask` (instalar dependências, `git push`...) |
| 6 | IA | **Para cada task**, em ordem: escreve o **teste primeiro** e confirma que falha |
| 7 | IA | Escreve o mínimo de código para passar, seguindo `backend/CLAUDE.md` (camada certa, subpacote do agregado) ou `frontend/CLAUDE.md`. O programa carrega o `CLAUDE.md` da pasta quando ela entra em `backend/` ou `frontend/` |
| 8 | Programa | A cada edição: `guard-files.sh` **bloqueia** arquivo protegido (`.env`, arquivos gerados, lockfiles, migration já commitada de qualquer serviço) e devolve o motivo à IA; depois da edição, o `format.sh` formata e roda o lint se for arquivo do `frontend/` |
| 9 | IA | Roda só os testes relevantes (o teste da classe ou do arquivo alterado), marca `[x]` no `tasks.md` e faz um commit pequeno: `feat(FND-001): <task>` |
| 10 | IA | Usa as skills de apoio quando a tarefa pede: `new-endpoint` (endpoint pelas quatro camadas e o contrato), `db-migration` (migration do serviço + entidade + adapter), `new-page` (tela) |
| 11 | IA | Se o `ArchitectureTest` falhar, move o código para a camada certa (nunca altera o teste). Se o plano se mostrar errado, **para**, propõe a mudança em `plan.md`/`tasks.md` e pede a sua aprovação |
| 12 | IA | Ao fim das tasks, roda tudo (comandos do `CLAUDE.md`): testes rápidos e de integração do backend; tipos, lint, testes e e2e do frontend |
| 13 | IA | **Fundação:** confirma que cada `CA-Txx` tem teste automatizado verde (e que os negativos foram provados). **Feature:** sobe o sistema e percorre cada `CA-xx` e o `CA-E2E` com o MCP de **navegador** |
| 14 | IA | Delega ao subagente `code-reviewer` com o diff da branch |
| 15 | Programa | Inicia o subagente em contexto isolado (só as instruções do agente e a tarefa, sem a conversa) e devolve a lista de problemas (inclui camadas, isolamento por clínica e invariantes) |
| 16 | IA | Corrige o que for "Bloqueante" e "Importante"; atualiza `docs/` se mudou arquitetura, modelo de dados ou regra de negócio |
| 17 | IA | Marca a spec `Implementada` no `spec.md` e no índice **só se** todos os critérios estiverem ✅, e diz quais specs ficaram liberadas |
| 18 | Programa | Ao tentar encerrar, dispara o `verify.sh`: testes (com o de arquitetura), tipos e lint do que mudou. Se falhar, **impede a IA de terminar** e devolve o erro; ela volta a corrigir |
| 19 | IA | Entrega o resumo: tasks feitas, critérios ✅ ou ❌, pendências, specs liberadas e onde você deve olhar com mais atenção |
| 20 | Você | Revisa o diff, testa se quiser e abre o PR. **O `git push` é seu** (a regra do projeto e a permissão `ask` garantem isso) |

### `/new-service <nome>`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/new-service billing 8083` quando uma spec ou plan exige um serviço que ainda não existe |
| 2 | Programa | Aceita (foi você) e carrega `skills/new-service/SKILL.md` |
| 3 | IA | Lê `backend/CLAUDE.md`, `overview.md`, o ADR-0002 e um serviço existente; confirma com você nome, responsabilidade, agregados iniciais e porta |
| 4 | IA | Cria o módulo de build (quatro camadas vazias, configuração com esquema próprio, teste de arquitetura, teste de fumaça), registra no build raiz, no `overview.md` e no `data-model.md`, e conecta o front (geração de clients, client, encaminhamento) |
| 5 | IA | Roda os testes do serviço novo, mostra o resumo e **para** antes do primeiro agregado |
| 6 | Você | Aprova e faz o commit; o próximo passo é `/domain <servico> detalhar` |

### `/update-harness`

| # | Quem | O que acontece |
|---|---|---|
| 1 | Você | Digita `/update-harness` depois de as fundações existirem (etapa 11) ou de a IA errar repetidamente |
| 2 | Programa | Aceita (foi você) e carrega `skills/update-harness/SKILL.md` |
| 3 | IA | Lê `CLAUDE.md`, skills, agentes, `settings.json` e `conventions`, e compara com o código real e o `git log` |
| 4 | IA | Pergunta quais erros a IA tem repetido e propõe o mecanismo mais forte para cada um: **hook > teste (de arquitetura, por exemplo) ou lint > regra no `CLAUDE.md` > nota em conventions** |
| 5 | IA | Apresenta as mudanças em formato de diff e **para** |
| 6 | Você | Aprova; só então a IA aplica. Faz o commit |

### Quando uma regra "tem que valer sempre"
Não dependa da IA lembrar. Quem garante é o **programa** ou o **build**: um hook (determinístico), uma permissão em `settings.json`, um teste de arquitetura ou um teste no CI. A IA lê o `CLAUDE.md` e **tende** a obedecer; o hook e o teste **impõem**.
