# 01y_extract_usvi_ber_supplemental.R
# Reemplaza el proxy de EE.UU. para USVI donde BER publica inflación CPI anual comparable.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

derived_path <- "data-raw/usvi_ber_annual_avg_inflation_2020_2024.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(supplemental_path))

derived <- tibble::tribble(
  ~iso3c, ~country, ~year, ~inflation, ~source, ~source_priority, ~filled, ~source_dataset, ~source_indicator, ~source_url, ~source_note,
  "VIR", "Virgin Islands (U.S.)", 2020L, 5.8, "USVI_BER_CPI", 7L, TRUE, "USVI Bureau of Economic Research, CPI Review 2023", "All-items CPI, annual-average percent change", "https://usviber.org/document/usvi-consumer-price-index-2023/", "Official BER chart reports 2020 all-items CPI inflation as 5.8%; later review used because BER notes all data are subject to revision.",
  "VIR", "Virgin Islands (U.S.)", 2021L, 8.6, "USVI_BER_CPI", 7L, TRUE, "USVI Bureau of Economic Research, 2021 Consumer Price Index", "All-items CPI, annual-average percent change", "https://usviber.org/document/consumer-price-index-january-december-2021/", "Official BER release states the Consumer Price Index rose 8.6% on an annual average in 2021.",
  "VIR", "Virgin Islands (U.S.)", 2022L, 9.8, "USVI_BER_CPI", 7L, TRUE, "USVI Bureau of Economic Research, 2022 CPI Inflation Review", "All-items CPI, annual-average percent change", "https://usviber.org/document/u-s-virgin-islands-consumer-price-index-2022-inflation-review/", "Official BER release states the Consumer Price Index rose 9.8% on an annual average in 2022.",
  "VIR", "Virgin Islands (U.S.)", 2023L, 8.4, "USVI_BER_CPI", 7L, TRUE, "USVI Bureau of Economic Research, CPI Review 2023", "All-items CPI, annual-average percent change", "https://usviber.org/document/usvi-consumer-price-index-2023/", "Official BER release states the Consumer Price Index rose 8.4% on an annual average in 2023.",
  "VIR", "Virgin Islands (U.S.)", 2024L, 7.1, "USVI_BER_CPI", 7L, TRUE, "USVI Bureau of Economic Research, CPI Review 2024", "All-items CPI, annual-average percent change", "https://usviber.org/document/usvi-consumer-price-index-review-2024/", "Official BER release states the USVI Consumer Price Index rose 7.1% in 2024 and describes the comparison as based on the 12-month average of the CPI."
)

write_csv(derived, derived_path)

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, derived) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived USVI values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added USVI official rows: ", nrow(derived))
