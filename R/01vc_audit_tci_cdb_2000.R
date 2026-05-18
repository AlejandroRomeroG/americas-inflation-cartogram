# 01vc_audit_tci_cdb_2000.R
# Reemplaza TCI 2000 ECLAC diciembre-diciembre con CDB annual change in consumer prices.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

supplemental_path <- "data-raw/supplemental_inflation_values.csv"
audit_path <- "data-raw/tci_cdb_2000_audit.csv"

stopifnot(file.exists(supplemental_path))

supplemental <- read_csv(supplemental_path, show_col_types = FALSE)

removed_rows <- supplemental %>%
  filter(iso3c == "TCA", year == 2000L, source == "ECLAC_TCI") %>%
  mutate(
    audit_action = "replaced_definition_mismatch",
    audit_note = paste(
      "ECLAC 2000 reports December-December variation.",
      "CDB reports annual change in consumer prices for 2000, which is closer to the panel definition."
    )
  )

cdb_row <- tibble::tibble(
  iso3c = "TCA",
  country = "Turks and Caicos Islands",
  year = 2000L,
  inflation = 8.0,
  source = "CDB_TCI",
  source_priority = 10L,
  filled = TRUE,
  source_dataset = "Caribbean Development Bank Annual Report 2001",
  source_indicator = "Annual change in consumer prices",
  source_url = "https://www.caribank.org/sites/default/files/publication-resources/CDB-Annual-Report-2001.pdf",
  source_note = paste(
    "CDB Selected Economic Indicators table reports Turks and Caicos Islands annual change",
    "in consumer prices for 2000. It replaces the ECLAC December-December observation for 2000."
  )
)

out <- supplemental %>%
  filter(!(iso3c == "TCA" & year == 2000L & source == "ECLAC_TCI")) %>%
  bind_rows(cdb_row) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

audit_rows <- bind_rows(
  removed_rows %>% select(any_of(names(removed_rows))),
  cdb_row %>%
    mutate(
      audit_action = "added_cdb_annual_change",
      audit_note = "Replacement improves definition alignment with annual CPI inflation."
    )
)

write_csv(out, supplemental_path)
write_csv(audit_rows, audit_path)

message("Removed TCI ECLAC 2000 rows: ", nrow(removed_rows))
message("Added TCI CDB 2000 rows: ", nrow(cdb_row))
message("Saved supplemental values: ", supplemental_path)
message("Saved audit log: ", audit_path)
