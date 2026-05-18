# 01b_fill_us_territories.R
# Copia la inflación de Estados Unidos a territorios asociados a EE. UU.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

raw_path <- "data-raw/wdi_inflation_americas_raw.csv"
out_path <- "data/wdi_inflation_americas_filled_stage1.csv"

territories <- tribble(
  ~iso3c, ~country,
  "PRI", "Puerto Rico (US)",
  "VIR", "Virgin Islands (U.S.)"
)

base <- read_csv(raw_path, show_col_types = FALSE)
usa <- base %>%
  filter(iso3c == "USA") %>%
  rename(
    usa_country = country,
    usa_iso3c = iso3c
  )

territory_fill <- tidyr::crossing(territories, usa) %>%
  transmute(
    country = country,
    iso3c = iso3c,
    year = year,
    inflation = inflation,
    region = "Latin America & Caribbean",
    income_level = income_level,
    lending_type = lending_type,
    capital = NA_character_,
    latitude = NA_real_,
    longitude = NA_real_,
    source = "WDI_USA_proxy",
    source_priority = 90,
    filled = TRUE
  )

base_tagged <- base %>% mutate(source = "WDI", source_priority = 1, filled = FALSE)

combined <- bind_rows(
  base_tagged,
  territory_fill
) %>%
  arrange(country, year, source_priority)

dir.create("data", showWarnings = FALSE, recursive = TRUE)
write_csv(combined, out_path)
message("Saved: ", out_path)
