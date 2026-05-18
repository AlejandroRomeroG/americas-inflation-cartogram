# 04_audit_source_reliability.R
# Builds source reliability audit tables for the final country-year panel.

options(repos = c(CRAN = "https://cloud.r-project.org"))
Sys.setlocale(category = "LC_CTYPE", locale = "en_US.UTF-8")

library(readr)
library(dplyr)

panel_path <- "data/inflation_americas_panel_stage1_prioritized.csv"
out_dir <- "outputs/tables"

stopifnot(file.exists(panel_path))
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

panel <- read_csv(panel_path, show_col_types = FALSE)

source_tier <- function(source) {
  case_when(
    source %in% c("WDI") ~ "A_direct_core",
    source %in% c(
      "BERMUDA_DOS",
      "BVI_CSO",
      "BVI_DPU",
      "CBS_CURACAO",
      "ESO_CAYMAN",
      "ONEI_CUB",
      "PR_DTRH_CPI",
      "STAT_SXM",
      "TCI_STATS",
      "TCI_STATS_PRELIM",
      "USVI_BER_CPI",
      "USVI_BER_HIST_CPI"
    ) ~ "A_local_official",
    source %in% c(
      "CEPALSTAT_CUB",
      "ECLAC_BVI",
      "ECLAC_TCI",
      "ILOSTAT_BMU",
      "ILOSTAT_CUB",
      "ILOSTAT_CYM",
      "ILOSTAT_VGB",
      "IMF_WEO",
      "UN_TCI",
      "UNSYB_ILO_CPI_DERIVED"
    ) ~ "B_institutional_compilation",
    source %in% c("CDB_TCI") ~ "B_institutional_historical",
    source %in% c("IPS_VIDAL_CUB") ~ "C_academic_estimate",
    source %in% c(
      "CABA_IPC",
      "INDEC_IPC_GBA",
      "INSEE_GLP_PROXY_MAF",
      "NA_LEEWARD_CPI",
      "WB_FRA_PROXY_MAF",
      "WDI_USA_proxy"
    ) ~ "C_official_proxy",
    source %in% c(
      "BVI_MOF_PROJ",
      "CIA_FACTBOOK_TCI",
      "FOCUSECONOMICS_CUB"
    ) ~ "D_secondary_or_projection",
    source %in% c(
      "ILOSTAT_VGB_BRIDGE",
      "WB_GDP_DEFLATOR_PROXY_CUB",
      "WB_USA_PROXY_TCI"
    ) ~ "E_last_resort_proxy",
    TRUE ~ "Unclassified"
  )
}

audit <- panel %>%
  mutate(audit_tier = source_tier(source))

write_csv(
  audit %>%
    count(source, source_priority, audit_tier, name = "n") %>%
    arrange(audit_tier, source_priority, source),
  file.path(out_dir, "source_reliability_audit.csv")
)

write_csv(
  audit %>%
    count(iso3c, country, audit_tier, source, source_priority, name = "n_years") %>%
    arrange(country, audit_tier, source_priority, source),
  file.path(out_dir, "source_country_year_audit.csv")
)

write_csv(
  audit %>%
    count(iso3c, country, audit_tier, name = "total") %>%
    tidyr::pivot_wider(names_from = audit_tier, values_from = total, values_fill = 0) %>%
    arrange(country),
  file.path(out_dir, "source_tier_by_country.csv")
)

write_csv(
  audit %>%
    filter(audit_tier %in% c(
      "C_academic_estimate",
      "C_official_proxy",
      "D_secondary_or_projection",
      "E_last_resort_proxy"
    )) %>%
    group_by(iso3c, country, source, source_priority, audit_tier) %>%
    summarise(
      n = n(),
      years = paste0(min(year), "-", max(year)),
      .groups = "drop"
    ) %>%
    arrange(desc(audit_tier), desc(source_priority), country, source),
  file.path(out_dir, "improvement_candidates_by_source.csv")
)

write_csv(
  audit %>%
    arrange(desc(abs(inflation))) %>%
    select(iso3c, country, year, inflation, source, audit_tier) %>%
    slice_head(n = 50),
  file.path(out_dir, "top_inflation_outliers_audit.csv")
)

message("Saved source reliability audit tables in ", out_dir)
