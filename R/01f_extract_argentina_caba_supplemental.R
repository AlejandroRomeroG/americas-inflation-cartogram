# 01f_extract_argentina_caba_supplemental.R
# Completa Argentina 2014-2016 con IPC oficial CABA cuando no hay IPC nacional
# comparable publicado para el promedio anual.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
caba_path <- "data-raw/argentina_official_subnational_cpi_2013_2017.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(caba_path), file.exists(supplemental_path))

panel_missing_arg <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "ARG", is.na(inflation)) %>%
  select(iso3c, country, year)

caba_cpi <- read_csv(caba_path, show_col_types = FALSE)
names(caba_cpi)[1:2] <- c("date", "cpi")

arg_inflation <- caba_cpi %>%
  transmute(
    date = as.Date(date),
    year = as.integer(format(date, "%Y")),
    cpi = as.numeric(cpi)
  ) %>%
  filter(!is.na(year), !is.na(cpi)) %>%
  group_by(year) %>%
  summarise(
    months = n(),
    avg_cpi = mean(cpi),
    .groups = "drop"
  ) %>%
  arrange(year) %>%
  mutate(
    lag_months = lag(months),
    inflation = if_else(
      months == 12L & lag_months == 12L,
      (avg_cpi / lag(avg_cpi) - 1) * 100,
      NA_real_
    )
  ) %>%
  select(year, inflation)

new_supplemental <- panel_missing_arg %>%
  inner_join(arg_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "CABA_IPC",
    source_priority = 9,
    filled = TRUE,
    source_dataset = "Buenos Aires City Consumer Price Index, official time-series API",
    source_indicator = "IPC CABA Nivel general, annual average percent change",
    source_url = "https://apis.datos.gob.ar/series/api/series?ids=193.1_NIVEL_GENERAL_JULI_0_13",
    source_note = "Official subnational proxy used only for Argentina 2014-2016 because comparable national average CPI is not published"
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added CABA Argentina rows: ", nrow(new_supplemental))
