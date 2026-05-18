# 03b_make_cartogram_mp4_hq.R
# High-quality MP4 render from cartogram frames, avoiding GIF re-encoding.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c(
  "tidyverse", "sf", "ggplot2", "gganimate", "viridis", "transformr", "cartogram"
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
library(transformr)
library(cartogram)

panel_sf_path <- "data/inflation_americas_panel_sf.rds"
cartogram_cache_path <- "data/cartogram_americas_1980_2024_sf.rds"
mp4_path <- Sys.getenv(
  "CARTOGRAM_MP4_PATH",
  "outputs/figures/inflation_americas_cartogram_1980_2024_hq.mp4"
)
cartogram_lang <- tolower(Sys.getenv("CARTOGRAM_LANG", "en"))

env_num <- function(name, default) {
  value <- Sys.getenv(name)
  if (identical(value, "")) {
    return(default)
  }
  as.numeric(value)
}

render_fps <- env_num("CARTOGRAM_FPS", 5)
render_duration <- env_num("CARTOGRAM_DURATION", 34)
render_nframes <- env_num("CARTOGRAM_NFRAMES", NA_real_)
render_end_pause <- env_num("CARTOGRAM_END_PAUSE", 12)
render_crf <- Sys.getenv("CARTOGRAM_CRF", "8")
render_preset <- Sys.getenv("CARTOGRAM_PRESET", "veryslow")

ffmpeg_options <- list(
  vcodec = "libx264",
  crf = render_crf,
  preset = render_preset,
  pix_fmt = "yuv420p",
  movflags = "+faststart"
)

if (!identical(Sys.getenv("CARTOGRAM_BF"), "")) {
  ffmpeg_options$bf <- Sys.getenv("CARTOGRAM_BF")
}
if (!identical(Sys.getenv("CARTOGRAM_REFS"), "")) {
  ffmpeg_options$refs <- Sys.getenv("CARTOGRAM_REFS")
}
if (!identical(Sys.getenv("CARTOGRAM_GOP"), "")) {
  ffmpeg_options$g <- Sys.getenv("CARTOGRAM_GOP")
  ffmpeg_options$keyint_min <- Sys.getenv("CARTOGRAM_GOP")
}

stopifnot(file.exists(panel_sf_path), file.exists(cartogram_cache_path))

panel_sf <- readRDS(panel_sf_path) %>%
  filter(year >= 1980, year <= 2024) %>%
  filter(!is.na(geometry))

cartogram_sf <- readRDS(cartogram_cache_path)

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

target_crs <- 8857
americas_bbox <- st_as_sfc(
  st_bbox(c(xmin = -170, ymin = -60, xmax = -25, ymax = 85), crs = st_crs(4326))
) %>%
  st_transform(target_crs) %>%
  st_bbox()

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

animate_args <- list(
  plot = p,
  renderer = ffmpeg_renderer(
    format = "mp4",
    options = ffmpeg_options
  ),
  width = 1180,
  height = 2556,
  fps = render_fps,
  end_pause = render_end_pause,
  res = 144
)

if (is.na(render_nframes)) {
  animate_args$duration <- render_duration
} else {
  animate_args$nframes <- as.integer(render_nframes)
}

animation <- do.call(animate, animate_args)

anim_save(mp4_path, animation)

message("High-quality MP4 saved in ", mp4_path)
