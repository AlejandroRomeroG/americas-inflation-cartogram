# 01vb_audit_tci_factbook_dates.R
# Corrige filas de Turks and Caicos tomadas de GeoFactbook/CIA que estaban fechadas por edicion, no por ano de referencia.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

base_panel_path <- "data/wdi_inflation_americas_filled_stage1.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"
audit_path <- "data-raw/tci_factbook_date_audit.csv"

stopifnot(file.exists(base_panel_path), file.exists(supplemental_path))

supplemental <- read_csv(supplemental_path, show_col_types = FALSE)

removed_rows <- supplemental %>%
  filter(
    iso3c == "TCA",
    year %in% c(1998L, 1999L),
    source == "CIA_FACTBOOK_TCI"
  ) %>%
  mutate(
    audit_action = "removed_misdated_secondary_row",
    audit_note = paste(
      "GeoFactbook listed these values by Factbook edition year, but direct CIA Factbook archives show",
      "8% refers to 1994 est. in the 1998 edition and 4% refers to 1995 in the 1999 edition."
    )
  )

usa_proxy <- read_csv(base_panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "USA", year %in% c(1998L, 1999L)) %>%
  transmute(
    iso3c = "TCA",
    country = "Turks and Caicos Islands",
    year,
    inflation,
    source = "WB_USA_PROXY_TCI",
    source_priority = 70,
    filled = TRUE,
    source_dataset = "World Bank WDI, United States",
    source_indicator = "Inflation, consumer prices (annual %) FP.CPI.TOTL.ZG",
    source_url = "https://api.worldbank.org/v2/country/US/indicator/FP.CPI.TOTL.ZG",
    source_note = paste(
      "Last-resort proxy after audit removed misdated GeoFactbook/CIA secondary rows:",
      "direct CIA Factbook 1998 reports 8% as 1994 est. and Factbook 1999 reports 4% as 1995.",
      "UN documentation supports the proxy logic because TCI prices tracked the United States and US currency is used;",
      "replace with direct TCI CPI if found."
    )
  )

out <- supplemental %>%
  filter(!(iso3c == "TCA" & year %in% c(1998L, 1999L) & source == "CIA_FACTBOOK_TCI")) %>%
  bind_rows(usa_proxy) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

audit_rows <- bind_rows(
  removed_rows %>% select(any_of(names(removed_rows))),
  usa_proxy %>%
    mutate(
      audit_action = "added_last_resort_proxy",
      audit_note = "Replacement keeps the panel complete while avoiding wrong-year Factbook observations."
    )
)

write_csv(out, supplemental_path)
write_csv(audit_rows, audit_path)

message("Removed misdated TCI Factbook rows: ", nrow(removed_rows))
message("Added TCI USA-proxy replacement rows: ", nrow(usa_proxy))
message("Saved supplemental values: ", supplemental_path)
message("Saved audit log: ", audit_path)
