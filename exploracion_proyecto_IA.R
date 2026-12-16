# ==========================================================================
# FUNDAMENTOS DE CIENCIA DE DATOS - TRABAJO FINAL
# PARTE 1: CARGA, VALIDACIÓN Y EXPLORACIÓN DE LOS DATOS
# Proyecto: Uso y confianza en la inteligencia artificial según experiencia
# Dataset: Stack Overflow Developer Survey
# ==========================================================================

# 0. PREPARACIÓN ===========================================================

# Ejecuta install.packages() solo una vez si aún no tienes los paquetes.
# install.packages("dplyr")
# install.packages("ggplot2")
# install.packages("tidyr")
# install.packages("stringr")

library(dplyr)
library(ggplot2)
library(tidyr)
library(stringr)

# 1. CARGA DEL DATASET =====================================================

# Busca el CSV en las ubicaciones del proyecto; si no está, permite seleccionarlo.
opciones_csv <- c(
  file.path("data", "raw", "survey_results_public.csv"),
  "survey_results_public.csv"
)
opciones_csv <- opciones_csv[file.exists(opciones_csv)]
ruta_csv <- if (length(opciones_csv) > 0) opciones_csv[1] else file.choose()

encuesta <- read.csv(
  ruta_csv,
  stringsAsFactors = FALSE,
  na.strings = c("", "NA"),
  check.names = FALSE
)

# Registrar la estructura de la fuente antes de agregar variables derivadas.
filas_iniciales <- nrow(encuesta)
columnas_iniciales <- ncol(encuesta)
faltantes_iniciales <- sum(is.na(encuesta))

# Cada fila representa una respuesta de una persona a la encuesta.
# Variables principales:
# WorkExp  : años de experiencia laboral.
# AISelect : frecuencia de uso o intención de uso de herramientas de IA.
# AIAcc    : nivel de confianza en las respuestas de la IA.
# DevType  : tipo de rol o perfil profesional.

# 2. EXPLORACIÓN INICIAL ===================================================

dim(encuesta)        # número de filas y columnas
names(encuesta)      # nombres de las variables

# Revisar los tipos sin imprimir respuestas individuales ni texto libre.
tipos_variables <- data.frame(
  variable = names(encuesta),
  tipo = vapply(encuesta, function(x) class(x)[1], character(1)),
  stringsAsFactors = FALSE
)
print(tipos_variables)

# Registrar cantidad inicial de filas y columnas
cat("\nREGISTROS INICIALES:", nrow(encuesta), "\n")
cat("COLUMNAS INICIALES:", ncol(encuesta), "\n")

# 3. VALIDACIÓN DE COLUMNAS ================================================

# Columnas necesarias para el análisis
columnas_necesarias <- c("WorkExp", "AISelect", "AIAcc", "DevType")

# Leer el esquema oficial para confirmar los nombres y significados.
opciones_esquema <- c(
  file.path("data", "raw", "survey_results_schema.csv"),
  "survey_results_schema.csv"
)
opciones_esquema <- opciones_esquema[file.exists(opciones_esquema)]
if (length(opciones_esquema) == 0) {
  stop("No se encontró survey_results_schema.csv en data/raw/ ni en la raíz del proyecto.")
}

esquema <- read.csv(
  opciones_esquema[1],
  stringsAsFactors = FALSE,
  na.strings = c("", "NA"),
  check.names = FALSE
)

if (!all(c("qname", "question") %in% names(esquema))) {
  stop("El esquema no tiene las columnas qname y question esperadas.")
}

diccionario_clave <- esquema %>%
  filter(qname %in% columnas_necesarias) %>%
  select(variable = qname, significado = question)

validacion_esquema <- data.frame(
  columna = columnas_necesarias,
  documentada_en_esquema = columnas_necesarias %in% diccionario_clave$variable
)

print(validacion_esquema)
print(diccionario_clave)

if (any(!validacion_esquema$documentada_en_esquema)) {
  stop("Una o más variables del análisis no aparecen en el esquema oficial.")
}

# Comprobar si existen todas las columnas necesarias
validacion_columnas <- data.frame(
  columna = columnas_necesarias,
  existe = columnas_necesarias %in% names(encuesta)
)

print(validacion_columnas)

# Detener el script si falta alguna columna necesaria
if (any(!validacion_columnas$existe)) {
  stop("Faltan columnas necesarias. Revisa los nombres del dataset.")
}

# 4. VALIDACIÓN DE TIPOS DE DATOS ==========================================

