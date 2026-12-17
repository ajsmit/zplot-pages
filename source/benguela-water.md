The [NOAA GODAS](https://www.psl.noaa.gov/mddb2/makePlot.html?variableID=157955) example distributed with rzarr contains potential temperature at 25 levels in 2020. The script converts kelvin to degrees Celsius and projects the horizontal grid. The two sections sample the same path through the January and July volumes. The small source grid limits the horizontal detail of the sections.

The method uses trilinear interpolation and retains missing values where required neighbours are absent. A single year describes a comparison between months. Estimating a seasonal climatology would require several years.

Install **rzarr** and **ncdf4** for this example. Try `print(sample_month(4))` to draw April on the same scale. Both distance and height use metres internally. The axes display kilometres horizontally and metres vertically.
