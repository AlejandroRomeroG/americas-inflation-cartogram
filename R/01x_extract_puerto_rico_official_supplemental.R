# 01x_extract_puerto_rico_official_supplemental.R
# Reemplaza el proxy de EE.UU. para Puerto Rico con IPC oficial del DTRH/Indicadores.PR.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)
library(stringr)

historical_path <- "data-raw/puerto_rico_ipc_anual_1941_2010_base2006.csv"
current_path <- "data-raw/puerto_rico_ipc_current_jun2025.csv"
derived_path <- "data-raw/puerto_rico_official_annual_avg_inflation_1980_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(
  file.exists(historical_path),
  file.exists(current_path),
  file.exists(supplemental_path)
)

historical <- read_csv(historical_path, show_col_types = FALSE) %>%
  rename(year_raw = 1, annual_avg_index = 2) %>%
  mutate(
    year = as.integer(str_extract(as.character(year_raw), "\\d{4}")),
    annual_avg_index = as.numeric(annual_avg_index)
  ) %>%
  filter(!is.na(year), !is.na(annual_avg_index)) %>%
  arrange(year) %>%
  mutate(inflation = 100 * (annual_avg_index / lag(annual_avg_index) - 1)) %>%
  filter(year >= 1980, year <= 2010) %>%
  transmute(
    year,
    annual_avg_index,
    inflation,
    source_dataset = "Indicadores.PR / DTRH, IPC anual 1941-2010 base 2006",
    source_url = "https://indicadores.pr/dataset/ndice-de-precios-al-consumidor-historico"
  )

month_lookup <- c(
  "enero" = 1,
  "febrero" = 2,
  "marzo" = 3,
  "abril" = 4,
  "mayo" = 5,
  "junio" = 6,
  "julio" = 7,
  "agosto" = 8,
  "septiembre" = 9,
  "octubre" = 10,
  "noviembre" = 11,
  "diciembre" = 12
)

current_raw <- read_csv(current_path, show_col_types = FALSE, locale = locale(encoding = "UTF-8")) %>%
  select(date_raw = 1, all_items = last_col()) %>%
  filter(date_raw != "Código") %>%
  mutate(
    all_items = as.numeric(all_items),
    month_name = str_to_lower(str_extract(date_raw, "^[^-]+")),
    month = unname(month_lookup[month_name]),
    year_2 = as.integer(str_extract(date_raw, "\\d{2}$")),
    year = case_when(
      is.na(year_2) ~ NA_integer_,
      year_2 <= 26 ~ 2000L + year_2,
      TRUE ~ 1900L + year_2
    )
  )

current_annual <- current_raw %>%
  filter(!is.na(year), !is.na(month), !is.na(all_items), year <= 2024) %>%
  group_by(year) %>%
  summarise(
    n_months = n_distinct(month),
    annual_avg_index = mean(all_items),
    .groups = "drop"
  ) %>%
  filter(n_months == 12) %>%
  arrange(year) %>%
  mutate(inflation = 100 * (annual_avg_index / lag(annual_avg_index) - 1)) %>%
  filter(year >= 2011, year <= 2024) %>%
  transmute(
    year,
    annual_avg_index,
    inflation,
    source_dataset = "Indicadores.PR / DTRH, Indice de Precios al Consumidor mensual",
    source_url = "https://indicadores.pr/dataset/indice-de-precios-al-consumidor"
  )

derived <- bind_rows(historical, current_annual) %>%
  arrange(year) %>%
  mutate(
    iso3c = "PRI",
    country = "Puerto Rico (US)",
    source = "PR_DTRH_CPI",
    source_priority = 7L,
    filled = TRUE,
    source_indicator = "All-items consumer price index, annual-average percent change",
    source_note = case_when(
      year <= 2010 ~ "Official annual all-items CPI index. Inflation derived as annual percent change in the annual-average index.",
      TRUE ~ "Official monthly all-items CPI index. Inflation derived as annual percent change in the calendar-year average of 12 monthly observations."
    )
  ) %>%
  select(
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
    source_note,
    annual_avg_index
  )

stopifnot(nrow(derived) == 45, all(1980:2024 %in% derived$year), !anyNA(derived$inflation))

write_csv(derived, derived_path)

existing <- read_csv(supplemental_path, show_col_types = FALSE)

new_supplemental <- derived %>%
  select(any_of(names(existing)))

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived Puerto Rico values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added Puerto Rico official rows: ", nrow(new_supplemental))
