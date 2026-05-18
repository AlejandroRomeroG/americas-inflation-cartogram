# 01z_extract_usvi_historical_ber_supplemental.R
# Reemplaza parte del proxy de EE.UU. para USVI con indicadores historicos BER.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

derived_path <- "data-raw/usvi_ber_historical_inflation_2002_2019.csv"
supplemental_path <- "data-raw/supplemental_inflation_values.csv"

stopifnot(file.exists(supplemental_path))

cpi_2001_base <- tibble::tribble(
  ~year, ~index,
  2001L, 104.1,
  2002L, 106.3,
  2003L, 108.7,
  2004L, 111.5,
  2005L, 114.2,
  2006L, 117.6,
  2007L, 123.3,
  2008L, 132.1
)

inflation_2002_2008 <- cpi_2001_base %>%
  arrange(year) %>%
  mutate(inflation = 100 * (index / lag(index) - 1)) %>%
  filter(year >= 2002) %>%
  transmute(
    year,
    inflation,
    source_dataset = "USVI Bureau of Economic Research, Annual Economic Indicators 2008",
    source_indicator = "USVI Consumer Price Index (2001=100), index-point annual percent change",
    source_url = "https://usviber.org/wp-content/uploads/2022/07/ECON08.pdf",
    source_note = "Official BER Annual Economic Indicators report USVI CPI index points on a 2001=100 base. Inflation derived as annual percent change in the published index."
  )

cpi_2009_base <- tibble::tribble(
  ~year, ~index,
  2009L, 100.0,
  2010L, 104.0,
  2011L, 109.7,
  2012L, 115.7,
  2013L, 118.5,
  2014L, 119.3,
  2015L, 121.7,
  2016L, 123.8,
  2017L, 130.0
)

inflation_2010_2017 <- cpi_2009_base %>%
  arrange(year) %>%
  mutate(inflation = 100 * (index / lag(index) - 1)) %>%
  filter(year >= 2010) %>%
  transmute(
    year,
    inflation,
    source_dataset = "USVI Bureau of Economic Research, Annual Economic Indicators 2020/2021",
    source_indicator = "USVI Consumer Price Index (2009=100), index-point annual percent change",
    source_url = "https://usviber.org/wp-content/uploads/2023/06/Econ21.pdf",
    source_note = "Official BER Annual Economic Indicators report USVI CPI index points on a 2009=100 base through 2017. Inflation derived as annual percent change in the published index; 2009 base is treated as 100."
  )

inflation_2018_2019 <- tibble::tribble(
  ~year, ~inflation,
  2018L, 4.0,
  2019L, 3.0
) %>%
  mutate(
    source_dataset = "USVI Office of Management & Budget / Division of Economic Research, December 2019 CPI bulletin",
    source_indicator = "USVI CPI all-islands annual inflation rate",
    source_url = "https://usviber.org/wp-content/uploads/2022/08/December-USVI-Consumer-Price-Index-3-13-20-3.pdf",
    source_note = "Official December 2019 CPI bulletin chart reports USVI CPI all-islands annual inflation rates for 2018 and 2019. The bulletin describes the December 2018-December 2019 all-items change; use is limited to replacing the weaker USA proxy."
  )

derived <- bind_rows(inflation_2002_2008, inflation_2010_2017, inflation_2018_2019) %>%
  mutate(
    iso3c = "VIR",
    country = "Virgin Islands (U.S.)",
    source = "USVI_BER_HIST_CPI",
    source_priority = 9L,
    filled = TRUE
  ) %>%
  select(
    iso3c,
    country,
    year,
    inflation,
    source,
    source_priority,
    filled,
    source_dataset,
    source_indicator,
    source_url,
    source_note
  ) %>%
  arrange(year)

stopifnot(nrow(derived) == 17, !anyNA(derived$inflation))

write_csv(derived, derived_path)

existing <- read_csv(supplemental_path, show_col_types = FALSE)

out <- bind_rows(existing, derived) %>%
  arrange(iso3c, year, source_priority) %>%
  distinct(iso3c, year, source, .keep_all = TRUE)

write_csv(out, supplemental_path)

message("Saved derived USVI historical values: ", derived_path)
message("Saved supplemental values: ", supplemental_path)
message("Added USVI historical official rows: ", nrow(derived))
