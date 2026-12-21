# Compare one quality-controlled Argo cast with monthly GODAS potential temperature.
# The float observation may have contributed to the analysis. This comparison
# illustrates sampling differences and cannot establish independent model skill.
library(zplot)
station <- Sys.getenv("ZPLOT_CAST", tempfile(fileext=".nc"))
if (!file.exists(station)) {
    download.file("https://data-argo.ifremer.fr/dac/coriolis/3901903/profiles/D3901903_112.nc",
                  station, mode="wb")
}
stopifnot(digest::digest(file=station,algo="sha256") ==
          "2feba9481256d8ef9629741c5de81c203967487ca774f03b23f9bdf88f5c56fa")
nc <- ncdf4::nc_open(station)
get_cast <- function(key) ncdf4::ncvar_get(nc,key)
lon <- get_cast("LONGITUDE")[1]
lat <- get_cast("LATITUDE")[1]
stopifnot(substr(get_cast("POSITION_QC"),1,1)=="1",
          as.Date(floor(get_cast("JULD")[1]),origin="1950-01-01")==as.Date("2020-01-02"))
adjusted <- function(key) {
    name <- paste0(key,"_ADJUSTED")
    v <- get_cast(name)[,1]
    qc <- strsplit(get_cast(paste0(name,"_QC"))[1],"")[[1]]
    v[qc!="1"] <- NA_real_
    v
}
pressure <- adjusted("PRES")
salinity <- gsw::gsw_SA_from_SP(adjusted("PSAL"),pressure,lon,lat)
theta <- gsw::gsw_pt0_from_t(salinity,adjusted("TEMP"),pressure)
depth <- -gsw::gsw_z_from_p(pressure,lat)
ncdf4::nc_close(nc)
i <- which.min(ifelse(is.finite(theta),abs(depth-5),Inf))
station <- data.frame(lon,lat,K=theta[i]+273.15)
print(data.frame(station,pressure=pressure[i],depth=depth[i],degC=theta[i]))

file <- rzarr::zarr_example_netcdf("profiles")
source_map <- zplot(file,variable="temperature",index=list(time=1,depth=1),
                    cmap="thermal") |> zlabels(label = "Potential temperature (K)")
pick <- zaction(zexplore(source_map,data=file),"select",x=lon,y=lat)$inspection
print(c(lon=pick$x,lat=pick$y,monthly_K=pick$value))
convert <- function(p) zconvert(p,"degC",function(v) v-273.15)
map <- source_map |>
    zmark(c(12.5,lon,16.5),c(-34,lat,-29),"line",colour="white",below_layers=TRUE) |>
    zlayer(station,source_crs=4326,fill_by="K",units="K",scale="field",size_mm=3.7) |>
    convert() |> zscale(limits=c(9,22)) |> zlabels(title="January at 5 m")
section <- ztransect(file,c(seq(12.5,lon,length.out=6),seq(lon,16.5,length.out=8)[-1]),
                     c(seq(-34,lat,length.out=6),seq(lat,-29,length.out=8)[-1]),
                     variable="temperature",index=list(time=1)) |>
    convert() |> zscale(limits=c(9,22),cmap=map$palette) |> zlabels(label=map$label,title="January along the route")
section <- zreference(section,vertical=section$transect$distance[6],colour="white",linetype=2)
use <- which(is.finite(theta) & depth<250)
use <- use[seq(1,length(use),by=5)]
profile <- convert(pick$linked$profile) |>
    zmark(theta[use],depth[use],colour="#AB421E",size_mm=1.1) |>
    zlabels(title="January profile",xlab="Potential temperature (°C)")
series <- convert(pick$linked$series) |>
    zlabels(title="2020 monthly means at 5 m",ylab="Potential temperature (°C)") |>
    zmark(as.Date("2020-01-02"),theta[i],colour="#AB421E",size_mm=2.5)
fig <- zfigure(map,section,profile,series,ncol=2,share=TRUE)
dir.create("output",showWarnings=FALSE)
proof <- zsave(fig,"output/ocean.png",180,162,dpi=205,layout_report=TRUE)
print(proof$issues)
nc <- ncdf4::nc_open(file)
direct <- ncdf4::ncvar_get(nc,"temperature")
ncdf4::nc_close(nc)
cell <- c(pick$column,pick$row)
same <- function(a,b) isTRUE(all.equal(as.numeric(a),as.numeric(b)))
stopifnot(same(pick$linked$profile$x,direct[cell[1],cell[2],,1]),
          same(pick$linked$series$y,direct[cell[1],cell[2],1,]),
          same(map$z,t(direct[,,1,1])-273.15))
for (k in seq_len(nrow(section$transect))) {
    ix <- which.min(abs(section$transect$x[k]-map$x))
    iy <- which.min(abs(section$transect$y[k]-map$y))
    stopifnot(same(section$z[,k],direct[ix,iy,,1]-273.15))
}
stopifnot(!nrow(proof$issues),isTRUE(all.equal(as.numeric(section$z[,6]),profile$x,check.attributes=FALSE)))
