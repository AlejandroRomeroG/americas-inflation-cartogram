# 01i_extract_sint_maarten_supplemental.R
# Completa Sint Maarten con fuentes oficiales históricas y modernas de CPI.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
sxm_path <- "data-raw/sint_maarten_inflation_supplemental.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(sxm_path), file.exists(supplemental_path))

panel_missing_sxm <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "SXM", is.na(inflation)) %>%
  select(iso3c, country, year)

sxm_inflation <- read_csv(sxm_path, show_col_types = FALSE) %>%
  select(year, inflation, source_segment, measure, source_url, source_note)

new_supplemental <- panel_missing_sxm %>%
  inner_join(sxm_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "STAT_SXM",
    source_priority = if_else(source_segment == "Windward Islands", 30, 8),
    filled = TRUE,
    source_dataset = source_segment,
    source_indicator = measure,
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Sint Maarten rows: ", nrow(new_supplemental))