# Revisar el tipo de dato de cada variable utilizada
tipos_datos <- data.frame(
  columna = columnas_necesarias,
  tipo = sapply(encuesta[columnas_necesarias], function(x) class(x)[1])
)

print(tipos_datos)

# WorkExp debe ser numérica
if (!is.numeric(encuesta$WorkExp)) {
  warning("WorkExp no es numérica. Se intentará convertir.")
  encuesta$WorkExp <- suppressWarnings(as.numeric(encuesta$WorkExp))
}

# AISelect, AIAcc y DevType se analizarán como variables categóricas
encuesta <- encuesta %>%
  mutate(
    AISelect = as.character(AISelect),
    AIAcc = as.character(AIAcc),
    DevType = as.character(DevType)
  )

# 5. VALIDACIÓN DE VALORES FALTANTES =======================================

# Cantidad de valores faltantes por columna
faltantes <- data.frame(
  columna = names(encuesta),
  cantidad_faltantes = colSums(is.na(encuesta)),
  porcentaje_faltantes = round(
    colSums(is.na(encuesta)) / nrow(encuesta) * 100, 2
  )
)

faltantes <- faltantes %>%
  arrange(desc(cantidad_faltantes))

# En la salida pública se omiten cantidades menores que 30.
faltantes_publicables <- faltantes %>%
  transmute(
    variable = columna,
    cantidad_faltantes = ifelse(cantidad_faltantes >= 30, cantidad_faltantes, NA_integer_),
    porcentaje_faltantes = ifelse(cantidad_faltantes >= 30, porcentaje_faltantes, NA_real_),
    publicable = cantidad_faltantes >= 30
  )

print(faltantes_publicables)

# Revisar específicamente las variables principales
faltantes_principales <- faltantes %>%
  filter(columna %in% columnas_necesarias)

print(faltantes_principales)

# 6. VALIDACIÓN DE DUPLICADOS ===============================================

# Revisar y eliminar únicamente filas idénticas en todas sus columnas.
filas_antes_limpieza <- nrow(encuesta)
duplicados_exactos <- sum(duplicated(encuesta))

cat("\nFILAS DUPLICADAS EXACTAS:", duplicados_exactos, "\n")

encuesta <- encuesta[!duplicated(encuesta), , drop = FALSE]
filas_despues_limpieza <- nrow(encuesta)

cat("FILAS ANTES DE ELIMINAR DUPLICADOS:", filas_antes_limpieza, "\n")
cat("FILAS DESPUÉS DE ELIMINAR DUPLICADOS:", filas_despues_limpieza, "\n")

# Revisar posibles identificadores duplicados, si existe ResponseId
if ("ResponseId" %in% names(encuesta)) {
  duplicados_id <- sum(duplicated(encuesta$ResponseId))
  cat("IDENTIFICADORES ResponseId DUPLICADOS:", duplicados_id, "\n")
  if (duplicados_id > 0) {
    stop("Hay ResponseId repetidos después de quitar duplicados exactos; revísalos antes de analizar.")
  }
}

# 7. REVISIÓN DE CATEGORÍAS ================================================

# Categorías y frecuencias de uso de IA
recuento_ai <- encuesta %>%
  count(AISelect, sort = TRUE, name = "cantidad")

print(recuento_ai)

# Categorías y frecuencias de confianza en IA
recuento_confianza <- encuesta %>%
  count(AIAcc, sort = TRUE, name = "cantidad")

print(recuento_confianza)

# Categorías y frecuencias de experiencia laboral
recuento_experiencia <- encuesta %>%
  count(WorkExp, sort = TRUE, name = "cantidad")

print(recuento_experiencia)

# Categorías y frecuencias de roles profesionales
recuento_roles <- encuesta %>%
  count(DevType, sort = TRUE, name = "cantidad")

print(recuento_roles)

# 8. VALIDACIÓN DE ROLES MÚLTIPLES ==========================================

# En respuestas con varios roles, el dataset puede separar las opciones
# mediante punto y coma (;). Se revisará cuántas respuestas tienen
# uno o más roles utilizando ese separador.

roles_validos <- encuesta %>%
  filter(!is.na(DevType), str_trim(DevType) != "")

validacion_roles <- roles_validos %>%
  mutate(
    cantidad_roles = str_count(DevType, fixed(";")) + 1
  )

cat("\nRESPUESTAS CON ROL INFORMADO:", nrow(roles_validos), "\n")
cat("RESPUESTAS CON UN SOLO ROL:",
    sum(validacion_roles$cantidad_roles == 1), "\n")
cat("RESPUESTAS CON VARIOS ROLES:",
    sum(validacion_roles$cantidad_roles > 1), "\n")

