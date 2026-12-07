# Do repositório vazio à primeira feature negocial com IA

6 de dezembro de 2026

## Visão geral

Um repositório novo com o starter genérico chega à primeira feature negocial em 12 etapas, agrupadas em quatro blocos: **preparar**, **decidir**, **especificar** e **implementar**. Só o último bloco produz código.

| Bloco | Etapas | O que sai | Produz código? |
| --- | --- | --- | --- |
| A. Preparar | 0 | stack definida, starter adaptado, primeiro commit | não |
| B. Decidir | 1 a 5 | produto, arquitetura, domínio em esboço, modelo de dados, ADRs | não |
| C. Especificar | 6 a 9 | fundações aprovadas, domínio detalhado, `NEG-001` aprovada | não |
| D. Implementar | 10 a 12 | fundações implementadas, harness alinhado, `NEG-001` implementada | sim |

**Como usar este documento**

- Siga as etapas em ordem. Use **uma sessão do Claude Code por etapa** (`/clear` entre elas) e faça **um commit ao fim de cada uma**.
- Cada prompt está num bloco de código, pronto para copiar. Antes de colar, troque os textos entre colchetes, como `[STACK BACKEND]`, pelos valores do seu projeto (tabela abaixo).
- Na sintaxe dos comandos, `<algo>` é obrigatório e `[algo]` é opcional.
- O starter tem dois guias de apoio: `COMO-USAR.md` (cola) e `docs/PASSO-A-PASSO.md` (explicação completa).

**Tipos de instrução**

Cada passo do guia começa com uma etiqueta que diz o que fazer com o bloco que vem a seguir:

| Etiqueta | O que é | Onde usar | Como reconhecer |
| --- | --- | --- | --- |
| **[Prompt]** | texto em linguagem natural para a IA | cole na conversa do Claude Code, depois de trocar os placeholders | frases e pedidos, como "Leia… Me entreviste…" |
| **[Comando do Claude Code]** | atalho que carrega uma skill do starter | digite na conversa do Claude Code | começa com `/` (`/domain`, `/spec`, `/plan`, `/implement`) |
| **[Comando de terminal]** | comando do sistema operacional | rode no terminal (Git Bash, WSL ou o do editor), na raiz do repositório | começa com um programa (`git`, `grep`, `chmod`, `claude`) |
| **[Ação sua]** | algo que só você faz | no editor, no navegador ou na sua cabeça | revisar, aprovar, editar um arquivo, conferir uma lista |

No Claude Code, um comando de terminal também pode ser rodado direto da conversa com `!` na frente (ex.: `! git status`).

**Pré-requisitos**

- Git e Claude Code.
- `bash` e um destes para os hooks lerem JSON: `jq`, `python3` ou `node`. No Windows, use WSL ou Git Bash.
- Node, para os MCPs de navegador e de documentação (iniciados com `npx`).
- As ferramentas da stack que você escolher na Etapa 0.

**Placeholders usados nos prompts**

| Placeholder | O que colocar | Exemplo |
| --- | --- | --- |
| `[DESCRIÇÃO DO PRODUTO]` | um parágrafo: problema, público, o que o sistema faz | sistema de agendamento para clínicas |
| `[CONTEXTO DO TIME]` | experiência do time, restrições, padrões da empresa, infraestrutura existente | time conhece bem a linguagem X; a empresa usa nuvem Y |
| `[PREFERÊNCIAS DE STACK]` | tecnologias desejadas ou proibidas, se houver | "preferimos a linguagem X no backend" |
| `[STACK FRONTEND]` | linguagem, framework de UI, roteamento, camada de dados, testes | definido na Etapa 0 |
| `[STACK BACKEND]` | linguagem, framework, build com vários módulos, acesso a dados, testes | definido na Etapa 0 |
| `[BANCO DE DADOS]` | banco relacional ou outro, com suporte a um esquema por serviço | definido na Etapa 0 |
| `[MULTI-TENANT]` | sim (e qual é o tenant) ou não | sim: cada clínica é um tenant |
| `<servico>` | nome curto de um serviço da tabela do overview | `scheduling` |
| `<agregado>` | agregado dentro do serviço | `appointment` |
| `<nome-da-feature>` | nome curto, em kebab-case | `login-da-equipe` |
| `<descrição>` | uma frase do que o usuário consegue fazer | "a equipe entra com e-mail e senha" |
| `<id>` | id da spec | `FND-001`, `NEG-001` |

## Bloco A: preparar o repositório e definir a stack (Etapa 0)

Na Etapa 0 você escolhe a stack e a IA adapta o starter a ela: preenche os marcadores, os comandos dos hooks e as permissões. Nada de código ainda.

