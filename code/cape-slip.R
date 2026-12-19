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
input <- archive("sections.zip", "ecb8650199f586748814b6829708f96f36c414fefe4e9bf5a26b8c9da6926bbe")
bed <- crop(height,ext(-840000,450000,-4275000,-3300000))
ref <- aggregate(bed,4)
bounds <- project(rast(input("bnds.tif")),ref,method="near")
b <- values(bounds)
# Combine sediment layers into one class, then retain the three crustal layers.
h <- seq(-66000,6000,500)
v <- vapply(h,function(level){
  i <- rowSums(b>=level)
  ifelse(i<3,NA,pmax(i-4,1))
},numeric(ncell(ref)))
cube <- as.array(setValues(rast(ref,nlyrs=length(h)),v))
x <- xFromCol(ref,seq_len(ncol(ref)))
y <- yFromRow(ref,seq_len(nrow(ref)))
strike <- 18*pi/180
dip <- 65*pi/180
down <- c(cos(strike)*cos(dip),-sin(strike)*cos(dip),-sin(dip))
along <- c(sin(strike),cos(strike),0)
point <- c(-148000,-3800000,0)
main <- rbind(c(-806000,-4060000),c(-190000,-3820000),c(405000,-3540000))
cross <- rbind(c(-365000,-3340000),c(-190000,-3820000),c(-30000,-4250000))
units <- c("Sediment"="#F6CC84","Upper crust"="#E68759","Middle crust"="#AF4663","Lower crust"="#42396D","Mantle"="#288080")
cut <- function(a,p) zslice(a,p,x,y,h,method="nearest",n=1050,levels=seq(-56000,4000,250),
                            colours=units,limits=c(1,5),scale=1000,unit="km")
plane <- function(d) zfault(cube,x,y,h,point,18,65,displacement=d)
strike_slip <- plane(144000*along)
scene <- zlandscape(bed,width=4180,bearing=14,altitude=17,opacity=.34,exaggeration=7,shading=22,
 section=list(cut(strike_slip,main),cut(strike_slip,cross)),lines=list(route(main,"#FFD757",6),route(cross,"#FFFAB9",6)))
page <- zplate(scene,"A    /    Reference"=cut(cube,main),
 "B    /    Normal   ·   10 km"=cut(plane(10000*down),main),
 "C    /    Reverse   ·   10 km"=cut(plane(-10000*down),main),
 "D    /    Along strike   ·   144 km"=cut(strike_slip,main),
 layout=matrix(c(1,1,1,1,2:5),2,byrow=TRUE),heights=c(2.6,1),key=units,
 title="Slip beneath the Cape",subtitle="06     /     GEOLOGICAL EXPERIMENT     +     CRUST1.0",
 tag="PRESCRIBED MOTION     /     HEIGHT ×7",
 caption=c("CRUST1.0 interfaces at 1°   /   ETOPO 2022   /   Equal Earth centred on 17°E   /   Strike 18° clockwise from grid north and dip 65° to the right",
 "The oblique view shows D. Sections follow the gold line from west to east. Slip is hypothetical. The surface remains fixed and samples outside the source volume are blank."))
zsave(page,"cape-slip.pdf",420,297,dpi=320)
zsave(page,"cape-slip.png",420,297,dpi=135)
