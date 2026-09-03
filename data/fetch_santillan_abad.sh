#!/usr/bin/env bash
# fetch_santillan_abad.sh — Baja el paquete de reproducibilidad de Santillán y Abad (2025).
#
# Santillán, S. y Abad, C. L. (2025). "An Analysis of HPC and Edge Architectures in the
# Cloud". IC2E 2025, pp. 259-266. DOI 10.1109/IC2E65552.2025.00043
#
# El paquete es MIT (DiSEL: Distributed Systems @ ESPOL Research Lab), así que
# redistribuirlo sería legal — pero se baja en vez de copiarse, por el mismo criterio que
# se aplicó a Cloudscape: el corpus de otro grupo se cita y se referencia, no se
# republica. Se fija el commit para que el análisis sea reproducible aunque el
# repositorio de origen cambie.
set -euo pipefail

COMMIT="2e69b3a"
REPO="https://github.com/disel-espol/hpc-and-edge-cloud-architectures.git"
DEST="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/external/hpc-and-edge-cloud-architectures"

if [ -d "$DEST/.git" ]; then
  echo "Ya está en $DEST — actualizando al commit fijado."
  git -C "$DEST" fetch --quiet origin
else
  mkdir -p "$(dirname "$DEST")"
  echo "Clonando $REPO …"
  git clone --quiet "$REPO" "$DEST"
fi

git -C "$DEST" checkout --quiet "$COMMIT"
echo "✓ $DEST @ $COMMIT"
echo
echo "Los scripts de scripts/santillan_abad/ lo encuentran solos."
echo "Si lo tenés en otro lado:  export SANTILLAN_PKG=/ruta/a/.../Workshop_paper"
