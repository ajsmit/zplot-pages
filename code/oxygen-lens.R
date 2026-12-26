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
input <- archive("benguela.zip", "1ab8786a05180ea98fdf9651c3692a7704d9cf1db28b9de8b1dc3f4f1db262ae")
a <- readRDS(input("atlas.rds"))
h <- seq(0,-1200,-50)
# Reproject the annual fields to the same horizontal grid. Keep the
# nearest original wet mask and remove levels below the ETOPO seabed.
field <- function(v, bed) {
  r <- rast(nrows=length(a$y), ncols=length(a$x), nlyrs=length(h),
            xmin=0,xmax=21,ymin= -36,ymax= -10,crs="EPSG:4326")
  values(r) <- matrix(aperm(v[order(a$y,decreasing=TRUE),,match(h,a$h)],c(2,1,3)),ncol=length(h))
  dest <- aggregate(bed,4,fun="mean")
  f <- project(r,dest,method="bilinear")
  b <- values(f)
  b[is.na(values(project(r,dest,method="near"))) | outer(values(dest,mat=FALSE),h,">=")] <- NA
  setValues(f,b)
}
sea <- c("#173054","#245070","#265678","#428A96","#96CFBC","#E3D19D","#E8945E","#9A514B","#FFEAC7")
lev <- c(-5400,-4200,-2500,-700,-1,0,750,1600,2600)
bed <- crop(height,ext(-1392000,108000,-3396000,-1728000))
o <- field(a$o,bed)
# The nested surfaces use the same field, camera and viewing distance.
skin <- zmedium(o,z=h,level=100,colour="#FFD56D",opacity=.31)
core <- zmedium(o,z=h,level=60,colour="#FF6849",opacity=.65)
cloud <- zmedium(o,z=h,band=c(0,60),colour="#C62550",opacity=.72,reference=120000)
p <- xy(c(3,7,11,13.5),rep(-20,4))
q <- xy(rep(9.5,4),c(-26,-22,-18,-14))
pal <- c("20"="#992642","60"="#FF6849","100"="#FFD56D","140"="#DBE5B2","180"="#4DB4AA","220 µmol/kg"="#21436A")
cut <- function(path) zslice(o,path,z=h,levels=seq(-1200,0,5),colours=pal,limits=c(20,220),
                            scale=c(1000,1),unit=c("km","m"))
east <- cut(p)
north <- cut(q)
view <- function(bearing,layers=NULL,cuts=NULL) {
  zlandscape(bed,width=2220,bearing=bearing,altitude=26,perspective=.13,exaggeration=110,
    colours=sea,breaks=lev,shading=25,ambient=.55,medium=layers,section=cuts,rays=14,
    lines=list(route(p,"#FAF6DD",4),route(q,"#FAF6DD",4)))
}
plate <- zplate("A    /    Looking north-east     +     Oxygen surfaces"=view(25,list(cloud,core,skin)),
  "B    /    Looking south-west     +     Intersecting sections"=view(205,cuts=list(east,north)),
  "C    /    West to east at 20°S"=east,"D    /    South to north at 9.5°E"=north,
  title="The northern Benguela oxygen minimum",subtitle="02     /     NAMIBIA     +     ANGOLA",
  tag="DISSOLVED OXYGEN     /     HEIGHT ×110",layout=matrix(c(1,2,3,4),2,byrow=TRUE),
  heights=c(2.35,1),key=pal,caption=c(
  "World Ocean Atlas 2023   /   Annual mean dissolved oxygen, 1965–2022   /   ETOPO 2022   /   Equal Earth centred on 17°E",
  "The gold surface marks 100 µmol/kg and the coral surface marks 60 µmol/kg. Crimson shading indicates lower concentrations. The white lines follow the seabed beneath the cuts."))
zsave(plate, "oxygen-lens.pdf", 420, 297, dpi=320)
zsave(plate, "oxygen-lens.png", 420, 297, dpi=135)
