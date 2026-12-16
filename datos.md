# Datos, esquema y limpieza

## Archivos de origen

- survey_results_public.csv: respuestas de la Stack Overflow Developer Survey 2025. El análisis local confirmó **49.123 filas y 170 columnas**.
- survey_results_schema.csv: diccionario del cuestionario con **139 filas y 6 columnas**.

Los archivos originales se mantienen sin modificar y no se publican en este repositorio. El script los busca dentro de data/raw/; también acepta el CSV de respuestas en la raíz.

## Variables principales según el esquema

| Variable | Tipo leído por R | Faltantes | Porcentaje | Significado |
| --- | --- | ---: | ---: | --- |
| WorkExp | integer | 6.279 | 12,78% | Años de experiencia profesional; la encuesta pide dejar el valor cero en blanco. |
| AISelect | character | 15.437 | 31,43% | Si se usan herramientas de IA en el proceso de desarrollo y con qué frecuencia o intención. |
| AIAcc | character | 15.859 | 32,28% | Confianza en la precisión de los resultados de herramientas de IA. |
| DevType | character | 5.487 | 11,17% | Rol actual o el desempeñado durante más tiempo en el último año. |

El script lee el esquema, verifica qname y question, confirma que las cuatro variables estén descritas y exporta sus preguntas a outputs/diccionario_variables_clave.csv. ResponseId se usa como identificador técnico; no es un predictor del análisis.

## Faltantes y duplicados

El conteo del archivo original es **4.381.271 celdas faltantes**. Los valores faltantes se conservan y no se imputan. Las celdas con menos de 30 casos se ocultan en la tabla pública de faltantes por variable.

Se detectaron **0 filas duplicadas exactas** y **0 ResponseId repetidos**. El script elimina únicamente filas idénticas completas y registra el antes/después:

| Momento | Filas |
| --- | ---: |
| Antes de quitar duplicados exactos | 49.123 |
| Después | 49.123 |

Las cuatro variables principales tienen 30.715 casos completos. Este cruce es descriptivo; el análisis no elimina el resto de la base.

Los análisis por experiencia requieren WorkExp mayor o igual a 1 y una respuesta observada en AISelect o AIAcc según el gráfico. Los valores ausentes o menores que un año no se asignan a una banda. Los faltantes de AISelect y AIAcc también quedan fuera únicamente del gráfico que necesita esa respuesta.

## Respuestas múltiples por rol

El código busca punto y coma en DevType. En esta copia hay **0 respuestas** con varios roles. Si una versión futura separa roles con punto y coma, el script los expande en filas por rol conservando ResponseId. En tal caso una persona podría contarse en más de un grupo de rol; los grupos no serían mutuamente excluyentes.

## Bandas, categorías y bases

WorkExp se resume en cinco bandas: 1–2, 3–5, 6–10, 11–20 y 21 o más años. AISelect conserva sus cinco respuestas de frecuencia o intención. AIAcc conserva los cinco niveles originales de confianza.

| Experiencia | Base AISelect | Base AIAcc |
| --- | ---: | ---: |
| 1–2 años | 3.083 | 3.024 |
| 3–5 años | 4.938 | 4.861 |
| 6–10 años | 6.876 | 6.797 |
| 11–20 años | 8.982 | 8.909 |
| 21 o más años | 7.211 | 7.158 |

En el mapa de calor, “confianza” agrupa Somewhat trust y Highly trust. El complemento incluye la respuesta neutral y las dos opciones de desconfianza. Se exige n≥30 en la celda y al menos 30 respuestas en cada lado de la comparación.

## Salidas reproducibles

El script R exporta solo agregados:

- calidad_resumen.csv: filas, columnas originales y derivadas, celdas faltantes, duplicados y casos completos.
- faltantes_por_variable.csv y faltantes_variables_principales.csv: faltantes; cantidades menores que 30 suprimidas en el primero.
- tipos_variables.csv, tipos_variables_principales.csv y diccionario_variables_clave.csv.
- bases_por_experiencia.csv, uso_por_experiencia.csv y confianza_por_experiencia.csv.
- uso_por_rol_experiencia.csv, confianza_por_rol_experiencia.csv y recuento_roles.csv.
- Cuatro gráficos PNG en docs/assets/.

Las celdas con conteos menores que 30 no se publican. No se exportan respuestas individuales ni texto libre.

## Licencia y privacidad

No redistribuir el CSV de respuestas. Stack Overflow indica ODbL 1.0 para los datos y DbCL 1.0 para contenidos individuales. No se confirmó la licencia declarada para la copia específica de Kaggle; consulta sus términos antes de redistribuirla. La página del proyecto presenta únicamente resultados agregados y cita la fuente original.
