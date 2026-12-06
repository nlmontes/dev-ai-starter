---
name: new-service
description: Cria um novo serviço no backend (módulo de build em backend/services/, aplicação implantável própria, onion architecture, esquema de dados próprio) e o conecta ao frontend. Use quando um plan exigir um serviço que ainda não existe.
argument-hint: "<nome-do-servico> [porta]"
disable-model-invocation: true
---

# Novo serviço: $ARGUMENTS

Leia antes: `backend/CLAUDE.md`, `docs/architecture/overview.md`, `docs/architecture/adr/0002-onion-servicos.md`, o ADR-0001 (stack) e **um serviço existente para copiar o padrão**.

## Antes de criar
1. Confirme com o usuário: nome (curto, sem espaços: ex. `scheduling`, `billing`), sistema a que pertence, responsabilidade, agregados iniciais e porta (a próxima livre na tabela do overview).
2. Confira que a responsabilidade não pertence a um serviço existente. Na dúvida, pergunte.

## Estrutura (mesmos papéis de qualquer serviço; nomes e arquivos conforme a stack)
```
backend/services/<servico>/
├── [arquivo de build do módulo]     # depende de platform
├── [ponto de entrada da aplicação]  # inclui a platform na configuração
├── domain/
├── application/
├── infrastructure/
│   └── config/                       # relógio injetado, configurações do serviço
├── presentation/
├── [configuração]                    # porta, esquema próprio, conexão por variáveis de ambiente
├── [pasta de migrations]             # primeira migration: cria o esquema do serviço
└── [testes]
    ├── teste de arquitetura          # copiar do serviço existente / docs/conventions/backend.md
    └── teste de fumaça               # sobe a aplicação com banco descartável e confere a saúde
```

## Passos
1. Registre o módulo de build novo no arquivo de build raiz do backend.
2. Crie a estrutura acima. As camadas começam vazias (só uma nota descrevendo cada camada), exceto `infrastructure/config`.
3. Configuração: porta, esquema de dados próprio, validação do mapeamento contra o esquema ao subir, conexão por variáveis de ambiente.
4. Teste de arquitetura com as mesmas regras dos outros serviços.
5. Teste de fumaça que sobe a aplicação e confere o endpoint de saúde.
6. Frontend: acrescente o serviço (e onde está o contrato) ao script de geração de clients, crie `src/shared/api/<servico>/` e adicione os prefixos no encaminhamento do servidor de desenvolvimento.
7. Registre o serviço na tabela de serviços (e de sistemas, se for um sistema novo) do `overview.md` e o esquema no `data-model.md`.
8. Integração contínua: confira que o pipeline cobre o módulo novo.
9. Rode os testes do serviço novo (comandos do `CLAUDE.md`) e deixe tudo verde.

Mostre o resumo e pare para aprovação antes de criar o primeiro agregado.
