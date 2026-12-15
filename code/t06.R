# Find the right water column
library(zplot)

# Inspect before selecting
f <- rzarr::zarr_example_netcdf("profiles")
nc <- ncdf4::nc_open(f)
print(lapply(nc$dim,function(d) head(d$vals)))
print(nc$var$temperature$units)
lon <- nc$dim$lon$vals[2]
ncdf4::nc_close(nc)

# Keep latitude and depth
section <- function(i,name) zplot(f,variable="temperature",
  index=list(lon=2,time=i),title=name,contours=c(285,288,290),
  contour_labels=TRUE,label="Potential temperature (K)",cmap="tide")
jan <- section(1,"January 2020")
jul <- section(7,"July 2020")
fig <- zfigure(jan,jul,ncol=2,share=TRUE,font=9)

zsave(fig, "t06.png", 176, 115, dpi = 180)

# Use a coordinate selection for the same longitude. Test whether indexing and coordinate selection return identical January values.
p <- zplot(f,variable="temperature",at=list(lon=lon),index=list(time=1))
stopifnot(identical(p$z,jan$z))
print(lon)
