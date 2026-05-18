# 01_download_wb_inflation.R
# Descarga inflación anual por país para América usando WDI del Banco Mundial.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c(
  "WDI", "tidyverse", "janitor", "countrycode"
)

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(WDI)
library(tidyverse)
library(janitor)
library(countrycode)

indicator_code <- "FP.CPI.TOTL.ZG"
start_year <- 1980
end_year <- 2024

countries_raw <- WDI::WDI_data$country %>%
  as_tibble() %>%
  clean_names()

america_countries <- countries_raw %>%
  filter(region %in% c("Latin America & Caribbean", "North America")) %>%
  filter(!is.na(capital), capital != "") %>%
  transmute(
    iso3c,
    country,
    region,
    income_level = income,
    lending_type = lending
  ) %>%
  distinct()

country_batches <- split(america_countries$iso3c, ceiling(seq_along(america_countries$iso3c) / 10))

inflation_raw <- purrr::map_dfr(
  country_batches,
  ~ WDI(
    country = .x,
    indicator = indicator_code,
    start = start_year,
    end = end_year,
    extra = TRUE,
    cache = NULL
  )
) %>%
  as_tibble() %>%
  clean_names()

inflation_americas <- inflation_raw %>%
  transmute(
    iso3c,
    country,
    year,
    inflation = fp_cpi_totl_zg,
    region,
    income_level = income,
    lending_type = lending,
    capital = capital,
    latitude,
    longitude
  ) %>%
  filter(iso3c %in% america_countries$iso3c) %>%
  arrange(country, year)

dir.create("data-raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)

write_csv(inflation_americas, "data-raw/wdi_inflation_americas_raw.csv")
write_csv(america_countries, "data/america_country_list.csv")

coverage_table <- inflation_americas %>%
  group_by(country, iso3c) %>%
  summarise(
    first_year = if (all(is.na(inflation))) NA_integer_ else min(year[!is.na(inflation)]),
    last_year = if (all(is.na(inflation))) NA_integer_ else max(year[!is.na(inflation)]),
    non_missing_years = sum(!is.na(inflation)),
    .groups = "drop"
  ) %>%
  arrange(desc(non_missing_years), country)

write_csv(coverage_table, "outputs/tables/inflation_coverage_by_country.csv")

message("Descarga terminada: data-raw/wdi_inflation_americas_raw.csv")
