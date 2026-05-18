# 01v_extract_tci_historical_supplemental.R
# Completa Turks and Caicos 1980-1996 con puntos directos y proxy estadounidense de ultimo recurso.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
source_path <- "data-raw/tci_inflation_1980_1996_supplemental.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(source_path), file.exists(supplemental_path))

panel_missing <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "TCA", is.na(inflation)) %>%
  select(iso3c, country, year)

source_values <- read_csv(source_path, show_col_types = FALSE) %>%
  mutate(filled = TRUE)

new_supplemental <- panel_missing %>%
  inner_join(source_values, by = "year") %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source,
    source_priority,
    filled,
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
message("Added Turks and Caicos historical rows: ", nrow(new_supplemental))
