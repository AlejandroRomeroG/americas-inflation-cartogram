# 01s_extract_un_statistical_yearbook_cpi_supplemental.R
# Deriva inflacion anual desde indices CPI promedio anual ONU/ILO cuando no hay tasa directa.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
index_path <- "data-raw/un_statistical_yearbook_1989_cpi_annual_avg_1979_1988.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(index_path), file.exists(supplemental_path))

panel_missing <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(is.na(inflation)) %>%
  select(iso3c, country, year)

derived_inflation <- read_csv(index_path, show_col_types = FALSE) %>%
  arrange(iso3c, year) %>%
  group_by(iso3c) %>%
  mutate(inflation = (cpi_index_1980_100 / lag(cpi_index_1980_100) - 1) * 100) %>%
  ungroup() %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    year,
    inflation,
    source = "UNSYB_ILO_CPI_DERIVED",
    source_priority = 16,
    filled = TRUE,
    source_dataset = "United Nations Statistical Yearbook 1989, table 22",
    source_indicator = "All-items consumer price index, annual averages, 1980=100",
    source_url = "https://digitallibrary.un.org/record/107773/files/ST_ESA_STAT_SER.S_12-EN.pdf",
    source_note = "Derived as annual percent change in the rounded all-items annual-average CPI index published by the United Nations Statistical Office; table source is International Labour Office"
  )

new_supplemental <- panel_missing %>%
  inner_join(derived_inflation, by = c("iso3c", "year")) %>%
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
message("Added UN Statistical Yearbook CPI-derived rows: ", nrow(new_supplemental))