**0.1 Copie o starter para a raiz do repositório e faça o primeiro commit**

**[Ação sua]** Copie os arquivos do starter para a raiz do repositório. Depois:

**[Comando de terminal]** Rode na raiz do repositório (o último comando abre o Claude Code):

```bash
chmod +x .claude/hooks/*.sh
git add -A
git commit -m "chore: starter de desenvolvimento com IA"
claude
```

**0.2 Defina a stack (prompt)**

**[Prompt]** Cole na conversa do Claude Code, trocando os quatro placeholders do início:

```text
Vamos definir a stack deste projeto.

Produto: [DESCRIÇÃO DO PRODUTO]
Contexto do time: [CONTEXTO DO TIME]
Preferências ou restrições de stack: [PREFERÊNCIAS DE STACK]
Multi-tenant: [MULTI-TENANT]

Leia docs/architecture/adr/0001-stack.md, docs/architecture/adr/0002-onion-servicos.md
e docs/conventions/testing.md. Para cada linha da tabela do ADR-0001, traga 2–3 opções
com prós e contras, considerando que a IA precisa conhecê-las bem e que cada tipo de
teste da pirâmide precisa de ferramenta (inclusive teste de arquitetura e banco
descartável para testes de integração). Eu escolho.

Depois:
1. escreva o ADR-0001 como Proposta;
2. substitua todos os marcadores de stack ([STACK FRONTEND], [STACK BACKEND],
   [BANCO DE DADOS], [FERRAMENTA DE MIGRATION], [FORMATO DO CONTRATO],
   [GERADOR DE CLIENT], [FERRAMENTA DE TESTE DE ARQUITETURA], [comando] etc.)
   nos CLAUDE.md, no overview, no data-model e nas convenções;
3. preencha a seção Comandos do CLAUDE.md e o .claude/harness.env com os comandos
   esperados, marcados como "a confirmar após as fundações";
4. acrescente os comandos de rotina da stack em "allow" e a instalação de
   dependências em "ask" no .claude/settings.json;
5. acrescente ao .gitignore as pastas de build e de dependências da stack;
6. se o projeto não for multi-tenant, remova as partes marcadas como opcionais
   (overview, backend/CLAUDE.md, ADR-0002 item 7, FND-001).

Mostre o diff antes de aplicar.
```

**0.3 Confira se sobrou algum marcador ou comando vazio**

**[Comando de terminal]** Rode na raiz do repositório:

```bash
grep -rnE "\[(STACK|BANCO|FERRAMENTA|FORMATO|GERADOR|COMO SUBIR|comando|URL local)" --include=*.md --exclude=COMO-USAR.md --exclude=PASSO-A-PASSO.md .
grep -nE '^[A-Z_]+=""' .claude/harness.env
```

O segundo comando lista as variáveis ainda vazias do `harness.env`. Deixe vazias só as que não se aplicam à sua stack.

**0.4 Troque o topo do `CLAUDE.md`** (`[Nome do Projeto]` e `[Uma frase...]`) e faça o commit:

**[Ação sua]** Edite o topo do `CLAUDE.md` no editor. Depois:

**[Comando de terminal]**

```bash
git add -A
git commit -m "chore: define a stack e adapta o starter"
```

**Pronto quando:** o ADR-0001 está como Proposta, a busca não encontra marcadores de stack e o commit está feito.

**Armadilha:** escolher uma stack sem ferramenta de teste de arquitetura ou sem banco descartável para testes de integração. Sem elas, o hook de verificação e as fundações perdem a força.

## Bloco B: decidir (Etapas 1 a 5)

O Bloco B transforma a ideia em documentos que a IA vai ler em todas as etapas seguintes: produto, arquitetura, domínio, dados e decisões técnicas. Você responde às perguntas e aprova; a IA escreve.

### Etapa 1: produto (`vision.md` e `prd.md`)

**[Prompt]** Cole na conversa do Claude Code, trocando `[DESCRIÇÃO DO PRODUTO]`:

```text
Quero construir: [DESCRIÇÃO DO PRODUTO].

Me entreviste (no máximo 5 perguntas por vez) até ter informação suficiente para
preencher docs/product/vision.md e docs/product/prd.md. Inclua no PRD uma seção de
requisitos transversais (autenticação, multi-tenant, auditoria, privacidade de dados,
acessibilidade, idioma e fuso). Não invente respostas: o que ficar em aberto, marque
como questão em aberto.
```

**Pronto quando:** todo item do PRD tem perfil e prioridade (MVP ou Depois), e o que ninguém sabe está marcado como pendência.

