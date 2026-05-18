# 03_make_cartogram_gif_fixed.R
# Cartograma animado de inflación anual por país en América.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c(
  "tidyverse", "sf", "ggplot2", "gganimate", "viridis", "gifski", "transformr", "cartogram"
)

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(tidyverse)
library(sf)
library(ggplot2)
library(gganimate)
library(viridis)
library(gifski)
library(transformr)
library(cartogram)

panel_sf_path <- "data/inflation_americas_panel_sf.rds"
cartogram_cache_path <- "data/cartogram_americas_1980_2024_sf.rds"
gif_path <- Sys.getenv(
  "CARTOGRAM_GIF_PATH",
  "outputs/figures/inflation_americas_cartogram_1980_2024.gif"
)
cartogram_lang <- tolower(Sys.getenv("CARTOGRAM_LANG", "en"))

panel_sf <- readRDS(panel_sf_path) %>%
  filter(year >= 1980, year <= 2024) %>%
  filter(!is.na(geometry))

weight_floor <- 1
weight_ceiling <- 151
weight_exponent <- 1
font_family <- "Times New Roman"
inflation_palette <- c(
  "#2d1b69",
  "#1f78b4",
  "#2aa876",
  "#f3e79b",
  "#f08a4b",
  "#b2182b"
)
inflation_palette_values <- scales::rescale(c(-10, 0, 10, 25, 75, 150))

text_labels <- if (identical(cartogram_lang, "es")) {
  list(
    title = "Cartograma inflacionario de América",
    subtitle = "Año: {closest_state}",
    legend = "Inflación (%)"
  )
} else {
  list(
    title = "Inflation Cartogram of the Americas",
    subtitle = "Year: {closest_state}",
    legend = "Inflation (%)"
  )
}

dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("data", showWarnings = FALSE, recursive = TRUE)

years <- sort(unique(panel_sf$year))

target_crs <- 8857
americas_bbox <- st_as_sfc(
  st_bbox(c(xmin = -170, ymin = -60, xmax = -25, ymax = 85), crs = st_crs(4326))
) %>%
  st_transform(target_crs) %>%
  st_bbox()

cache_is_current <- file.exists(cartogram_cache_path) &&
  file.info(cartogram_cache_path)$mtime >= file.info(panel_sf_path)$mtime

if (cache_is_current) {
  message("Usando cache de cartogramas: ", cartogram_cache_path)
  cartogram_sf <- readRDS(cartogram_cache_path)
} else {
  cartogram_list <- vector("list", length(years))

  for (i in seq_along(years)) {
    y <- years[i]
    message("Procesando cartograma para año: ", y)

    dat_y <- panel_sf %>%
      filter(year == y) %>%
      st_make_valid() %>%
      group_by(iso3c, country, year, inflation, inflation_plot, inflation_cartogram_weight) %>%
      summarise(do_union = TRUE, .groups = "drop") %>%
      st_transform(target_crs)

    dat_y$cart_weight <- if_else(
      is.na(dat_y$inflation_plot),
      weight_floor,
      weight_floor +
        (weight_ceiling - weight_floor) *
          (pmax(dat_y$inflation_plot, 0) / 150) ^ weight_exponent
    )

    cg <- tryCatch(
      {
        cartogram::cartogram_cont(
          dat_y,
          weight = "cart_weight",
          itermax = 28,
          maxSizeError = 1.25,
          prepare = "adjust",
          threshold = 0.02
        )
      },
      error = function(e) {
        message("Fallo cartogram_cont en ", y, "; uso geometria original. Motivo: ", conditionMessage(e))
        dat_y
      }
    )

    cg$year <- y
    cartogram_list[[i]] <- cg
  }

  cartogram_sf <- do.call(rbind, cartogram_list)
  saveRDS(cartogram_sf, cartogram_cache_path)
  message("Cache de cartogramas guardado en ", cartogram_cache_path)
}

x_buffer <- (americas_bbox[["xmax"]] - americas_bbox[["xmin"]]) * 0.015
y_buffer <- (americas_bbox[["ymax"]] - americas_bbox[["ymin"]]) * 0.045

p <- ggplot(cartogram_sf) +
  geom_sf(aes(fill = inflation_plot), color = "grey18", linewidth = 0.12) +
  scale_fill_gradientn(
    colors = inflation_palette,
    values = inflation_palette_values,
    limits = c(-10, 150),
    breaks = c(-10, 0, 10, 25, 50, 75, 100, 125, 150),
    labels = c("-10", "0", "10", "25", "50", "75", "100", "125", "150+"),
    oob = scales::squish,
    na.value = "grey78",
    name = text_labels$legend,
    guide = guide_colorbar(
      title.position = "top",
      direction = "vertical",
      ticks = TRUE,
      frame.colour = "grey30",
      barwidth = grid::unit(1.4, "lines"),
      barheight = grid::unit(18, "lines")
    )
  ) +
  labs(
    title = text_labels$title,
    subtitle = text_labels$subtitle,
    caption = "X: @ale_romero0"
  ) +
  coord_sf(
    xlim = c(americas_bbox[["xmin"]] - x_buffer, americas_bbox[["xmax"]] + x_buffer),
    ylim = c(americas_bbox[["ymin"]] - y_buffer, americas_bbox[["ymax"]] + y_buffer),
    expand = FALSE
  ) +
  theme_void(base_size = 18, base_family = font_family) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5, margin = margin(b = 8), size = 36),
    plot.subtitle = element_text(hjust = 0.5, margin = margin(b = 10), size = 34),
    plot.caption = element_text(hjust = 1, size = 18, margin = margin(t = 4, r = 14)),
    legend.position = c(0.14, 0.32),
    legend.direction = "vertical",
    legend.background = element_rect(fill = scales::alpha("white", 0.92), color = NA),
    legend.box.background = element_rect(fill = scales::alpha("white", 0.92), color = NA),
    legend.title = element_text(size = 18, margin = margin(b = 10)),
    legend.text = element_text(size = 16),
    legend.spacing.y = grid::unit(0.35, "lines"),
    aspect.ratio = 1.8,
    plot.background = element_rect(fill = "white", color = NA),
    panel.background = element_rect(fill = "white", color = NA),
    plot.margin = margin(28, 18, 28, 18)
  ) +
  transition_states(year, transition_length = 2, state_length = 1, wrap = FALSE) +
  ease_aes("cubic-in-out")

animate(
  p,
  renderer = gifski_renderer(gif_path),
  width = 1179,
  height = 2556,
  fps = 5,
  duration = 34,
  end_pause = 12,
  res = 144
)

message("GIF guardado en ", gif_path)
