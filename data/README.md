# Datos

## `cloudscape_gt/` — vacío a propósito

El ground truth es el **dataset Cloudscape** de la Universidad de Wisconsin–Madison:
396 arquitecturas de AWS anotadas a mano a partir de videos de la lista *This is My
Architecture* publicados entre marzo de 2019 y diciembre de 2023.

**No se redistribuye acá.** El repositorio original no declara ningún archivo de
licencia, y sin una licencia explícita no corresponde republicar el dataset de otro
grupo. Se baja con:

```bash
bash data/fetch_cloudscape.sh
```

Eso clona `github.com/WiscADSL/Cloudscape` y deja los graphml en `data/cloudscape_gt/`,
que es donde los buscan todos los scripts.

Cita del dataset:

> S. Satija, C. Ye, R. Kosgi, A. Jain, R. Kankaria, Y. Chen, A. Arpaci-Dusseau,
> R. Arpaci-Dusseau y K. Srinivasan. *Cloudscape: A Study of Storage Services in
> Modern Cloud Architectures*. USENIX FAST '25, pp. 103–121.

## `graphs/` — 446 grafos, pipeline Standard

Salida del pipeline de dos etapas sobre los videos de *This is My Architecture*. De
estos, **396 tienen contraparte en Cloudscape** (son los que permiten medir) y **61 no
existen en el dataset original** — 33 de ellos de 2024, que es el período que Cloudscape
no cubre.

Cada `.graphml` sigue el esquema de Cloudscape: nodos con `service`, `name` y `notes`;
aristas con `flow_id`, `seq` y `type`.

## `graphs_parsimonious/` — 421 grafos, pipeline Parsimonious

Segundo brazo del experimento, con un diseño de prompt deliberadamente distinto.
Ver `PROVENANCE.md` en esa carpeta.

## `manual_world_models/` — lecturas humanas de la pizarra

Transcripciones hechas a mano de lo que se ve en la pizarra de cada video, **sin usar
la transcripción del audio**. Formato: `entities` + `visual_connections`.

Sirven para dos mediciones que ningún otro artefacto permite:

1. Cuánto de Cloudscape está **efectivamente dibujado** en la pizarra. Lo que sólo se
   dice en el audio no es recuperable por visión, y marca un techo real para cualquier
   sistema que trabaje sobre la imagen.
2. Qué rinde Stage 2 con una lectura visual perfecta, separando el error de la etapa de
   visión del error de la etapa de traducción.

## Lo que no está

- **Videos y transcripciones** (`data/raw` en el repositorio de trabajo): 36 GB de
  material de AWS. No se redistribuye.
- **Frames de pizarra**: ~420 MB de imágenes extraídas de esos videos.