### Etapa 2: arquitetura (`overview.md`) e ADRs de forma

**[Prompt]** Cole na conversa do Claude Code:

```text
Leia vision.md, prd.md e os ADRs 0001 e 0002. Preencha docs/architecture/overview.md,
incluindo a tabela de serviços (nome, sistema, responsabilidade, agregados, porta,
prefixos de API) e a tabela de sistemas (internos e externos com que o projeto se
integra, time responsável, onde está o contrato). Depois liste as decisões que ainda
faltam (autenticação e origem do tenant, estilo de UI, gateway e implantação) com 2–3
opções e prós/contras cada. Eu escolho e você escreve os ADRs como Proposta.
```

**[Ação sua]** Revise os ADRs e mude o status para **Aceita** no ADR-0001 (stack) e no ADR-0002 (onion e serviços).

**Pronto quando:** o overview descreve os serviços sem dependência circular entre eles, e os ADRs 0001 e 0002 estão aceitos.

### Etapa 3: domínio em esboço

**[Comando do Claude Code]** Digite na conversa, sem argumentos:

```text
/domain
```

Sem argumentos, a skill esboça **todos** os serviços do overview: cria o `glossary.md` e uma página curta por serviço (responsabilidade, agregados, principais invariantes, fronteiras). Forma completa do comando: `/domain [servico] [esboco|detalhar] [agregado]`.

**Pronto quando:** todo serviço tem responsabilidade, agregados e fronteiras, e o glossário tem uma definição por termo.

### Etapa 4: modelo de dados (`data-model.md`)

**[Prompt]** Cole na conversa do Claude Code, trocando `[BANCO DE DADOS]`:

```text
Leia overview.md, docs/domain/ e as regras da skill db-migration. Escreva a primeira
versão de docs/architecture/data-model.md para [BANCO DE DADOS], com uma seção por
esquema de serviço. Para cada invariante (INV-xx) que o banco pode reforçar, diga como
(único, check, índice parcial). Marque os campos com dados pessoais. Deixe claro que o
modelo ainda não foi executado.
```

**Pronto quando:** cada serviço tem seu esquema descrito e, se multi-tenant, toda tabela de negócio tem a coluna do tenant (ou uma exceção justificada).

### Etapa 5: ADRs que as fundações exigem

**[Prompt]** Cole na conversa do Claude Code, trocando os placeholders de stack:

```text
Liste os ADRs citados como "a criar" nas specs de docs/specs/foundations/. Para cada um,
traga 2–3 opções compatíveis com [STACK FRONTEND] e [STACK BACKEND], com prós e
contras. Eu escolho e você escreve o ADR como Proposta; eu mudo para Aceita.
```

Normalmente são dois: **autenticação** (e a origem do tenant, se multi-tenant) e **estilo de UI**.

**Pronto quando:** cada fundação que você vai manter tem os seus ADRs aceitos.

## Bloco C: especificar (Etapas 6 a 9)

O Bloco C fecha tudo o que a Fase 1 precisa antes do primeiro plan: as cinco fundações técnicas, o domínio detalhado e a primeira feature. É a parte onde o erro é mais barato, então revise com calma.

### Etapa 6: revisar as fundações (`FND-001` a `FND-005`)

O starter traz cinco fundações rascunhadas, com corpo neutro. Revise uma por sessão, nesta ordem:

| Id | Garante | Depende de |
| --- | --- | --- |
| FND-001 | núcleo técnico (`platform`, módulo mínimo de serviço) e isolamento por tenant (opcional) | — |
| FND-002 | saúde e rastreabilidade (endpoints de saúde, correlação, logs sem dado pessoal) | FND-001 |
| FND-003 | erros padronizados, regra de dependência por teste de arquitetura, fluxo de referência | FND-001, FND-002 |
| FND-004 | shell do frontend e contrato de API por serviço | FND-003 |
| FND-005 | ambiente local reproduzível e integração contínua | FND-001, FND-002 |

**[Prompt]** Cole na conversa do Claude Code, uma sessão por fundação, trocando `<id>` e os placeholders de stack:

```text
Leia docs/specs/README.md e a spec <id>. Ajuste-a aos ADRs aceitos e ao overview,
usando [STACK FRONTEND], [STACK BACKEND] e [BANCO DE DADOS] só na seção
"Vinculação ao projeto" e em "Dependências novas previstas" (o corpo continua neutro).
Me pergunte o que faltar para resolver as "Questões em aberto". Não implemente nada.
```

Troque `<id>` por `FND-001`, depois `FND-002` e assim por diante.

