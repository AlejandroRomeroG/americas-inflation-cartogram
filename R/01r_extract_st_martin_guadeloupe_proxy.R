# 01r_extract_st_martin_guadeloupe_proxy.R
# Completa St. Martin (French part) con Guadeloupe como proxy oficial de INSEE.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)
library(janitor)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
monthly_path <- "data-raw/guadeloupe_insee_cpi_monthly.csv"
derived_path <- "data-raw/guadeloupe_proxy_st_martin_annual_avg_inflation_1999_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(panel_path), file.exists(monthly_path), file.exists(supplemental_path))

monthly_all_items <- read_delim(monthly_path, delim = ";", show_col_types = FALSE) %>%
  clean_names() %>%
  filter(designation_coicop == "Ensemble des produits") %>%
  mutate(
    year = as.integer(substr(periode, 1, 4)),
    month = as.integer(substr(periode, 6, 7))
  )

annual_index <- monthly_all_items %>%
  filter(year <= 2019) %>%
  group_by(year) %>%
  summarise(
    annual_avg_index = if (n_distinct(month) == 12) mean(valeur, na.rm = TRUE) else NA_real_,
    months = n_distinct(month),
    .groups = "drop"
  ) %>%
  arrange(year)

computed_rates <- annual_index %>%
  mutate(
    prev_index = lag(annual_avg_index),
    inflation = (annual_avg_index / prev_index - 1) * 100
  ) %>%
  filter(year >= 1999, !is.na(inflation)) %>%
  transmute(
    year,
    inflation,
    source_key = "INSEE_GLP_PROXY_MAF",
    source_priority = 35,
    source_dataset = "INSEE/KaruData Guadeloupe monthly CPI",
    source_indicator = "Annual percent change in annual average all-items CPI",
    source_url = "https://guadeloupe.opendatasoft.com/explore/dataset/insee-indices-des-prix-a-la-consommation-en-guadeloupe-valeurs-mensuelles/",
    source_note = "Proxy for St. Martin (French part) using official INSEE Guadeloupe all-items CPI; computed from 12 monthly observations as annual percent change in annual average CPI"
  )

# INSEE/KaruData monthly export has missing months in 2020-2021. For these
# years and the subsequent published annual rates, use annual figures reported
# by INSEE/IEDOM for Guadeloupe.
published_rates <- tibble::tribble(
  ~year, ~inflation, ~source_url, ~source_note,
  1997L, 1.5, "https://www.senat.fr/rap/a98-06822/a98-06822_mono.html", "Proxy for St. Martin (French part) using Guadeloupe price change reported in the French Senate overseas budget report; source states Guadeloupe price increase was 1.5% in 1997 and that CPI calculation resumed in 1997 after being interrupted since June 1992",
  1998L, 1.9, "https://www.bnsp.insee.fr/ark:/12148/bc6p06z2tfz.pdf", "Proxy for St. Martin (French part) using INSEE Antiane report for Guadeloupe; report states all-household consumer prices increased 1.9% from December 1997 to December 1998 after 1.5% in 1997",
  2020L, 0.4, "https://www.iedom.fr/IMG/rapport_annuel_iedom_guadeloupe_2021/index-232.html", "Proxy for St. Martin (French part) using IEDOM/INSEE Guadeloupe annual CPI table; 2020 rate derived from the published 2020 annual average all-items index and the 2019 annual average index",
  2021L, 1.2, "https://www.iedom.fr/IMG/rapport_annuel_iedom_guadeloupe_2021/index-232.html", "Proxy for St. Martin (French part) using IEDOM/INSEE Guadeloupe annual CPI table; table reports annual average all-items index and variation 2021/2020",
  2022L, 3.6, "https://www.insee.fr/fr/statistiques/7618604?sommaire=7620275", "Proxy for St. Martin (French part) using INSEE Guadeloupe 2022 economic review; article reports annual inflation of 3.6% in 2022 after 1.2% in 2021",
  2023L, 3.9, "https://www.insee.fr/fr/statistiques/7764304", "Proxy for St. Martin (French part) using INSEE Analyses Guadeloupe; article reports annual price increase of 3.9% in 2023 after 3.6% in 2022",
  2024L, 2.6, "https://www.insee.fr/fr/statistiques/8570907?sommaire=8570926", "Proxy for St. Martin (French part) using INSEE Guadeloupe 2024 economic review; article reports inflation of 2.6% in annual average in 2024"
) %>%
  mutate(
    source_key = "INSEE_GLP_PROXY_MAF",
    source_priority = 35,
    source_dataset = "INSEE/IEDOM Guadeloupe annual CPI publications",
    source_indicator = "Annual average all-items CPI inflation"
  ) %>%
  select(year, inflation, source_key, source_priority, source_dataset, source_indicator, source_url, source_note)

guadeloupe_proxy <- bind_rows(computed_rates, published_rates) %>%
  arrange(year)

write_csv(guadeloupe_proxy, derived_path)

panel_missing_maf <- read_csv(panel_path, show_col_types = FALSE) %>%
  filter(iso3c == "MAF", is.na(inflation)) %>%
  select(iso3c, country, year)

new_supplemental <- panel_missing_maf %>%
  inner_join(guadeloupe_proxy, by = "year") %>%
  filter(!is.na(inflation)) %>%
  transmute(
    iso3c,
    country,
    year,
    inflation,
    source = source_key,
    source_priority,
    filled = TRUE,
    source_dataset,
    source_indicator,
    source_url,
    source_note
  )

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, new_supplemental) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived Guadeloupe proxy values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added St. Martin Guadeloupe proxy rows: ", nrow(new_supplemental))
