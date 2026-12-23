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
z <- crop(height,ext(-2520000,-1740000,3690000,4026000))
lights <- data.frame(azimuth=c(303,73),elevation=c(19,24),weight=c(5,2),
                  colour=c("#FF9952","#568CF4"),trace=TRUE,radius=c(2,4))
view <- function(a,b,width) zlandscape(a,width=width,altitude=48,bearing=349,
   perspective=.22,exaggeration=22,shading=18,ambient=.14,lights=lights,rays=24,
   receiver="slope",bounce=if(b) .76 else 0,bounces=max(1,b),occlusion=.79,
   colours=c("#243554","#514567","#D36B58","#F0A768","#FFEFB9","#F6F5EE"),
   breaks=c(-500,0,900,1900,3200,4300))
focus <- crop(z,ext(-2274000,-1992000,3780000,3936000))
sheet <- zplate(view(z,5,4800),"Direct and ambient light"=view(focus,0,1670),
    "One diffuse reflection"=view(focus,1,1670),"Five diffuse reflections"=view(focus,5,1670),
    layout=rbind(c(1,1,1),2:4),heights=c(2,1),
    title="Reflected light in the High Atlas",subtitle="09    /    MOROCCO     +     THE ATLAS MOUNTAINS",
    tag="WARM WESTERN LIGHT     /     COOL EASTERN LIGHT",
    background="#16162A",ink="#F9E8D4",accent="#F49C6E",
    caption=c("NOAA ETOPO 2022   /   3 km grid   /   Equal Earth centred on 17°E   /   Height ×22   /   Shading ×18",
    "The main view includes five reflections. The three smaller views use the same central crop, camera, exposure and light sources. The reflector is neutral."))
zsave(sheet, 'atlas-light.pdf', 420, 297, dpi=320)
zsave(sheet, 'atlas-light.png', 420, 297, dpi=135)
