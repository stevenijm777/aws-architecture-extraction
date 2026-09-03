#!/usr/bin/env bash
# Baja el ground truth de Cloudscape.
#
# El dataset es de la Universidad de Wisconsin-Madison y su repositorio no declara
# licencia, así que no se redistribuye en este repositorio: se obtiene de la fuente.
# Ver data/README.md.
set -euo pipefail

DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/cloudscape_gt"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Clonando Cloudscape…"
git clone --depth 1 https://github.com/WiscADSL/Cloudscape.git "$TMP/Cloudscape"

mkdir -p "$DEST"
cp "$TMP/Cloudscape/data/graphs/"*.graphml "$DEST/"
# el catálogo de servicios lo necesitan el evaluador y la clasificación HPC/edge
cp "$TMP/Cloudscape/data/graphs/services.csv" "$DEST/" 2>/dev/null \
  || cp "$TMP/Cloudscape/data/services.csv" "$DEST/" 2>/dev/null \
  || echo "  ! no encontré services.csv — revisá la estructura del repositorio original"

N=$(find "$DEST" -name '*.graphml' | wc -l)
echo "✓ $N arquitecturas en data/cloudscape_gt/"
[ "$N" -eq 396 ] || echo "  ! se esperaban 396; el dataset puede haber cambiado de versión"
