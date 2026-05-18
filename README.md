# Inflation Cartogram of the Americas

Animated continuous cartogram of annual consumer-price inflation across the Americas, 1980-2024.

The final dataset contains 45 economies and 45 years, for 2,025 country-year observations with no missing inflation values. The visualization is generated in English and Spanish as GIF and high-quality vertical MP4.

## Final Outputs

- `outputs/figures/inflation_americas_cartogram_1980_2024.gif`
- `outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact.mp4`
- `outputs/figures/inflation_americas_cartogram_1980_2024_es.gif`
- `outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact_es.mp4`

The MP4 files are rendered at `1180 x 2556`, `10 fps`, `600 frames`, and exactly `60` seconds. The GIF files are rendered at `1179 x 2556`.

## Data

The core source is World Bank WDI, indicator `FP.CPI.TOTL.ZG`:

- `Inflation, consumer prices (annual %)`

Missing WDI values were filled with documented official, institutional, academic, and proxy sources. The full source audit is kept in:

- `data-raw/sources.md`
- `outputs/tables/source_reliability_audit.csv`
- `outputs/tables/improvement_candidates_by_source.csv`
- `outputs/tables/source_country_year_audit.csv`

The final panel is:

- `data/inflation_americas_panel_stage1_prioritized.csv`
- `data/inflation_americas_panel_sf.rds`

The current weakest elements are mostly territorial proxies and historical bridge estimates, documented in `outputs/tables/improvement_candidates_by_source.csv`.

## Reproducibility

The repository includes local source inputs in `data-raw/`, so the main workflow can be rebuilt without repeating the research/download phase.

Install system dependencies needed by `sf`, `cartogram`, and video rendering:

- R 4.4 or newer
- GDAL, GEOS, PROJ
- FFmpeg
- Optional but recommended: Times New Roman or a compatible serif font

The R scripts install missing CRAN packages automatically, but the expected package set is listed in `DESCRIPTION`.

Rebuild the data and audit tables:

```sh
make data audit
```

Regenerate the English outputs:

```sh
make gif mp4
```

Regenerate the Spanish outputs:

```sh
make gif-es mp4-es
```

Run the full workflow:

```sh
make all
```

Force cartogram geometries to be recomputed from scratch:

```sh
make clean-cache
make gif
```

The same full workflow is also available as:

```sh
Rscript R/00_run_pipeline.R
```

## Workflow

The reproducible path from curated local inputs is:

1. `R/01c_prioritize_sources.R`
2. `R/02_build_panel_and_shapes.R`
3. `R/04_audit_source_reliability.R`
4. `R/03_make_cartogram_gif_fixed.R`
5. `R/03b_make_cartogram_mp4_hq.R`

Earlier `R/01*.R` scripts document the supplemental source construction and can be rerun selectively when updating a source. The final `supplemental_inflation_values.csv` is committed as the curated source layer for reproducibility.

## Visual Method

The map is a continuous cartogram. Countries sharing borders push against one another as their cartographic weight changes.

Inflation is truncated to `[-10, 150]` for color and deformation stability. The cartogram weight is:

```text
1 + 150 * (max(inflation_truncated, 0) / 150)
```

This keeps negative and missing-safe values from collapsing geometry while preserving a scale close to the data.

## Spanish Version

Spanish labels are enabled with:

```sh
CARTOGRAM_LANG=es
```

The Spanish title is:

```text
Cartograma inflacionario de América
```

## License

No explicit license has been assigned yet. Add one before inviting external reuse.
