# 01l_extract_cayman_ilostat_supplemental.R
# Completa Cayman Islands 1980-1994 con ILOSTAT histórico.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
cayman_path <- "data-raw/cayman_ilostat_historical_inflation_1980_1994.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(cayman_path), file.exists(supplemental_path))

panel_missing_cayman <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CYM", is.na(inflation)) %>%
  select(iso3c, country, year)

cayman_inflation <- read_csv(cayman_path, show_col_types = FALSE)

new_supplemental <- panel_missing_cayman %>%
  inner_join(cayman_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "ILOSTAT_CYM",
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
message("Added Cayman ILOSTAT rows: ", nrow(new_supplemental))
