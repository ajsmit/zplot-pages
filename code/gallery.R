dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the repository root with zplot and rzarr installed.
library(zplot)
library(rzarr)

args <- commandArgs(trailingOnly = TRUE)
if (!length(args)) {
    source_file <- tempfile(fileext = ".nc")
    url <- paste0("https://psl.noaa.gov/thredds/fileServer/Datasets/noaa.ersst.v5/",
                  "sst.mon.ltm.1991-2020.nc")
    download.file(url, source_file, mode = "wb")
} else source_file <- args[1]
check_netcdf <- function(path) {
    magic <- readBin(path, "raw", n = 4)
    stopifnot(identical(magic[1:3], charToRaw("CDF")) ||
              identical(magic, as.raw(c(137, 72, 68, 70))))
}
check_netcdf(source_file)
dir.create("output", showWarnings = FALSE)
write_figure <- function(fig, name, width, height) {
    zsave(fig, file.path("man/figures", paste0(name, ".png")), width, height, dpi = 180)
    zsave(fig, file.path("output", paste0(name, ".pdf")), width, height, dpi = 300)
}

world <- zmap(source_file, variable = "sst", index = list(time = 1),
              projection = "equalearth", cmap = "thermal", limits = c(-2, 32),
              label = "Sea surface temperature (\u00b0C)")
write_figure(zfigure(world, title = "January sea surface temperature",
                      subtitle = "Monthly mean for 1991\u20132020",
                      caption = "NOAA ERSST v5     /     Equal Earth projection     /     Grey indicates missing values"),
             "earth", 190, 138)

store <- zarr_example(example = "ostia")
sst <- zarr_lazy(store, "sea_surface_temperature")
map <- zplot(sst, at = list(time = "2019-11-15"), contours = 20, contour_labels = TRUE, cmap = "thermal",
             title = "a    15 November 2019")
section <- zplot(sst, index = list(lon = 30), contours = 20, contour_labels = TRUE, cmap = "thermal",
                 title = "b    Along 11.475\u00b0E", xlab = "November 2019")
stopifnot(abs(map$x[30] - 11.475) < 1e-5, identical(map$z[, 30], section$z[, 15]))
days <- as.Date("2019-11-01") + c(0, 14, 29)
sequence_plot <- zpanels(sst, "time", days, ncol = 3,
                         at = list(lon = c(10.5, 13.5), lat = c(-18.5, -15.5)),
                         titles = c("a    1 November", "b    15 November", "c    30 November"),
                         title = "The Angola\u2013Benguela front in November 2019",
                         subtitle = "Daily sea surface temperature",
                         caption = "UK Met Office OSTIA     /     White lines mark 20 \u00b0C     /     Grey indicates missing values",
                         cmap = "thermal", contours = 20, limits = c(16, 28))
middle <- sequence_plot$panels[[2]]
stopifnot(identical(middle$z, map$z[11:70, 11:70]),
          identical(middle$selection$time, days[2]))
write_figure(sequence_plot, "sequence", 210, 119)
unlink(store, recursive = TRUE)
write_figure(zfigure(map, section, ncol = 2, share = TRUE,
                      title = "Angola\u2013Benguela front",
                      subtitle = "Daily sea surface temperature in November 2019",
                      caption = "UK Met Office OSTIA     /     White lines mark 20 \u00b0C     /     Grey indicates missing values"),
             "ocean", 210, 133)

nc <- zarr_example_netcdf("profiles")
section <- zplot(nc, variable = "temperature", index = list(lon = 2, time = 1),
                 title = "a    January 2020", contours = c(285, 288, 290),
                 label = "Potential temperature (K)", cmap = "tide")
winter <- zplot(nc, variable = "temperature", index = list(lon = 2, time = 7),
                title = "b    July 2020", contours = c(285, 288, 290),
                label = "Potential temperature (K)", cmap = "tide")
coords <- ncdf4::nc_open(nc)
stopifnot(coords$dim$lon$vals[2] == 13.5,
          all(format(as.Date(coords$dim$time$vals[c(1, 7)], origin = "2020-01-01"), "%m") ==
              c("01", "07")))
ncdf4::nc_close(coords)
write_figure(zfigure(section, winter, ncol = 2, share = TRUE,
                      title = "The water column at 13.5\u00b0E",
                      subtitle = "Monthly mean potential temperature off southern Africa",
                      caption = "NOAA GODAS     /     White contours at 285, 288 and 290 K"),
             "depth", 210, 128)

air_file <- if (length(args) > 1L) args[2] else {
    path <- tempfile(fileext = ".nc")
    download.file(paste0("https://psl.noaa.gov/thredds/fileServer/Datasets/",
                         "ncep.reanalysis.derived/pressure/air.mon.ltm.1991-2020.nc"),
                  path, mode = "wb")
    path
}
check_netcdf(air_file)
air_data <- ncdf4::nc_open(air_file)
starts <- ncdf4::ncvar_get(air_data, "climatology_bounds")[1, c(1, 7)]
stopifnot(air_data$var$air$units == "degC",
          air_data$dim$level$units == "millibar",
          ncdf4::ncatt_get(air_data, "time", "climo_period")$value == "1991/01/01 - 2020/12/31",
          all(as.Date(starts / 24, origin = "1800-01-01") == as.Date(c("1991-01-01", "1991-07-01"))))
ncdf4::nc_close(air_data)
atmosphere <- function(month, title) {
    zplot(air_file, variable = "air", at = list(lon = 330), index = list(time = month),
          title = title, label = "Air temperature (\u00b0C)", ylab = "Pressure (hPa)",
          cmap = "thermal", contours = c(-60, -40, -20, 0), limits = c(-95, 30))
}
jan <- atmosphere(1, "a    January")
jul <- atmosphere(7, "b    July")
stopifnot(jan$ydown, jul$ydown, min(jan$z, jul$z) >= -95, max(jan$z, jul$z) <= 30)
write_figure(zfigure(jan, jul, ncol = 2, share = TRUE,
                      title = "Air temperature along 30\u00b0W",
                      subtitle = "Monthly means on pressure surfaces, 1991\u20132020",
                      caption = "NCEP/NCAR Reanalysis     /     White contours at -60, -40, -20 and 0 \u00b0C"),
             "atmosphere", 210, 135)

flowers <- zplot(iris, "Sepal.Length", "Petal.Length", group = "Species",
                 title = "a    Iris morphology", xlab = "Sepal length (cm)", ylab = "Petal length (cm)")
ozone <- transform(airquality, date = as.Date(sprintf("1973-%02d-%02d", Month, Day)))
air <- zplot(ozone, "date", "Ozone", type = "line", colour = "#116D76",
             title = "b    New York, 1973", xlab = "Sampling date", ylab = "Ozone (ppb)")
write_figure(zfigure(flowers, air, ncol = 2,
                      caption = "R datasets     /     Anderson's iris measurements and New York air quality records"),
             "observations", 210, 100)
