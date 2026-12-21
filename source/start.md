## Start with R

If you have a local copy of the repository, run `R CMD INSTALL .` in a terminal. You will need **Rcpp** and the tools for compiling R packages. If you have access to the private repository, you can also install **zplot** from GitHub.

```r
remotes::install_github("ajsmit/zplot", ref = "@revision", upgrade = "never")
library(zplot)

zplot(volcano, contours = c(120, 150, 180), cmap = "forest") |>
  zlabels(label = "Elevation (m)")
```

To revise the wording, keep the field and change only the labels you need.

```r
hill <- zplot(volcano) |> zdeclare(units = "m")
hill |>
  zlabels(title = "Maunga Whau", subtitle = "Elevation above sea level",
          xlab = "Column", ylab = "Row", source = "Source: R datasets, volcano")
```

Use [zlabels()](reference/zlabels.html) for titles and the source credit. Use [zaxes()](reference/zaxes.html) for tick positions and the text beside each tick. [Lesson 1](tutorials/t01.html) shows how to check the position of the summit.

The columns of a matrix run along the *x* axis and the first row is at the bottom. To show real positions, supply a named list with the coordinates of the cell centres, in the same order as the dimensions of the array.

```r
sites <- zplot(iris, "Sepal.Length", "Petal.Length", group = "Species") |>
  zlabels(xlab = "Sepal length (cm)", ylab = "Petal length (cm)")
sites
```

If you supply a data frame, **zplot** draws a scatter plot. Use `type = "line"` to join the observations in the order of the rows. The line is broken wherever a measurement is missing.

![Iris dimensions by species and a daily ozone series with gaps](img/observations.png)
