#!/usr/bin/env bash
# PreToolUse (Edit|MultiEdit|Write): bloqueia edição de arquivos protegidos.
# Sair com código 2 bloqueia a ação, e a mensagem em stderr volta para a IA.
# Os caminhos protegidos vêm de .claude/harness.env.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
FILE="$(hook_file_path "$INPUT")"
[ -z "$FILE" ] && exit 0
REL="$(rel_path "$FILE")"
BASE="$(basename "$REL")"

block() { echo "BLOQUEADO pelo hook guard-files: $1" >&2; exit 2; }

# 1. Segredos (vale para qualquer stack)
case "$BASE" in
  .env.example|.env.sample) ;;
  .env|.env.*) block "'$REL' contém segredos. Peça ao humano para editar, ou atualize o .env.example." ;;
esac

# 2. Arquivos gerados, lockfiles e wrappers (configurados em harness.env)
if [ -n "${PROTECTED_PATHS:-}" ] && matches_any "$REL" "$PROTECTED_PATHS"; then
  block "'$REL' é gerado ou gerenciado por ferramenta. Use o comando correspondente (ver CLAUDE.md), não edite à mão."
fi

# 3. Migrations já commitadas são imutáveis
if [ -n "${MIGRATIONS_GLOB:-}" ] && matches_any "$REL" "$MIGRATIONS_GLOB"; then
  if git ls-files --error-unmatch "$REL" >/dev/null 2>&1; then
    block "'$REL' já foi commitada. Migrations aplicadas são imutáveis: crie uma nova (skill /db-migration)."
  fi
fi

exit 0
