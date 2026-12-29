#!/usr/bin/env bash
set -euo pipefail

raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/skills" "$tmp/licencas"
: > "$tmp/ORIGEM.txt"

while read -r url caminho; do
  [ -n "$url" ] || continue
  dono="$(basename "$(dirname "$url")")"
  clone="$tmp/clones/$dono"
  if [ ! -d "$clone" ]; then
    git clone --quiet --depth 1 "$url" "$clone" </dev/null
    mkdir -p "$tmp/licencas/$dono"
    cp "$clone"/LICENSE* "$tmp/licencas/$dono/"
  fi
  [ -f "$clone/$caminho/SKILL.md" ] || { echo "Skill em falta: $url $caminho" >&2; exit 1; }
  cp -R "$clone/$caminho" "$tmp/skills/"
  echo "$(basename "$caminho") $url $(git -C "$clone" rev-parse HEAD)" >> "$tmp/ORIGEM.txt"
done < "$raiz/externas.txt"

rm -rf "$raiz/externas"
mkdir -p "$raiz/externas"
cp -R "$tmp/skills" "$tmp/licencas" "$tmp/ORIGEM.txt" "$raiz/externas/"
echo "Skills externas atualizadas. Reveja com 'git diff' antes de fazer commit."
