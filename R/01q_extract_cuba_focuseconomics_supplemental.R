# 01q_extract_cuba_focuseconomics_supplemental.R
# Completa Cuba 2023-2024 con una fuente secundaria de inflación AOP cuando
# CEPALSTAT/ONEI mensual no trae todavía una serie anual completa comparable.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
source_path <- "data-raw/cuba_focuseconomics_inflation_aop_2021_2025.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(source_path), file.exists(supplemental_path))

panel_missing_cuba <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUB", is.na(inflation)) %>%
  select(iso3c, country, year)

cuba_inflation <- read_csv(source_path, show_col_types = FALSE) %>%
  filter(year <= 2024)

new_supplemental <- panel_missing_cuba %>%
  inner_join(cuba_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = source_key,
    source_priority,
    filled = TRUE,
    source_dataset,
    source_indicator,
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Cuba FocusEconomics rows: ", nrow(new_supplemental))
