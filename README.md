# Uso de herramientas de IA y confianza en sus resultados

Análisis descriptivo de la Stack Overflow Developer Survey 2025, realizado en R.

**Pregunta:** ¿Cómo se relacionan el uso de herramientas de IA y la confianza en sus resultados con el rol y los años de experiencia profesional de las personas encuestadas en 2025?

El análisis trabaja con una fila por respuesta, conserva los faltantes y publica tablas agregadas y gráficos. Describe asociaciones; no estima efectos causales ni representa necesariamente a todas las personas desarrolladoras.

## Resultados descriptivos

La copia local del CSV contiene **49.123 filas y 170 columnas**. El esquema oficial contiene **139 filas y 6 columnas**. Se confirmaron las variables del análisis: AISelect, AIAcc, DevType y WorkExp. No hubo filas exactas duplicadas ni ResponseId repetidos: quedaron **49.123 filas** tras la regla de deduplicación. Se contaron **4.381.271 celdas faltantes** en el archivo original y **30.715 respuestas** completas en las cuatro variables principales. Los faltantes se conservaron.

- Entre quienes reportaron experiencia y AISelect, el uso diario fue 52,74% para 1–2 años, 52,35% para 3–5, 50,83% para 6–10, 47,83% para 11–20 y 39,66% para 21 o más años.
- La opción “No, and I don't plan to” pasó de 14,63% en 1–2 años a 20,12% en 21 o más.
- En AIAcc, “Somewhat trust” fue 30,82% para 1–2 años, 31,13% para 3–5, 29,98% para 6–10, 29,92% para 11–20 y 27,75% para 21 o más. “Highly trust” se mantuvo entre 2,58% y 3,46%.
- En el mapa de calor por rol y experiencia, las celdas publicables observadas van de 18,9% a 54,3%. El gráfico muestra sus bases y oculta los cortes que no cumplen el umbral de publicación.

Los porcentajes son composiciones dentro de cada grupo que respondió las preguntas involucradas. No deben interpretarse como efectos de la experiencia o del rol.

## Gráficos e informe

El informe estático con las cuatro figuras está en [docs/index.html](docs/index.html). Las imágenes se guardan en docs/assets y las tablas agregadas, con sus bases, en outputs. El HTML es un archivo separado: el script R **no lo genera**. Si se actualizan las tablas o los gráficos, se actualiza también docs/index.html para mantener ambos entregables alineados.

## Datos

No se incluye el CSV de respuestas en el repositorio. Descárgalo desde [Kaggle: Stack Overflow Annual Developer Survey 2025](https://www.kaggle.com/datasets/edoardogalli/stack-overflow-annual-developer-survey-2025) o desde la [página oficial de la encuesta 2025](https://survey.stackoverflow.co/2025/). Descarga el esquema desde el [archivo 2025 de StackExchange Survey](https://github.com/StackExchange/Survey/tree/main/packages/archive/2025).

Coloca los archivos en data/raw/ con estos nombres:

    data/raw/survey_results_public.csv
    data/raw/survey_results_schema.csv

El script también acepta el CSV de respuestas en la raíz del proyecto. No subas el archivo de respuestas ni otros microdatos a GitHub.

## Reproducir el análisis

Se requiere R 4.1 o posterior y los paquetes dplyr, ggplot2, tidyr y stringr. En RStudio:

1. Abre como carpeta de trabajo la raíz del proyecto.
2. Si faltan los paquetes, instala una sola vez:

       install.packages(c("dplyr", "ggplot2", "tidyr", "stringr"))

3. Abre exploracion_proyecto_IA.R y ejecuta **Source**. El script busca los CSV en data/raw/ y en la raíz; si no encuentra el CSV de respuestas, abre el selector de archivos.
4. Revisa las tablas en outputs/ y las cuatro imágenes PNG en docs/assets/.

La página HTML permanece independiente del script. Los archivos de trabajo de RStudio y los microdatos se excluyen del control de versiones.

## Variables principales

| Variable | Significado |
| --- | --- |
| AISelect | Si la persona usa herramientas de IA en su proceso de desarrollo y con qué frecuencia o intención. Se mantienen las cinco respuestas originales. |
| AIAcc | Confianza en la precisión de los resultados de herramientas de IA. Se conservan los cinco niveles para la comparación por experiencia. |
| DevType | Rol actual o el que ocupó durante más tiempo en el último año. |
| WorkExp | Años de experiencia profesional. La pregunta indica que cero años se deje en blanco. |
| ResponseId | Identificador para revisar duplicados y conservar el vínculo si se separan roles múltiples. No se usa como predictor. |

## Modelo futuro

El primer análisis es descriptivo. En una ampliación se podría clasificar AIAcc con un modelo supervisado. El resultado podría mantener los cinco niveles de confianza; predictores candidatos serían AISelect, WorkExp y DevType. Antes habría que decidir cómo tratar los faltantes, revisar el desbalance de clases y codificar los roles múltiples sin que una misma persona quede en entrenamiento y validación. Se evaluarían macro-F1, exactitud balanceada y matriz de confusión frente a una referencia simple. El modelo no está implementado y no permitiría inferir causalidad.

## Limitaciones, ética y licencia

La encuesta es voluntaria y puede tener autoselección. Las respuestas son autoinformadas y transversales. Los resultados describen a quienes respondieron cada pregunta y no se generalizan automáticamente a toda la comunidad desarrolladora. WorkExp faltante o menor que un año no se asigna a una banda; no se puede distinguir el cero de la no respuesta porque el formulario pide dejar el cero en blanco.

El script no exporta respuestas individuales ni texto libre. Las tablas pequeñas se suprimen con un mínimo de 30 respuestas; para la proporción de confianza del mapa de calor se requieren además al menos 30 respuestas en cada lado de la comparación. Los roles pueden solaparse si la fuente incluye varios por persona.

Stack Overflow indica ODbL 1.0 para los datos y DbCL 1.0 para contenidos individuales. La licencia declarada para la copia específica de Kaggle no quedó confirmada; por eso no se redistribuyen los microdatos. Revisa los términos vigentes antes de compartir una copia descargada.

## Documentación del proyecto

- [Informe HTML estático](docs/index.html)
- [Datos, esquema y limpieza](datos.md)
- [Especificación del proyecto](especificacion.md)
- [Guía para explicar el código](guia_exposicion.md)
- [Script de análisis en R](exploracion_proyecto_IA.R)
