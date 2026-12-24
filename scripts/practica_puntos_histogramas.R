# practica_puntos_histogramas.R — Práctica guiada 4b-bis (R)
# Completa los pasos marcados con TODO. Ejecuta desde la raíz del repositorio:
#   Rscript scripts/practica_puntos_histogramas.R
#
# Requiere: ggplot2, dplyr.
#
# Reglas del buen gráfico que debes aplicar:
#   - un punto por observación (día de una tienda), no promedios;
#   - jitter pequeño y reproducible para evitar superposición;
#   - título que diga qué se muestra y ejes con unidades;
#   - histogramas comparables: mismos límites y misma escala;
#   - bins elegidos con criterio y justificados con los conteos;
#   - gráficos guardados como archivo en figuras/.

library(ggplot2)
library(dplyr)

AZUL <- "#205080"
ORO <- "#8a6d1f"

guardar <- function(p, nombre, width = 7, height = 4.2) {
  ggsave(file.path("figuras", paste0(nombre, ".png")), p,
         width = width, height = height, dpi = 150, bg = "white")
}

# TODO 0: crea la carpeta figuras/ si no existe.
dir.create("figuras", showWarnings = FALSE)

# ---------------------------------------------------------------------------
# TODO 1: carga data/ventas_express.csv en `ventas` e inspecciona la estructura
# ---------------------------------------------------------------------------
ventas <- read.csv("data/ventas_express.csv")
str(ventas)
print(head(ventas))
print(colSums(is.na(ventas)))
print(table(ventas$tienda))
print(table(ventas$tipo_dia))

# ---------------------------------------------------------------------------
# TODO 2: tablas resumen por tienda y por tipo_dia
# ---------------------------------------------------------------------------
resumen_tienda <- ventas |>
  group_by(tienda) |>
  summarise(
    n = n(),
    media = mean(ventas),
    mediana = median(ventas),
    desv = sd(ventas),
    minimo = min(ventas),
    maximo = max(ventas),
    .groups = "drop"
  ) |>
  arrange(desc(mediana))
print(resumen_tienda)

resumen_tipo <- ventas |>
  group_by(tipo_dia) |>
  summarise(
    n = n(),
    media = mean(ventas),
    mediana = median(ventas),
    desv = sd(ventas),
    minimo = min(ventas),
    maximo = max(ventas),
    .groups = "drop"
  )
print(resumen_tipo)

resumen_todos <- ventas |>
  summarise(
    n = n(),
    media = mean(ventas),
    mediana = median(ventas),
    desv = sd(ventas),
    minimo = min(ventas),
    maximo = max(ventas)
  )
print(resumen_todos)

# ---------------------------------------------------------------------------
# TODO 3: ordena las tiendas por mediana descendente y conviértelas en factor.
# ---------------------------------------------------------------------------
ventas$tienda <- factor(ventas$tienda, levels = resumen_tienda$tienda)
ventas$tipo_dia <- factor(
  ventas$tipo_dia,
  levels = c("Laborable", "Fin de semana")
)

# ---------------------------------------------------------------------------
# TODO 4: gráfico de puntos por tienda
# ---------------------------------------------------------------------------
p_puntos_tienda <- ggplot(ventas, aes(x = tienda, y = ventas)) +
  geom_point(
    position = position_jitter(width = 0.16, height = 0, seed = 7),
    alpha = 0.65,
    color = AZUL,
    size = 2
  ) +
  stat_summary(
    fun = median,
    fun.min = median,
    fun.max = median,
    geom = "errorbar",
    width = 0.5,
    color = ORO,
    linewidth = 1
  ) +
  labs(
    title = "Ventas diarias por tienda: un punto por día",
    x = "Tienda",
    y = "Ventas diarias (USD)"
  ) +
  coord_cartesian(ylim = c(0, 4000)) +
  theme_minimal()
guardar(p_puntos_tienda, "puntos_ventas_tienda")

# ---------------------------------------------------------------------------
# TODO 5: los mismos puntos, coloreados por tipo_dia
# ---------------------------------------------------------------------------
p_puntos_tipo <- ggplot(
  ventas,
  aes(x = tienda, y = ventas, color = tipo_dia)
) +
  geom_point(
    position = position_jitter(width = 0.16, height = 0, seed = 7),
    alpha = 0.65,
    size = 2
  ) +
  scale_color_manual(
    values = c("Laborable" = AZUL, "Fin de semana" = ORO)
  ) +
  labs(
    title = "Ventas diarias por tienda y tipo de día",
    x = "Tienda",
    y = "Ventas diarias (USD)",
    color = "Tipo de día"
  ) +
  coord_cartesian(ylim = c(0, 4000)) +
  theme_minimal()
