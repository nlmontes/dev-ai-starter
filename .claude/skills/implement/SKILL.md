---
name: implement
description: Implementa as tasks de uma spec (FND-NNN ou NEG-NNN) com plan aprovado, task a task, com testes primeiro, verificação no final e atualização do índice.
argument-hint: "<FND-NNN | NEG-NNN>"
disable-model-invocation: true
---

# Implementar a spec $ARGUMENTS

## Antes de começar
1. Leia `spec.md`, `plan.md` e `tasks.md` em `docs/specs/foundations/$ARGUMENTS-*/` ou `docs/specs/features/$ARGUMENTS-*/`.
2. Confira de novo **Depende de**: tudo precisa estar `Implementada`. Se não estiver, pare.
3. Crie ou entre na branch: `found/$ARGUMENTS-<nome>` para fundação, `feat/$ARGUMENTS-<nome>` para negocial (`git switch -c ...`).
4. Garanta o ambiente local: comando "Subir o ambiente local" do `CLAUDE.md`.

## Para cada task não marcada em tasks.md, em ordem
1. **Teste primeiro**: escreva o teste que expressa o comportamento esperado e confirme que ele falha.
2. Implemente o mínimo para passar, seguindo backend/CLAUDE.md ou frontend/CLAUDE.md. No backend, cada classe vai na camada certa (domain, application, infrastructure, presentation) e no subpacote do agregado.
3. Rode só os testes relevantes:
   - backend: o teste da classe, no serviço da task (forma de rodar um teste isolado conforme a stack; ver `CLAUDE.md`)
   - frontend: o teste do arquivo alterado
4. Marque `[x]` na task em tasks.md e faça um commit pequeno: `feat($ARGUMENTS): <task>`.
5. Se o plano se mostrar errado ou incompleto: **pare**, atualize `plan.md`/`tasks.md` com a mudança proposta e peça aprovação. Não improvise arquitetura.

Para contratos de API: depois de mudar o controller, suba o serviço e regenere os tipos/clients do frontend (comando no `CLAUDE.md`).

Se o teste de arquitetura falhar, uma classe está na camada errada ou depende de quem não deveria. Corrija o código; nunca altere nem desative o teste.

## Ao terminar todas as tasks
1. Rode tudo (comandos do `CLAUDE.md`): testes rápidos e de integração do backend; tipos, lint, testes e e2e do frontend.
2. Verifique os critérios:
   - **fundação:** cada `CA-Txx` tem um teste automatizado verde que roda no CI (cite o teste). Os critérios negativos (ex.: o teste de arquitetura falha diante de uma violação) foram provados e a prova está descrita no resumo.
   - **negocial:** suba os serviços envolvidos (tabela "Serviços envolvidos" do plan) e o frontend, e use o MCP de navegador para percorrer cada `CA-xx` e o `CA-E2E`. Anote o resultado de cada um. Para serviços externos, use o ambiente de teste ou o simulador previsto no plan.
3. Chame o subagente `code-reviewer` com o diff da branch (`git diff main...HEAD`). Corrija o que for "Bloqueante" e "Importante".
4. Se mudou arquitetura, modelo de dados, regra de negócio ou convenção, atualize `docs/` (data-model.md, `docs/domain/<servico>.md` + glossário, ADR novo, conventions).
5. **Só se todos os critérios estiverem ✅:** mude o status para `Implementada` na `spec.md` e em `docs/specs/README.md`, e diga quais specs ficaram liberadas (as que tinham esta em "Depende de"). Se algum estiver ❌, mantenha `Aprovada` e explique.
6. Entregue um resumo: tasks feitas, critérios verificados (✅/❌), pendências, specs liberadas, e o que o humano deve revisar com mais atenção.

Nunca desative, pule ou apague testes para fazer a verificação passar.
