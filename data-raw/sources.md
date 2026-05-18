# Data Sources

## Inflation

**Core source:** World Bank, World Development Indicators (WDI)

- Indicator: **Inflation, consumer prices (annual %)**
- Code: `FP.CPI.TOTL.ZG`
- Level: country-year
- Target coverage: all economies in the Americas included in the project panel

**Supplemental institutional source:** International Monetary Fund, World Economic Outlook (WEO), April 2026

- Indicator: **All Items, Consumer price index (CPI), Period average, percent change**
- Code: `PCPIPCH`
- Level: country-year
- Project use: fill WDI gaps when WEO publishes a country-year observation.
- Local file: `data-raw/WEOApr2026all.xlsx`
- Extracted values: `data-raw/supplemental_inflation_values.csv`

**Candidate source for CPI-index reconstruction:** Federal Reserve Bank of St. Louis (FRED), World Bank / IMF IFS mirror

- Open case: Aruba 1980-1984.
- Downloaded series: `data-raw/fred_aruba_cpi.csv`
- Potential use: compute inflation as the annual percent change in the CPI index.
- Methodological note: the series starts in 1980, so it cannot compute 1980 inflation without a 1979 index. It must also be validated against the 1985 WDI rate before integration.

**Supplemental official subnational source:** INDEC, historical IPC-GBA

- Integrated case: Argentina 1980-1997.
- Downloaded series: `data-raw/indec_argentina_ipc_gba_1943_2013.xls`
- Project use: compute inflation as the annual percent change in the annual-average IPC-GBA index when WDI does not provide an observation.
- Methodological note: IPC-GBA is subnational. It is used as an official historical proxy because the project needs a continuous country-year series and IPC-GBA is the official series available for those years.

**Supplemental official subnational source:** Argentina National Public Administration Time Series API, Buenos Aires City CPI

- Integrated case: Argentina 2014-2016.
- Downloaded series: `data-raw/argentina_official_subnational_cpi_2013_2017.csv`
- API series: `193.1_NIVEL_GENERAL_JULI_0_13`
- Project use: compute inflation as the annual percent change in the annual-average CABA CPI when no comparable national annual-average publication is available for 2014-2016.
- Methodological note: this is an official subnational proxy, chosen because it has complete monthly continuity and Argentina lacks a comparable national annual-average series for 2014-2016 in WDI/WEO.

**Academic source reviewed as a cross-check:** Billion Prices Project / Harvard Dataverse

- Dataset: `doi:10.7910/DVN/6RQCRS`
- Downloaded file: `data-raw/bpp_price_indices_csv.zip`
- Project use: methodological cross-check for Argentina. It is not integrated directly because the public dataset ends in August 2015 and does not cover the full year 2016.
- Note: the BPP / PriceStats Argentina series produces a 2014 annual-average change close to CABA CPI, supporting the official subnational proxy for that interval.

**Supplemental official historical source:** Central Bureau of Statistics Netherlands Antilles, Statistical Yearbook 2006

- Integrated case: Aruba 1980-1984.
- Coded series: `data-raw/netherlands_antilles_leeward_cpi_1979_1985.csv`
- Project use: historical proxy for Aruba before its 1986 `status aparte`, using the official Leeward Islands CPI series.
- Methodological note: the table reports end-of-period percent change, not annual-average inflation. It is used only for 1980-1984 because no public Aruba annual-average table was found for 1979-1984; the yearbook itself indicates that the relevant historical segment corresponds to Aruba and Curaçao.

**Supplemental official source:** Central Bureau of Statistics Curaçao, FAQ Economy

- Integrated case: Curaçao 1980-2000 and 2020-2024.
- Coded series: `data-raw/cbs_curacao_annual_inflation_1971_2024.csv`
- Project use: fill missing annual inflation observations with the official table `Annual consumer price index and inflation rates for Curaçao since 1970`.
- Methodological note: the source reports annual inflation for the total population and uses 2023=100 as the price reference.

**Supplemental official / historical source:** Department of Statistics Sint Maarten and Statistical Yearbook Netherlands Antilles

- Integrated case: Sint Maarten 1980-2005 and 2018-2024.
- Coded series: `data-raw/sint_maarten_inflation_supplemental.csv`
- Project use: fill 1996-2005 with Sint Maarten-specific annual-average CPI; fill 2018-2024 with modern STAT data; fill 1980-1995 with an official Windward Islands proxy.
- Methodological note: 1980-1995 uses Windward Islands end-of-period change as a historical proxy. 2019-2023 is computed from official quarterly CPI because no localized annual-average publication was found.

