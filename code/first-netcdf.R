# zplot version 2.1.0.9032
# The first figure exercise needs only zplot and ncdf4.
library(zplot)
days <- as.Date("2020-01-01") + 0:5
lat <- -34:-32
lon <- 16:19
sst <- array(NA_real_, c(6, 3, 4))
for (i in seq_along(days)) {
    sst[i,,] <- outer(lat, lon, function(y, x) 18 + (y + 33)/2 + 1.5*sin(i - (x - 16)))
}

axes <- list(ncdf4::ncdim_def("time", "days since 2020-01-01", 0:5),
             ncdf4::ncdim_def("lat", "degrees_north", lat),
             ncdf4::ncdim_def("lon", "degrees_east", lon))
file <- tempfile(fileext = ".nc")
nc <- ncdf4::nc_create(file, ncdf4::ncvar_def("sst", "degC", axes, prec = "double"))
tryCatch(ncdf4::ncvar_put(nc, "sst", sst), finally = ncdf4::nc_close(nc))

station <- zplot(file, variable = "sst", at = list(lat = -33, lon = 17))
map <- zplot(file, variable = "sst", at = list(time = days[1]), cmap = "thermal")
stopifnot(all(station$y == sst[,2,2]), all(map$z == sst[1,,]))
survey <- zfigure(zmark(map, station, colour = "black"), station, ncol = 2)
print(zdescribe(survey))
print(survey)
