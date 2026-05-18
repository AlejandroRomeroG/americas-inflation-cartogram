# 01c_prioritize_sources.R
# Colapsa a una sola observación por país-año según prioridad de fuente.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

in_path <- "data/wdi_inflation_americas_filled_stage1.csv"
out_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
summary_path <- "outputs/tables/panel_stage1_gap_summary.csv"

panel <- read_csv(in_path, show_col_types = FALSE)

supplemental_path <- "data-raw/supplemental_inflation_values.csv"

if (file.exists(supplemental_path)) {
  supplemental <- read_csv(supplemental_path, show_col_types = FALSE)

  supplemental_panel <- panel %>%
    semi_join(supplemental %>% select(iso3c, year), by = c("iso3c", "year")) %>%
    select(any_of(names(panel))) %>%
    left_join(
      supplemental %>%
        select(
          iso3c,
          year,
          supplemental_inflation = inflation,
          supplemental_source = source,
          supplemental_source_priority = source_priority,
          supplemental_filled = filled
        ),
      by = c("iso3c", "year"),
      relationship = "many-to-many"
    ) %>%
    mutate(
      inflation = supplemental_inflation,
      source = supplemental_source,
      source_priority = supplemental_source_priority,
      filled = supplemental_filled
    ) %>%
    select(any_of(names(panel)))

  panel <- bind_rows(panel, supplemental_panel)
}

panel_final <- panel %>%
  arrange(iso3c, year, desc(!is.na(inflation)), source_priority) %>%
  group_by(iso3c, year) %>%
  slice(1) %>%
  ungroup() %>%
  arrange(country, year)

gap_summary <- panel_final %>%
  group_by(iso3c, country, source, filled) %>%
  summarise(
    first_year = if (all(is.na(inflation))) NA_integer_ else min(year[!is.na(inflation)]),
    last_year = if (all(is.na(inflation))) NA_integer_ else max(year[!is.na(inflation)]),
    non_missing = sum(!is.na(inflation)),
    missing = sum(is.na(inflation)),
    total_years = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(missing), country)

dir.create("data", showWarnings = FALSE, recursive = TRUE)
dir.create("outputs/tables", showWarnings = FALSE, recursive = TRUE)

write_csv(panel_final, out_path)
write_csv(gap_summary, summary_path)

message("Saved prioritized panel: ", out_path)
message("Saved gap summary: ", summary_path)