# Separar los roles para realizar recuentos por cada categoría.
# Si una persona tiene varios roles, aparecerá en más de un grupo.
roles_separados <- roles_validos %>%
  separate_rows(DevType, sep = ";") %>%
  mutate(DevType = str_trim(DevType)) %>%
  filter(DevType != "")

recuento_roles_separados <- roles_separados %>%
  count(DevType, sort = TRUE, name = "cantidad")

print(recuento_roles_separados)

# 9. CREACIÓN DE BANDAS DE EXPERIENCIA =====================================

# Se agrupan los años de experiencia para facilitar la comparación.
# Los valores faltantes o menores que 1 no se asignan a una banda.

encuesta <- encuesta %>%
  mutate(
    banda_experiencia = case_when(
      WorkExp >= 1 & WorkExp <= 2 ~ "1-2 años",
      WorkExp >= 3 & WorkExp <= 5 ~ "3-5 años",
      WorkExp >= 6 & WorkExp <= 10 ~ "6-10 años",
      WorkExp >= 11 & WorkExp <= 20 ~ "11-20 años",
      WorkExp >= 21 ~ "21 o más años",
      TRUE ~ NA_character_
    ),
    banda_experiencia = factor(
      banda_experiencia,
      levels = c(
        "1-2 años",
        "3-5 años",
        "6-10 años",
        "11-20 años",
        "21 o más años"
      )
    )
  )

# Actualizar la tabla de roles para incorporar la banda de experiencia.
# Se vuelve a separar desde la tabla principal para conservar esa variable.
roles_separados <- encuesta %>%
  filter(!is.na(DevType), str_trim(DevType) != "") %>%
  separate_rows(DevType, sep = ";") %>%
  mutate(DevType = str_trim(DevType)) %>%
  filter(DevType != "")

# Recuento de personas por banda de experiencia
recuento_bandas <- encuesta %>%
  count(banda_experiencia, name = "cantidad")

print(recuento_bandas)

# 10. RESÚMENES PARA EL ANÁLISIS ============================================

# Uso de IA según experiencia
resumen_uso <- encuesta %>%
  filter(!is.na(banda_experiencia), !is.na(AISelect)) %>%
  count(banda_experiencia, AISelect, name = "cantidad") %>%
  complete(banda_experiencia, AISelect, fill = list(cantidad = 0)) %>%
  group_by(banda_experiencia) %>%
  # Se publica una banda solo si todas sus categorias tienen n >= 30.
  filter(all(cantidad >= 30)) %>%
  mutate(
    base = sum(cantidad),
    porcentaje = round(cantidad / base * 100, 2)
  ) %>%
  ungroup()

print(resumen_uso)

# Confianza en IA según experiencia
resumen_confianza <- encuesta %>%
  filter(!is.na(banda_experiencia), !is.na(AIAcc)) %>%
  count(banda_experiencia, AIAcc, name = "cantidad") %>%
  group_by(banda_experiencia) %>%
  mutate(porcentaje = round(cantidad / sum(cantidad) * 100, 2)) %>%
  ungroup()

print(resumen_confianza)

# 11. GRÁFICOS =============================================================

# GRÁFICO 1: Uso de IA por banda de experiencia
# Barras apiladas al 100% para comparar frecuencia e intención de uso.

grafico_uso_experiencia <- ggplot(
    resumen_uso,
    aes(x = banda_experiencia, y = porcentaje, fill = AISelect)
  ) +
    geom_col(position = "fill") +
    scale_y_continuous(labels = scales::percent_format(scale = 100)) +
    labs(
      title = "Uso de inteligencia artificial según experiencia",
      x = "Años de experiencia laboral",
      y = "Porcentaje de respuestas",
      fill = "Uso de IA"
    ) +
    theme_minimal()

if (interactive()) print(grafico_uso_experiencia)

# GRÁFICO 2: Uso de IA por rol y experiencia
# Se muestran los roles con una base mínima de respuestas.
# Una respuesta con varios roles puede contarse en más de un grupo.

base_minima <- 200

roles_grafico <- roles_separados %>%
  filter(!is.na(banda_experiencia)) %>%
  count(DevType, name = "total_respuestas") %>%
  filter(total_respuestas >= base_minima) %>%
  pull(DevType)

