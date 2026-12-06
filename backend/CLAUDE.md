# Backend: onion architecture, um serviço implantável por pasta

Stack: [STACK BACKEND] (decisão no ADR-0001) · Exemplos por camada: ../docs/conventions/backend.md · Arquitetura e serviços: ../docs/architecture/overview.md · Decisão do estilo: ../docs/architecture/adr/0002-onion-servicos.md

Terminologia (sistema, serviço, módulo de build, agregado, application service): ../docs/architecture/overview.md#terminologia. Nunca use "módulo" sozinho: é **serviço** (área de negócio implantável) ou **módulo de build** (unidade que a ferramenta de build compila e empacota).

## Estrutura
```
backend/
├── [arquivo de build raiz]          # agrega os módulos de build: platform + serviços
├── platform/                        # módulo de build TÉCNICO compartilhado. Nunca código de domínio.
│   ├── error/                       # erros-base (sem framework) + tradutor para o formato padrão de erro
│   ├── paging/                      # consulta e resposta paginadas
│   ├── security/                    # configuração base, usuário autenticado
│   ├── tenant/                      # (opcional, se multi-tenant) identificador do tenant e contexto da requisição
│   ├── persistence/                 # base de persistência com auditoria (criado em / atualizado em)
│   └── web/                         # id de correlação, log de requisições
└── services/
    └── <servico>/                   # cada serviço é um módulo de build e uma aplicação implantável própria
        ├── [ponto de entrada da aplicação]
        ├── domain/                  # 1º nível = CAMADA
        │   └── <agregado>/          # 2º nível = AGREGADO
        │       ├── <Agregado>                  # raiz do agregado: regras e invariantes, sem framework
        │       ├── <Agregado>Id                # value object
        │       ├── <Agregado>Status
        │       ├── <Agregado>Repository        # PORTA (interface) de persistência
        │       └── <Agregado>NotFound          # erro de domínio
        ├── application/
        │   └── <agregado>/
        │       ├── <Agregado>Service           # casos de uso (application service), transação
        │       └── <Acao><Agregado>Command
        ├── infrastructure/
        │   └── persistence/<agregado>/
        │       ├── <Agregado>Record            # modelo de persistência (tabela)
        │       ├── <Agregado>DataAccess        # acesso a dados da stack
        │       └── <Agregado>RepositoryAdapter # implementa a porta do domínio
        ├── presentation/
        │   └── <agregado>/
        │       ├── <Agregado>Controller        # entrada HTTP
        │       └── dto/                        # request e response
        └── [pasta de migrations do serviço]    # migrations versionadas do esquema do serviço
```
Nomes de arquivo, extensões e sufixos seguem as convenções da linguagem escolhida; a organização (camada → agregado) e os papéis não mudam.

## Regra de dependência (o coração da arquitetura)
```
presentation ──▶ application ──▶ domain ◀── infrastructure
                                   ▲
         (todas podem usar platform; domain só a parte sem framework dela)
```
- **domain** depende só da linguagem e dos tipos sem framework de `platform` (erros-base e, se houver, identificador de tenant). **Proibido no domain:** framework web, framework de injeção, biblioteca de persistência/ORM, serialização, anotações de validação.
- **application** depende só de `domain` (e de `platform`). Pode usar o mecanismo de transação e de injeção do framework. Nunca conhece controller, DTO HTTP, modelo de persistência ou acesso a dados.
- **infrastructure** implementa as portas do `domain`/`application` (repositórios, clientes de outros serviços e de sistemas externos). Nunca é chamada diretamente por `application` ou `presentation`: só via interface.
- **presentation** depende de `application` (e lê tipos do `domain` para montar respostas). Nunca acessa `infrastructure`.
- **platform** não depende de nenhum serviço. Serviços não dependem uns dos outros em código: comunicação entre serviços só por API ou eventos.
- A regra é verificada por um **teste de arquitetura** em cada serviço, com [FERRAMENTA DE TESTE DE ARQUITETURA]. Se ele falhar, corrija o código, nunca o teste.

## Regras
- Agregado sem alteração direta de estado por fora: o estado muda por métodos de negócio (`cancelar(por, agora)`), que garantem as invariantes (INV-xx) de `docs/domain/<servico>.md`. Nomes seguem `docs/domain/glossary.md`.
- Fábricas no agregado: uma para criar (aplica as regras de criação) e outra para reconstruir a partir da persistência.
- Erros de domínio estendem os erros-base de `platform` (não encontrado, conflito, regra de negócio). O tradutor da platform converte para o formato padrão de erro da API. Não crie tradutores por serviço sem motivo.
- Modelo de persistência ≠ agregado. O adapter converte entre os dois.
- O controller recebe o DTO de request (validado), converte para Command, chama o application service e converte o resultado para o DTO de response. Nunca devolve agregado nem modelo de persistência.
- Dependências injetadas pelo construtor (ou equivalente da linguagem). Transação só em `application`; leituras marcadas como somente leitura quando a stack permitir.
- **Multi-tenant (se o projeto for):** todo agregado de negócio pertence a um tenant. O application service obtém o tenant atual pelo contexto da platform, e todo adapter filtra por ele. Nenhuma consulta sem filtro de tenant.
- O esquema muda só por migration do próprio serviço; a aplicação valida o mapeamento contra o esquema ao subir (sem gerar DDL automaticamente). Um serviço não lê dados de outro.
- Endpoints documentados no contrato da API, incluindo os erros. Logs estruturados, sem dados pessoais.
- O "agora" vem de um relógio injetado, para ser controlável nos testes.

## Testes por camada
- **domain**: testes unitários puros, sem framework e sem mocks: o domínio é testado diretamente.
- **application**: testes do application service com as portas substituídas por mocks ou fakes.
- **presentation**: testes da camada HTTP (status, corpo, validação, erros), sem subir o serviço inteiro quando a stack permitir.
- **infrastructure**: testes de integração com banco real descartável (adapter, consultas, migrations, filtro de tenant).
- **arquitetura**: teste de arquitetura em cada serviço.
- Comandos: seção "Comandos" do `CLAUDE.md` da raiz. A formatação roda automaticamente no hook de Stop.
