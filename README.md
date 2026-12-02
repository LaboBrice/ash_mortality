# Urban forest temporal analysis following emerald ash borer invasion

[![DOI](https://zenodo.org/badge/github/1173802969.svg)](https://doi.org/10.5281/zenodo.24755993) 

---

## Overview

This repository contains the data and R scripts for *Growth of co-occurring trees compensates for ash decline in urban woodlands* by Mélanie Primeau, Marie-Hélène Brice, and Stéphanie Pellerin (*Canadian Journal of Forest Research*).

The study compares forest inventories from 2011 and 2023 to examine how urban woodlands in Montréal, Canada, changed following emerald ash borer invasion. The workflow covers:

- Locations of the 28 forest patches surveyed
- Ash (*Fraxinus* spp.) health across stem diameter classes
- Changes in tree density, basal area, and species richness
- Changes in sapling density and species richness
- Differences in ash density decline between patches with and without documented TreeAzin treatment

---

## Quick Start

### Installation and Execution

Open R 4.2 or later in the repository root (the directory containing `DESCRIPTION`). Install the dependencies once, then run the four analysis scripts:

```r
if (!requireNamespace("pak", quietly = TRUE)) install.packages("pak")
pak::local_install_deps(upgrade = FALSE)

source("R/01_create_site_map.R")     # Map the study patches
source("R/02_fraxinus_analysis.R")   # Compare ash health across diameter classes
source("R/03_temporal_analysis.R")   # Compare the 2011 and 2023 inventories
source("R/04_treeazin_analysis.R")   # Compare ash decline by treatment status
```

The scripts create `output/figures/` for maps and plots and `output/tables/` for summaries and statistical results. The map script downloads the Montréal land boundary and hydrography layers on its first run and caches them in `data/mtl_polygones/`.

---

## Repository Structure

```text
ash_mortality/
├── R/
│   ├── 00_setup.R                  # Load packages and shared functions
│   ├── 01_create_site_map.R        # Map the study patches
│   ├── 02_fraxinus_analysis.R      # Analyze ash health by diameter class
│   ├── 03_temporal_analysis.R      # Compare communities between inventories
│   ├── 04_treeazin_analysis.R      # Compare ash decline by treatment status
│   ├── fun_plotting.R              # Shared plotting functions
│   └── fun_statistical.R           # Shared statistical functions
├── data/
│   ├── fraxinus_health_DBH.csv     # Ash health status and diameter class
│   ├── treeazin_raw/               # Municipal injection records and boundaries
│   ├── sapling_2011.csv            # Sapling density (stems/ha)
│   ├── sapling_2023.csv
│   ├── density_2011.csv            # Tree density (stems/ha)
│   ├── density_2023.csv
│   ├── BA_2011.csv                 # Tree basal area (m²/ha)
│   ├── BA_2023.csv
│   ├── species_labels.csv          # Species codes and scientific names
│   └── sites_shp/                  # Forest patch polygons (NAD83 / MTM zone 8)
├── output/                         # Created when the scripts run
│   ├── figures/
│   └── tables/
├── DESCRIPTION                     # R version and package dependencies
└── README.md
```

[Bergeron (2020)](https://umontreal.scholaris.ca/items/d0c80b9e-fc6c-4a04-a29f-1d285bac21b1) inventoried trees and saplings in 2011, and our teams repeated the inventories in 2023. The datasets shared in data/ contain a subset of the original 2011 inventory and the corresponding 2023 records. For each year, the shared tree data cover 214 plots across 28 forest patches, and the shared sapling data cover 141 plots across 21 forest patches.

The Ville de Montréal supplied the 2014–2018 public ash injection records and the municipal boundaries used to determine treatment-record coverage. Both datasets are included in `data/treeazin_raw/`. [Injection records](https://www.donneesquebec.ca/recherche/dataset/vmtl-frenes-publics-proteges-injection-agrile-du-frene) · [Administrative boundaries](https://www.donneesquebec.ca/recherche/dataset/vmtl-limites-administratives-agglomeration) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

---

## Analysis Workflow

### Script 00: Setup

Loads the required R packages and shared plotting and statistical functions. Each analysis script sources this file automatically.

### Script 01: Site Map

Maps the 28 forest patches in Montréal and shows the study area within Québec.

**Key output**: `fig1_location_map.pdf`

### Script 02: Fraxinus Analysis

Tests whether ash health status varies across diameter at breast height (DBH) classes using a chi-square test with a Monte Carlo p-value.

**Key outputs**: `fig2_fraxinus_health_by_dbh.pdf`, `chi_square_health_dbh.csv`

### Script 03: Temporal Analysis

Compares tree and sapling density, tree basal area, and species richness between 2011 and 2023 using paired tests. Figure 3 shows species-level changes in tree density, tree basal area, and sapling density.

**Key outputs**: `fig3_temporal_community_change.pdf` and its SVG version, species-level test results, and plot-level summaries.

### Script 04: TreeAzin Treatment Analysis

Uses a one-way ANOVA to compare the 2011–2023 percentage decline in mean ash density between patches with documented TreeAzin injections (9 patches) and those with zero recorded injections (6 patches).

**Key outputs**: `treeazin_group_summary.csv`, `treeazin_anova.csv`

---

## Requirements

### R Packages

`DESCRIPTION` lists the dependencies for R 4.2 or later. The Quick Start command installs them, including `rnaturalearthhires` from the rOpenSci GitHub repository.

- **Statistical analysis**: `vegan`, `car`, `BSDA`
- **Data preparation**: `dplyr`, `tidyr`, `lubridate`, `readxl`
- **Visualization**: `ggplot2`, `ggpubr`, `ggrepel`, `patchwork`, `cowplot`
- **Spatial analysis and map data**: `sf`, `ggspatial`, `rnaturalearth`, `rnaturalearthdata`, `rnaturalearthhires`

---

**Last updated**: December 2026
