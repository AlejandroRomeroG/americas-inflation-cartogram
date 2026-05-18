# 01qa_extract_cuba_onei_supplemental.R
# Replaces Cuba 2023-2024 secondary values with official ONEI monthly CPI.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
source_path <- "data-raw/cuba_onei_monthly_cpi_2022_2024.csv"
derived_path <- "data-raw/cuba_onei_annual_avg_inflation_2023_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(source_path), file.exists(supplemental_path))

monthly_cpi <- read_csv(source_path, show_col_types = FALSE) %>%
  mutate(
    year = as.integer(year),
    month = as.integer(month),
    cpi = as.numeric(cpi)
  )

annual_cpi <- monthly_cpi %>%
  group_by(year) %>%
  summarise(
    months_available = n_distinct(month),
    annual_avg_cpi = mean(cpi),
    source_url = paste(unique(source_url), collapse = " | "),
    .groups = "drop"
  ) %>%
  arrange(year) %>%
  mutate(inflation = (annual_avg_cpi / lag(annual_avg_cpi) - 1) * 100)

stopifnot(all(annual_cpi$months_available == 12))

cuba_onei <- annual_cpi %>%
  filter(year %in% 2023:2024) %>%
  transmute(
    year,
    inflation,
    annual_avg_cpi,
    source_url,
    source_note = paste0(
      "Computed as annual percent change in the annual average of monthly CPI. ",
      "For 2023-2024, monthly CPI levels come from ONEI December CPI bulletins; ",
      "2022 monthly CPI is the already-integrated CEPALSTAT official compilation used only as the lag-year base."
    )
  )

write_csv(cuba_onei, derived_path)

panel_cuba <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "CUB", year %in% cuba_onei$year) %>%
  select(iso3c, country, year)

new_supplemental <- panel_cuba %>%
  inner_join(cuba_onei, by = "year") %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "ONEI_CUB",
    source_priority = 9,
    filled = TRUE,
    source_dataset = "ONEI monthly Consumer Price Index bulletins",
    source_indicator = "Annual percent change in annual average CPI",
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived Cuba ONEI values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added Cuba ONEI rows: ", nrow(new_supplemental))
