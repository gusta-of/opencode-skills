#!/usr/bin/env bash
set -euo pipefail

raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
destino="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
manifesto="$destino/.opencode-skills-manifesto"
copia="$destino/backup-opencode-skills/$(date +%Y%m%d-%H%M%S)-$$"

versao="${1:-}"
if [ -z "$versao" ]; then
  numero="$(opencode --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -n1 || true)"
  case "$numero" in
    1.*) versao=v1 ;;
    2.*) versao=v2 ;;
    *) echo "Não detetei a versão do OpenCode. Use: bash instalar.sh v1|v2" >&2; exit 1 ;;
  esac
fi
case "$versao" in v1|v2) ;; *) echo "Versão inválida: $versao" >&2; exit 1 ;; esac

mkdir -p "$destino/skills" "$destino/agents"

if [ -f "$manifesto" ]; then
  while read -r item; do
    case "$item" in
      *..*) ;;
      skills/?*|agents/?*) rm -rf "${destino:?}/$item" ;;
    esac
  done < "$manifesto"
fi
: > "$manifesto"

instalar() {
  local origem="$1" item="$2"
  if [ -e "$destino/$item" ]; then
    mkdir -p "$copia/$(dirname "$item")"
    mv "$destino/$item" "$copia/$item"
    echo "Cópia de segurança: $copia/$item"
  fi
  cp -R "$origem" "$destino/$item"
  echo "$item" >> "$manifesto"
}

for pasta in "$raiz"/skills/*/ "$raiz"/externas/skills/*/; do
  [ -f "$pasta/SKILL.md" ] || continue
  instalar "${pasta%/}" "skills/$(basename "$pasta")"
done

for ficheiro in "$raiz/agents/$versao"/*.md; do
  instalar "$ficheiro" "agents/$(basename "$ficheiro")"
done

descrever() {
  local ficheiro="$1" palavras="$2" novo
  novo="$(mktemp)"
  awk -v texto="description: \"Ativar SOMENTE quando o pedido contiver um destes gatilhos: $palavras. Sem gatilho, não usar.\"" '
    /^---/ { bloco++ }
    bloco == 1 && /^description:/ { print texto; next }
    { print }
  ' "$ficheiro" > "$novo"
  cat "$novo" > "$ficheiro"
  rm -f "$novo"
}

while IFS='|' read -r item palavras; do
  case "$item" in
    skills/*) alvo="$destino/$item/SKILL.md" ;;
    agents/*) alvo="$destino/$item.md" ;;
    *) continue ;;
  esac
  if [ -f "$alvo" ]; then descrever "$alvo" "$palavras"; fi
done < "$raiz/gatilhos.txt"

regras="$destino/AGENTS.md"
if [ -f "$regras" ]; then
  mkdir -p "$copia"
  cp "$regras" "$copia/AGENTS.md"
fi
temporario="$(mktemp)"
if [ -f "$regras" ]; then
  sed '/<!-- opencode-skills:begin -->/,/<!-- opencode-skills:end -->/d' "$regras" > "$temporario"
fi
{
  cat "$temporario"
  echo '<!-- opencode-skills:begin -->'
  cat "$raiz/regras.md"
  echo '<!-- opencode-skills:end -->'
} > "$regras"
rm -f "$temporario"

echo "Instalado para OpenCode $versao em $destino. Reinicie o OpenCode."
