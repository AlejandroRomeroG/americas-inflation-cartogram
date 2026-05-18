# 01h_extract_curacao_cbs_supplemental.R
# Completa Curaçao con inflación anual oficial publicada por CBS Curaçao.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
curacao_path <- "data-raw/cbs_curacao_annual_inflation_1971_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(curacao_path), file.exists(supplemental_path))

panel_missing_curacao <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUW", is.na(inflation)) %>%
  select(iso3c, country, year)

curacao_inflation <- read_csv(curacao_path, show_col_types = FALSE) %>%
  select(year, inflation, source_url, source_note)

new_supplemental <- panel_missing_curacao %>%
  inner_join(curacao_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "CBS_CURACAO",
    source_priority = 8,
    filled = TRUE,
    source_dataset = "CBS Curacao FAQ Economy annual CPI table",
    source_indicator = "Annual consumer price index inflation rate",
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Curacao CBS rows: ", nrow(new_supplemental))
