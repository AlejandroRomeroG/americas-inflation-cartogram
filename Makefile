.PHONY: all data audit gif gif-es mp4 mp4-es clean-cache

all: data audit gif gif-es mp4 mp4-es

data:
	Rscript R/01c_prioritize_sources.R
	Rscript R/02_build_panel_and_shapes.R

audit:
	Rscript R/04_audit_source_reliability.R

gif:
	CARTOGRAM_LANG=en \
	CARTOGRAM_GIF_PATH=outputs/figures/inflation_americas_cartogram_1980_2024.gif \
	Rscript R/03_make_cartogram_gif_fixed.R

gif-es:
	CARTOGRAM_LANG=es \
	CARTOGRAM_GIF_PATH=outputs/figures/inflation_americas_cartogram_1980_2024_es.gif \
	Rscript R/03_make_cartogram_gif_fixed.R

mp4:
	CARTOGRAM_LANG=en \
	CARTOGRAM_MP4_PATH=outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact.mp4 \
	CARTOGRAM_FPS=10 \
	CARTOGRAM_NFRAMES=600 \
	CARTOGRAM_END_PAUSE=0 \
	CARTOGRAM_CRF=4 \
	CARTOGRAM_PRESET=veryslow \
	CARTOGRAM_BF=2 \
	CARTOGRAM_REFS=4 \
	CARTOGRAM_GOP=600 \
	Rscript R/03b_make_cartogram_mp4_hq.R

mp4-es:
	CARTOGRAM_LANG=es \
	CARTOGRAM_MP4_PATH=outputs/figures/inflation_americas_cartogram_1980_2024_60s_hq_exact_es.mp4 \
	CARTOGRAM_FPS=10 \
	CARTOGRAM_NFRAMES=600 \
	CARTOGRAM_END_PAUSE=0 \
	CARTOGRAM_CRF=4 \
	CARTOGRAM_PRESET=veryslow \
	CARTOGRAM_BF=2 \
	CARTOGRAM_REFS=4 \
	CARTOGRAM_GOP=600 \
	Rscript R/03b_make_cartogram_mp4_hq.R

clean-cache:
	rm -f data/cartogram_americas_1980_2024_sf.rds
