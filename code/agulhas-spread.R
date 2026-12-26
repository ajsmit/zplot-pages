# zplot version 2.1.0.9038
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
# Vary the position of a sample by one projected grid interval.
a <- zslab(file,"thetao",list(time=9))
offsets <- rbind(c(0,0),c(1,0),c(-1,0),c(0,1),c(0,-1))
at <- function(axis,shift) {
 i <- seq_along(axis)+shift
 i[i<1 | i>length(axis)] <- NA_integer_
 i
}
# Each output cell summarises the centre and its four neighbours on the centre grid.
stopifnot(identical(dim(a), c(length(y), length(x), length(h))))
s <- zspread(function(i) a[at(y,offsets[i,2]),at(x,offsets[i,1]),],
             5, minimum = 5, assume_aligned = TRUE)
dates_sd <- zspread(function(i) zslab(file,"thetao",list(time=i)),16,minimum=16)
path <- cbind(centre[9,1]+c(-490000,490000),centre[9,2])
pal <- c("#102752","#2466A3","#46C8C2","#FFDF8D","#F06251")
draw <- function(v,threshold,colour) {
 zlandscape(bed,width=2630,altitude=23,bearing=-9,exaggeration=61,rays=18,shading=22,
 ambient=.77,breaks=lev,colours=sea,medium=zmedium(v,x,y,h,band=c(threshold,20),opacity=.67,reference=30000,colour=colour),
 traces=segment(path[,1],path[,2],0,ink,6))
}
section <- function(v,top) zslice(v,path,x,y,h,limits=c(0,top),levels=seq(-1200,-50,5),
 contours=top/2,colours=pal,scale=c(1000,1),unit=c("km","m"),ink=ink)
page <- zplate(
 "A    /    Position sensitivity on 8 July    ·    spread ≥ 0.5 °C"=draw(s$sd,.5,"#FF8457"),
 "B    /    Variation through time    ·    spread ≥ 2 °C"=draw(dates_sd$sd,2,"#48F7DB"),
 "C    /    Five positions within 12 km    ·    0 to 1 °C"=section(s$sd,1),
 "D    /    Sixteen dates at four-day intervals    ·    0 to 4 °C"=section(dates_sd$sd,4),
 layout=matrix(1:4,2,byrow=TRUE),heights=c(2,1),
 title="Temperature in space and time",subtitle="04     /     CAPE BASIN     +     SAMPLING EXPERIMENT",
 tag="6 JUNE TO 5 AUGUST 1999     /     HEIGHT ×61",background=paper,ink=ink,accent="#5DE0C9",
 key=c("C   /   0"=pal[1],"0.25"=pal[2],"0.50"=pal[3],"0.75"=pal[4],"≥ 1 °C"=pal[5],
 "D   /   0"=pal[1],"1"=pal[2],"2"=pal[3],"3"=pal[4],"≥ 4 °C"=pal[5]),
 caption=c("GLORYS12V1 potential temperature   /   Copernicus Marine   /   ETOPO 2022   /   Equal Earth centred on 17°E",
 "Sample standard deviations for complete sets of positions or dates. The line through the 8 July centre marks both sections. White contours trace the thresholds in A and B."))
zsave(page,"agulhas-spread.pdf",420,297,dpi=320)
zsave(page,"agulhas-spread.png",420,297,dpi=135)
ncdf4::nc_close(nc)
