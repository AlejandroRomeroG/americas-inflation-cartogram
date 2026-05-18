# 01m_extract_bvi_supplemental.R
# Completa British Virgin Islands con ILOSTAT histórico y CSO moderno.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
bvi_path <- "data-raw/bvi_inflation_supplemental.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(bvi_path), file.exists(supplemental_path))

panel_missing_bvi <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "VGB", is.na(inflation)) %>%
  select(iso3c, country, year)

bvi_inflation <- read_csv(bvi_path, show_col_types = FALSE)

new_supplemental <- panel_missing_bvi %>%
  inner_join(bvi_inflation, by = "year") %>%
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
message("Added BVI rows: ", nrow(new_supplemental))
