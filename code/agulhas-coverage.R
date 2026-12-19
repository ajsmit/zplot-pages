# zplot version 2.1.0.9032
library(zplot)
library(zplot3d)
library(terra)
read_grid <- function(name, sha) {
  f <- file.path(Sys.getenv("ROOT", "."), "data", paste0(name, ".tif"))
  if (!file.exists(f)) {
    f <- tempfile(fileext = ".tif")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/", name, ".tif"), f, mode = "wb")
  }
  stopifnot(digest::digest(file = f, algo = "sha256") == sha)
  r <- rast(f, guessCRS = FALSE)
  if (!nzchar(crs(r))) crs(r) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
  r
}
height <- read_grid("africa-relief", "77c95262bb6a7e7ecb6dd75327a4179fa1dcf0a941563885e4c7259b8beb8db0")
eq <- crs(height)
xy <- function(lon, lat) project(cbind(lon, lat), "EPSG:4326", eq)
route <- function(p, colour = "#FFDB73", width = 5) {
  geom <- sf::st_sfc(sf::st_linestring(p), crs = eq)
  list(geometry = geom, width = width, colour = colour)
}
archive <- function(name, sha) {
  f <- file.path(Sys.getenv("ROOT", "."), "data", name)
  if (!file.exists(f)) {
    f <- tempfile(fileext = ".zip")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/", name), f, mode = "wb")
  }
  stopifnot(digest::digest(file = f, algo = "sha256") == sha)
  path <- tempfile()
  unzip(f, exdir = path)
  function(name) file.path(path, name)
}
input <- archive("agulhas.zip", "5327d4cf9c166d7249cd386077f17ee700231df52da14810e185552b0cbde5eb")
file <- input("ring.nc")
nc <- ncdf4::nc_open(file)
read <- function(k) ncdf4::ncvar_get(nc,k)
x <- nc$dim$x$vals
y <- nc$dim$y$vals
h <- nc$dim$z$vals
dates <- as.Date(nc$dim$time$vals,origin="1950-01-01")
centre <- xy(read("longitude"),read("latitude"))
surface <- function(k,i) t(ncdf4::ncvar_get(nc,k,c(1,1,i),c(-1,-1,1)))
bed <- crop(height,ext(-744000,456000,-5160000,-3960000))
sea <- c("#102442","#235378","#468A9E","#96D6CA","#D1E2B1","#E9B469","#B56649","#FBD7A0")
lev <- c(-5400,-4000,-2400,-800,-1,0,900,2300)
ink <- "#F1F3E7"
paper <- "#08192A"
gold <- "#FFE09A"
segment <- function(x,y,z,colour,width) {
 j <- seq_len(length(x)-1)
 data.frame(x=x[j],y=y[j],z=z,xend=x[j+1],yend=y[j+1],zend=z,colour=colour,width=width,arrow=FALSE)
}
# Compare sampling support with the atlas estimate of analysis error.
a <- readRDS(input("climate.rds"))
z <- seq(-1200,0,50)
wet <- as.matrix(resample(bed,rast(nrow=length(y),ncol=length(x),ext=ext(min(x)-6000,max(x)+6000,min(y)-6000,max(y)+6000),crs=eq)),wide=TRUE)[length(y):1,]
ll <- project(as.matrix(expand.grid(y=y,x=x)[,2:1]),eq,"EPSG:4326")
id <- cbind(round(ll[,2]-min(a$y))+1,round(ll[,1]-min(a$x))+1)
field <- function(v) {
 r <- array(vapply(match(z,a$z),function(k) v[,,k][id],numeric(nrow(id))),c(length(y),length(x),length(z)))
 stopifnot(identical(r[30,48,],as.numeric(v[id[30+47*length(y),1],id[30+47*length(y),2],match(z,a$z)])))
 for(k in seq_along(z)) r[,,k][wet>=z[k]] <- NA
 r
}
count <- field(a$count)
error <- field(a$error)
path <- rbind(c(-720000,-4640000),c(426000,-4640000))
view <- function(v,band,ink) zlandscape(bed,width=2550,exaggeration=78,altitude=23,
 bearing=-8,shading=24,ambient=.72,breaks=lev,colours=sea,perspective=.08,
 medium=zmedium(v,x,y,z,band=band,colour=ink,opacity=.77,reference=45000),
 traces=segment(path[,1],path[,2],0,"#FFF8DE",6))
sample_section <- function(v,limits,pal) zslice(v,path,x,y,z,levels=z,method="nearest",
 n=650,limits=limits,colours=pal,scale=c(1000,1),unit=c("km","m"))
cnt <- c("0"="#EAF4DE","50"="#80D0AA","100"="#2FA59A","150"="#25637A","200+"="#152C59")
err <- c("0"="#F9EECA","0.01"="#F6BE70","0.02"="#EA704D","0.03"="#B6334D","≥0.04 °C"="#4E183B")
plate <- zplate("A    /    At least 150 temperature observations"=view(count,c(150,5000),"#24F0B8"),
 "B    /    Standard error of the analysis ≥ 0.02 °C"=view(error,c(.02,1),"#FF694D"),
 "C    /    Number of observations per cell and depth"=sample_section(count,c(0,200),cnt),
 "D    /    Estimated standard error   ·   °C"=sample_section(error,c(0,.04),err),
 layout=matrix(1:4,2,byrow=TRUE),heights=c(2.1,1),
 title="Where temperature was sampled",subtitle="03     /     CAPE BASIN     +     WORLD OCEAN ATLAS 2023",
 tag="1955 TO 2022     /     HEIGHT ×78",key=c(cnt,err),
 caption=c("Annual temperature statistics   /   NOAA World Ocean Atlas 2023 at 1°   /   ETOPO 2022   /   Equal Earth centred on 17°E",
 "White lines mark the sections. The lower panels use the nearest atlas cell at each point. Blank intervals indicate missing estimates. The volume colours show threshold ranges."))
zsave(plate,"agulhas-coverage.pdf",420,297,dpi=320)
zsave(plate,"agulhas-coverage.png",420,297,dpi=135)
ncdf4::nc_close(nc)
