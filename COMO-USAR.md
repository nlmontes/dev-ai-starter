# Como usar: cola de comandos e prompts

> **Esta é a cola do dia a dia**: o que digitar, em que ordem, e os prompts prontos para copiar.
> Para entender o processo (objetivo de cada etapa, quando está pronta, armadilhas, como o ambiente funciona, quem executa cada passo), leia uma vez o **[docs/PASSO-A-PASSO.md](docs/PASSO-A-PASSO.md)**.
> Status e dependências das specs: **[docs/specs/README.md](docs/specs/README.md)**.

## Pré-requisitos
- Git, Claude Code e as ferramentas da stack que você escolher na Etapa 0.
- Para os hooks: `bash` e um destes para ler JSON: `jq`, `python3` ou `node`.
- Para os MCPs (navegador e documentação): Node, porque eles são iniciados com `npx`.
- **Windows:** rode o Claude Code no WSL ou no Git Bash (os hooks são scripts bash).
- Uma vez: `chmod +x .claude/hooks/*.sh`

## Formato dos comandos
Tudo o que vem depois do nome do comando, na mesma linha, é argumento. `<algo>` é obrigatório, `[algo]` é opcional.

| Comando | Forma | Exemplo |
|---|---|---|
| `/domain` | `/domain [servico] [esboco\|detalhar] [agregado]` | `/domain` · `/domain scheduling detalhar` · `/domain scheduling detalhar appointment` |
| `/spec` | `/spec [--foundation] <nome> [descrição]` | `/spec agendar-consulta Paciente agenda consulta` · `/spec --foundation gateway` |
| `/plan` | `/plan <FND-NNN \| NEG-NNN>` (de preferência em *plan mode*: Shift+Tab) | `/plan FND-001` |
| `/implement` | `/implement <FND-NNN \| NEG-NNN>` | `/implement NEG-002` |
| `/new-service` | `/new-service <nome> [porta]` | `/new-service billing 8083` |
| `/update-harness` | sem argumentos | `/update-harness` |
| `/clear` | sem argumentos | entre uma etapa e outra |

## A ordem, em uma lista
Uma sessão por etapa (`/clear` entre elas). Commit ao fim de cada uma.

| Etapa | O que fazer |
|---|---|
| 0 | Prompt **Etapa 0** (definir a stack e adaptar o starter); trocar o topo do `CLAUDE.md`; `git init` + commit |
| 1 | Prompt **Etapa 1** (vision + PRD) |
| 2 | Prompt **Etapa 2** (overview + ADRs de forma) |
| 3 | `/domain` |
| 4 | Prompt **Etapa 4** (data-model) |
| 5 | Prompt **Etapa 5** (ADRs que as fundações exigem) |
| 6 | Prompt **Etapa 6**, uma vez para cada FND (001 a 005) |
| 7 | `/domain <servico> detalhar` para cada serviço cujas regras a primeira feature usa |
| 8 | `/spec <nome> <descrição>` → `NEG-001` |
| 9 | Conferir o portão (checklist na Etapa 9 do passo a passo) |
| 10 | Para cada spec, na ordem de dependência: `/plan <id>` → aprovar → `/implement <id>` → PR |
| 11 | Prompt **Etapa 11** + `/update-harness` |
| 12 | Por feature: `/domain <servico> detalhar` (domínios ainda não aprovados que ela usa) → `/spec` → `/plan` (decide serviços e coordenação; pode pedir `/new-service`) → `/implement` |

---

## Prompts prontos

### Etapa 0: preparar o repositório e definir a stack
```bash
git init && git add -A && git commit -m "chore: harness inicial"
claude
```

> Vamos definir a stack deste projeto. Contexto: [time, experiência, restrições, preferências, infraestrutura existente]. Leia docs/architecture/adr/0001-stack.md, docs/architecture/adr/0002-onion-servicos.md e docs/conventions/testing.md. Para cada linha da tabela do ADR-0001, traga 2–3 opções com prós e contras, considerando que a IA precisa conhecê-las bem e que cada tipo de teste da pirâmide precisa de ferramenta (inclusive teste de arquitetura e banco descartável para testes de integração). Pergunte também se o projeto é multi-tenant. Eu escolho. Depois: (1) escreva o ADR-0001 como Proposta; (2) substitua todos os marcadores de stack ([STACK ...], [BANCO DE DADOS], [FERRAMENTA ...], [FORMATO DO CONTRATO], [GERADOR DE CLIENT], [comando] etc.) nos CLAUDE.md, no overview, no data-model e nas convenções; (3) preencha a seção Comandos do CLAUDE.md e o .claude/harness.env com os comandos esperados, marcados como "a confirmar após as fundações"; (4) acrescente os comandos de rotina da stack em "allow" e a instalação de dependências em "ask" no .claude/settings.json; (5) acrescente ao .gitignore as pastas de build e de dependências da stack; (6) se o projeto não for multi-tenant, remova as partes marcadas como opcionais. Mostre o diff antes de aplicar.

