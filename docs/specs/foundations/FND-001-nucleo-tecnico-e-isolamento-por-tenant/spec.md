# FND-001: Núcleo técnico e isolamento de dados por tenant

- **Tipo**: Fundação · **Status**: Rascunho
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: ADR-0001 (stack), ADR-0002 (onion, serviços, esquema por serviço, multi-tenant) · ADR de autenticação e origem do tenant (**a criar**)
- **Depende de**: —
- **Features que dependem desta**: todas (toda feature grava ou lê dados de tenant)

> **Multi-tenant é opcional.** Se o projeto **não** atender vários tenants: renomeie para "Núcleo técnico compartilhado", remova G-03, G-04, RT-03 a RT-05 e CA-T01 a CA-T03, e tire o ADR de autenticação das dependências desta spec (ele continua necessário para o login).

## Contexto
Todos os serviços precisam da mesma base técnica e nenhum pode, por descuido, ler ou gravar dados de outro tenant. Se cada feature resolver isso sozinha, basta uma esquecer o filtro para vazar dados. Esta fundação cria o módulo de build técnico compartilhado, o módulo de build mínimo de serviço e a garantia de isolamento, provada por teste.

## Garantias
- **G-01**: Existe um módulo de build técnico compartilhado, usado por todos os serviços, que não contém regra de negócio.
- **G-02**: Todo serviço nasce com a mesma estrutura: camadas `domain`, `application`, `infrastructure`, `presentation`, esquema próprio no banco, migrations versionadas e validação do esquema ao subir.
- **G-03**: Nenhuma operação de negócio lê ou grava dados sem um tenant definido.
- **G-04**: Um tenant nunca lê nem altera dados de outro tenant.
- **G-05**: Todo registro de negócio tem data de criação e de atualização preenchidas automaticamente.

## Regras técnicas
- **RT-01**: Build com vários módulos: um arquivo de build raiz, o módulo de build técnico compartilhado e um módulo de build por serviço. O módulo de build compartilhado não depende de nenhum serviço.
- **RT-02**: O módulo de build compartilhado oferece: identificador de tenant (tipo da linguagem, sem framework), contexto do tenant da requisição, classe base de persistência com auditoria, paginação e exceções-base.
- **RT-03**: O tenant da requisição é resolvido pelo módulo de build compartilhado a partir da credencial autenticada. O cliente nunca escolhe o tenant por parâmetro.
- **RT-04**: Toda tabela de dado de tenant tem a coluna do tenant, indexada. Exceções precisam ser declaradas em "Vinculação ao projeto".
- **RT-05**: Todo adapter de persistência recebe o tenant e filtra por ele em todas as consultas e gravações.
- **RT-06**: Cada serviço usa um esquema de dados próprio; nenhum serviço acessa o esquema de outro. O mapeamento de persistência é validado contra o esquema ao subir (sem geração automática de DDL).

## Critérios técnicos de aceite
- **CA-T01** (G-03): Dada uma requisição a um endpoint de negócio sem tenant resolvido, quando ela é processada, então é recusada (401/403, conforme o ADR de autenticação) e nenhuma consulta ao banco é feita.
- **CA-T02** (G-04): Dados registros dos tenants A e B, quando o adapter consulta no contexto de A, então só retorna registros de A. *(teste de integração com banco real)*
- **CA-T03** (G-04): Dado o contexto do tenant A, quando se tenta alterar um registro de B pelo seu id, então a operação se comporta como "não encontrado" e B não é alterado. *(teste de integração)*
- **CA-T04** (G-02): Quando o serviço sobe, então as migrations são aplicadas no esquema do próprio serviço; e dada uma entidade divergente do esquema, a inicialização falha. *(teste de integração)*
- **CA-T05** (G-05): Quando um registro é criado e depois alterado, então as datas de criação e de atualização são preenchidas pela classe base, sem código no serviço. *(teste de integração)*
- **CA-T06** (G-01, G-02): O módulo de build mínimo do serviço compila, sobe o contexto com o módulo de build compartilhado e tem os quatro pacotes de camada. *(teste de contexto)*

## Fora de escopo
- Fluxo de login e emissão da credencial (spec negocial própria, conforme o ADR de autenticação).
- Erros padronizados e verificação automática das camadas (FND-003).
- Saúde e logs (FND-002).

## Dependências novas previstas
- [Ferramenta de testes de integração com banco descartável (ADR-0001).]
- [Biblioteca de segurança conforme o ADR de autenticação.]

## Vinculação ao projeto
- Tenant = **[conceito de negócio, ex.: clínica, empresa]**. Identificador e contexto do tenant em `platform` (`tenant`); coluna `tenant_id` (ou o nome do glossário).
- Módulo de build compartilhado: `backend/platform/`. Primeiro serviço: `backend/services/<primeiro-servico>/` (definir).
- Base de persistência com auditoria: em `platform` (`persistence`).
- Exceções à RT-04: [ex.: a tabela de cadastro dos próprios tenants, se existir.]

## Questões em aberto
- [ ] ADR de autenticação: de onde vem a clínica (claim do token? cabeçalho validado?). Bloqueia CA-T01.
- [ ] Qual é o primeiro serviço (nome e porta)?
- [ ] Modelo de implantação confirmado (ADR-0002, "Suposição a confirmar")?
