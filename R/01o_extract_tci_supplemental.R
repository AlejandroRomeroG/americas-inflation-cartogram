# 01o_extract_tci_supplemental.R
# Completa Turks and Caicos Islands con Statistics Authority.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
tci_path <- "data-raw/tci_inflation_rate_2005_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(tci_path), file.exists(supplemental_path))

panel_missing_tci <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "TCA", is.na(inflation)) %>%
  select(iso3c, country, year)

tci_inflation <- read_csv(tci_path, show_col_types = FALSE)

new_supplemental <- panel_missing_tci %>%
  inner_join(tci_inflation, by = "year") %>%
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
message("Added TCI rows: ", nrow(new_supplemental))
