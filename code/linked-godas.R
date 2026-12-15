# Data supplied with rzarr. Read one map at a time in panel order.
library(zplot)
file <- rzarr::zarr_example_netcdf("profiles")
read_session <- function(data,source) {
    field <- function(t=1,k=1) zplot(data,variable="temperature",index=list(depth=k,time=t),
        cmap="thermal",label="Temperature (K)")
    series <- lapply(1:12,function(t) field(t=t))
    profiles <- lapply(1:25,function(k) field(k=k))
    time <- do.call(c,lapply(series,function(a) a$selection$time))
    depth <- unlist(lapply(profiles,function(a) a$selection$depth))
    first <- series[[1]]
    values <- function(panels) {
        stopifnot(all(vapply(panels,function(a)
            identical(a$x,first$x) && identical(a$y,first$y) && identical(a$units,"K"),logical(1))))
        simplify2array(lapply(panels,function(a) a$z))
    }
    p <- zmap(first,projection="mercator",coast=FALSE)
    zexplore(p,series=values(series),profiles=values(profiles),time=time,depth=depth,
        source=source,attribution="NOAA GODAS via rzarr. January 2020 at 5 m. Depth in metres.") |>
        zaction("vertex",x=12.5,y=-33) |>
        zaction("vertex",x=15.5,y=-31)
}
ref <- read_session(file,"NetCDF")
image_hash <- function(s) {
    f <- tempfile(fileext=".png")
    zsave(zviews(s),f,185,162,dpi=240)
    unname(tools::md5sum(f))
}
reference <- image_hash(ref)
for (version in 2:3) {
    store <- rzarr::zarr_from_netcdf(file,tempfile(),"temperature",format=version)
    s <- read_session(rzarr::zarr_lazy(store,"temperature"),paste("Zarr",version))
    stopifnot(isTRUE(all.equal(s$series,ref$series)),isTRUE(all.equal(s$profiles,ref$profiles)),
        isTRUE(all.equal(s$time,ref$time)),isTRUE(all.equal(s$depth,ref$depth)),
        isTRUE(all.equal(s$plot$x,ref$plot$x)),isTRUE(all.equal(s$plot$y,ref$plot$y)),
        isTRUE(all.equal(zviews(s)$items[-1],zviews(ref)$items[-1])),
        identical(image_hash(s),reference))
    message("Zarr ",version," matches the NetCDF figure ",reference)
}
stopifnot(is.finite(ref$inspection$value))
print(ref$inspection)
dir.create("output",showWarnings=FALSE)
zsave(zviews(ref),"output/linked-godas.pdf",185,162)
if (interactive()) print(zstudio(ref))