**Supplemental official source:** Economics and Statistics Office Cayman Islands, Annual Economic Report

- Integrated case: Cayman Islands 1995-2009 and 2017-2024.
- Coded series: `data-raw/cayman_eso_annual_inflation_1995_2024.csv`
- Project use: fill missing observations with the official `Consumer Price Index and Inflation` table.
- Methodological note: the 2024 consolidated table covers 1996-2024; 1995 was taken from the same table in the Annual Economic Report 2018. The 1980-1994 period is filled from ILOSTAT because, although ESO states CPI exists from 1974, no auditable public table was found for those years.

**Supplemental institutional historical source:** ILOSTAT, CPI annual rate of change, Cayman Islands

- Integrated case: Cayman Islands 1980-1994.
- Coded series: `data-raw/cayman_ilostat_historical_inflation_1980_1994.csv`
- Project use: fill the period before the consolidated ESO table with historical ILOSTAT series `CPI_ACPI_COI_RT_A`.
- Methodological note: ILOSTAT publishes this as a discontinued annual CPI series. The ILO sources-and-methods page for Cayman Islands identifies the Statistics Unit / Department of Finance and Development and its official publications as the historical CPI source.

**Supplemental official / international source:** Bermuda Department of Statistics, ILOSTAT, and United Nations Statistical Yearbook

- Integrated case: Bermuda 1980-2024.
- Coded series: `data-raw/bermuda_inflation_supplemental.csv`
- Project use: fill 2001-2024 with official Bermuda Department of Statistics publications; fill 1980-1984 and 1986-2000 with the discontinued ILOSTAT annual CPI inflation series, whose sources-and-methods page identifies Bermuda Department of Statistics publications as the source.
- Methodological note: 1985 is derived from the annual-average CPI index published in United Nations Statistical Yearbook 1989, table 22, sourced to the International Labour Office. It enters with lower priority (`UNSYB_ILO_CPI_DERIVED`) because it is calculated from rounded indices. The discontinued ILOSTAT series omits 1985, probably due to a CPI base transition. No non-CPI figure, such as the GDP deflator, was integrated. For 2024 the project uses the annual-average change of 1.9%, not the December year-over-year rate of 2.1%.

**Supplemental official / institutional source:** British Virgin Islands Central Statistics Office, Development Planning Unit, ECLAC, ILOSTAT, and United Nations Statistical Yearbook

- Integrated case: British Virgin Islands 1980-2024.
- Coded series: `data-raw/bvi_inflation_supplemental.csv`; 1985 bridge: `data-raw/bvi_1985_bridge_supplemental.csv`
- Project use: fill 2010-2023 with official tables, presentations, and the Government of the Virgin Islands Macro-Economic Review; fill 2024 with the official Ministry of Finance projection; fill 2006-2009 with `Budget Estimates 2010`, whose economic indicators table cites the Development Planning Unit; fill 1981-1982 with the ECLAC price table citing `Prices in the British Virgin Islands, 1972-1983`; fill 1983-1984 and 1986-2005 with ILOSTAT historical series `CPI_ACPI_COI_RT_A`; fill 1980 from the annual-average CPI index in United Nations Statistical Yearbook 1989, table 22, sourced to the International Labour Office.
- Methodological note: ILOSTAT identifies the territory's Development Planning Unit and Economics and Statistics Unit as historical sources. The 1980 value enters with lower priority (`UNSYB_ILO_CPI_DERIVED`) because it is calculated from rounded UN/ILO indices. For 1985, the project uses a last-resort linear bridge (`ILOSTAT_VGB_BRIDGE`, priority 70), the midpoint between official ILOSTAT 1984 (1.064%) and 1986 (1.784%), because the UN/ILO table does not publish 1985 and ILO documentation indicates an official CPI base change in March 1985. For 2008, `Budget Estimates 2010` reports 7.5%, revising the 7.1% published in `Budget Estimates 2009`. The 2024 observation is integrated as a lower-priority official estimate/projection (`BVI_MOF_PROJ`).

**Supplemental official source:** Puerto Rico Department of Labor and Human Resources / Indicadores.PR