datos_roles <- roles_separados %>%
  filter(
    DevType %in% roles_grafico,
    !is.na(banda_experiencia),
    !is.na(AISelect)
  ) %>%
  count(DevType, banda_experiencia, AISelect, name = "cantidad") %>%
  complete(DevType, banda_experiencia, AISelect, fill = list(cantidad = 0)) %>%
  group_by(DevType, banda_experiencia) %>%
  # Se oculta la combinacion rol-experiencia si alguna categoria tiene n < 30.
  filter(all(cantidad >= 30)) %>%
  mutate(
    base = sum(cantidad),
    porcentaje = cantidad / base * 100
  ) %>%
  ungroup()

grafico_uso_roles <- ggplot(
    datos_roles,
    aes(x = banda_experiencia, y = porcentaje, fill = AISelect)
  ) +
    geom_col(position = "fill") +
    facet_wrap(~ DevType) +
    scale_y_continuous(labels = scales::percent_format(scale = 100)) +
    labs(
      title = "Uso de IA por rol profesional y experiencia",
      x = "Años de experiencia",
      y = "Porcentaje de respuestas",
      fill = "Uso de IA",
      caption = paste(
        "Solo roles con al menos", base_minima,
        "respuestas; se omiten cruces rol-experiencia con alguna opción n < 30.",
        "Una persona con varios roles aparece en cada grupo correspondiente."
      )
    ) +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))

if (interactive()) print(grafico_uso_roles)

# GRÁFICO 3: Confianza en IA por banda de experiencia
# Barras apiladas al 100% con los cinco niveles de confianza.

orden_confianza <- c(
  "Highly distrust",
  "Somewhat distrust",
  "Neither trust nor distrust",
  "Somewhat trust",
  "Highly trust"
)

resumen_confianza <- resumen_confianza %>%
  mutate(
    AIAcc = factor(AIAcc, levels = orden_confianza)
  ) %>%
  complete(banda_experiencia, AIAcc, fill = list(cantidad = 0)) %>%
  group_by(banda_experiencia) %>%
  # Se publica una banda solo si todos los niveles tienen n >= 30.
  filter(all(cantidad >= 30)) %>%
  mutate(
    base = sum(cantidad),
    porcentaje = round(cantidad / base * 100, 2)
  ) %>%
  ungroup()

bases_experiencia <- resumen_uso %>%
  distinct(banda_experiencia, base_uso = base) %>%
  full_join(
    resumen_confianza %>% distinct(banda_experiencia, base_confianza = base),
    by = "banda_experiencia"
  ) %>%
  arrange(banda_experiencia)

grafico_confianza_experiencia <- ggplot(
    resumen_confianza,
    aes(x = banda_experiencia, y = porcentaje, fill = AIAcc)
  ) +
    geom_col(position = "fill") +
    scale_y_continuous(labels = scales::percent_format(scale = 100)) +
    labs(
      title = "Nivel de confianza en la IA según experiencia",
      x = "Años de experiencia laboral",
      y = "Porcentaje de respuestas",
      fill = "Nivel de confianza"
    ) +
    theme_minimal()

if (interactive()) print(grafico_confianza_experiencia)

# GRÁFICO 4: Confianza por rol y experiencia
# Mapa de calor de la proporción que responde Somewhat trust o Highly trust.
# Se muestran los 15 roles con más respuestas y se suprimen las celdas pequeñas.

roles_confianza_grafico <- roles_separados %>%
  filter(!is.na(banda_experiencia)) %>%
  count(DevType, name = "total_respuestas") %>%
  filter(total_respuestas >= base_minima) %>%
  slice_max(order_by = total_respuestas, n = 15, with_ties = FALSE) %>%
  pull(DevType)

datos_calor <- roles_separados %>%
  filter(
    DevType %in% roles_confianza_grafico,
    !is.na(banda_experiencia),
    !is.na(AIAcc)
  ) %>%
  mutate(
    confianza_positiva = AIAcc %in% c("Somewhat trust", "Highly trust")
  ) %>%
  group_by(DevType, banda_experiencia) %>%
  summarise(
    n = n(),
    n_confianza = sum(confianza_positiva),
    n_otros = n - n_confianza,
    porcentaje_confianza = n_confianza / n * 100,
    .groups = "drop"
  ) %>%
  mutate(
    publicable = n >= 30 & n_confianza >= 30 & n_otros >= 30,
    etiqueta = ifelse(
      !publicable,
      "Suprimido",
      paste0("n=", n, "\n", round(porcentaje_confianza, 1), "%")
    ),
    porcentaje_publicable = ifelse(publicable, porcentaje_confianza, NA_real_),
    DevType = factor(DevType, levels = rev(roles_confianza_grafico))
  )

