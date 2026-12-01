# Urban Forest Temporal Analysis - Reproducible Workflow

> Analysis of tree community dynamics in urban woodlands following ash mortality (2011-2023)

**Associated Manuscript**: Growth of co-occurring trees compensates for ash decline in urban woodlands

**Authors**: Mélanie Primeau, Marie-Hélène Brice, Stéphanie Pellerin

---

## Overview

This repository contains the complete reproducible workflow for analyzing temporal changes in urban forest composition and structure following emerald ash borer invasion in Montreal, Canada. The analysis includes:

- Study site mapping with spatial context
- Ash tree (*Fraxinus* spp.) health status across size classes
- Temporal changes in tree density, basal area, and species richness (2011-2023)
- Temporal changes in sapling abundance and species richness
- Patch-level decline in ash density by documented TreeAzin treatment status

---

## Quick Start

### Installation and Execution

```r
# Navigate to project directory
setwd("path/to/ash_mortality")

# install pak 
install.packages("pak")

# install all dependencies using DESCRIPTION
pak::pak()

# Run the complete analysis workflow
source("R/01_create_site_map.R")    # Create study site map
source("R/02_fraxinus_analysis.R")  # Analyze ash tree health
source("R/03_temporal_analysis.R")  # Analyze temporal changes in forest structure
source("R/04_treazin_analysis.R")   # Compare ash decline by TreeAzin treatment status

# Outputs will be saved to:
# - output/figures/  (maps, plots, visualizations)
# - output/tables/   (statistical results, summary tables)
```

---

## Repository Structure

```sh
ash_mortality/
├── R                               # R analysis scripts (numbered workflow) 
│   ├── 00_setup.R                  # Package installation and custom function 
│   ├── 01_create_site_map.R        # Study site map generation
│   ├── 02_fraxinus_analysis.R      # Ash tree health analysis           
│   ├── 03_temporal_analysis.R      # Temporal community analysis            
│   ├── 04_treazin_analysis.R       # TreeAzin treatment and decline in ash density
│   ├── fun_plotting.R              # Statistical testing functions  
│   └── fun_statistical.R           # Visualization functions      
│
├── data/                             # Processed data files (ready for analysis)
│   ├── fraxinus_health_DBH.csv       # Ash health status by DBH category
│   ├── treazin_raw/                  # Municipal injection points and borough boundaries
│   ├── sapling_2011.csv              # Sapling density per plot (stems/ha), 2011
│   ├── sapling_2023.csv              # Sapling density per plot (stems/ha), 2023
│   ├── density_2011.csv              # Tree density per plot (stems/ha), 2011
│   ├── density_2023.csv              # Tree density per plot (stems/ha), 2023
│   ├── BA_2011.csv                   # Tree basal area per plot (m²/ha), 2011
│   ├── BA_2023.csv                   # Tree basal area per plot (m²/ha), 2023
│   ├── species_labels.csv            # Species code to Latin name mapping
│   └── sites_shp/                    # Study site spatial data
│       └── sites_coordinates.shp     # Forest patch polygons (NAD83/MTM zone 8)
│
├── output/                           # Analysis outputs (auto-generated)
│   ├── figures/                      # Generated plots and maps
│   └── tables/                       # Statistical results and summary tables
│
└── README.md                         # This file
```

---


Tree densities come from the study’s 2011 and 2023 overstory censuses. Ville de Montréal provided the 2014–2018 injection records and borough boundaries in `data/treazin_raw/`. [Injection records](https://www.donneesquebec.ca/recherche/dataset/vmtl-frenes-publics-proteges-injection-agrile-du-frene) · [Administrative boundaries](https://www.donneesquebec.ca/recherche/dataset/vmtl-limites-administratives-agglomeration) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## Analysis Workflow

### Script 00: Setup
Installs packages, loads custom functions, prepares environment.

### Script 01: Site Map
Creates study site map with Montreal/Quebec context.
**Key output**: `fig1_location_map.pdf`

### Script 02: Fraxinus Analysis
Tests relationship between ash health status and tree size (chi-square test).
**Key outputs**: `fig2_fraxinus_health_by_dbh.pdf`, `chi_square_health_dbh.csv`

### Script 03: Temporal Analysis
Compares 2011-2023 changes in tree/sapling communities using paired tests. Analyzes species abundance, richness, density, and basal area.
**Key outputs**: `fig3_temporal_community_change.pdf`, significance test results, richness/density/basal area statistics

### Script 04: TreeAzin Treatment Analysis

Compares the 2011–2023 percentage decline in ash density between patches with and without documented TreeAzin treatment using a one-way ANOVA.
**Key outputs**: `treazin_group_summary.csv`, `treazin_anova.csv`

---

## Requirements

### R Packages
The following packages are automatically installed by `R/00_setup.R`:
- **Statistics**: `vegan`, `car`, `BSDA`
- **Data manipulation**: `dplyr`, `tidyr`, `lubridate`, `readxl`
- **Visualization**: `ggplot2`, `ggpubr`, `ggrepel`, `patchwork`, `cowplot`
- **Spatial analysis**: `sf`, `ggspatial`, `rnaturalearth`, `rnaturalearthdata`

---

## Citation

If you use this code or data, please cite:

> Primeau, M., Pellerin, S., & Brice, M.-H. (2026). Growth of co-occurring trees compensates for ash mortality in urban woodlands. *submitted to Canadian Journal of forest research*.


---

**Last updated**: November 2026
