# 01n_extract_cuba_ilostat_supplemental.R
# Completa Cuba 2001-2008 con ILOSTAT histórico.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
cuba_path <- "data-raw/cuba_ilostat_inflation_2001_2008.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(cuba_path), file.exists(supplemental_path))

panel_missing_cuba <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUB", is.na(inflation)) %>%
  select(iso3c, country, year)

cuba_inflation <- read_csv(cuba_path, show_col_types = FALSE)

new_supplemental <- panel_missing_cuba %>%
  inner_join(cuba_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "ILOSTAT_CUB",
    source_priority = 12,
    filled = TRUE,
    source_dataset = "ILOSTAT CPI annual rate of change, discontinued",
    source_indicator = "National CPI, all items, annual rate of change",
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Cuba ILOSTAT rows: ", nrow(new_supplemental))
