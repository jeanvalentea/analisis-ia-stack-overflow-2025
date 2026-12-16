# Guía para exponer el análisis en R

Esta guía explica el archivo exploracion_proyecto_IA.R con palabras sencillas. El script analiza los datos, exporta tablas agregadas e imágenes; **no crea ni contiene el HTML**. La página docs/index.html es otro archivo estático que resume esas salidas.

## 1. Pregunta del proyecto

La pregunta compara respuestas sobre uso de IA y confianza en sus resultados con el rol profesional y la experiencia. Las variables centrales son:

- AISelect: uso o frecuencia de uso de herramientas de IA.
- AIAcc: confianza en la precisión de los resultados de IA.
- DevType: rol profesional.
- WorkExp: años de experiencia laboral.

El proyecto describe asociaciones entre respuestas. No prueba que el rol o la experiencia causen el uso o la confianza.

## 2. Carga y verificación del origen

El script busca survey_results_public.csv en data/raw/ y luego en la raíz del proyecto. Si no lo encuentra, abre el selector de archivos. También busca survey_results_schema.csv en data/raw/ o en la raíz.

El esquema tiene seis columnas. El código verifica que encuentre qname y question, y que las cuatro variables de la pregunta estén descritas. Así se revisan los nombres de las variables y el texto de las preguntas antes de resumirlas.

La exploración registra dimensiones y tipos sin mostrar respuestas individuales ni texto libre en la consola. La copia tiene 49.123 filas y 170 columnas; la tabla de trabajo agrega una variable derivada de banda de experiencia y queda con 171 columnas.

## 3. Faltantes, duplicados y tamaño

Las celdas vacías y los textos NA se leen como valores faltantes. El script cuenta los faltantes de las 170 columnas originales y de las variables centrales. Los conserva: no cambia una respuesta vacía a “no usa” ni la convierte en desconfianza.

Se consideran duplicados exactos dos filas idénticas en todas sus columnas. El script elimina solo esas copias y cuenta las filas antes y después. En la copia analizada no hubo duplicados exactos ni ResponseId repetidos; el total fue 49.123 antes y 49.123 después.

La cantidad de casos completos en AISelect, AIAcc, DevType y WorkExp es 30.715. Ese cruce se informa como diagnóstico; no se descartan todas las demás respuestas. Cada gráfico usa las respuestas observadas de las variables que necesita.

## 4. Experiencia y respuestas múltiples

WorkExp se agrupa en cinco bandas: 1–2, 3–5, 6–10, 11–20 y 21 o más años. Los valores faltantes o menores que un año no entran en estas comparaciones. La pregunta pide dejar en blanco el valor cero, así que un vacío puede significar menos de un año o falta de respuesta.

El código revisa si DevType incluye punto y coma. En esta copia hubo cero respuestas con roles múltiples. Si otra versión contiene varios roles, separate_rows los separa y la persona aparece en cada rol reportado; por ello los totales por rol podrían solaparse. ResponseId permite conservar el vínculo con la respuesta original.

## 5. Reglas de bases y publicación

Para los gráficos de uso y confianza por experiencia, se muestra una banda solo cuando cada categoría de respuesta tiene al menos 30 observaciones. En el gráfico de uso por rol, cada rol debe tener al menos 200 respuestas en total y cada cruce rol-experiencia debe tener al menos 30 respuestas en todas las categorías de AISelect. En el mapa de calor, una celda se publica si n y cada grupo de la comparación tienen al menos 30.

Los CSV de outputs registran la cantidad por categoría y el denominador base. Las cantidades de faltantes menores que 30 se ocultan en la tabla exportada de todas las variables. No se exportan microdatos ni respuestas textuales.

## 6. Qué muestra cada figura

| Figura | Variables | Cómo explicarla |
| --- | --- | --- |
| 1. Uso según experiencia | AISelect y WorkExp | Cada barra suma 100% y conserva las cinco respuestas de frecuencia o intención originales. El uso diario se reduce de 52,74% en 1–2 años a 39,66% en 21 o más años en esta copia. |
| 2. Uso por rol y experiencia | AISelect, DevType y WorkExp | Paneles de barras apiladas que comparan las cinco respuestas de AISelect. Los grupos con categorías pequeñas se omiten; si una persona reporta varios roles, puede aparecer en más de un panel. |
| 3. Confianza según experiencia | AIAcc y WorkExp | Cada barra muestra los cinco niveles originales. “Somewhat trust” va de 30,82–31,13% en los grupos de hasta cinco años a 27,75% en 21 o más años. |
| 4. Confianza por rol y experiencia | AIAcc, DevType y WorkExp | Mapa de calor para los 15 roles con más respuestas. Se combinan “Somewhat trust” y “Highly trust”; cada celda visible muestra n y porcentaje. Las celdas insuficientes dicen “Suprimido”. |

Los ejes de las tres barras apiladas se muestran de 0% a 100%. El porcentaje se calcula dentro de cada grupo y depende de que la respuesta de la variable correspondiente esté informada.

## 7. Qué archivos produce R

El script crea tablas agregadas en outputs/: resumen de calidad, faltantes, tipos, diccionario de variables principales, bases por experiencia y recuentos de uso, confianza y rol. Guarda cuatro PNG en docs/assets/.

Al ejecutarse desde RStudio, interactive() permite ver las figuras en el panel Plots. En un proceso no interactivo se guardan directamente los PNG. El script no crea docs/index.html: esa página estática se actualiza aparte con los resultados y las imágenes generadas.

Para repetirlo, abre exploracion_proyecto_IA.R en RStudio desde la carpeta raíz y haz clic en Source. Se requieren dplyr, ggplot2, tidyr y stringr.

## 8. Interpretación y límites

En la copia analizada, las respuestas de uso diario fueron más frecuentes en los grupos de hasta cinco años que en el grupo de 21 o más. En la confianza, la respuesta “Somewhat trust” es ligeramente menor en el grupo de 21 o más años. El mapa por rol muestra diferencias entre celdas, pero las bases y supresiones hacen que no todos los roles tengan todos los grupos visibles.

La encuesta es voluntaria y autoinformada. Puede haber autoselección y sesgos de no respuesta. Por ser transversal, no permite atribuir causa. Los porcentajes no representan necesariamente a todas las personas desarrolladoras.

## 9. Modelo como trabajo futuro

Un modelo supervisado podría usar AIAcc como resultado y AISelect, WorkExp y DevType como predictores. Primero se debería decidir si se mantienen los cinco niveles o se agrupan con una justificación, tratar faltantes sin imputar etiquetas arbitrarias y comprobar el desbalance de clases. También se debe dividir entrenamiento y validación por ResponseId, antes de expandir roles. Macro-F1, exactitud balanceada y matriz de confusión permitirían comparar el resultado con una referencia simple.

El modelo queda fuera del análisis inicial. Una predicción no prueba causalidad ni describe con certeza la confianza de una persona concreta.
