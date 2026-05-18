# 01j_extract_cayman_eso_supplemental.R
# Completa Cayman Islands con inflación anual oficial de ESO.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
cayman_path <- "data-raw/cayman_eso_annual_inflation_1995_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(cayman_path), file.exists(supplemental_path))

panel_missing_cayman <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CYM", is.na(inflation)) %>%
  select(iso3c, country, year)

cayman_inflation <- read_csv(cayman_path, show_col_types = FALSE) %>%
  select(year, inflation, source_url, source_note)

new_supplemental <- panel_missing_cayman %>%
  inner_join(cayman_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "ESO_CAYMAN",
    source_priority = 8,
    filled = TRUE,
    source_dataset = "Cayman Islands Annual Economic Report CPI table",
    source_indicator = "Consumer Price Index and Inflation, annual average rate",
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Cayman ESO rows: ", nrow(new_supplemental))
