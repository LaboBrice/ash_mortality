# =============================================================================
# Plotting Functions
# =============================================================================

#' Plot Fraxinus Health State by DBH
#'
#' Creates a stacked bar chart showing health state proportions across DBH categories
#'
#' @param fraxinus_health Data frame with DBH and Health columns
#' @param n_data Optional data frame with DBH and n columns for sample size labels
#' @return A ggplot object
plot_fraxinus_health <- function(fraxinus_health, n_data = NULL) {

  p <- ggplot(fraxinus_health, aes(x = DBH, fill = Health)) +
    geom_bar(position = "fill") +
    scale_fill_manual(
      values = c("Healthy" = "darkgreen", "Light Decline" = "springgreen",
                 "Moderate Decline" = "yellow2", "Severe Decline" = "sienna1",
                 "Dead with basal sprouts" = "red2", "Dead" = "red4")
    ) +
    labs(
      title = NULL,
      x = "DBH (cm)",
      y = "Proportion",
      fill = "Health State"
    ) +
    theme_minimal() +
    theme(
      panel.grid = element_blank(),
      axis.text = element_text(color = "black"),
      axis.text.x = element_text(margin = margin(t = -10))
    )

  # Add count labels at y = 0.25
  if (!is.null(n_data)) {
    n_data$y_position <- 0.25
    p <- p + geom_text(data = n_data,
                       aes(x = DBH, y = y_position, label = n),
                       inherit.aes = FALSE, size = 3, color = "white")
  }

  return(p)
}


#' Create Temporal Comparison Scatter Plot
#'
#' Creates a scatter plot comparing 2011 vs 2023 values with a 1:1 reference line
#' and optional species highlighting
#'
#' @param data Data frame containing the data to plot
#' @param x_col Name of column for x-axis (2011 values)
#' @param y_col Name of column for y-axis (2023 values)
#' @param label_col Optional column name for point labels
#' @param highlight_species Character vector of species to highlight
#' @param x_label Label for x-axis (default: "2011")
#' @param y_label Label for y-axis (default: "2023")
#' @param title Optional plot title
#' @param x_limit Optional x-axis upper limit
#' @param y_limit Optional y-axis upper limit
#' @param show_labels Draw automatic species labels
#' @param label_positions Optional label centres, keyed by label_col, in axis units
#' @return A ggplot object
plot_temporal_scatter <- function(data, x_col, y_col, label_col = NULL,
                                  highlight_species = NULL,
                                  x_label = "2011", y_label = "2023",
                                  title = NULL, x_limit = NULL, y_limit = NULL,
                                  show_labels = TRUE, label_positions = NULL) {

  # Create shape column if highlighting
  if (!is.null(highlight_species) && !is.null(label_col)) {
    data$Shape <- ifelse(data[[label_col]] %in% highlight_species,
                         "Highlighted", "Normal")
  } else {
    data$Shape <- "Normal"
  }

  # Create color column based on significance
  if (!is.null(highlight_species) && !is.null(label_col)) {
    data$Color <- ifelse(data[[label_col]] %in% highlight_species, "black", "grey60")
  } else {
    data$Color <- "black"
  }

  p <- ggplot(data, aes(x = .data[[x_col]], y = .data[[y_col]])) +
    geom_point(aes(shape = Shape, color = Color), size = 2) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "black") +
    scale_shape_manual(values = c("Highlighted" = 17, "Normal" = 16)) +
    scale_color_identity() +
    labs(title = title, x = x_label, y = y_label) +
    theme_minimal() +
    theme(
      text = element_text(size = 10),
      legend.position = "none",
      panel.grid = element_blank(),
      axis.ticks = element_line(color = "black"),
      panel.border = element_rect(color = "black", fill = NA, linewidth = 1)
    )

  # Add labels if provided (only for significant species)
  if (show_labels && !is.null(label_col)) {
    if (!is.null(highlight_species)) {
      # Only label significant species
      label_data <- data %>% filter(.data[[label_col]] %in% highlight_species)
      if (!is.null(label_positions)) {
        positioned <- inner_join(label_data, label_positions, by = label_col)
        p <- p +
          geom_segment(data = positioned, aes(xend = label_x, yend = label_y),
                       linewidth = 0.22, colour = "grey40") +
          geom_label(data = positioned,
                     aes(x = label_x, y = label_y, label = .data[[label_col]]),
                     fontface = "italic", size = 2.5, linewidth = 0,
                     label.padding = grid::unit(0.07, "lines"))
        label_data <- anti_join(label_data, label_positions, by = label_col)
      }
      p <- p + geom_text_repel(data = label_data, aes(label = .data[[label_col]]),
                               fontface = "italic", size = 2.5, max.overlaps = Inf, force = 4, force_pull = 0.03,
                               segment.size = 0.2, segment.color = "grey40",
                               bg.color = "white", bg.r = 0.1,
                               box.padding = 0.5, point.padding = 0.2,
                               min.segment.length = 0, seed = 42)
    } else {
      # Label all if no highlight_species specified
      p <- p + geom_text_repel(aes(label = .data[[label_col]]),
                               fontface = "italic", size = 3, max.overlaps = Inf,
                               box.padding = 0.5, point.padding = 0.3,
                               min.segment.length = 0, seed = 42)
    }
  }

  # Set limits if provided
  if (!is.null(x_limit)) p <- p + xlim(0, x_limit)
  if (!is.null(y_limit)) p <- p + ylim(0, y_limit)

  return(p)
}
