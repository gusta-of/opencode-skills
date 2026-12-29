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

echo "Instalado para OpenCode $versao em $destino. Reinicie o OpenCode."
