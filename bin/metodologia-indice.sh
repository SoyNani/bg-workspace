#!/bin/bash
# Genera los índices de búsqueda (derivados, no se editan a mano):
#   docs/requirements/INDICE.md   — una línea por REQ: ID | título | estado | fecha
# Sirve al bloque del roadmap y a la pregunta de linaje de /iniciar.
set -uo pipefail
B="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
# bin/ puede estar en la raíz del workspace o dentro de docs/
if [[ -d "$B/../docs" ]]; then W="$(cd "$B/.." && pwd)"; else W="$(cd "$B/../.." && pwd)"; fi
D="$W/docs"
{
  echo "# Índice de requerimientos (generado por bin/metodologia-indice.sh · $(date +%Y-%m-%d))"
  echo
  echo "Buscar aquí antes de crear un REQ: \`grep -i 'palabra' docs/requirements/INDICE.md\`. No editar a mano."
  echo
  echo "| ID | Título | Estado | Fecha |"
  echo "|---|---|---|---|"
  for f in "$D"/requirements/*/spec.md "$D"/proyectos/*/requirements/*/spec.md; do
    [ -f "$f" ] || continue
    id="$(basename "$(dirname "$f")")"
    t="$(grep -m1 '^# ' "$f" | cut -c3- | sed -E "s/^(Especificación )?$id[: —-]*//; s/\|/·/g" | cut -c1-110)"
    e="$(grep -m1 -i -E '^> ?\*{0,2}Estado:?\*{0,2}' "$f" | sed -E 's/^> ?\*{0,2}Estado:?\*{0,2} ?//; s/\|/·/g' | cut -c1-60)"
    d="$(grep -m1 -o -E '20[0-9]{2}-[0-9]{2}-[0-9]{2}' "$f")"
    echo "| $id | $t | ${e:-—} | ${d:-—} |"
  done
} > "$D/requirements/INDICE.md"
echo "INDICE.md: $(( $(grep -c "^| " "$D/requirements/INDICE.md") - 1 )) REQs"