- Integrated case: Puerto Rico 1980-2024.
- Downloaded series: `data-raw/puerto_rico_ipc_anual_1941_2010_base2006.csv`; `data-raw/puerto_rico_ipc_current_jun2025.csv`
- Derived series: `data-raw/puerto_rico_official_annual_avg_inflation_1980_2024.csv`
- Project use: replace the U.S. proxy (`WDI_USA_proxy`) in Puerto Rico with inflation derived from the official all-items CPI.
- Methodological note: 1980-2010 is calculated as the annual percent change in the annual-average CPI index from the historical `IPC anual 1941-2010 base 2006` dataset. 2011-2024 is calculated from the calendar-year average of twelve monthly observations in the current CPI dataset. The 1984-2010 overlap between the current monthly dataset and the historical annual dataset has a maximum difference of 0.0048 index points, so the substitution is considered robust. The series enters as `PR_DTRH_CPI`, priority 7.

**Supplemental official source:** U.S. Virgin Islands Bureau of Economic Research, Consumer Price Index Reviews and Annual Economic Indicators

- Integrated case: U.S. Virgin Islands 2002-2008 and 2010-2024.
- Downloaded CPI Review PDFs: `data-raw/usvi_cpi_review_2021.pdf`; `data-raw/usvi_cpi_review_2022.pdf`; `data-raw/usvi_cpi_review_2023.pdf`; `data-raw/usvi_cpi_review_2024.pdf`
- Downloaded historical indicator PDFs: `data-raw/usvi_annual_economic_indicators_2007_econ07.pdf`; `data-raw/usvi_annual_economic_indicators_2008_econ08.pdf`; `data-raw/usvi_annual_economic_indicators_2020_econ21.pdf`; `data-raw/usvi_annual_economic_indicators_2021_econ21.pdf`; cross-check `data-raw/usvi_cpi_december_2019.pdf`
- Derived series: `data-raw/usvi_ber_historical_inflation_2002_2019.csv`; `data-raw/usvi_ber_annual_avg_inflation_2020_2024.csv`
- Project use: replace the U.S. proxy (`WDI_USA_proxy`) in USVI for the years in which BER publishes a territorial CPI series.
- Methodological note: 2002-2008 is calculated from the official `USVI Consumer Price Index (2001=100)` in Annual Economic Indicators. 2010-2017 is calculated from the official `USVI Consumer Price Index (2009=100)`, treating 2009 as 100. 2018-2019 is integrated from the official December 2019 CPI bulletin, which reports all-islands annual inflation rates but describes a December-to-December change. 2020-2024 is integrated from CPI Reviews 2021-2024. USVI 1980-2001 remains `WDI_USA_proxy` until a public territorial CPI table is found. Values for 2002-2019 enter as `USVI_BER_HIST_CPI`, priority 9; 2020-2024 enters as `USVI_BER_CPI`, priority 7.

**Supplemental historical / proxy source:** IPS Cuba / Pavel Vidal and World Bank WDI GDP deflator, Cuba

- Integrated case: Cuba 1980-2000.
- Coded series: `data-raw/cuba_inflation_1980_2000_supplemental.csv`
- Project use: fill 1990-2000 with the table `La inflación y el salario real: 1989-2006`, which reports the annual CPI percent change calculated by Cuba's National Statistics Office (ONE) and, for 1990-1994, author estimates based on documented formal and informal data; fill 1980-1989 with the WDI GDP deflator as an institutional last-resort proxy because no comparable annual CPI series was found for that period.
- Methodological note: `IPS_VIDAL_CUB` enters with priority 18 because it combines ONE data with explicit academic estimates for the early-crisis years. `WB_GDP_DEFLATOR_PROXY_CUB` enters with priority 60 because it is not CPI but a national-accounts price proxy. It should be replaced if an official or academic annual CPI table is found for 1980-1989.

**Supplemental institutional historical source:** ILOSTAT, CPI annual rate of change, Cuba

- Integrated case: Cuba 2001-2008.
- Coded series: `data-raw/cuba_ilostat_inflation_2001_2008.csv`
- Project use: fill the period published by ILOSTAT as annual CPI rate (`CPI_ACPI_COI_RT_A`).
- Methodological note: the ILOSTAT source dictionary identifies source `GA:2287` as `CPS - Consumer Price Index` for Cuba. Modern ONEI integration remains partial because many recent publications report December year-over-year or cumulative inflation, not necessarily comparable annual-average inflation.

