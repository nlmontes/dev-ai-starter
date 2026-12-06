---
name: update-harness
description: Revisa e melhora o ambiente de IA do projeto (CLAUDE.md, skills, subagentes, hooks, docs de convenção) com base no código atual e nos erros recentes.
disable-model-invocation: true
---

# Manutenção do harness

## Passos
1. Leia: `CLAUDE.md`, `backend/CLAUDE.md`, `frontend/CLAUDE.md`, `.claude/skills/*/SKILL.md`, `.claude/agents/*.md`, `.claude/settings.json` e `docs/conventions/*`.
2. Compare com o código real (amostre features recentes, `git log --oneline -30`):
   - instruções desatualizadas (comandos, pastas, libs que mudaram)
   - padrões que o código segue mas não estão documentados
   - regras documentadas que o código viola com frequência
3. Pergunte ao usuário quais erros a IA tem repetido. Para cada um, proponha o mecanismo mais forte possível:
   hook (determinístico) > teste/lint (determinístico) > regra no CLAUDE.md > nota em conventions.
4. Procure procedimentos repetidos em sessões ou commits que mereçam virar skill.
5. Mantenha o CLAUDE.md raiz abaixo de ~100 linhas: mova detalhe para `docs/conventions/` e deixe ponteiros.
6. Apresente as mudanças propostas em formato de diff e aplique só após aprovação.
