# FND-005: Ambiente local reproduzível e integração contínua

- **Tipo**: Fundação · **Status**: Rascunho
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: ADR-0001 (stack), ADR-0002 (esquema por serviço) · [ADR de CI/deploy, se criado]
- **Depende de**: FND-001, FND-002
- **Features que dependem desta**: todas (nenhuma mudança entra sem passar pelo CI)

## Contexto
Os hooks garantem a qualidade na máquina de quem usa a IA, mas o que protege o repositório é o CI. E qualquer pessoa precisa conseguir subir o sistema do zero, numa máquina nova, sem passos escondidos.

## Garantias
- **G-01**: O sistema sobe localmente do zero com os comandos documentados no `CLAUDE.md`.
- **G-02**: Todo PR passa pelas verificações obrigatórias; nenhuma falha entra na branch principal.
- **G-03**: Nenhum segredo é versionado; toda configuração sensível vem de variáveis de ambiente, documentadas.
- **G-04**: Quando uma verificação falha, o CI guarda evidências para diagnóstico.

## Regras técnicas
- **RT-01**: Ambiente local em containers para a infraestrutura (banco); serviços e frontend rodam pelos comandos do projeto. Schemas e configurações iguais aos usados nos testes.
- **RT-02**: Pipeline com jobs separados: backend (todos os módulos de build, unitários + arquitetura + integração), frontend (tipos, lint, testes), contrato (tipos gerados atualizados) e e2e.
- **RT-03**: Varredura de segredos em todo PR.
- **RT-04**: Um arquivo de exemplo de variáveis de ambiente documenta todas as variáveis, sem valores reais.
- **RT-05**: Em falha, o CI publica relatórios de teste e, no e2e, capturas de tela e traces.

## Critérios técnicos de aceite
- **CA-T01** (G-01): Num ambiente limpo (o próprio CI), seguindo só os comandos do `CLAUDE.md`, o banco sobe, os serviços sobem e o health de cada um responde UP.
- **CA-T02** (G-02): Dado um PR com um teste falhando (backend, frontend ou arquitetura), então o pipeline falha e o merge é bloqueado. *(prova com um PR de teste)*
- **CA-T03** (G-02): Dado um PR que muda um contrato sem regenerar os tipos do frontend, então o job de contrato falha.
- **CA-T04** (G-03): Dado um commit com um segredo de exemplo (ex.: chave em formato real), então a varredura falha.
- **CA-T05** (G-03): Toda variável lida pelos `application.yml` e pelo frontend consta no arquivo de exemplo. *(script de verificação no CI)*
- **CA-T06** (G-04): Dado um e2e falhando, então o CI publica relatório, captura de tela e trace como artefatos.

## Fora de escopo
- Deploy em ambientes (spec própria, com ADR de deploy).
- Proteção de branch é configurada pelo humano no GitHub; esta spec só exige que o pipeline exista e falhe corretamente.

## Dependências novas previstas
- [Plataforma de integração contínua e ferramenta de varredura de segredos.]
- [Ferramenta de ambiente local (ex.: containers para o banco).]

## Vinculação ao projeto
- [Arquivo de definição do ambiente local (banco e dependências)], [arquivo do pipeline de CI], `.env.example`.
- Comandos de referência: seção "Comandos" do `CLAUDE.md`; os mesmos comandos alimentam `.claude/harness.env`.

## Questões em aberto
- [ ] Ferramenta de varredura de segredos.