**Supplemental regional institutional source:** CEPALSTAT, Consumer price index, Cuba

- Integrated case: Cuba 2009-2022.
- Downloaded file: `data-raw/cepalstat_cpi_indicator_365.xlsx`
- Derived series: `data-raw/cuba_cepalstat_annual_avg_inflation_2009_2022.csv`
- Project use: compute inflation as the annual percent change in the annual average of monthly CPI, preserving comparability with ILOSTAT 2001-2008.
- Methodological note: CEPALSTAT compiles official national data. The Statistical Yearbook for Latin America and the Caribbean 2024 states that price series are based on official country data. In the current download, Cuba 2023 has ten months available, not twelve; those missing months were replaced with the official ONEI monthly bulletins described below.

**Supplemental official source:** Cuba National Office of Statistics and Information (ONEI), monthly CPI bulletins

- Integrated case: Cuba 2023-2024.
- Downloaded PDFs: `data-raw/cuba_onei_ipc_diciembre_2023.pdf`; `data-raw/cuba_onei_ipc_diciembre_2024.pdf`
- Coded series: `data-raw/cuba_onei_monthly_cpi_2022_2024.csv`
- Derived series: `data-raw/cuba_onei_annual_avg_inflation_2023_2024.csv`
- Project use: fill 2023-2024 with annual-average CPI inflation calculated from official monthly indices published by ONEI in December bulletins.
- Methodological note: the December 2023 ONEI bulletin publishes monthly indices for January-December 2023, and the December 2024 bulletin does the same for January-December 2024, both on a December 2010 base. Annual inflation is calculated as the percent change in the annual-average index, matching the definition used for CEPALSTAT 2009-2022. The 2022 average is taken from the already integrated official CEPALSTAT series. `ONEI_CUB` enters with priority 9 and replaces `FOCUSECONOMICS_CUB` in the final panel.

**Archived secondary cross-check:** FocusEconomics / Macrobond, Cuba Inflation Rate Data

- Archived case: Cuba 2023-2024.
- Coded series: `data-raw/cuba_focuseconomics_inflation_aop_2021_2025.csv`
- Project use: external cross-check. It no longer dominates the final panel because complete official ONEI figures were found.
- Methodological note: the secondary source reported annual-average CPI inflation. Its 2023-2024 values match the ONEI calculations when rounded to one decimal. It is retained as a cross-check, not as an active priority source.

**Supplemental official / institutional source:** Turks and Caicos Islands Statistics Authority, ECLAC, United Nations, CDB, CIA World Factbook, and U.S. WDI proxy

- Integrated case: Turks and Caicos Islands 1980-2024.
- Coded series: `data-raw/tci_inflation_rate_2005_2024.csv`; historical 1980-1996 segment: `data-raw/tci_inflation_1980_1996_supplemental.csv`; audits: `data-raw/tci_factbook_date_audit.csv` and `data-raw/tci_cdb_2000_audit.csv`
- Project use: fill 2005-2024 with the official `Inflation Rate 2005-2024` table; fill 2000 with CDB Annual Report 2001, which reports annual change in consumer prices; fill 2001-2004 with ECLAC economic indicators, which report CPI variation and cite official figures; fill 1997 with a historical secondary estimate based on CIA World Factbook; fill 1983 with the annual change in consumer prices from CDB Annual Report 1984 reproduced in an ECLAC/CDCC document; fill 1994 with UN working paper A/AC.109/2051, which reports an estimated 3.0% price increase; fill 1995 with a CIA World Factbook archive; fill 1980-1982, 1984-1993, 1996, and 1998-1999 with U.S. WDI CPI as a last-resort proxy.
- Methodological note: ECLAC 2001-2004 reports December-to-December variation, so it enters with lower priority (`ECLAC_TCI`, 11) than the modern national table. For 2000, the project uses CDB (`CDB_TCI`, priority 10) because its selected indicators table reports `Annual Change in Consumer Prices`, which is more aligned with the panel definition than the ECLAC December-to-December observation. 1983 and 1994 enter as direct institutional points (`CDB_TCI` and `UN_TCI`, priority 17). 1995 and 1997 enter with low priority (`CIA_FACTBOOK_TCI`, 40). A later audit removed GeoFactbook/CIA rows for 1998 and 1999 because direct CIA World Factbook editions show that the 8% value corresponds to a 1994 estimate and the 4% value to 1995, not to the publication years. The U.S. proxy (`WB_USA_PROXY_TCI`, priority 70) is justified by UN documentation noting that TCI prices tracked the United States because almost all goods were imported and the U.S. dollar is used. It should be replaced if direct historical TCI CPI is found. 2024 is marked `2024p` in the local source and enters as a lower-priority official preliminary observation (`TCI_STATS_PRELIM`).

