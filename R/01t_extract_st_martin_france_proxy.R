# 01t_extract_st_martin_france_proxy.R
# Usa Francia como proxy oficial de ultimo recurso para Saint-Martin frances cuando no hay CPI territorial.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
france_path <- "data-raw/france_wb_inflation.json"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(france_path), file.exists(supplemental_path))

panel_missing_maf <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "MAF", is.na(inflation)) %>%
  select(iso3c, country, year)

france_raw <- jsonlite::fromJSON(france_path)

france_inflation <- france_raw[[2]] %>%
  transmute(
    year = as.integer(date),
    inflation = as.numeric(value)
  ) %>%
  filter(!is.na(inflation))

new_supplemental <- panel_missing_maf %>%
  inner_join(france_inflation, by = "year") %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "WB_FRA_PROXY_MAF",
    source_priority = 50,
    filled = TRUE,
    source_dataset = "World Bank WDI / IMF International Financial Statistics, France",
    source_indicator = "Inflation, consumer prices (annual %) FP.CPI.TOTL.ZG",
    source_url = "https://api.worldbank.org/v2/country/FR/indicator/FP.CPI.TOTL.ZG",
    source_note = "Official France CPI inflation used as a last-resort proxy for Saint-Martin French part before public Guadeloupe/Saint-Martin CPI coverage; Saint-Martin was administratively part of Guadeloupe until 2007, but INSEE sources indicate the Guadeloupe CPI was interrupted before resuming in 1997"
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Saint-Martin France-proxy rows: ", nrow(new_supplemental))
