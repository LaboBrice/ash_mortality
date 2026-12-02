# =============================================================================
# Step 4: TreeAzin Treatment and Decline in Ash Density (2011-2023)
# =============================================================================
# Compare the percentage decline in ash density between forest patches with
# and without documented TreeAzin treatment during 2014-2018.
# Sources: public ash injection records are available from: 
# https://donnees.montreal.ca/dataset/frenes-publics-proteges-injection-agrile-du-frene.
# =============================================================================

source("R/00_setup.R")

cat("\n=== TREEAZIN TREATMENT ANALYSIS ===\n\n")

# -----------------------------------------------------------------------------
# 1. LOAD DATA
# -----------------------------------------------------------------------------

raw_dir <- "data/treeazin_raw"
density_2011 <- read.csv("data/density_2011.csv")
density_2023 <- read.csv("data/density_2023.csv")
patches <- st_read("data/sites_shp/sites_coordinates.shp", quiet = TRUE)
boundaries <- st_read(file.path(raw_dir, "limites-administratives-agglomeration-nad83.geojson"),
                      quiet = TRUE)
injection_points <- lapply(2014:2018, function(year) {
  archive <- file.path(raw_dir, paste0("injectionfrenepublic", year, ".zip"))
  st_geometry(st_read(paste0("/vsizip/", normalizePath(archive, winslash = "/")), quiet = TRUE))
})

# -----------------------------------------------------------------------------
# 2. CALCULATE MEAN ASH DENSITY PER PATCH AND YEAR
# -----------------------------------------------------------------------------

patch_lookup <- patches %>%
  st_drop_geometry() %>%
  transmute(patchCode = tolower(patchCode), patchID)

# Pool all ash stems within each plot
ash_density_by_plot <- bind_rows("2011" = density_2011, "2023" = density_2023, .id = "Year") %>%
  transmute(sitesCode, Year = as.integer(Year),
            patchCode = tolower(sub("[0-9].*$", "", sitesCode)),
            ash_density = fraxi.cf.penns + fraxi.nigra) %>%
  left_join(patch_lookup, by = "patchCode") %>%
  select(sitesCode, Year, patchID, ash_density)


ash_density_by_patch <- ash_density_by_plot %>%
  group_by(patchID, Year) %>%
  summarise(mean_density = mean(ash_density), .groups = "drop") %>%
  pivot_wider(names_from = Year, values_from = mean_density, names_prefix = "mean_ash_density_")

# -----------------------------------------------------------------------------
# 3. COUNT DOCUMENTED INJECTIONS WITHIN PATCH BOUNDARIES
# -----------------------------------------------------------------------------

boroughs <- boundaries %>%
  filter(TYPE == "Arrondissement") %>%
  st_transform(st_crs(patches))

# Restrict treatment coverage to patches wholly within a Montréal borough.
covered <- lengths(st_within(patches, boroughs)) > 0
injection_count <- integer(nrow(patches))
for (points in injection_points) {
  injections <- st_transform(points, st_crs(patches))
  injection_count <- injection_count + lengths(st_contains(patches, injections))
}

treatment_counts <- patches %>%
  st_drop_geometry() %>%
  transmute(patchID, treatments_2014_2018 = if_else(covered, injection_count, NA_integer_))

treeazin_by_patch <- ash_density_by_patch %>%
  left_join(treatment_counts, by = "patchID") %>%
  arrange(patchID)

# -----------------------------------------------------------------------------
# 4. COMPARE MEAN PERCENTAGE DECLINE BY TREATMENT STATUS
# -----------------------------------------------------------------------------

treeazin_data <- treeazin_by_patch %>%
  filter(!is.na(treatments_2014_2018)) %>%
  mutate(
    treatment = factor(treatments_2014_2018 > 0,
                       levels = c(FALSE, TRUE),
                       labels = c("No documented treatment", "Documented treatment")),
    percent_decline = 100 * (mean_ash_density_2011 - mean_ash_density_2023) / mean_ash_density_2011
  )

treeazin_summary <- treeazin_data %>%
  group_by(treatment) %>%
  summarise(
    n_patches = n(),
    mean_percent_decline = mean(percent_decline),
    sd_percent_decline = sd(percent_decline),
    .groups = "drop"
  )
print(treeazin_summary)

treeazin_model <- aov(percent_decline ~ treatment, data = treeazin_data)
treeazin_anova <- anova(treeazin_model)
print(treeazin_anova)

dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(ash_density_by_plot, "output/tables/ash_density_by_plot.csv", row.names = FALSE)
write.csv(treeazin_by_patch, "output/tables/treeazin_by_patch.csv", row.names = FALSE)
write.csv(treeazin_summary, "output/tables/treeazin_group_summary.csv", row.names = FALSE)
write.csv(data.frame(term = rownames(treeazin_anova), treeazin_anova, check.names = FALSE),
          "output/tables/treeazin_anova.csv", row.names = FALSE)
