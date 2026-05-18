# 01d_extract_imf_weo_supplemental.R
# Extrae valores IMF WEO para observaciones faltantes en el panel.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c("readr", "readxl", "dplyr", "tidyr", "stringr")

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(readr)
library(readxl)
library(dplyr)
library(tidyr)
library(stringr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
weo_path <- "data-raw/WEOApr2026all.xlsx"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(weo_path))

panel <- read_csv(panel_path, show_col_types = FALSE)

missing_panel <- panel %>%
  filter(is.na(inflation)) %>%
  select(iso3c, country, year)

weo_long <- read_excel(weo_path, sheet = "Countries") %>%
  filter(.data[["INDICATOR.ID"]] == "PCPIPCH") %>%
  select(
    iso3c = .data[["COUNTRY.ID"]],
    weo_country = .data[["COUNTRY"]],
    all_of(as.character(1980:2024))
  ) %>%
  pivot_longer(
    cols = all_of(as.character(1980:2024)),
    names_to = "year",
    values_to = "inflation"
  ) %>%
  mutate(year = as.integer(year))

new_supplemental <- missing_panel %>%
  left_join(weo_long, by = c("iso3c", "year")) %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "IMF_WEO",
    source_priority = 10,
    filled = TRUE,
    source_dataset = "IMF World Economic Outlook April 2026",
    source_indicator = "PCPIPCH - All Items CPI period average percent change",
    source_url = "https://data.imf.org/en/datasets/IMF.RES:WEO",
    source_note = "WEO value used to fill WDI missing observation"
  )

if (file.exists(supplemental_path)) {
  existing <- read_csv(supplemental_path, show_col_types = FALSE)
  out <- bind_rows(existing, new_supplemental)
} else {
  out <- new_supplemental
}

out <- out %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Rows in supplemental file: ", nrow(out))
