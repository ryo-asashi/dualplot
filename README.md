
<!-- README.md is generated from README.Rmd. Please edit that file -->

# dualplot

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/ryo-asashi/dualplot/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ryo-asashi/dualplot/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

**dualplot** provides a unified, lightweight set of 2D plotting
primitives that render seamlessly with either **Base R graphics**
(`engine = "graphics"`) or **ggplot2** (`engine = "ggplot2"`).

Designed as a zero-heavy-dependency visualization backend for
statistical and machine learning packages (such as `midr`), **dualplot**
keeps `ggplot2` strictly in `Suggests` while offering bidirectional
aesthetic translation, unified legends, and clean monograph styling
across both backends.

## Installation

You can install the development version of **dualplot** from
[GitHub](https://github.com/ryo-asashi/dualplot) with:

``` r
# install.packages("pak")
pak::pak("ryo-asashi/dualplot")
```

## Core Primitives

All six plotting primitives share a consistent interface (`theme`,
`theme.values`, `legend`, `legend.title`, `engine`, and `...`):

| Function | Description |
|:---|:---|
| `draw_bars()` | Horizontal/vertical bar charts, dot charts (`type = "dot"`), grouped bars, and waterfall charts (`connect = TRUE`) |
| `draw_lines()` | Multi-line series and ICE curves over continuous or discrete x-axes, with optional point overlays |
| `draw_points()` | Scatter and jitter plots with continuous or discrete color mapping and Base overlay support |
| `draw_boxes()` | Horizontal or vertical grouped boxplots |
| `draw_matrix()` | Symmetric or square matrix heatmaps (e.g., correlation or pairwise interaction importance matrices) |
| `draw_surface()` | 2D grid heatmaps / interaction surfaces with optional data-point overlays |

## Quick Example

``` r
library(dualplot)

# 1. Base R graphics (zero ggplot2 dependency)
old_par <- par_monograph(mfrow = c(1, 2))
draw_bars(
  mtcars[1:5, "disp", drop = FALSE],
  horizontal = FALSE,
  main = "mtcars - barplot",
  engine = "graphics"

)
draw_matrix(
  cor(mtcars[, 1:5]),
  theme = "Cividis",
  main = "mtcars - heatmap",
  legend.title = "corr",
  engine = "graphics"
)
```

<img src="man/figures/README-example-1.png" width="100%" />

``` r
draw_surface(
  z = volcano,
  theme = "mako",
  main = "volcano - surface",
  legend.title = "z",
  engine = "graphics"
)
draw_boxes(
  iris,
  main = "iris - boxplot",
  horizontal = FALSE,
  engine = "graphics"
)
```

<img src="man/figures/README-example-2.png" width="100%" />

``` r
par(old_par)
```

``` r
# 2. Switch seamlessly to ggplot2
library(ggplot2)
#> Warning: package 'ggplot2' was built under R version 4.5.3
library(patchwork)
p1 <- draw_bars(
  mtcars[1:5, "disp", drop = FALSE],
  horizontal = FALSE,
  main = "mtcars - barplot",
  engine = "ggplot2"
) +
  theme_monograph(grid.type = "x")
p2 <- draw_matrix(
  cor(mtcars[, 1:5]),
  theme = "Cividis",
  main = "mtcars - heatmap",
  legend.title = "corr",
  engine = "ggplot2"
) +
  theme_monograph()
p1 + p2
```

<img src="man/figures/README-example-gg-1.png" width="100%" />

``` r
p3 <- draw_surface(
  z = volcano,
  theme = "mako",
  main = "volcano - surface",
  legend.title = "z",
  engine = "ggplot2"
) +
  theme_monograph()
p4 <- draw_boxes(
  iris,
  main = "iris - boxplot",
  horizontal = FALSE,
  engine = "ggplot2"
) +
  theme_monograph()
p3 + p4
```

<img src="man/figures/README-example-gg-2.png" width="100%" />

## Global Options & Styling

- **Engine selection**: Set the default rendering backend globally via
  `dualplot_options(engine = "ggplot2")` or
  `dualplot_options(engine = "graphics")`.
- **Default ggplot2 theme**: Attach a default theme automatically to all
  `ggplot2` outputs via
  `dualplot_options(gg.theme = theme_monograph())`.
- **Unified parameter translation**: Pass either Base R (`col`, `pch`,
  `cex`, `lty`, `lwd`, `main`) or `ggplot2` (`colour`, `shape`, `size`,
  `linetype`, `linewidth`, `title`) aesthetic arguments to any
  `draw_*()` function; **dualplot** translates and filters them
  automatically for the active backend.
- **Unified legends**: Control legend visibility and placement across
  both engines using `legend = TRUE` / `FALSE`, inside corners
  (`"topright"`, `"topleft"`, `"bottomright"`, `"bottomleft"`), or
  outside margins (`"top"`, `"bottom"`, `"left"`, `"right"`).
