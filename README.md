# Extracción automática de arquitecturas cloud desde video

Un agente multimodal de dos etapas que extrae grafos de arquitectura AWS desde los
videos de *This is My Architecture*, evaluado contra el dataset **Cloudscape**
(UW–Madison, USENIX FAST '25).

Este repositorio contiene el conjunto mínimo con el que un tercero puede **regenerar
cada cifra** del trabajo y comprobarla.

---

## El resultado, en una línea

**Servicios sí, topología no.** El sistema identifica los servicios de una arquitectura
casi tan bien como un anotador humano, y falla al reconstruir cómo se conectan.

| Métrica (protocolo estricto, n = 321) | Standard | Parsimonious |
|---|---:|---:|
| F1 de servicios | 86.78 % | 85.73 % |
| F1 de aristas | 59.65 % | 57.01 % |

---

## Tres hallazgos

### 1 · La diferencia entre los dos diseños de prompt es real en topología y no está establecida en servicios

Comparación pareada sobre los 321 videos que ambos pipelines procesaron:

| | Δ (Parsimonious − Standard) | IC 95 % | signos | Wilcoxon |
|---|---:|:---:|---:|---:|
| F1 de servicios | −1.05 | [−1.95, −0.15] | p = 0.049 | **p = 0.066** |
| F1 de aristas | −2.64 | [−4.15, −1.12] | p = 0.00026 | p = 0.00006 |

En servicios las dos pruebas no paramétricas divergen y hay 159 empates de 321, así que
la diferencia **no queda establecida**. En aristas coinciden y el intervalo no toca el
cero. La afirmación defendible es partida, no una paridad.

→ [`evidence/table1_parsimonious_vs_standard.md`](evidence/table1_parsimonious_vs_standard.md)

### 2 · Ninguna diferencia entre variantes de prompt es detectable

Once variantes de prompt sobre el mismo panel de 30 videos, 55 comparaciones pareadas.
**Los 55 tamaños de efecto son insignificantes**: Â₁₂ de Vargha-Delaney entre 0.452 y
0.553, con los 55 intervalos de confianza incluyendo el 0.5 y un ancho medio de 0.110.

Siguiendo a Arcuri y Briand, ese intervalo angosto alrededor de 0.5 es lo que separa
*no hay efecto* de *no hay potencia*: acota cuánto podría estar escondido y lo deja
cerca de cero. Sin corregir por comparaciones múltiples sobreviven 3 de 55; bajo
Holm-Bonferroni —una corrección que los propios Arcuri y Briand desaconsejan por
conservadora— no sobrevive ninguna. La conclusión no depende de esa elección.

El contraste vive en la misma tabla, con el mismo prompt, el mismo panel y la misma
prueba: el brazo de oráculo da **Â₁₂ = 0.861 [0.794, 0.927]**, un efecto grande.

De fondo está el piso de ruido: sobre réplicas nulas del panel de 30, la desviación de
la diferencia pareada por video es de **6.43 puntos** de Edge F1 —IC 95 % [4.73, 8.01]—,
lo que da un efecto mínimo detectable de **3.29 puntos** con IC **[2.42, 4.09]**
(α = 0.05, 1−β = 0.80), contra un rango total de 3.61 entre la mejor y la peor variante.

Dos precisiones sobre ese umbral, las dos a favor de la conclusión:

- **El rango de 3.61 cae a caballo del intervalo** (0.88× – 1.49× MDE), así que no debe
  citarse como si estuviera establecido por encima del umbral. Lo que sostiene RQ2 no es
  el MDE sino los tamaños de efecto: 55 de 55 intervalos de Â₁₂ contienen el 0.5.
- **El piso mide la segunda etapa, no el sistema completo.** Las réplicas nulas
  reutilizaron la salida de la primera etapa desde caché, así que la varianza perceptual
  es cero por construcción y 6.43 es una **cota inferior**. Un MDE mayor refuerza todos
  los resultados negativos de este trabajo y deja intacto el positivo.

→ [`results/piso_ruido_panel30.json`](results/piso_ruido_panel30.json) ·
[`notebooks/01_calibracion_ruido.ipynb`](notebooks/01_calibracion_ruido.ipynb) ·
[`notebooks/02_evidencia_ablacion.ipynb`](notebooks/02_evidencia_ablacion.ipynb)

### 3 · El cuello de botella no es la percepción — es la fuente

Tres brazos, mismo prompt (sha `ed1d85054d73`), mismo panel de 30, cambiando **solo** el
World Model que entra a la segunda etapa:

| brazo | Service F1 | Edge F1 | vs producción |
|---|---:|---:|---|
| Producción (4 réplicas) | 87.10 | 58.13 | — |
| **A · transcripción humana de la pizarra** | 87.82 | **60.40** | +2.27 = **0.69× MDE → ruido** |
| B · ground truth como entrada | 99.57 | 82.17 | +24.04 = **7.31× MDE → señal** |

Si el límite fuera que la primera etapa *lee mal* la pizarra, el brazo A —donde una
persona la transcribió a ciegas, sin audio y sin ver el ground truth— tendría que
acercarse al brazo B. **No se despega de producción.**

Y hay una medición directa que lo confirma sin pasar por la segunda etapa. Puntuando
esas 30 transcripciones humanas **contra el ground truth**:

| quién lee la pizarra | Service F1 | Edge F1 | aristas/arq. |
|---|---:|---:|---:|
| **una persona, solo la pizarra** | **87.36** | **57.60** | 8.63 |
| el pipeline completo | 87.10 | 58.13 | 9.03 |
| *ground truth* | 100 | 100 | 12.03 |

**La persona y la máquina fallan igual**, con medio punto de diferencia. Y la persona
**también subdibuja**: 8.63 aristas contra 12.03, un déficit de −3.40 por arquitectura,
prácticamente el mismo −3.38 del pipeline.

La conclusión es más fuerte que "falla la percepción": **la pizarra sola no contiene la
topología**, y el sistema ya está en el techo de lo que esa fuente permite. El ground
truth de Cloudscape se anotó viendo el video completo, con narración, y buena parte de
las aristas vive en ese canal verbal y no en el dibujo — algo que los propios autores
del dataset documentan al definir que *"cuando la descripción verbal no coincide con lo
que dibujaron, consideramos la descripción verbal como la referencia"*.

→ [`notebooks/06_rq3_oraculos.ipynb`](notebooks/06_rq3_oraculos.ipynb) ·
[`notebooks/15_techo_de_la_pizarra.ipynb`](notebooks/15_techo_de_la_pizarra.ipynb) ·
[`results/rq3_oraculos.json`](results/rq3_oraculos.json)

*Limitación declarada: el brazo A tiene una sola corrida contra 4 y 2 de los otros. La
afirmación es "no distinguible del ruido", que es más débil que "igual".*

---

## Ampliación de octubre de 2026

Siete experimentos más sobre el panel de 30, cada uno con su notebook en
[`notebooks/hipotesis/`](notebooks/hipotesis/). Ninguno gasta llamadas: leen las corridas
guardadas en `results/`.

| | Qué se midió | Resultado |
|---|---|---|
| H1 | Cambiar el modelo de la etapa 2 con la misma transcripción manual | Flash, Pro y Claude quedan entre 59,80 y 61,27 de F1 de aristas; Gemini 4 Argon, medido después, en 60,40 (`results/pro_vs_flash/argon_gemini-4-argon_stage1-manual/`) |
| H2 | Un modelo más fuerte con el ground truth como entrada | Claude iguala a Flash (~83); Pro cae a ~70 |
| H3 | Qué aristas pierde la etapa 2 con la respuesta delante | Retornos y pares repetidos; las aristas simples pasan |
| H4 | Quitar la pizarra y el audio con el ground truth como entrada | Flash no cambia; Pro sube 16 puntos |
| H5 | Por qué cae Pro, y su ruido entre corridas | Rehace el grafo desde la pizarra y el audio; se repite |
| H6 | Cuánto lee la etapa 1 con cada modelo, con y sin audio | Seis lecturas automáticas entre 50,6 y 53,3; la humana, 57,6 |
| H7 | Un prompt que declara autoritativas las conexiones recibidas (V9) | 100 con el ground truth como entrada y sin efecto en producción. Con V9 en producción, Pro, Claude y Argon quedan en 57,52, 56,18 y 59,19 (`results/prompt_v9/`, `results/claude_produccion_v9/`) |

Las corridas están en `results/pro_vs_flash/` (Gemini), `results/claude*/` (Claude),
`results/prompt_v9/`, `results/stage1_vs_manual/` y `results/permisivo_semana/`; los
prompts nuevos, en `prompts/` con su hash en `MANIFEST.json`. Los notebooks se ejecutan
con el ground truth bajado o apuntando `CLOUDSCAPE_GT` a una copia local:

```bash
CLOUDSCAPE_GT=data/cloudscape_gt python scripts/utils/ejecutar_notebooks.py notebooks/hipotesis/H*.ipynb
```

Las pizarras no se redistribuyen, así que las figuras de ejemplo muestran un aviso en su
lugar.

---

## Reproducir

**Toda cifra del artículo sale de los quince notebooks de `notebooks/`, y ninguno gasta
llamadas a la API**: leen los resultados ya guardados en `results/` y los grafos de
`data/`. Regenerar esos resultados sí requiere una clave, y no hace falta para verificar
nada.

```bash
python -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
bash data/fetch_cloudscape.sh     # el ground truth no se redistribuye (ver data/README.md)
jupyter lab notebooks/
```

Los notebooks se pueden correr en cualquier orden salvo uno: **el 01 antes que el 02**,
porque el 02 consume los umbrales que el 01 exporta. Esa separación es deliberada —el
piso de ruido se fija sin mirar las hipótesis que después se evalúan contra él—.

Varios traen **compuertas**: recalculan una cifra publicada desde los datos crudos y
fallan si no coincide. Si alguien regenera los grafos y cambian, el notebook se detiene
en vez de reportar números viejos.

| notebook | qué establece |
|---|---|
| `01_calibracion_ruido` | σ_d y el MDE — **la fuente del 6.43 / 3.29** |
| `02_evidencia_ablacion` | las 55 comparaciones y sus tamaños de efecto |
| `03_evaluacion_metricas` | cómo se puntúa: del JSON al grafo, y de ahí a F1 |
| `05_rq1_desempeno` | la asimetría servicios/topología sobre los 321 |
| `06_rq3_oraculos` | los tres brazos |
| `15_techo_de_la_pizarra` | el techo de la fuente, el IC de σ_d, qué etapa mide el piso |

Hay además tres scripts que regeneran artefactos concretos sin abrir un notebook:

```bash
python scripts/ablation/build_evidence_tables.py     # las dos tablas de evidence/
python scripts/ablation/evaluate_permissive_panel.py # protocolo permisivo vs estricto
```

> ⚠️ `scripts/ablation/measure_noise_floor.py` **está deprecado** y se conserva solo como
> registro. Usa pares del panel de 14 y produce `results/noise_floor.json` con σ_d = 8.76,
> que **no es la cifra del artículo**. El piso vigente es
> `results/piso_ruido_panel30.json`, que genera el notebook 01.

Para la actualización del análisis de Santillán y Abad hace falta su entorno con
versiones fijadas (`scripts/santillan_abad/requirements.txt`), porque su notebook está
escrito para APIs que las versiones nuevas de matplotlib y pandas ya quitaron. Fijarlas
permite correr su código **sin modificarlo**, que es lo que hace válida la reproducción.

---

## Actualización de resultados publicados

El análisis de **Santillán y Abad (IC2E 2025)** sobre arquitecturas HPC y edge cubre las
396 arquitecturas de Cloudscape, hasta 2023. Se volvió a correr su notebook —sin tocar
su lógica— sobre **457**, agregando las 61 que extrajo este pipeline.

Antes de actualizar nada se verificó que la corrida base reproduce el paper: su Tabla I
(280/101/11/4) y las medias de workflows de su Fig. 9 (4.0 / 3.3 / 4.5 / 3.1) salen
exactas, y los archivos que su notebook regenera coinciden 396/396 con los publicados.

**Sus cifras no cambian materialmente con 2024 adentro.** La prevalencia de
arquitecturas edge pasa de 25.5 % a 27.4 %, y entre los 33 videos de 2024 es del 27 %.

Conviene decirlo con precisión: los autores **no afirman ninguna tendencia temporal**.
Advierten en su §III-E que la variación anual de esta playlist *"puede ocurrir por azar
o por un esfuerzo humano explícito"* del equipo de AWS, y que al ser material
promocional *"no se hacen afirmaciones de representatividad"*. Lo que esta actualización
muestra es que sus prevalencias se mantienen estables al sumar un año — no que sobreviva
una tendencia que nunca postularon, y tampoco que exista adopción creciente de edge en
la industria.

→ [`notebooks/10_rq5_tarea_downstream.ipynb`](notebooks/10_rq5_tarea_downstream.ipynb) · [`notebooks/14_rq5_mecanismo_y_workflows.ipynb`](notebooks/14_rq5_mecanismo_y_workflows.ipynb)

---

## Limitaciones declaradas

- **Otros modelos, solo en el panel de 30.** Los resultados sobre las 321 arquitecturas
  son de Gemini 3.6 Flash. Gemini 3.1 Pro, Claude Opus 5.5 y Gemini 4 Argon se midieron
  sobre el panel, varias condiciones con una sola corrida, y a Claude no se le puede fijar
  la temperatura.
- **La consistencia del ground truth no está verificada.** No hay acuerdo
  inter-anotador (Fleiss's kappa) sobre Cloudscape, así que todo F1 se mide contra una
  referencia cuya consistencia interna se desconoce. No es una carencia sólo nuestra:
  Garcia et al. (ASE 2013) tampoco lo reportan sobre sus ocho arquitecturas de
  referencia, y admiten que *"no existe una única arquitectura correcta"*.
- **El techo no es la anotación humana perfecta: es lo que el presentador dijo.** Los
  autores de Cloudscape documentan en su §2.3 que la presencia mínima de EBS en el
  dataset se debe a que los ingenieros no lo mencionaban en los videos. **Un servicio
  que existe pero no se verbaliza no llega al ground truth**, así que ninguna métrica
  medida contra él puede superar ese límite — el nuestro tampoco.
- **La anotación del ground truth no es uniforme entre categorías de servicio.** El
  equipo de Cloudscape declara que su foco era el almacenamiento y que documentaron más
  información sobre esos servicios que sobre el resto. Cualquier análisis de error
  partido por categoría de servicio arrastra ese sesgo y tiene que declararlo.
- **El prompt de producción de Parsimonious se eligió mirando un solo video.** Con el
  único piso calibrado disponible —el del brazo Standard— el efecto mínimo detectable
  con n = 1 es de **9.7 puntos** de Service F1, contra un rango de 2.84 entre las once
  variantes. Esa decisión no fue medible, y no es reparable hacia atrás.
- **No hay piso de ruido calibrado para el brazo Parsimonious.** La única re-corrida
  disponible está separada por doce días y muestra un corrimiento de media de +3.61
  puntos de Edge F1, del tamaño del efecto que se busca medir: incluye deriva entre
  sesiones además de ruido, así que no se usa como umbral. Todas las comparaciones se
  expresan contra el piso de Standard.
- **La fase de selección de prompts, en los dos brazos, operó por debajo de su propio
  umbral de detección.** Los 2.64 puntos de diferencia en aristas son reales con 321
  videos e invisibles con 30 o menos. La comparación central de este trabajo es ella
  misma un caso del problema metodológico que reporta.
- **Pocas repeticiones por condición, y es una cota de costo.** Arcuri y Briand
  recomiendan del orden de 1000 corridas por condición, y GenProg reporta 100 por
  programa; acá hay entre 1 y 4. La diferencia no es de criterio: los dos precedentes
  justifican su número observando que una corrida sólo consume CPU, mientras que acá
  cada corrida son 30 llamadas a una API comercial con cuota de 20 por día en el tier
  gratuito. Reproducir el panel diez veces son 300 llamadas y varios días. De los 11
  prompts, sólo uno tiene réplicas.
- **El no-determinismo se midió por identidad byte a byte, que es un criterio duro.**
  A temperatura 0.0, 0 de 170 salidas repetidas fueron idénticas. Ese número no es
  comparable con los que reporta la literatura de *drift* sobre texto libre corto —donde
  las fracciones de salidas idénticas son mucho mayores—, porque una salida estructurada
  larga deja de ser idéntica con un solo token de diferencia. La cifra que sostiene los
  veredictos de este trabajo no es esa sino σ_d, la varianza a nivel de métrica.

---

## Procedencia del segundo brazo

El brazo **Parsimonious** lo desarrolló y evaluó otra integrante del proyecto en un
laboratorio propio.
Su bitácora completa —cada versión del prompt, con qué modelo se corrió, sobre qué
videos y con qué resultado— está en
[`data/provenance/parsimonious_prompt_history.md`](data/provenance/parsimonious_prompt_history.md).

Es la fuente de dos limitaciones que el trabajo declara:

- **El prompt de producción se eligió sobre un solo video.** El registro 18 (2026-07-31)
  documenta la evaluación del prompt v9 sobre `ww5fiygF6eg` y nada más. Ese mismo
  registro muestra que la selección se hizo con `gemini-3.5-flash` mientras que las
  corridas de producción usaron `gemini-3.6-flash`: el prompt se eligió sobre un modelo
  distinto del que lo ejecutó.
- **Los dos brazos no comparten panel.** El lote de 30 sobre el que se evaluó
  Parsimonious comparte apenas **9 arquitecturas** con el panel de 30 del brazo
  Standard, así que ninguna métrica de dispersión es comparable entre brazos. Por eso
  este repositorio publica un único piso de ruido, el de Standard.


---

## Estructura

```
notebooks/  los quince notebooks que producen cada cifra del artículo,
            y en hipotesis/ los siete de la ampliación de octubre de 2026
data/       grafos generados, world models transcritos a mano y leídos por cada
            modelo (stage1_world_models/), y cómo bajar el GT
prompts/    los prompts de las dos etapas, con SHA-256 de cada uno
results/    corridas de evaluación, ablación, piso de ruido
scripts/    evaluación, ablación, y la actualización de Santillán y Abad
evidence/   las tablas del artículo, regenerables desde results/
```

## Créditos

- **Ground truth**: dataset Cloudscape, UW–Madison (USENIX FAST '25). No redistribuido.
- **Análisis HPC/edge**: Santillán y Abad, IC2E 2025. Paquete de reproducibilidad MIT.
- **Pipeline Parsimonious** (`data/graphs_parsimonious/`): ver `PROVENANCE.md`.
