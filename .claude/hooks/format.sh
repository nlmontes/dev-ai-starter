#!/usr/bin/env bash
# PostToolUse (Edit|MultiEdit|Write): formata e faz lint do arquivo do frontend recém-editado.
# Erros de lint que sobram voltam para a IA (exit 2) e são corrigidos na hora.
# O backend é formatado uma vez no fim do turno (verify.sh), porque costuma ser mais lento.
# Os comandos vêm de .claude/harness.env; se estiverem vazios, nada acontece.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

INPUT="$(cat)"
FILE="$(hook_file_path "$INPUT")"
[ -z "$FILE" ] && exit 0
REL="$(rel_path "$FILE")"

FDIR="${FRONTEND_DIR:-frontend}"
[[ "$REL" == "$FDIR"/* ]] || exit 0
[ -f "$REL" ] || exit 0
ready "${FRONTEND_READY_PATH:-}" || exit 0
[ -n "${FRONTEND_FILE_EXTENSIONS:-}" ] || exit 0

EXT="${REL##*.}"
case " $FRONTEND_FILE_EXTENSIONS " in *" $EXT "*) ;; *) exit 0 ;; esac
FREL="${REL#"$FDIR"/}"

cd "$FDIR" || exit 0
if [ -n "${FRONTEND_FORMAT_FILE_CMD:-}" ]; then
  bash -c "${FRONTEND_FORMAT_FILE_CMD//\{file\}/$FREL}" >/dev/null 2>&1 || true
fi
if [ -n "${FRONTEND_LINT_FILE_CMD:-}" ]; then
  if ! OUT="$(bash -c "${FRONTEND_LINT_FILE_CMD//\{file\}/$FREL}" 2>&1)"; then
    echo "O lint encontrou problemas em $REL que precisam ser corrigidos:" >&2
    echo "$OUT" | tail -n 30 >&2
    exit 2
  fi
fi
exit 0
