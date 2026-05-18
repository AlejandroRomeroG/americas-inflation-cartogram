# 00_run_pipeline.R
# Rebuilds the reproducible project workflow from the curated local inputs.

run_step <- function(path) {
  message("\n==> ", path)
  source(path, local = new.env(parent = globalenv()))
}

run_step("R/01c_prioritize_sources.R")
run_step("R/02_build_panel_and_shapes.R")
run_step("R/04_audit_source_reliability.R")

Sys.setenv(
  CARTOGRAM_LANG = "en",
  CARTOGRAM_GIF_PATH = "outputs/figures/inflation_americas_cartogram_1980_2024.gif"
)
run_step("R/03_make_cartogram_gif_fixed.R")

Sys.setenv(
  CARTOGRAM_LANG = "es",
  CARTOGRAM_GIF_PATH = "outputs/figures/inflation_americas_cartogram_1980_2024_es.gif"
)
run_step("R/03_make_cartogram_gif_fixed.R")

mp4_env <- c(
  CARTOGRAM_FPS = "10",
  CARTOGRAM_NFRAMES = "600",
  CARTOGRAM_END_PAUSE = "0",
  CARTOGRAM_CRF = "4",
  CARTOGRAM_PRESET = "veryslow",
  CARTOGRAM_BF = "2",
  CARTOGRAM_REFS = "4",
  CARTOGRAM_GOP = "600"
)
do.call(Sys.setenv, as.list(mp4_env))

Sys.setenv(
  CARTOGRAM_LANG = "en",
  CARTOGRAM_MP4_PATH = "outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact.mp4"
)
run_step("R/03b_make_cartogram_mp4_hq.R")

Sys.setenv(
  CARTOGRAM_LANG = "es",
  CARTOGRAM_MP4_PATH = "outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact_es.mp4"
)
run_step("R/03b_make_cartogram_mp4_hq.R")
