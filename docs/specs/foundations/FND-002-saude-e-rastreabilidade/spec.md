# FND-002: Saúde e rastreabilidade de serviço

- **Tipo**: Fundação · **Status**: Rascunho
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: ADR-0002 (serviços) · [ADR de observabilidade, se criado]
- **Depende de**: FND-001
- **Features que dependem desta**: todas (diagnóstico de qualquer falha em produção)

## Contexto
Com vários serviços, um problema só é diagnosticável se cada requisição puder ser seguida de ponta a ponta e se cada serviço disser se está saudável. Os logs também não podem expor dados pessoais (LGPD).

## Garantias
- **G-01**: Todo serviço informa se está vivo e se está pronto para receber tráfego (incluindo acesso ao banco).
- **G-02**: Toda requisição tem um identificador de correlação, devolvido ao cliente e presente em todos os logs dela.
- **G-03**: Todo serviço registra cada requisição em log estruturado, sem dados pessoais.

## Regras técnicas
- **RT-01**: Endpoints de vivacidade e prontidão padronizados em todos os serviços; a prontidão verifica o banco.
- **RT-02**: O identificador de correlação é aceito do cabeçalho de entrada (se válido) ou gerado, propagado em chamadas a outros serviços e devolvido no cabeçalho de resposta.
- **RT-03**: Log em JSON com: correlação, tenant, método, rota (com o padrão da rota, não os valores), status e duração.
- **RT-04**: Corpo de requisição e de resposta nunca é logado; parâmetros que podem conter dado pessoal também não.
- **RT-05**: Tudo isso vive no módulo de build técnico compartilhado; o serviço não escreve código para ter saúde e logs.

## Critérios técnicos de aceite
- **CA-T01** (G-01): Dado o serviço com o banco disponível, quando o endpoint de prontidão é chamado, então responde UP. *(teste de integração)*
- **CA-T02** (G-01): Dado o banco indisponível, quando o endpoint de prontidão é chamado, então responde DOWN, e a vivacidade continua UP. *(teste de integração)*
- **CA-T03** (G-02): Dada uma requisição sem cabeçalho de correlação, então a resposta traz um identificador gerado; dada uma com o cabeçalho, então o mesmo valor volta. *(teste web)*
- **CA-T04** (G-02, G-03): Quando uma requisição é processada, então o log tem uma linha JSON com correlação, tenant, método, padrão da rota, status e duração. *(teste que captura o log)*
- **CA-T05** (G-03): Dada uma requisição com um campo de dado pessoal no corpo (ex.: e-mail, CPF), quando ela é logada, então o valor não aparece em nenhuma linha de log. *(teste que captura o log)*

## Fora de escopo
- Tracing distribuído com ferramenta externa (APM). Pode virar fundação própria.
- Métricas de negócio.

## Dependências novas previstas
- [Recurso da stack para endpoints de saúde (vivacidade e prontidão).]
- [Biblioteca de log estruturado em JSON.]

## Vinculação ao projeto
- Cabeçalho de correlação: [ex.: `X-Trace-Id` ou `traceparent`, conforme decisão].
- Tenant no log (se multi-tenant): `tenant_id`.
- Código em `platform` (`web`).

## Questões em aberto
- [ ] Nome do cabeçalho de correlação.
