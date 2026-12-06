# FND-004: Shell do frontend e contrato de API por serviço

- **Tipo**: Fundação · **Status**: Rascunho
- **Autor**: [humano] + IA · **Data**: AAAA-MM-DD
- **ADRs que motivam**: ADR-0001 (stack, contrato OpenAPI), ADR-0002 (vários serviços) · ADR de estilo de UI (**a criar**)
- **Depende de**: FND-003
- **Features que dependem desta**: todas as que têm tela

## Contexto
Cada serviço publica o seu contrato. O frontend precisa consumir todos eles com tipos gerados, nunca escritos à mão, e tratar erros, carregamento e sessão expirada sempre do mesmo jeito. Sem isso, cada tela reinventa o tratamento e o contrato diverge em silêncio.

## Garantias
- **G-01**: Os tipos de API do frontend são gerados do contrato de cada serviço; uma divergência de contrato quebra a verificação de tipos.
- **G-02**: Erros da API são exibidos de forma padronizada: por campo nos formulários, mensagem geral nos demais casos.
- **G-03**: Sessão inválida leva ao login, em qualquer tela.
- **G-04**: Toda tela de dados trata carregamento, erro (com tentar de novo) e vazio.
- **G-05**: O layout base funciona de celular a desktop.

## Regras técnicas
- **RT-01**: Um client tipado por serviço e um núcleo compartilhado (desembrulho de respostas, tipo de erro, cabeçalhos comuns).
- **RT-02**: Um script único regenera os tipos de todos os serviços; os arquivos gerados nunca são editados à mão.
- **RT-03**: Em desenvolvimento, cada prefixo de rota é encaminhado ao serviço responsável; o frontend sempre usa caminhos relativos.
- **RT-04**: Dados do servidor só por uma camada de cache de consultas; nada de requisições soltas em efeitos de componente.
- **RT-05**: Componentes base de UI (estado de erro, carregando, vazio, campo com erro) em `shared`, reutilizados pelas features.

## Critérios técnicos de aceite
- **CA-T01** (G-01): Com os serviços no ar, quando o script de geração roda, então gera os tipos de todos sem erro e a verificação de tipos passa.
- **CA-T02** (G-01): Dado um contrato alterado e tipos regenerados, quando o código usa o campo antigo, então a verificação de tipos falha. *(no CI: regenerar e comparar com o versionado)*
- **CA-T03** (G-02): Dada uma resposta 400 com erros por campo, quando o formulário é enviado, então cada mensagem aparece junto do seu campo. *(teste de componente com API simulada)*
- **CA-T04** (G-03): Dada uma resposta 401 em qualquer tela, então o usuário é levado ao login (ou à tela provisória, enquanto o login não existe). *(teste de componente)*
- **CA-T05** (G-04): Dado o serviço fora do ar, quando a página inicial carrega, então mostra o estado de erro com "tentar novamente", e o botão refaz a chamada. *(teste de componente)*
- **CA-T06** (G-05): A página inicial renderiza sem rolagem horizontal em 390px e em 1440px. *(e2e com dois tamanhos de tela)*

## Fora de escopo
- Telas de negócio.
- Tela de login real (spec negocial).
- Tema visual completo (depende do ADR de UI).

## Dependências novas previstas
- [Gerador de tipos/clients a partir do contrato, camada de dados do servidor, roteamento, simulação da API em testes, e2e no navegador (ADR-0001).]
- [Biblioteca de UI conforme ADR.]

## Vinculação ao projeto
- Estrutura em `frontend/CLAUDE.md` e padrões em `docs/conventions/frontend.md`.
- Clients em `src/shared/api/<servico>/`; script de geração e encaminhamento do servidor de desenvolvimento: [caminhos conforme a stack].
- Primeiro client: o do primeiro serviço (FND-001).

## Questões em aberto
- [ ] ADR de estilo de UI (biblioteca de componentes, abordagem de CSS). Bloqueia RT-05 e CA-T06.
