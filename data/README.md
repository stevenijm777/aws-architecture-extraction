# Data Directory (`data/`)

Este directorio contiene los grafos de arquitecturas AWS extraídos y las carpetas para la evaluación del pipeline.

## Estructura de Datos

```
data/
├── graphs/                  # 431 archivos GraphML — Grafos extraídos (pipeline completo)
├── graphs_parsimonious/     # 406 archivos GraphML — Grafos extraídos (versión parsimoniosa)
└── cloudscape_gt/           # Ground truth en formato Cloudscape (vacío por defecto, generado por scripts)
```

## Descripción de los Grafos Extraídos

- **`graphs/`**: Contiene 431 grafos en formato `.graphml` derivados de la segmentación y reconocimiento de servicios e interconexiones en diagramas de arquitectura de AWS en video/imágenes.
- **`graphs_parsimonious/`**: Contiene 406 grafos `.graphml` que aplican el filtro de parsimonia para consolidar componentes redundantes o transitorios.
- **`cloudscape_gt/`**: Directorio preparado para almacenar las anotaciones de Ground Truth (GT) para la validación y cálculo de métricas (GED, precisión, recall).

## Obtención de Datos Adicionales / Pesados

Los archivos pesados (marcos de video `frames/`, imágenes crudas `raw/`, audios `audio/` y trackers intermedios) no se incluyen en el repositorio para mantener el tamaño ligero. 

Para obtener los datasets completos o reproducir la extracción desde cero:
1. Contactar al equipo mantenedor del proyecto para solicitar el paquete de datos raw/frames.
2. Ejecutar los scripts de procesamiento en el entorno configurado para regenerar las instancias de `cloudscape_gt` y procesamientos intermedios.
