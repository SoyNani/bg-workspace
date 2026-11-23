#!/usr/bin/env bash
# Prepara el workspace en una máquina: comprueba herramientas y clona los repos de celulas.conf en repos/{celula}/{nombre}.
# Se puede repetir: lo que ya está, lo salta. macOS, Linux y Windows (Git Bash).
# Uso: bin/instalar.sh
set -uo pipefail
W="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$W/celulas.conf"

titulo() { printf '\n\033[1m== %s ==\033[0m\n' "$1"; }
ok()     { printf '  ✓ %s\n' "$1"; }
aviso()  { printf '  ! %s\n' "$1"; }

titulo "Herramientas"
command -v git >/dev/null || { printf '  ✗ falta git\n'; exit 1; }
ok "$(git --version)"
command -v claude >/dev/null && ok "claude $(claude --version 2>/dev/null | head -1)" || aviso "falta Claude Code: npm install -g @anthropic-ai/claude-code"
case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) git config --global core.autocrlf false; git config --global core.longpaths true; ok "git en Windows: autocrlf=false, longpaths=true" ;;
esac

titulo "Repos por célula (en repos/, ignorados por este repo)"
[[ -f "$CONF" ]] || { aviso "no existe celulas.conf"; exit 1; }
TOTAL=0; FALLARON=()
while IFS='|' read -r celula nombre url || [[ -n "$celula" ]]; do
  celula="${celula//[[:space:]]/}"; nombre="${nombre//[[:space:]]/}"; url="${url//[[:space:]]/}"
  [[ -z "$celula" || "$celula" == \#* ]] && continue
  TOTAL=$((TOTAL + 1)); repo="$celula/$nombre"
  if [[ -z "$nombre" || -z "$url" ]]; then aviso "línea incompleta: $repo"; FALLARON+=("$repo"); continue; fi
  mkdir -p "$W/repos/$celula"
  if [[ -d "$W/repos/$repo/.git" ]]; then ok "$repo ya está"
  elif git clone -q "$url" "$W/repos/$repo"; then ok "$repo clonado"
  else aviso "$repo no se pudo clonar ($url)"; FALLARON+=("$repo"); fi
done < "$CONF"
(( TOTAL )) || aviso "celulas.conf no tiene repos todavía"

if (( ${#FALLARON[@]} )); then
  titulo "Repos que no se clonaron (${#FALLARON[@]})"
  printf '  %s\n' "${FALLARON[@]}"
  echo "  Corrige el acceso o la url y vuelve a correr bin/instalar.sh."
  exit 1
fi
printf '\nSiguiente: abre `claude` en %s y sigue docs/metodologia/TALLER.md.\n' "$W"
