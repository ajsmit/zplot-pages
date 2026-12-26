# zplot version 2.1.0.9037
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
temp <- c("4 °C"="#303867","8 °C"="#266B9C","12 °C"="#44B8B5","16 °C"="#FFD78B","20 °C"="#E65A45")
salt <- c("34.2"="#393061","34.6"="#367BAD","35.0"="#7BD4BC","35.4"="#F9DE8D","35.8"="#CE5746")
frame <- function(i,res=4100,engine="cpu") {
 theta <- zslab(file,"thetao",list(time=i))
 sal <- zslab(file,"so",list(time=i))
 p <- centre[i,]
 path <- cbind(p[1]+c(-270000,270000),p[2])
 # Keep the warmer saline core visible through the temperature surface.
 water <- list(
 zmedium(theta,x,y,h,level=12,colour="#35E4DC",opacity=.36),
 zmedium(sal,x,y,h,band=c(35.45,36),colour="#FF7151",opacity=.43,reference=36000))
 seeds <- as.matrix(expand.grid(x=seq(-648000,396000,87000),y=seq(-5088000,-4020000,89000),z=0))
 flow <- zflow3d(surface("u",i),surface("v",i),x=x,y=y,z=0,seeds=seeds,
 step=7200,steps=23,colour=ink,width=res/980,arrows=21)
 # Positive sea-level anomaly contours and the west to east section.
 high <- grDevices::contourLines(x,y,t(surface("sla",i)),levels=.3)
 contours <- do.call(rbind,lapply(high,function(g) segment(g$x,g$y,0,gold,res/640)))
 line <- segment(path[,1],path[,2],0,"#FFFFFF",res/550)
 track <- if (i>1) segment(centre[1:i,1],centre[1:i,2],0,"#FA7DB0",res/550)
 labels <- data.frame(x=c(p[1],xy(18.42,-33.95)[1]),y=c(p[2],xy(18.42,-33.95)[2]),z=c(0,600),
 label=c("Ring centre","Cape Town"))
 scene <- zlandscape(bed,width=res,engine=engine,altitude=17,bearing=-10,perspective=.1,
  shading=26,exaggeration=62,ambient=.77,rays=16,breaks=lev,colours=sea,
  medium=water,traces=rbind(flow[,names(line)],contours,line,track),sites=labels)
 cut <- function(v,pal,limits) zslice(v,path,x,y,h,levels=seq(-1200,-50,5),colours=pal,
  limits=limits,contours=if(limits[1]==4) c(8,12,16) else c(34.6,35,35.4),scale=c(1000,1),unit=c("km","m"),ink=ink,n=760,
  observations=data.frame(distance=270000,height=-85,colour="white",size=1.8))
 zplate(scene,"A    /    Potential temperature   ·   °C"=cut(theta,temp,c(4,20)),
 "B    /    Practical salinity"=cut(sal,salt,c(34.2,35.8)),
 title="Following an Agulhas ring",subtitle="01     /     CAPE BASIN     +     META 276154   ·   27",
 tag=paste(format(dates[i],"%d %B %Y"),"    /    HEIGHT ×62"),
 layout=matrix(c(1,1,2,3),2,byrow=TRUE),heights=c(2.6,1),background=paper,ink=ink,accent="#53E2CF",
 key=c("12 °C surface"="#35E4DC","Salinity ≥ 35.45"="#FF7151","+0.30 m"=gold,"Track"="#FA7DB0",temp[c(1,3,5)],salt[c(1,3,5)]),
 caption=c("DUACS surface geostrophic streamlines and sea-level anomaly   /   SSALTO/DUACS META4.0 DT via AVISO+   /   GLORYS12V1   /   ETOPO 2022   /   Equal Earth 17°E",
 "The white line spans 540 km from grid west to east. Dots mark the ring centre at 270 km along each section. Isolines mark 8, 12 and 16 °C in A and 34.6, 35.0 and 35.4 in B."))
}
plate <- frame(9)
zsave(plate,"agulhas-ring.pdf",420,297,dpi=320)
zsave(plate,"agulhas-ring.png",420,297,dpi=135)
# Set ZPLOT_RING_MOVIE=yes to render all 16 dates.
if (Sys.getenv("ZPLOT_RING_MOVIE")=="yes") {
 movie <- zmovie(function(i) frame(i,2000),sprintf("Day %02d",4*(0:15)))
 zanimate(movie,"agulhas-ring.apng",fps=2,width_mm=420,height_mm=297,dpi=96)
}
ncdf4::nc_close(nc)