**[Ação sua]** Ao final de cada fundação, revise e aprove: o status vira `Aprovada` na spec e no índice. Se o projeto **não** for multi-tenant, siga o aviso no topo da FND-001 e remova as partes de tenant.

Para criar uma fundação nova: `/spec --foundation <nome-da-fundacao> <descrição>`.

**Pronto quando:** as cinco fundações (ou as que você manteve) estão `Aprovada` e sem questões em aberto.

### Etapa 7: detalhar o domínio que a primeira feature usa

**[Comando do Claude Code]** Digite na conversa, trocando `<servico>`:

```text
/domain <servico> detalhar
```

Rode uma vez para **cada serviço** cujas regras a primeira feature usa. A skill entrevista sobre estados, transições, invariantes, prazos e concorrência. Revise as regras, de preferência com quem conhece o negócio, e aprove. Para aprofundar só um agregado: `/domain <servico> detalhar <agregado>`.

**Pronto quando:** cada domínio usado pela primeira feature está `Aprovado`.

### Etapa 8: escrever a primeira feature (`NEG-001`)

**[Comando do Claude Code]** Digite na conversa, trocando `<nome-da-feature>` e `<descrição>`:

```text
/spec <nome-da-feature> <descrição>
```

Escolha uma feature **pequena que atravesse front, API e banco**, para provar que as fundações funcionam juntas. O login da equipe costuma ser uma boa escolha. Exemplo: `/spec login-da-equipe A equipe da clínica entra com e-mail e senha e vê a tela inicial`.

A spec negocial **não fala de arquitetura**: ela referencia as regras do domínio (`INV-xx`), define as regras próprias (`RN-xx`) e os critérios (`CA-xx` e um `CA-E2E`). Quais serviços participam é decidido no plan. Revise e aprove.

**Pronto quando:** a `NEG-001` está `Aprovada` e lista em "Depende de" as fundações de que precisa.

### Etapa 9: portão "pronto para planejar"

**[Ação sua]** Confira cada item antes de seguir para o Bloco D:

- [ ] Todas as specs da Fase 1 (fundações e `NEG-001`) estão `Aprovada` e sem questões em aberto.
- [ ] Todo ADR citado por alguma fundação está `Aceita`.
- [ ] Todo domínio referenciado pela `NEG-001` está `Aprovado`.
- [ ] O índice `docs/specs/README.md` lista tudo, com dependências corretas e sem ciclos.
- [ ] As dependências novas (bibliotecas) estão listadas por spec, para serem aprovadas no plan.
- [ ] O `CLAUDE.md` não tem marcadores de modelo.
- [ ] Commit feito.

## Bloco D: implementar (Etapas 10 a 12)

O Bloco D implementa uma spec de cada vez, na ordem de dependência: primeiro as fundações, depois o alinhamento do harness, e por fim a `NEG-001`. Cada plan só nasce quando todas as specs de que ele depende estão `Implementada`.

### Etapa 10: o laço de cada fundação

Para cada fundação, nesta ordem: **FND-001 → FND-002 → FND-003 → FND-004 → FND-005**. Use uma sessão para o plan e outra para a implementação.

1. Entre no *plan mode* (Shift+Tab) e digite.

    **[Comando do Claude Code]** Trocando `<id>` pela fundação da vez:

    ```text
    /plan <id>
    ```

2. Revise a abordagem, os riscos, a tabela critério → teste e a lista de dependências novas. Aprove o plan e as dependências de uma vez.
3. Implemente.

    **[Comando do Claude Code]** Numa sessão nova (`/clear`), com o mesmo `<id>`:

    ```text
    /implement <id>
    ```

4. Acompanhe; responda se a IA parar para perguntar. No fim, revise o diff, confira o resumo (cada critério ✅ ou ❌) e abra o PR. O `git push` é seu.

Onde prestar mais atenção:

- **`/plan FND-001`** é a revisão de plan mais importante do projeto: define o build com vários módulos em [STACK BACKEND], o que entra em `platform` e a estrutura mínima de um serviço. Tudo o que vier depois vai imitar isso.
- **`/implement FND-003`** cria o fluxo de referência pelas quatro camadas e o teste de arquitetura. Leia esse código com cuidado, não só os testes.
- Até a FND-001 existir, o hook de verificação não roda testes, porque ainda não há código. Isso é esperado.

### Etapa 11: alinhar o harness à stack real

Neste starter, esta etapa é **obrigatória**: os comandos do `CLAUDE.md` e do `harness.env` foram escritos na Etapa 0 como "a confirmar". Agora que o código existe, eles viram os comandos reais, e os hooks passam a funcionar de verdade.

**[Prompt]** Cole na conversa do Claude Code, trocando os placeholders de stack:

