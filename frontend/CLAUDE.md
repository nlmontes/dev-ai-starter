# Frontend

Stack: [STACK FRONTEND] (decisão no ADR-0001) · Detalhes e exemplos: ../docs/conventions/frontend.md

## Estrutura (por feature)
```
src/
├── app/                   # ponto de entrada, rotas, provedores globais, layout
├── features/<feature>/    # ex.: appointments/
│   ├── api                # acesso aos dados do servidor (consultas e mutações) usando o client do serviço
│   ├── components/
│   ├── pages/             # componentes de rota
│   └── testes ao lado do código
├── shared/
│   ├── api/core           # tratamento comum de respostas e erros da API, cabeçalhos
│   ├── api/<servico>/     # client e tipos GERADOS do contrato de cada serviço. NUNCA edite à mão.
│   ├── ui/                # componentes genéricos (botão, campo, tabela, estados de carregando/erro/vazio)
│   └── lib/               # utilitários puros
└── test/                  # configuração de testes, simulação da API
e2e/                       # testes ponta a ponta no navegador
```

## Comandos
Ver a seção "Comandos" do `CLAUDE.md` da raiz (rodar, tipos, lint, testes, e2e, regenerar tipos da API).

## Regras
- Tipagem estrita, se a linguagem permitir. Nada de tipos "qualquer" para fugir do compilador.
- Dados do servidor só pela camada de dados escolhida (cache de consultas); nada de requisições soltas dentro de componentes.
- Tipos e clients de API vêm de `shared/api/<servico>/`, gerados do contrato. Nunca duplique à mão.
- Cada feature usa o client do serviço responsável pelos endpoints (tabela de serviços em docs/architecture/overview.md).
- Em desenvolvimento, cada prefixo de rota da API é encaminhado à porta do serviço responsável. O frontend sempre chama caminhos relativos.
- Features não importam umas das outras. O que for comum sobe para `shared/`.
- Estado local no componente. Estado global só se for realmente necessário (discuta antes).
- Acessibilidade: HTML semântico, rótulo em todo campo, foco visível.
- Toda tela de dados trata carregando, erro (com tentar de novo) e vazio.

## Testes
- Testes de componente com a API simulada.
- Teste o comportamento visível (buscar por papel e rótulo), não detalhes de implementação.
- E2E no navegador para os fluxos críticos dos critérios de aceite.
- Para conferir a tela durante o desenvolvimento, use o MCP de navegador e abra a URL local do frontend.
