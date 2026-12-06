# FND-003: Erros padronizados e regra de dependência entre camadas

- **Tipo**: Fundação · **Status**: Rascunho
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: ADR-0002 (onion architecture)
- **Depende de**: FND-001, FND-002
- **Features que dependem desta**: todas (toda feature devolve erros e escreve código nas camadas)

## Contexto
Sem um padrão, cada endpoint devolve erros num formato diferente e pode vazar detalhes internos. E sem verificação automática, a regra de dependência da onion architecture vira só um texto que a IA (ou uma pessoa) pode esquecer. Esta fundação padroniza os erros e transforma a regra de camadas em teste. Ela também cria o **fluxo de referência**: o primeiro exemplo real das quatro camadas, que todas as features vão imitar.

## Garantias
- **G-01**: Todo erro de API sai num formato padrão único, com status coerente com a causa.
- **G-02**: Nenhum erro expõe detalhes internos (stack trace, SQL, nomes de classe); o detalhe vai só para o log.
- **G-03**: A regra de dependência entre camadas é verificada a cada build, e uma violação quebra o build.
- **G-04**: Existe um fluxo de referência que atravessa as quatro camadas, usado como modelo pelas features.
- **G-05**: A API só aceita chamadas de navegador das origens configuradas.

## Regras técnicas
- **RT-01**: Formato de erro ProblemDetail (RFC 9457). Exceções-base no módulo de build compartilhado, sem dependência de framework: não encontrado → 404, conflito → 409, regra de negócio → 422. Validação de entrada → 400 com mapa campo → mensagem. Erro inesperado → 500 genérico.
- **RT-02**: Um único tratador de erros, no módulo de build compartilhado. Serviços não criam tratadores próprios sem justificativa.
- **RT-03**: Todo erro inclui o identificador de correlação (FND-002).
- **RT-04**: Regra de dependência: `presentation → application → domain ← infrastructure`. O `domain` não usa framework. O módulo de build compartilhado não depende de serviços, e serviços não dependem entre si.
- **RT-05**: A regra é verificada por teste de arquitetura em cada serviço, rodando junto dos testes unitários.
- **RT-06**: O fluxo de referência tem exatamente uma classe por responsabilidade em cada camada (agregado + porta; caso de uso; entidade ORM + repositório + adapter; controller + DTOs).
- **RT-07**: As origens permitidas vêm de configuração por ambiente.

## Critérios técnicos de aceite
- **CA-T01** (G-01): Dado um corpo inválido, quando um endpoint é chamado, então responde 400 em ProblemDetail com o mapa de erros por campo. *(teste web)*
- **CA-T02** (G-01): Dadas as exceções-base de não encontrado, conflito e regra de negócio, quando lançadas num caso de uso, então a API responde 404, 409 e 422 em ProblemDetail, sem tratador no serviço. *(teste web)*
- **CA-T03** (G-02): Dada uma exceção inesperada, então a resposta é 500 com mensagem genérica, sem stack trace nem nome de classe, e o detalhe aparece no log com a correlação. *(teste web + captura de log)*
- **CA-T04** (G-03): Dada uma classe do `domain` que importa uma classe de framework, quando os testes rodam, então o teste de arquitetura falha. *(prova feita com uma violação temporária, registrada no PR)*
- **CA-T05** (G-03): Dado um acesso de `presentation` a `infrastructure`, ou de `application` a `presentation`/`infrastructure`, então o teste de arquitetura falha.
- **CA-T06** (G-03): O módulo de build compartilhado não depende de nenhum serviço, e nenhum serviço depende de outro. *(teste de arquitetura)*
- **CA-T07** (G-04): Quando o endpoint de referência é chamado com um tenant válido, então responde 200 com o dado lido pelas quatro camadas. *(teste de integração)*
- **CA-T08** (G-05): Dada uma requisição de navegador de uma origem não configurada, então ela é bloqueada pela política de CORS. *(teste web)*

## Fora de escopo
- Mensagens de erro traduzidas por idioma.
- Contrato e exibição de erros no frontend (FND-004).

## Dependências novas previstas
- [Ferramenta de teste de arquitetura (ADR-0001).]
- [Gerador do contrato de API, para documentar os erros.]

## Vinculação ao projeto
- Erros-base e tradutor em `platform` (`error`) (ver `docs/conventions/backend.md`).
- Teste de arquitetura em cada serviço, com as regras de `docs/conventions/backend.md`.
- Fluxo de referência: agregado `info`, primeira migration com a tabela `app_info`, `GET /api/v1/info`, no primeiro serviço.

## Questões em aberto
- [ ] Nenhuma, depois de FND-001 e FND-002 aprovadas.
