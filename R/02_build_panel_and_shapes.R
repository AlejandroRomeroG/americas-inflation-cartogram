# 02_build_panel_and_shapes.R
# Limpia panel, descarga geometrías y prepara base espacial para cartograma.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

required_packages <- c(
  "tidyverse", "sf", "rnaturalearth", "countrycode", "janitor"
)

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

library(tidyverse)
library(sf)
library(rnaturalearth)
library(countrycode)
library(janitor)

panel_path <- if (file.exists("data/inflation_americas_panel_stage1_prioritized.csv")) {
  "data/inflation_americas_panel_stage1_prioritized.csv"
} else {
  "data-raw/wdi_inflation_americas_raw.csv"
}

start_year <- 1980
end_year <- 2024

inflation <- readr::read_csv(panel_path, show_col_types = FALSE) %>%
  clean_names()

world_shapes <- rnaturalearth::ne_countries(scale = "medium", returnclass = "sf") %>%
  clean_names()

americas_shapes <- world_shapes %>%
  filter(continent %in% c("North America", "South America")) %>%
  mutate(
    iso3c = if_else(admin == "France", NA_character_, iso_a3),
    iso3c = na_if(iso3c, "-99"),
    iso3c = countrycode(name_long, origin = "country.name", destination = "iso3c", warn = FALSE, nomatch = iso3c),
    iso3c = case_when(
      name_long == "Bahamas" ~ "BHS",
      name_long == "Venezuela" ~ "VEN",
      name_long == "United States of America" ~ "USA",
      name_long == "Bolivia" ~ "BOL",
      name_long == "Virgin Islands" ~ "VIR",
      TRUE ~ iso3c
    )
  )

panel_sf <- inflation %>%
  filter(year >= start_year, year <= end_year) %>%
  left_join(
    americas_shapes %>% select(iso3c, name_long, admin, geometry),
    by = "iso3c"
  ) %>%
  st_as_sf() %>%
  mutate(
    inflation_plot = pmax(pmin(inflation, 150), -10),
    inflation_cartogram_weight = if_else(
      is.na(inflation_plot),
      1,
      log1p(pmax(inflation_plot, 0)) + 1
    )
  )

coverage_shapes <- panel_sf %>%
  st_drop_geometry() %>%
  distinct(iso3c, country, name_long) %>%
  arrange(country)

missing_shapes <- coverage_shapes %>%
  filter(is.na(name_long))

present_shapes <- coverage_shapes %>%
  filter(!is.na(name_long))

readr::write_csv(coverage_shapes, "outputs/tables/country_shape_match.csv")
readr::write_csv(missing_shapes, "outputs/tables/countries_missing_shapes.csv")
readr::write_csv(present_shapes, "outputs/tables/countries_with_shapes.csv")

gap_summary <- panel_sf %>%
  st_drop_geometry() %>%
  group_by(iso3c, country) %>%
  summarise(
    first_year = if (all(is.na(inflation))) NA_integer_ else min(year[!is.na(inflation)]),
    last_year = if (all(is.na(inflation))) NA_integer_ else max(year[!is.na(inflation)]),
    non_missing = sum(!is.na(inflation)),
    missing = sum(is.na(inflation)),
    total_years = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(missing), country)

readr::write_csv(gap_summary, "outputs/tables/gaps_1980_2024.csv")

dir.create("data", showWarnings = FALSE, recursive = TRUE)

saveRDS(panel_sf, "data/inflation_americas_panel_sf.rds")
saveRDS(americas_shapes, "data/americas_country_shapes.rds")

message("Panel espacial guardado en data/inflation_americas_panel_sf.rds")
message("Países con geometría: ", nrow(present_shapes), " | sin geometría: ", nrow(missing_shapes))
