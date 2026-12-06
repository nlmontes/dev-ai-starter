#!/usr/bin/env bash
# Funções comuns dos hooks. Independente de stack.

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

# Carrega a configuração da stack, se existir.
if [ -f .claude/harness.env ]; then
  # shellcheck disable=SC1091
  . .claude/harness.env
fi

# Lê o caminho do arquivo (tool_input.file_path) do JSON recebido em stdin.
# Usa a primeira ferramenta disponível: jq, python3 ou node.
hook_file_path() {
  local input="$1"
  if command -v jq >/dev/null 2>&1; then
    jq -r '.tool_input.file_path // empty' <<<"$input" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import json,sys
try: print((json.load(sys.stdin).get("tool_input") or {}).get("file_path") or "")
except Exception: pass' <<<"$input"
  elif command -v node >/dev/null 2>&1; then
    node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{try{const j=JSON.parse(s);process.stdout.write((j.tool_input&&j.tool_input.file_path)||"")}catch{}})' <<<"$input"
  fi
}

# Caminho relativo à raiz do projeto.
rel_path() { local f="$1"; echo "${f#"$PWD"/}"; }

# Verdadeiro se o caminho casa com algum dos globs (separados por espaço).
matches_any() {
  local path="$1"; shift
  local g
  for g in $*; do
    # shellcheck disable=SC2053
    [[ "$path" == $g ]] && return 0
  done
  return 1
}

# Verdadeiro se o caminho indicado existe (vazio = considera que existe).
ready() { [ -z "$1" ] || [ -e "$1" ]; }
