## Where are estimates supported by observations?

The [World Ocean Atlas 2023](https://www.ncei.noaa.gov/products/world-ocean-atlas) reports observation counts and estimated standard errors on the same one-degree grid. The annual temperature fields cover 1955 to 2022. The count applies to one grid square at one standard depth. A single profile can contribute at several depths.

The upper panels show two selected ranges. Green marks at least 150 observations. Orange marks an estimated standard error of at least 0.02 °C in the objectively analysed field. Each lower panel follows the white line on the view above. The input variables are `t_dd` and `t_sea`.

The preparation uses the nearest atlas cell horizontally and selects standard depths at 50 m intervals. The projected grid and interpolated volume can smooth an edge in the view. The source estimates retain their one-degree resolution. Change the thresholds in `view()` to explore the extent of either region.