Para conferir que não sobrou nenhum marcador de stack nem comando vazio para os hooks:
```bash
grep -rnE "\[(STACK|BANCO|FERRAMENTA|FORMATO|GERADOR|COMO SUBIR|comando|URL local)" --include=*.md --exclude=COMO-USAR.md --exclude=PASSO-A-PASSO.md .
grep -nE '^[A-Z_]+=""' .claude/harness.env
```
(O segundo comando lista as variáveis ainda vazias. Deixe vazias só as que não se aplicam à sua stack.)

### Etapa 1: visão e PRD
> Quero construir [descreva sua ideia em um parágrafo]. Me entreviste (no máximo 5 perguntas por vez) até ter informação suficiente para preencher docs/product/vision.md e docs/product/prd.md. Não invente respostas: o que ficar em aberto, marque como questão em aberto.

### Etapa 2: arquitetura, serviços e decisões em aberto
> Leia vision.md, prd.md e os ADRs 0001 e 0002. Preencha docs/architecture/overview.md, incluindo a tabela de serviços (nome, sistema, responsabilidade, agregados, porta, prefixos de API) e a tabela de sistemas (internos e externos com que o projeto se integra, time responsável, onde está o contrato). Depois liste as decisões que ainda faltam (autenticação e origem da clínica, estilo de UI, gateway e deploy, confirmação do modelo de implantação do ADR-0002) com 2–3 opções e prós/contras cada. Eu escolho e você escreve os ADRs.

### Etapa 3: domínio em esboço
```
/domain
```

### Etapa 4: modelo de dados
> Leia overview.md, docs/domain/ e as regras da skill db-migration. Escreva a primeira versão de docs/architecture/data-model.md com uma seção por schema de serviço. Para cada invariante (INV-xx) que o banco pode reforçar, diga como (unique, check, índice parcial). Marque campos com dados pessoais (LGPD).

### Etapa 5: ADRs que as fundações exigem
> Liste os ADRs citados como "a criar" nas specs de docs/specs/foundations/. Para cada um, traga 2–3 opções com prós e contras. Eu escolho e você escreve o ADR como Proposta; eu mudo para Aceita.

### Etapa 6: revisar uma fundação (troque o id a cada sessão)
> Leia docs/specs/README.md e a spec FND-001. Ajuste-a aos ADRs aceitos e ao overview, preencha a "Vinculação ao projeto" e me pergunte o que faltar para resolver as "Questões em aberto". Não implemente nada.

Fundação nova: `/spec --foundation <nome>`.

### Etapas 7 e 8: domínios da primeira feature e a primeira feature
```
/domain <servico> detalhar           # um para cada domínio que a feature usa
/spec <nome-da-feature> <descrição>
```

### Etapa 10: o laço de cada spec
```
/plan FND-001
/implement FND-001
```
Ordem típica: `FND-001` → `FND-002` → `FND-003` → `FND-004` → `FND-005` → `NEG-001`.

### Etapa 11: alinhar o harness ao código real
> Agora que o código existe, revise CLAUDE.md, backend/CLAUDE.md, frontend/CLAUDE.md e docs/conventions/ para refletir exatamente os comandos, pastas e padrões que você criou. Em docs/conventions/backend.md, substitua os exemplos de `scheduling/appointment` por trechos reais do código, mantendo um exemplo por camada. Mostre o diff antes de aplicar.

Depois: `/update-harness`.

### Etapa 12: cada feature nova
```
/domain <servico> detalhar           # para cada domínio que a feature usa e ainda não está Aprovado
/spec <nome> <descrição>             # só negócio: regras referenciadas, RN-xx, CA-xx
/plan NEG-NNN                        # decide serviços envolvidos, coordenação e integrações
/new-service <nome> [porta]          # só se o plan pedir um serviço que ainda não existe
/implement NEG-NNN
```

---

## Atalhos do dia a dia
- **Revisão de segurança:** "Use o subagente security-auditor na branch atual." (antes de releases, ou em login, pagamento, upload)
- **Testes antes da implementação:** "Use o test-writer para escrever os testes dos critérios da spec NEG-004 antes de implementar."
- **Bug pequeno (dispensa spec):** "Reproduza o bug com um teste que falha, depois corrija."
- **Duas features em paralelo:**
  ```bash
  git worktree add ../proj-neg-003 -b feat/NEG-003-relatorios
  cd ../proj-neg-003 && claude
  ```
- **A IA repetiu um erro:** "Registre isso em Aprendizados no CLAUDE.md" (ou peça um hook/teste; ver "Manter o harness" no passo a passo).
