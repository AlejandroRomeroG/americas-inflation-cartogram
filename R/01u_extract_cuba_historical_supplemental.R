# 01u_extract_cuba_historical_supplemental.R
# Completa Cuba 1980-2000 con CPI historico publicado/estimado y proxy de deflactor pre-1990.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
source_path <- "data-raw/cuba_inflation_1980_2000_supplemental.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(source_path), file.exists(supplemental_path))

panel_missing <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUB", is.na(inflation)) %>%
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
message("Added Cuba historical rows: ", nrow(new_supplemental))
