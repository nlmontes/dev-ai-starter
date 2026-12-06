---
name: plan
description: Gera plan.md e tasks.md técnicos para uma spec aprovada (fundação FND-NNN ou negocial NEG-NNN) cujas dependências já estão implementadas.
argument-hint: "<FND-NNN | NEG-NNN>"
disable-model-invocation: true
---

# Planejar implementação da spec $ARGUMENTS

## Passos
1. Encontre a spec em `docs/specs/foundations/$ARGUMENTS-*/spec.md` ou `docs/specs/features/$ARGUMENTS-*/spec.md`. Se não existir, pare.
2. **Portões (se algum falhar, PARE e diga o que falta):**
   - status da spec é `Aprovada`;
   - cada id em **Depende de** está `Implementada` (confira na spec dele e em `docs/specs/README.md`); diga qual implementar antes;
   - não há "Questões em aberto" sem resposta (exceto as que a própria spec diz que o plan resolve);
   - negocial: cada domínio referenciado pela spec está `Aprovado` e não há "Regras novas para o domínio" pendentes; fundação: os ADRs citados estão `Aceita`.
3. Leia: `docs/specs/README.md`, as specs de que esta depende, `backend/CLAUDE.md` (onion architecture e regra de dependência), `docs/architecture/overview.md` (serviços e prefixos), os `docs/domain/<servico>.md` das regras referenciadas + `docs/domain/glossary.md`, a tabela "Sistemas" do overview, `docs/architecture/data-model.md`, `docs/conventions/api.md`, `docs/conventions/backend.md`, `docs/conventions/frontend.md` e os ADRs relevantes.
4. **Explore o código existente** antes de propor: encontre features parecidas e siga o mesmo padrão. Para APIs de bibliotecas, consulte o MCP de documentação (Context7) em vez de confiar na memória.
5. Escreva `plan.md` (template em `docs/specs/_template/plan.md`) com:
   - **fundação:** onde cada garantia vive (`platform`, pom pai, CI, estrutura dos serviços, shell do front) e como cada `CA-Txx` vira **teste automatizado no CI**; inclua o teste negativo que prova que a violação é barrada
   - **negocial:** os itens abaixo
   - **serviços envolvidos**, derivados das regras e dados que a feature usa: para cada um, o sistema, se é interno ou externo, o que faz na feature e quais regras usa (precisa de serviço novo? → `/new-service`, com aprovação). A feature não tem serviço dono: cada regra fica no serviço responsável por ela, conforme o domínio
   - **coordenação**, se houver mais de um serviço: quem encadeia os passos (o frontend, um serviço chamando os outros pela API, ou coreografia por eventos), por quê, alternativas descartadas e o que acontece se um passo falhar no meio
   - **integrações**: de → para, API ou evento, contrato, timeout, comportamento em falha, porta no domain e adapter na infrastructure (com tradução de modelo para sistemas externos). Chamada síncrona entre serviços exige a fundação de comunicação entre serviços `Implementada`; integração externa exige o contrato referenciado no `overview.md`. Se faltar, pare e aponte
   - mudanças no domínio: métodos de negócio, invariantes, portas novas (sem framework). Cada INV-xx citada na spec deve ter um lugar de garantia no código e um teste
   - casos de uso na application (commands, transações)
   - mudanças no banco do serviço (migrations, modelo de persistência, adapter)
   - contrato da API: método, rota, request/response, erros (ProblemDetail), status codes
   - arquivos a criar/alterar **num bloco por serviço interno**, agrupados por camada (domain, application, infrastructure, presentation), e no frontend
   - estratégia de testes: qual critério (`CA-Txx`, ou `CA-xx` + `CA-E2E`) é coberto por qual teste (domínio puro, application service, camada HTTP, integração, arquitetura, componente, e2e)
   - riscos, alternativas descartadas e se precisa de um ADR novo
6. Escreva `tasks.md` (template em `docs/specs/_template/tasks.md`):
   - tasks pequenas (até ~30 min de trabalho cada), em ordem de dependência
   - com vários serviços: **fornecedor primeiro, consumidor depois**, depois coordenação e front
   - dentro de cada serviço (de dentro para fora): domain + testes puros → application + testes → migration + modelo de persistência + adapter + teste de integração → presentation (DTOs + controller) + testes → regenerar tipos/clients da API → camada de dados do front → telas + testes → e2e
   - cada task diz como verificar que terminou
7. Se precisar de dependência nova (a spec lista as previstas em "Dependências novas previstas") ou de decisão arquitetural, destaque isso no topo e pergunte.
8. Preencha a coluna "Serviços" da feature em `docs/specs/README.md`.
9. Apresente um resumo e **pare para aprovação** (do plan e das dependências, de uma vez). Depois sugira `/implement $ARGUMENTS`.
