# Índice de specs

Fonte única de status e dependências. Atualizada por `/spec` (ao criar), por você (ao aprovar) e por `/implement` (ao concluir).

## Dois tipos de spec, duas pastas
| | Fundação (`foundations/`) | Negocial (`features/`) |
|---|---|---|
| O que é | Garantia técnica transversal que várias features assumem (isolamento, erros, camadas, CI...) | Comportamento visível para um perfil de usuário (PRD) |
| Template | `_template/spec-foundation.md` | `_template/spec.md` |
| Critérios | G-xx, RT-xx, CA-Txx (cada um vira teste automatizado no CI) | RN-xx, CA-xx e CA-E2E (Dado / Quando / Então) |
| Nasce de | Um ADR aceito; só existe se pelo menos duas features dependerem | Um item do PRD **e** o domínio `Aprovado` de cada serviço cujas regras ela referencia ([docs/domain/](../domain/)) |
| Vocabulário | Neutro, sem produto; o que é do projeto fica em "Vinculação ao projeto" | Do negócio; usa o [glossário](../domain/glossary.md) |
| Arquitetura | Descreve garantias técnicas; onde vivem fica no plan | **Nenhuma na spec.** A feature não tem serviço dono: pode usar um serviço, vários, um sistema ou partes de vários. Serviços envolvidos, coordenação e integrações são decididos no plan |
| Comando | `/spec --foundation <nome>` | `/domain <servico> detalhar` (para cada domínio ainda não aprovado que a feature usa) e depois `/spec <nome>` |
| Branch | `found/FND-NNN-nome` | `feat/NEG-NNN-nome` |

**Identificador por tipo**: cada tipo numera do 001 por conta própria, com prefixo: fundações `FND-NNN` (pasta `foundations/FND-NNN-nome/`) e negociais `NEG-NNN` (pasta `features/NEG-NNN-nome/`). O prefixo evita ambiguidade: `/plan FND-001`, `/implement NEG-001`. Criar uma fundação nova nunca desloca a numeração das features, e vice-versa.

Regras:
- A ordem de implementação vem de **Depende de**, não do número da pasta.
- Uma spec só vai para `/plan` e `/implement` quando tudo em "Depende de" estiver `Implementada`.
- Status: `Rascunho` → `Aprovada` → `Implementada`. Só você muda para `Aprovada`; o `/implement` muda para `Implementada` quando todos os critérios estão ✅.
- Uma spec negocial só é aprovada quando todos os domínios que ela referencia estão `Aprovado` e as regras novas que ela trouxe já foram registradas no domínio responsável.
- Toda spec negocial referencia o item do [PRD](../product/prd.md) e o domínio; toda fundação referencia o ADR que a motiva.
- Uma fundação só nasce com o ADR do assunto `Aceita`.

## Onde ficam os requisitos de negócio
| Nível | Onde | O que guarda |
|---|---|---|
| Produto | `docs/product/prd.md` (+ `vision.md`) | capacidades do sistema, perfis, prioridade, requisitos transversais, decisões de produto |
| Domínio | `docs/domain/<servico>.md` + `glossary.md` | regras permanentes (`INV-xx`), estados, prazos, vocabulário; cada regra com um único serviço responsável |
| Feature | spec negocial (`NEG-NNN`) | comportamento de uma funcionalidade: stories, fluxos, `RN-xx` próprias, `CA-xx`, `CA-E2E` |

Regra que vale para qualquer feature → domínio. Regra só desta feature → `RN-xx`. Uma `RN-xx` que se repete em outra feature deve ser promovida a `INV-xx`. Rastreabilidade: PRD → `NEG` → `INV`/`RN` → `CA` → teste.

## Fundações
| # | Nome | Status | Depende de | ADR |
|---|---|---|---|---|
| [FND-001](foundations/FND-001-nucleo-tecnico-e-isolamento-por-tenant/spec.md) | Núcleo técnico (`platform`, módulo de build mínimo de serviço) e isolamento de dados por tenant | Rascunho | — | ADR-0001, ADR-0002 · ADR de autenticação (a criar) |
| [FND-002](foundations/FND-002-saude-e-rastreabilidade/spec.md) | Saúde (vivacidade/prontidão) e rastreabilidade (correlação + logs JSON sem dado pessoal) | Rascunho | FND-001 | ADR-0002 |
| [FND-003](foundations/FND-003-erros-padronizados-e-regra-de-dependencia/spec.md) | Erros padronizados (ProblemDetail, sem vazamento), regra de dependência verificada por teste de arquitetura e fluxo de referência pelas quatro camadas | Rascunho | FND-001, FND-002 | ADR-0002 |
| [FND-004](foundations/FND-004-shell-do-frontend-e-contrato-de-api/spec.md) | Shell do frontend e contrato de API por serviço (tipos gerados, erros, sessão, estados de tela) | Rascunho | FND-003 | ADR-0001, ADR-0002 · ADR de UI (a criar) |
| [FND-005](foundations/FND-005-ambiente-local-e-ci/spec.md) | Ambiente local reproduzível e CI com verificações obrigatórias, varredura de segredos e evidências em falha | Rascunho | FND-001, FND-002 | ADR-0001, ADR-0002 |

> As cinco fundações vêm **rascunhadas pelo kit**, com corpo neutro. Revise cada uma, preencha a "Vinculação ao projeto" e resolva as "Questões em aberto" antes de aprovar. Junte, divida ou apague as que não fizerem sentido no seu projeto.

## Features (negociais)
| # | Nome | Status | Depende de | PRD | Domínios referenciados | Serviços (do plan) |
|---|---|---|---|---|---|---|
| — | *(nenhuma ainda; a primeira costuma ser o login, como fatia vertical que prova as fundações)* | | | | | |

## Backlog sugerido (ainda sem spec)
Ponto de partida; o conteúdo de cada uma sai da entrevista do `/spec`. Nada abaixo está aprovado.

| Candidata | Tipo | Bloqueada por | Observação |
|---|---|---|---|
| Login da equipe (primeira fatia vertical) | Feature | ADR de autenticação; FND-001 a FND-004 | Prova as fundações juntas, do front ao banco |
| Gateway (roteamento por prefixo, correlação, autenticação na borda) | Foundation | ADR de gateway | Só quando houver mais de um serviço em produção |
| Comunicação entre serviços (cliente HTTP atrás de porta, timeout, segurança interna) | Foundation | ADR de comunicação entre serviços | Só quando um serviço precisar chamar outro |
| Eventos entre serviços | Foundation | ADR de mensageria | Só quando surgir a primeira necessidade assíncrona |
| Integração com sistemas externos (adapter de tradução, contrato versionado, falhas) | Foundation | ADR de integração externa; contrato acordado | Só quando a primeira feature precisar de um sistema externo |

ADRs recomendados e ainda não criados: autenticação e origem do tenant, estilo de UI, gateway e deploy (ver `docs/architecture/overview.md`, "Decisões transversais").
