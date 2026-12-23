# zplot version 2.1.0.9036
library(zplot)
library(zplot3d)
library(terra)
read_grid <- function(name, sha) {
  f <- file.path(Sys.getenv("ROOT","."),"data",paste0(name,".tif"))
  if (!file.exists(f)) {
    f <- tempfile(fileext=".tif")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/",name,".tif"),f,mode="wb")
  }
  stopifnot(digest::digest(file=f,algo="sha256")==sha)
  r <- rast(f,guessCRS=FALSE)
  if(!nzchar(crs(r))) crs(r) <- "+proj=eqearth +lon_0=17 +datum=WGS84 +units=m"
  r
}
height <- read_grid("africa-relief","77c95262bb6a7e7ecb6dd75327a4179fa1dcf0a941563885e4c7259b8beb8db0")
eq <- crs(height)
xy <- function(lon,lat) project(cbind(lon,lat),"EPSG:4326",eq)
route <- function(p,colour="#FFDB73",width=5) {
  geom <- sf::st_sfc(sf::st_linestring(p),crs=eq)
  list(geometry=geom,width=width,colour=colour)
}
archive <- function(name,sha) {
  f <- file.path(Sys.getenv("ROOT","."),"data",name)
  if (!file.exists(f)) {
    f <- tempfile(fileext=".zip")
    download.file(paste0("https://ajsmit.github.io/zplot-pages/data/",name),f,mode="wb")
  }
  stopifnot(digest::digest(file=f,algo="sha256")==sha)
  path <- tempfile()
  unzip(f,exdir=path)
  function(name) file.path(path,name)
}
input <- archive("sections.zip","ecb8650199f586748814b6829708f96f36c414fefe4e9bf5a26b8c9da6926bbe")
model <- function(ref) project(rast(input("bnds.tif"))[[c(3,6,7,8,9)]],ref,method="near")
units <- c("Sediments"="#E7B658","Upper crust"="#D27047","Middle crust"="#9E415A",
           "Lower crust"="#553459","Mantle"="#262945")
z <- crop(height,ext(555000,2115000,-1320000,270000))
r <- model(z)
p <- xy(c(28,29.4,29.2,30.6,30.2,32,33),c(1,-1,-3,-4.8,-6,-7,-9.5))
# A smooth path gives continuous local directions for the inclined sections.
d <- c(0,cumsum(sqrt(rowSums(diff(p)^2))))
p <- apply(p,2,function(a) stats::spline(d,a,n=160,method="natural")$y)
pal <- c("Sediments"="#E9D783","Upper crust"="#B6D6B8","Middle crust"="#6DB4AE",
         "Lower crust"="#33738B","Mantle"="#203950")
map <- zlandscape(z,altitude=90,perspective=0,shading=17,rays=30,width=2450,
        lines=list(route(p,"#A12317",7)),
        sites=data.frame(x=p[c(1,7),1],y=p[c(1,7),2],label=c("A","B")))
slice <- function(angle) zslice(r,p,levels=seq(-52000,4000,250),
        method="contacts",colours=pal,n=860,dip=angle,scale=1000,unit="km")
sheet <- zplate("A to B   /   North at top"=map,"45° dip to the right"=slice(45),
    "Vertical"=slice(90),"45° dip to the left"=slice(135),
    layout=cbind(rep(1,3),2:4),widths=c(1,.96),key=pal,
    title="One route, three sections",subtitle="02    /    THE WESTERN BRANCH",tag="INCLINATION AT A COMMON DATUM",
    caption=c("CRUST1.0 model layers   /   NOAA ETOPO 2022   /   Equal Earth centred on 17°E",
    "All sections intersect the red route at sea level. At 40 km depth the inclined samples lie 40 grid kilometres to either side. Dip describes the cut through the model."))
zsave(sheet, 'rift-dip.pdf', 420, 297, dpi=320)
zsave(sheet, 'rift-dip.png', 420, 297, dpi=135)
