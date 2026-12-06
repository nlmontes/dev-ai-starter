#!/usr/bin/env bash
# Stop: antes de a IA encerrar o turno, roda as checagens da parte do código que mudou.
# Se algo falhar, sai com 2: a IA recebe o erro e continua trabalhando até ficar verde.
# Não repete se nada mudou desde a última verificação bem-sucedida.
# Os comandos vêm de .claude/harness.env; comando vazio = checagem pulada.
set -uo pipefail
INPUT="$(cat)"
# Evita loop infinito: se já estamos numa continuação forçada por este hook, não bloqueia de novo.
if grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true' <<<"$INPUT"; then exit 0; fi
. "$(dirname "$0")/lib.sh"

BDIR="${BACKEND_DIR:-backend}"
FDIR="${FRONTEND_DIR:-frontend}"
CACHE=".claude/.last-verified"

fingerprint() {
  { git diff HEAD 2>/dev/null
    git ls-files -o --exclude-standard | while read -r f; do echo "$f"; git hash-object "$f" 2>/dev/null; done
  } | git hash-object --stdin
}

FRONT=0; BACK=0; STATE=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  CHANGED="$(git status --porcelain | awk '{print $NF}')"
  [ -z "$CHANGED" ] && exit 0
  grep -q "^$FDIR/" <<<"$CHANGED" && FRONT=1
  grep -q "^$BDIR/" <<<"$CHANGED" && BACK=1
  [ $FRONT = 0 ] && [ $BACK = 0 ] && exit 0
  STATE="$(fingerprint)"
  [ -f "$CACHE" ] && [ "$(cat "$CACHE")" = "$STATE" ] && exit 0
else
  FRONT=1; BACK=1
fi

ERRORS=""
run() { # uso: run "rótulo" diretório "comando"
  local label="$1" dir="$2" cmd="$3" out
  [ -n "$cmd" ] || return 0
  if ! out="$(cd "$dir" && bash -c "$cmd" 2>&1)"; then
    ERRORS+=$'\n'"### FALHOU: $label"$'\n'"$(tail -n 40 <<<"$out")"$'\n'
  fi
}

if [ $BACK = 1 ] && [ -d "$BDIR" ] && ready "${BACKEND_READY_PATH:-}"; then
  [ -n "${BACKEND_FORMAT_CMD:-}" ] && (cd "$BDIR" && bash -c "$BACKEND_FORMAT_CMD" >/dev/null 2>&1) || true
  run "backend: testes unitários + arquitetura" "$BDIR" "${BACKEND_TEST_CMD:-}"
fi

if [ $FRONT = 1 ] && [ -d "$FDIR" ] && ready "${FRONTEND_READY_PATH:-}"; then
  run "frontend: verificação de tipos" "$FDIR" "${FRONTEND_TYPECHECK_CMD:-}"
  run "frontend: lint"                 "$FDIR" "${FRONTEND_LINT_CMD:-}"
  run "frontend: testes"               "$FDIR" "${FRONTEND_TEST_CMD:-}"
fi

if [ -n "$ERRORS" ]; then
  {
    echo "As checagens automáticas falharam. Corrija antes de encerrar (não desative testes nem regras para passar):"
    echo "$ERRORS"
  } >&2
  exit 2
fi

# Recalcula depois da formatação (ela pode ter alterado arquivos)
[ -n "$STATE" ] && fingerprint > "$CACHE"
exit 0