**Supplemental official proxy:** INSEE / KaruData / IEDOM, Guadeloupe CPI; World Bank / IMF IFS, France CPI

- Integrated case: St. Martin (French part) 1980-2024.
- Downloaded file: `data-raw/guadeloupe_insee_cpi_monthly.csv`
- Derived series: `data-raw/guadeloupe_proxy_st_martin_annual_avg_inflation_1999_2024.csv`
- Project use: fill French Saint Martin with Guadeloupe as the closest official consumer-price proxy when no public continuous Saint Martin CPI series exists; fill 1980-1996 with official France CPI as a last-resort fallback.
- Methodological note: Saint Martin was part of Guadeloupe before becoming a separate collectivity in 2007, so Guadeloupe is the closest territorial official proxy found. 1999-2019 is calculated from twelve monthly INSEE/KaruData observations as the annual percent change in annual-average all-items CPI. For 2020-2024, INSEE/IEDOM annual-average inflation publications are used because the monthly export has gaps in 2020-2021. For 1997-1998, historical publications reporting December-to-December price changes are used; the French source indicates that index calculation had been interrupted since June 1992 and resumed in 1997. For 1980-1996, France WDI/IMF IFS (`WB_FRA_PROXY_MAF`, priority 50) is used as a very low-priority official proxy until a historical territorial source is found.

## Useful APIs and Documentation

- World Bank API base: `https://api.worldbank.org/v2/`
- Example country-indicator query: `https://api.worldbank.org/v2/country/MEX/indicator/FP.CPI.TOTL.ZG?format=json`
- World Bank countries query: `https://api.worldbank.org/v2/country?format=json&per_page=400`
- IMF WEO portal: `https://data.imf.org/en/datasets/IMF.RES:WEO`
- FRED Aruba CPI series: `https://fred.stlouisfed.org/series/DDOE02AWA086NWDB`
- Argentina Time Series API: `https://apis.datos.gob.ar/series/api/`
- Statistical Yearbook Netherlands Antilles 2006: `https://digitallibrary.cbs.cw/content/CB/S0/00/00/05/00051/Stat_YearbookNA2006-2007.pdf`
- CBS Curaçao FAQ Economy: `https://www.cbs.cw/faq-economy`
- STAT Sint Maarten CPI table: `https://stats.sintmaartengov.org/tables.php?division=economy&table=qrtlyInflation&topic=cpi`
- ESO Cayman Annual Economic Report 2024: `https://www.eso.ky/storage/page_docums/uploadFilePdf/930/The%20Cayman%20Islands%20Annual%20Economic%20Report%202024%20Final.pdf`
- Estadísticas.PR, Puerto Rico CPI inventory: `https://estadisticas.pr/en/inventario-de-estadisticas/indice_de_precios_al_consumidor`
- Indicadores.PR, Puerto Rico historical CPI: `https://indicadores.pr/dataset/ndice-de-precios-al-consumidor-historico`
- Indicadores.PR, Puerto Rico current CPI: `https://indicadores.pr/dataset/indice-de-precios-al-consumidor`
- USVI BER CPI Review 2024: `https://usviber.org/document/usvi-consumer-price-index-review-2024/`
- USVI BER Annual Economic Indicators 2008: `https://usviber.org/wp-content/uploads/2022/07/ECON08.pdf`
- USVI BER Annual Economic Indicators 2021: `https://usviber.org/wp-content/uploads/2023/06/Econ21.pdf`

## Country Geometries

**Source:** `rnaturalearth` / Natural Earth

Natural Earth country polygons are used to build the spatial panel and join geometries to the inflation panel.

## Regional Coverage

The project includes World Bank economies in:

- Latin America & Caribbean
- North America

Regional aggregates are excluded.

## Notes

- The project intentionally keeps documented proxies for territories where no public annual-average CPI series was found.
- The weakest current observations are listed in `outputs/tables/improvement_candidates_by_source.csv`.
- IMF IFS, CEPAL, local statistical offices, and historical yearbooks remain the preferred route for future source upgrades.
