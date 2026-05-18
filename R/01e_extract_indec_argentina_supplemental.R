# 01e_extract_indec_argentina_supplemental.R
# Extrae inflación anual promedio desde la serie oficial IPC-GBA de INDEC.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c("readr", "readxl", "dplyr")

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(readr)
library(readxl)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
indec_path <- "data-raw/indec_argentina_ipc_gba_1943_2013.xls"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(indec_path), file.exists(supplemental_path))

panel_missing_arg <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "ARG", is.na(inflation)) %>%
  select(iso3c, country, year)

ipc_raw <- read_excel(
  indec_path,
  sheet = 2,
  skip = 4,
  col_types = "text"
)

names(ipc_raw)[1:3] <- c("year", "month", "cpi")

arg_inflation <- ipc_raw %>%
  transmute(
    year = as.integer(year),
    month = as.integer(month),
    cpi = as.numeric(cpi)
  ) %>%
  filter(!is.na(year), !is.na(month), !is.na(cpi)) %>%
  group_by(year) %>%
  summarise(avg_cpi = mean(cpi), .groups = "drop") %>%
  arrange(year) %>%
  mutate(inflation = (avg_cpi / lag(avg_cpi) - 1) * 100) %>%
  select(year, inflation)

new_supplemental <- panel_missing_arg %>%
  inner_join(arg_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "INDEC_IPC_GBA",
    source_priority = 8,
    filled = TRUE,
    source_dataset = "INDEC IPC-GBA historical linked series 1943-2013",
    source_indicator = "IPC-GBA Nivel general, annual average percent change",
    source_url = "https://sitioanterior.indec.gob.ar/informacion-de-archivo.asp?solapa=3",
    source_note = "Computed as annual percent change in annual average IPC-GBA index"
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added INDEC Argentina rows: ", nrow(new_supplemental))