grafico_confianza_roles <- ggplot(
    datos_calor,
    aes(x = banda_experiencia, y = DevType, fill = porcentaje_publicable)
  ) +
    geom_tile(color = "white") +
    geom_text(aes(label = etiqueta), size = 3) +
    scale_fill_gradient(
      low = "white",
      high = "steelblue",
      na.value = "grey85",
      guide = "none"
    ) +
    labs(
      title = "Confianza en la IA por rol y experiencia",
      subtitle = "Top 15 roles por frecuencia; Somewhat trust o Highly trust",
      x = "Años de experiencia laboral",
      y = "Rol profesional",
      fill = "Confianza (%)",
      caption = "Se suprimen las celdas con n < 30 o con menos de 30 respuestas en cualquiera de los dos grupos."
    ) +
    theme_minimal()

if (interactive()) print(grafico_confianza_roles)

# 12. EXPORTACION DE TABLAS AGREGADAS Y FIGURAS =============================
# El HTML se mantiene como archivo independiente. Este script solo exporta
# los resultados agregados y cuatro PNG que puede usar docs/index.html.

dir.create("outputs", showWarnings = FALSE)
dir.create(file.path("docs", "assets"), recursive = TRUE, showWarnings = FALSE)

casos_completos <- sum(complete.cases(encuesta[, columnas_necesarias, drop = FALSE]))
resumen_calidad <- data.frame(
  filas_antes = filas_iniciales,
  columnas_originales = columnas_iniciales,
  filas_esquema = nrow(esquema),
  columnas_esquema = ncol(esquema),
  faltantes_en_archivo_original = faltantes_iniciales,
  duplicados_exactos = duplicados_exactos,
  filas_despues = filas_despues_limpieza,
  columnas_despues = ncol(encuesta),
  casos_completos_variables_clave = casos_completos,
  stringsAsFactors = FALSE
)

write.csv(resumen_calidad, file.path("outputs", "calidad_resumen.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(faltantes_principales,
          file.path("outputs", "faltantes_variables_principales.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(faltantes_publicables,
          file.path("outputs", "faltantes_por_variable.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(tipos_variables, file.path("outputs", "tipos_variables.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(tipos_datos, file.path("outputs", "tipos_variables_principales.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(diccionario_clave, file.path("outputs", "diccionario_variables_clave.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(resumen_uso, file.path("outputs", "uso_por_experiencia.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(resumen_confianza,
          file.path("outputs", "confianza_por_experiencia.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(bases_experiencia,
          file.path("outputs", "bases_por_experiencia.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(datos_roles,
          file.path("outputs", "uso_por_rol_experiencia.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(datos_calor[datos_calor$publicable, ],
          file.path("outputs", "confianza_por_rol_experiencia.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(recuento_roles_separados %>% filter(cantidad >= 30),
          file.path("outputs", "recuento_roles.csv"),
          row.names = FALSE, fileEncoding = "UTF-8")

ggsave(file.path("docs", "assets", "01_uso_experiencia.png"),
       grafico_uso_experiencia, width = 10, height = 6, dpi = 160, bg = "white")
ggsave(file.path("docs", "assets", "02_uso_rol_experiencia.png"),
       grafico_uso_roles, width = 14, height = 9, dpi = 160, bg = "white")
ggsave(file.path("docs", "assets", "03_confianza_experiencia.png"),
       grafico_confianza_experiencia, width = 10, height = 6, dpi = 160, bg = "white")
ggsave(file.path("docs", "assets", "04_confianza_rol_experiencia.png"),
       grafico_confianza_roles, width = 14, height = 10, dpi = 160, bg = "white")

# 13. RECUENTO FINAL ========================================================

cat("\n========== RESUMEN FINAL ==========\n")
cat("Filas originales:", filas_iniciales, "\n")
cat("Columnas originales:", columnas_iniciales, "\n")
cat("Filas después de eliminar duplicados:", filas_despues_limpieza, "\n")
cat("Filas duplicadas exactas:", duplicados_exactos, "\n")
cat("Respuestas con WorkExp informado:", sum(!is.na(encuesta$WorkExp)), "\n")
cat("Respuestas con AISelect informado:", sum(!is.na(encuesta$AISelect)), "\n")
cat("Respuestas con AIAcc informado:", sum(!is.na(encuesta$AIAcc)), "\n")
cat("Respuestas con DevType informado:", sum(!is.na(encuesta$DevType)), "\n")
cat("Respuestas con varios roles:",
    sum(validacion_roles$cantidad_roles > 1), "\n")

cat("\nExploración y visualización completadas.\n")

# ==========================================================================
# FIN DEL SCRIPT
# ==========================================================================
