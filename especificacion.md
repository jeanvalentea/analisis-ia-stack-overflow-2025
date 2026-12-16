# Especificación del proyecto

## Objetivo y pregunta

Describir cómo se relacionan el uso de herramientas de inteligencia artificial y la confianza en sus resultados con el rol y la experiencia profesional reportados por quienes respondieron la Stack Overflow Developer Survey 2025.

**Pregunta:** ¿Cómo se relacionan el uso de herramientas de IA y la confianza en sus resultados con el rol y los años de experiencia profesional de las personas encuestadas en 2025?

## Justificación

El uso de IA puede variar según el trabajo desempeñado y la trayectoria profesional. Comparar esas respuestas ayuda a describir diferencias en prácticas de desarrollo y a formular preguntas para estudios posteriores. El proyecto está dirigido a estudiantes, docentes y personas interesadas en desarrollo de software. No se evaluará ni perfilará a individuos.

## Variables principales

| Variable | Papel | Interpretación |
| --- | --- | --- |
| AISelect | Uso de herramientas de IA | Respuesta de frecuencia o intención en el proceso de desarrollo; se mantienen sus cinco categorías originales. |
| AIAcc | Confianza | Confianza en la precisión de los resultados; se presentan los cinco niveles y se agrupan dos niveles positivos solo para el mapa de calor. |
| DevType | Rol profesional | Rol actual o el que tuvo por más tiempo en el último año. |
| WorkExp | Experiencia profesional | Años de experiencia laboral, agrupados en cinco intervalos. |
| ResponseId | Control | Revisión de unicidad y trazabilidad si se expanden roles; no entra como variable predictora. |

## Etapas del análisis

1. Leer el CSV de respuestas y el esquema oficial. Confirmar dimensiones, nombres, tipos y significados de las preguntas.
2. Registrar faltantes y duplicados exactos; eliminar solo copias idénticas y contar filas antes y después. Comprobar que ResponseId no esté repetido.
3. Conservar valores faltantes. Mantener la base completa y calcular cada resumen con las respuestas observadas de sus variables.
4. Revisar los separadores de DevType. Si hay roles múltiples, expandirlos conservando ResponseId y explicar el solapamiento entre grupos.
5. Crear bandas de experiencia 1–2, 3–5, 6–10, 11–20 y 21 o más años. Los faltantes o menores que un año no entran en estas comparaciones.
6. Calcular frecuencias, porcentajes y bases n; suprimir los cortes que no alcanzan 30 respuestas.
7. Exportar tablas y cuatro PNG desde el script R. Actualizar docs/index.html como archivo estático aparte a partir de esas salidas.

## Gráficos

| Figura | Variables | Qué muestra |
| --- | --- | --- |
| Uso según experiencia | AISelect, WorkExp | Barras apiladas al 100% con las cinco opciones originales de frecuencia/intención por banda. |
| Uso por rol y experiencia | AISelect, DevType, WorkExp | Barras apiladas facetadas. Solo roles con al menos 200 respuestas y cruces con al menos 30 respuestas en cada categoría de AISelect. |
| Confianza según experiencia | AIAcc, WorkExp | Barras apiladas al 100% con los cinco niveles originales, por banda. |
| Confianza por rol y experiencia | AIAcc, DevType, WorkExp | Mapa de calor con la proporción Somewhat/Highly trust para los 15 roles más frecuentes; celdas pequeñas se suprimen. |

Los grupos se forman entre respuestas observadas; no se reemplaza un faltante con “no” ni con una categoría de confianza. Las bases por banda se guardan en outputs/bases_por_experiencia.csv. Las tablas de cruces por rol incluyen la base de cada grupo.

## Resultados ejecutados

La copia del CSV tiene **49.123 filas × 170 columnas** y el esquema tiene **139 filas × 6 columnas**. No hubo duplicados exactos ni ResponseId repetidos. Tras la regla de deduplicación quedaron **49.123 filas**. El conteo original de valores faltantes fue **4.381.271** y el cruce completo de las cuatro variables principales tiene **30.715** personas.

En la escala de uso, el porcentaje que seleccionó uso diario va de **52,74% en 1–2 años a 39,66% en 21 o más años**. La respuesta “No, and I don't plan to” va de **14,63% a 20,12%** entre esos mismos intervalos. En confianza, “Somewhat trust” va de **30,82–31,13%** en los primeros dos grupos a **27,75%** en 21 o más. El mapa de calor muestra variación por rol y experiencia solo para celdas que pasan las reglas de publicación. Estos patrones son descriptivos, no causales.

## Modelo supervisado futuro

Como extensión se podría clasificar AIAcc, manteniendo sus cinco niveles o agrupándolos con una justificación previa. Predictores posibles son AISelect, WorkExp y DevType. Antes se analizarían faltantes y desbalance, se codificarían roles y se dividirían las observaciones por ResponseId antes de expandirlos. Se evaluarían macro-F1, exactitud balanceada y matriz de confusión frente a una referencia simple. El modelo no forma parte del trabajo inicial y no se usa para hacer afirmaciones causales.

## Limitaciones y ética

- Encuesta voluntaria con posible autoselección; no es una muestra aleatoria de desarrolladores.
- Respuestas autoinformadas y transversales; asociaciones no prueban causalidad.
- Los faltantes pueden ser sistemáticos. WorkExp vacío puede representar cero años según el formulario o una omisión.
- Los roles pueden solaparse si se separan respuestas múltiples.
- Solo se publican agregados; las celdas pequeñas se suprimen y no se publican respuestas textuales.
- No se redistribuye el CSV: la licencia de la copia Kaggle no quedó confirmada. Stack Overflow indica ODbL 1.0 y DbCL 1.0 para contenidos individuales.

## Entregables

- Script analítico: exploracion_proyecto_IA.R.
- Tablas: outputs/.
- Figuras: docs/assets/.
- Informe HTML independiente: docs/index.html.
- README e instrucciones de reproducibilidad.
