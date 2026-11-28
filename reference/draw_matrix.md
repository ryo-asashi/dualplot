# Draw Matrix Heatmaps

Renders a 2D numeric matrix as a tiled heatmap. Following
[`image()`](https://rdrr.io/r/graphics/image.html), matrix rows are
mapped to the x-axis and columns to the y-axis.

## Usage

``` r
draw_matrix(
  z,
  xticks = rownames(z),
  yticks = colnames(z),
  zlim = NULL,
  middle = 0,
  ...,
  main = NULL,
  sub = NULL,
  xlab = NULL,
  ylab = NULL,
  theme = NULL,
  legend = NULL,
  legend.title = NULL,
  engine = getOption("dualplot.engine", "graphics")
)
```

## Arguments

- z:

  numeric matrix of values to plot (rows map to x, columns to y).

- xticks, yticks:

  optional character vectors of tick labels for the x-axis (rows) and
  y-axis (columns). Default to `rownames(z)` and `colnames(z)`.

- zlim:

  optional numeric vector of length 2 for color scale limits.

- middle:

  numeric midpoint for diverging color themes (default `0`).

- ...:

  additional graphical parameters.

- main, sub, xlab, ylab:

  optional plot titles and axis labels.

- theme:

  optional color theme name or `"colortheme"` object.

- legend:

  logical or character legend position.

- legend.title:

  optional title string for the legend.

- engine:

  graphics backend: `"graphics"` or `"ggplot2"`.

## Value

Invisibly returns `NULL` for `"graphics"`, or a `"ggplot"` object for
`"ggplot2"`.

## Examples

``` r
cm <- cor(mtcars[, 1:5])
draw_matrix(cm, theme = "azurerose", legend = "right", legend.title = "Corr")


if (requireNamespace("ggplot2", quietly = TRUE)) {
  draw_matrix(cm, theme = "azurerose", legend.title = "Corr", engine = "ggplot2")
}
```