```text
Agora que o código existe em [STACK FRONTEND] e [STACK BACKEND], revise CLAUDE.md,
backend/CLAUDE.md, frontend/CLAUDE.md, .claude/harness.env, .claude/settings.json e
docs/conventions/ para refletir exatamente os comandos, pastas e padrões criados.
1. Rode cada comando do harness.env e da seção Comandos do CLAUDE.md e confirme que
   funciona; tire as marcações "a confirmar".
2. Preencha PROTECTED_PATHS e MIGRATIONS_GLOB com os caminhos reais (arquivos
   gerados, lockfiles, wrappers, pasta de migrations de cada serviço).
3. Em docs/conventions/backend.md, frontend.md e testing.md, troque o pseudocódigo
   por trechos reais do código, mantendo um exemplo por camada.
Mostre o diff antes de aplicar.
```

**[Comando do Claude Code]** Depois, digite na conversa:

```text
/update-harness
```

**Pronto quando:** cada comando do `harness.env` roda sem erro, as convenções mostram código real e o commit está feito.

### Etapa 12: implementar a primeira feature negocial

**[Comando do Claude Code]** Em *plan mode* (Shift+Tab):

```text
/plan NEG-001
```

No plan da feature, a IA decide os **serviços envolvidos** (derivados das regras que a spec referencia), **quem coordena** os passos quando há mais de um serviço e as **integrações**. Se precisar de um serviço que ainda não existe, ela pede para rodar `/new-service <servico> [porta]`. Revise e aprove.

**[Comando do Claude Code]** Numa sessão nova, depois de aprovar o plan:

```text
/implement NEG-001
```

A implementação vai de dentro para fora em cada serviço: domain → application → infrastructure → presentation → contrato → frontend. No fim, a IA percorre cada `CA-xx` e o `CA-E2E` no navegador, chama o revisor e, se todos os critérios estiverem ✅, marca a spec como `Implementada`.

**Pronto quando:** a `NEG-001` está `Implementada` no índice, o PR está aberto e a feature funciona de ponta a ponta.

## Checklist final e próximas features

Com a `NEG-001` implementada, o projeto sai da Fase 1 e entra no ciclo de features. Os itens abaixo confirmam que a base está sólida.

**Checklist da primeira feature**

- [ ] ADR-0001 (stack) e ADR-0002 (estilo) aceitos.
- [ ] Nenhum marcador de stack no repositório e `harness.env` com comandos que funcionam.
- [ ] `FND-001` a `FND-005` (ou as que você manteve) `Implementada`.
- [ ] Convenções com exemplos de código real (Etapa 11).
- [ ] `NEG-001` `Implementada`, com cada critério coberto por teste.
- [ ] Integração contínua rodando em todo PR.
- [ ] Branch principal protegida: PR obrigatório, CI verde e sem force push.

**Armadilhas comuns**

| Armadilha | Como evitar |
| --- | --- |
| Pular a revisão das specs para "ganhar tempo" | Specs são o lugar mais barato para corrigir um erro; revise antes de aprovar |
| Fazer vários plans de uma vez | Cada plan nasce quando a spec anterior está `Implementada`; as specs se influenciam |
| Esquecer a Etapa 11 | Sem ela, os hooks rodam comandos "a confirmar" e as convenções continuam em pseudocódigo |
| Colocar arquitetura na spec negocial | A spec fala de regras e comportamento; serviços e integrações ficam no plan |
| Regra de negócio repetida em várias specs | Promova a regra a invariante (`INV-xx`) no domínio do serviço responsável |
| Sessões longas demais | Uma sessão por etapa, com `/clear` entre elas |
| A IA repete o mesmo erro | Registre em "Aprendizados" no `CLAUDE.md` ou, melhor, transforme em hook ou teste |

**O ciclo das próximas features**

**[Comandos do Claude Code]** Um por sessão, nesta ordem (o texto depois de `#` é só explicação, não digite):

```text
/domain <servico> detalhar           # para cada domínio que a feature usa e ainda não está Aprovado
/spec <nome-da-feature> <descrição>  # só negócio: regras referenciadas, RN-xx, CA-xx
/plan NEG-NNN                        # decide serviços envolvidos, coordenação e integrações
/new-service <servico> [porta]       # só se o plan pedir um serviço que ainda não existe
/implement NEG-NNN
```

Uma nova garantia técnica que várias features vão usar (gateway, comunicação entre serviços, eventos) vira uma fundação: primeiro o ADR, depois `/spec --foundation <nome>`. A cada duas semanas, ou depois de mudanças grandes, rode `/update-harness`.
