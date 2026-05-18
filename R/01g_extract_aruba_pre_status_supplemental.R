# 01g_extract_aruba_pre_status_supplemental.R
# Completa Aruba 1980-1984 con la serie oficial histórica de las Leeward Islands
# de las Antillas Neerlandesas, donde Aruba estaba integrada antes de 1986.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
leeward_path <- "data-raw/netherlands_antilles_leeward_cpi_1979_1985.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(leeward_path), file.exists(supplemental_path))

panel_missing_abw <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "ABW", is.na(inflation)) %>%
  select(iso3c, country, year)

leeward_inflation <- read_csv(leeward_path, show_col_types = FALSE) %>%
  select(year, inflation, source_url, source_note)

new_supplemental <- panel_missing_abw %>%
  inner_join(leeward_inflation, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = "NA_LEEWARD_CPI",
    source_priority = 30,
    filled = TRUE,
    source_dataset = "Netherlands Antilles Statistical Yearbook 2006, Leeward Islands CPI",
    source_indicator = "Consumer Price Index Numbers Leeward Islands, end-of-period percent change",
    source_url,
    source_note = paste0(
      source_note,
      "; used as Aruba pre-1986 proxy because Aruba was part of the Netherlands Antilles before status aparte"
    )
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved supplemental values: ", supplemental_path)
message("Added Aruba pre-status-aparte rows: ", nrow(new_supplemental))
