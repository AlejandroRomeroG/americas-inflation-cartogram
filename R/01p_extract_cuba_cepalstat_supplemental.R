# 01p_extract_cuba_cepalstat_supplemental.R
# Completa Cuba 2009-2022 con CPI mensual de CEPALSTAT.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(readxl)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
cepal_path <- "data-raw/cepalstat_cpi_indicator_365.xlsx"
derived_path <- "data-raw/cuba_cepalstat_annual_avg_inflation_2009_2022.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(cepal_path), file.exists(supplemental_path))

month_lookup <- setNames(seq_along(month.name), month.name)

cuba_monthly_cpi <- read_excel(cepal_path) %>%
  janitor::clean_names() %>%
  filter(country_estandar == "Cuba") %>%
  transmute(
    year = as.integer(years_estandar),
    month = unname(month_lookup[months]),
    cpi = as.numeric(value)
  ) %>%
  filter(!is.na(year), !is.na(month), !is.na(cpi))

cuba_annual <- cuba_monthly_cpi %>%
  filter(year <= 2022) %>%
  group_by(year) %>%
  summarise(
    months_available = n_distinct(month),
    annual_avg_cpi = mean(cpi),
    .groups = "drop"
  ) %>%
  arrange(year) %>%
  mutate(inflation = (annual_avg_cpi / lag(annual_avg_cpi) - 1) * 100) %>%
  filter(year >= 2009, year <= 2022, months_available == 12) %>%
  transmute(
    year,
    inflation,
    annual_avg_cpi,
    source_url = "https://api-cepalstat.cepal.org/cepalstat/api/v1/indicator/365/data?format=excel&in=1&lang=en",
    source_note = "Computed as annual percent change in the annual average of monthly CPI from CEPALSTAT indicator 365; CEPALSTAT compiles official national data"
  )

write_csv(cuba_annual, derived_path)

panel_missing_cuba <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUB", is.na(inflation)) %>%
  select(iso3c, country, year)

new_supplemental <- panel_missing_cuba %>%
  inner_join(cuba_annual, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "CEPALSTAT_CUB",
    source_priority = 11,
    filled = TRUE,
    source_dataset = "CEPALSTAT Consumer price index, indicator 365",
    source_indicator = "Annual percent change in annual average CPI",
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived Cuba CEPALSTAT values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added Cuba CEPALSTAT rows: ", nrow(new_supplemental))
