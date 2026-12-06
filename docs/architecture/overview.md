# Arquitetura: visão geral

Decisões: `adr/0001-stack.md` (stack) e `adr/0002-onion-servicos.md` (estilo).

## Terminologia
Estes termos têm **um único sentido** em todo o projeto (docs, código, specs e conversas com a IA).

| Termo | Significa | Exemplo | Não usar para |
|---|---|---|---|
| **Sistema** | agregação **arquitetural** de serviços. Pode haver vários: os deste repositório (**internos**) e os de outros times ou terceiros (**externos**) | [ex.: "Sistema Clínico" = `scheduling` + `patients`] | feature; implantação (cada serviço continua implantado separadamente) |
| **Serviço** | aplicação implantável e independente, com porta, esquema de dados e implantação próprios, responsável por uma área do negócio e pelas regras e dados dela | [ex.: `scheduling`, `billing`] | classes de casos de uso (essas são *application services*) |
| **Módulo de build** | unidade que a ferramenta de build compila e empacota: uma pasta com o seu arquivo de build | `backend/platform/`, `backend/services/<servico>/` | áreas de negócio |
| **platform** | o módulo de build técnico compartilhado (erros-base, paginação, segurança, auditoria, logs e, se houver, contexto de tenant). Não é um serviço e não tem regra de negócio | `backend/platform/` | código de domínio |
| **Camada** | primeiro nível de pacote dentro de um serviço | `domain`, `application`, `infrastructure`, `presentation` | — |
| **Agregado** | conjunto de dados de negócio com um único responsável, que só muda por métodos de negócio; segundo nível de pacote em cada camada | [ex.: `appointment`] | tabela, tela |
| **Application service** | componente de casos de uso na camada `application` | [ex.: `AppointmentService`] | o serviço implantável |
| **Porta / adapter** | interface definida no `domain` (porta) e sua implementação na `infrastructure` (adapter) | [ex.: `AppointmentRepository` / `AppointmentRepositoryAdapter`] | — |
| **Feature** | unidade **negocial**: o que um perfil de usuário consegue fazer (spec `NEG-NNN`). É independente da arquitetura: pode usar um serviço, vários serviços, um sistema ou partes de sistemas diferentes | [ex.: "agendar consulta paga"] | serviço ou sistema |
| **Tenant** *(opcional)* | cliente isolado num sistema multi-tenant; todo dado de negócio pertence a um | [ex.: uma clínica, uma empresa] | usuário |

> O termo **"módulo" sozinho não é usado** neste projeto. Para área de negócio, use **serviço**; para unidade de build, use **módulo de build**.
>
> **Feature não tem serviço dono.** O que tem um único responsável é cada **regra** e cada **dado**: eles pertencem a um serviço e ficam no domínio dele (`docs/domain/<servico>.md`). A feature referencia essas regras; os serviços envolvidos e quem coordena os passos são decididos no `plan.md`.

## Componentes

```mermaid
flowchart LR
  U[Navegador] -->|HTTPS| FE[Frontend]
  FE -->|/api/v1/...| GW[Encaminhamento por prefixo<br/>dev: servidor do frontend · prod: gateway]
  GW --> S1[serviço A<br/>porta própria]
  GW --> S2[serviço B<br/>porta própria]
  S1 --> DB[(Banco de dados<br/>esquema por serviço)]
  S2 --> DB
  S1 -.usa.-> P[platform<br/>módulo técnico]
  S2 -.usa.-> P
  S1 -.->|contrato da API| FE
```

- **frontend/**: [STACK FRONTEND]. Dados do servidor por uma camada de cache de consultas; tipos e clients gerados do contrato **de cada serviço**.
- **backend/platform/**: módulo de build técnico compartilhado. Não contém código de domínio.
- **backend/services/<servico>/**: um serviço implantável por pasta, organizado em onion architecture. Sem estado entre requisições.
- **Banco de dados**: [BANCO DE DADOS], **um esquema por serviço**. Um serviço nunca lê o esquema de outro.

## Onion architecture dentro de cada serviço

```mermaid
flowchart TB
  subgraph Serviço
    PR[presentation<br/>controllers, DTOs HTTP] --> AP[application<br/>casos de uso, transações]
    AP --> DO[domain<br/>agregados, regras, portas<br/>sem framework]
    IN[infrastructure<br/>persistência, adapters, clientes externos] --> DO
    IN --> AP
  end
```

- Primeiro nível de pacote = **camada**; segundo nível = **agregado** (`domain/<agregado>`, `application/<agregado>`...).
- As dependências apontam **para dentro**: o `domain` não conhece ninguém, e as camadas externas conhecem as internas.
- `infrastructure` implementa as **portas** (interfaces) definidas no `domain` ou na `application`.
- Verificado por um teste de arquitetura em cada serviço. Detalhes em `backend/CLAUDE.md`; exemplos em `docs/conventions/backend.md`.

## Fluxo de uma requisição
Frontend → camada de dados → client gerado do serviço → **presentation** (controller valida o DTO de request e monta o command) → **application** (application service: transação, contexto de tenant se houver, orquestração) → **domain** (agregado aplica as regras) → porta de repositório → **infrastructure** (adapter de persistência, filtrando por tenant se houver) → banco de dados. Na volta: agregado → DTO de response. Erros de domínio viram o formato padrão de erro pelo tradutor da platform.

## Contexto de tenant *(opcional: só se o projeto for multi-tenant)*
Todo dado de negócio pertence a um tenant. A `platform` resolve o tenant da requisição, a `application` o usa em cada caso de uso, e os adapters de `infrastructure` sempre filtram por ele. Origem do tenant (credencial, cabeçalho validado): ADR de autenticação. Se o projeto não for multi-tenant, apague esta seção.

## Serviços
| Serviço | Sistema | Responsabilidade | Agregados | Porta | Prefixos de API | Depende de (via API/evento) |
|---|---|---|---|---|---|---|
| [servico] | [sistema] | [...] | [agregado] | [porta] | [/api/v1/...] | — |

> Ao criar um serviço (skill `new-service`), registre-o nesta tabela.

## Sistemas
Agregação arquitetural dos serviços. Inclui os sistemas **externos** com que este projeto se integra.

| Sistema | Interno/Externo | Serviços | Time responsável | Contrato (onde está) |
|---|---|---|---|---|
| [sistema] | interno | [servicos] | [este time] | contrato publicado por cada serviço |
| [sistema externo] | externo | [servicos] | [time / fornecedor] | [link ou arquivo do contrato acordado] |

Serviços **externos** não têm domínio, código nem testes neste repositório: o acesso a eles passa por uma porta, com um adapter em `infrastructure` que traduz o modelo deles para o nosso, e o contrato precisa estar acordado e referenciado aqui.

## Comunicação entre serviços
- Serviços não compartilham código de domínio nem tabelas.
- Quando uma feature usa vários serviços, o `plan.md` decide **quem coordena** os passos (o frontend chamando cada serviço, um serviço chamando os outros pela API, ou coreografia por eventos) e registra cada integração.
- Comunicação síncrona por API (cliente em `infrastructure`, atrás de uma porta) ou assíncrona por eventos (definir em ADR quando surgir a primeira necessidade).

## Decisões transversais
- Autenticação (e origem do tenant, se houver): [ADR pendente]
- Gateway/encaminhamento em produção e implantação: [ADR pendente]
- Observabilidade: logs estruturados com id de correlação (platform), endpoint de saúde em cada serviço, [rastreamento distribuído]