guardar(p_puntos_tipo, "puntos_ventas_tipo_dia")

# ---------------------------------------------------------------------------
# TODO 6: histogramas de 10 y 40 intervalos
# ---------------------------------------------------------------------------
limites <- range(ventas$ventas)
for (b in c(10, 40)) {
  p_hist <- ggplot(ventas, aes(x = ventas)) +
    geom_histogram(
      bins = b,
      boundary = limites[1],
      fill = AZUL,
      color = "white"
    ) +
    labs(
      title = sprintf("Distribución de ventas diarias (%d intervalos)", b),
      x = "Ventas diarias (USD)",
      y = "Días"
    ) +
    coord_cartesian(xlim = c(0, 4000)) +
    theme_minimal()
  guardar(p_hist, paste0("hist_bins", b))
}

# ---------------------------------------------------------------------------
# TODO 7: histograma elegido (20 intervalos) con media y mediana
# ---------------------------------------------------------------------------
media <- mean(ventas$ventas)
mediana <- median(ventas$ventas)
p_hist20 <- ggplot(ventas, aes(x = ventas)) +
  geom_histogram(
    bins = 20,
    boundary = limites[1],
    fill = AZUL,
    color = "white"
  ) +
  geom_vline(xintercept = media, color = ORO, linewidth = 1) +
  geom_vline(
    xintercept = mediana,
    color = "black",
    linetype = "dashed",
    linewidth = 1
  ) +
  labs(
    title = "Distribución de ventas diarias (20 intervalos)",
    subtitle = sprintf(
      "Media (dorada): %.1f USD · Mediana (discontinua): %.1f USD",
      media, mediana
    ),
    x = "Ventas diarias (USD)",
    y = "Días"
  ) +
  coord_cartesian(xlim = c(0, 4000)) +
  theme_minimal()
guardar(p_hist20, "hist_bins20")

# ---------------------------------------------------------------------------
# TODO 8: histograma por tipo de día (dos paneles)
# ---------------------------------------------------------------------------
medianas_tipo <- ventas |>
  group_by(tipo_dia) |>
  summarise(mediana = median(ventas), .groups = "drop")

p_hist_tipo <- ggplot(ventas, aes(x = ventas, fill = tipo_dia)) +
  geom_histogram(
    bins = 20,
    boundary = limites[1],
    color = "white"
  ) +
  geom_vline(
    data = medianas_tipo,
    aes(xintercept = mediana),
    color = "black",
    linetype = "dashed",
    linewidth = 0.9,
    inherit.aes = FALSE
  ) +
  facet_wrap(~ tipo_dia, ncol = 2) +
  scale_fill_manual(
    values = c("Laborable" = AZUL, "Fin de semana" = ORO)
  ) +
  labs(
    title = "Ventas diarias por tipo de día (20 intervalos)",
    x = "Ventas diarias (USD)",
    y = "Días"
  ) +
  coord_cartesian(xlim = c(0, 4000), ylim = c(0, 30)) +
  guides(fill = "none") +
  theme_minimal()
guardar(p_hist_tipo, "hist_por_tipo_dia", width = 9.2, height = 4)

# ---------------------------------------------------------------------------
# TODO 9: verificación final
# ---------------------------------------------------------------------------
for (b in c(10, 20, 40)) {
  cortes <- seq(limites[1], limites[2], length.out = b + 1)
  conteos <- hist(ventas$ventas, breaks = cortes, plot = FALSE)$counts
  cat(sprintf(
    "\nBins %d: ancho %.1f USD, vacíos %d\n",
    b, cortes[2] - cortes[1], sum(conteos == 0)
  ))
  cat("Conteos:", paste(conteos, collapse = ", "), "\n")
}

columnas <- c("fecha", "dia_semana", "tienda", "tipo_dia", "ventas")
cat("\nTres ventas más bajas:\n")
print(ventas |> arrange(ventas) |> slice_head(n = 3) |> select(all_of(columnas)))
cat("\nTres ventas más altas:\n")
print(ventas |> arrange(desc(ventas)) |> slice_head(n = 3) |> select(all_of(columnas)))
cat("\nLaborable más alto:\n")
print(
  ventas |>
    filter(tipo_dia == "Laborable") |>
    arrange(desc(ventas)) |>
    slice_head(n = 1) |>
    select(all_of(columnas))
)

figuras <- sort(list.files("figuras", pattern = "\\.png$"))
cat(sprintf("\nFiguras generadas (%d): %s\n", length(figuras),
            paste(figuras, collapse = ", ")))

cat("Listo: revisa los gráficos en figuras/\n")
