# zplot version 2.1.0.9033
library(zplot)
library(zplot3d)
library(terra)
library(grid)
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
# Across northern Tanzania and Kenya. Preserve the same camera and relief.
z <- crop(height,ext(1170000,2451000,-648000,141000))
lamps <- data.frame(azimuth=c(285,48),elevation=c(18,27),colour=c("#FFC774","#B6C3FF"),
                    weight=c(4,2),trace=c(TRUE,TRUE),radius=c(2,6))
inks <- c("#162B53","#195975","#617674","#836354","#CE8455","#F8C281","#E86132","#FFE6BC")
m <- c(-1200,-1,0,700,1400,2400,3800,5400)
scene <- function(t) zlandscape(z,altitude=16,perspective=.27,exaggeration=34,
    breaks=m,colours=inks,shading=11,lights=lamps,ambient=.34,occlusion=.7,
    transmission=t,haze="#BFCFE4",width=4570)
pair <- list(scene(1),scene(.24))

# Specify the page in millimetres. The map keeps the camera aspect ratio.
u <- function(x) unit(x,"mm")
label <- function(s,x,y,size=11,face=1,col=ink,just="left",family="sans") {
  grid.text(s,u(x),u(y),just=just,gp=gpar(fontsize=size,fontface=face,col=col,fontfamily=family))
}
box <- function(x,y,w,h,col) grid.rect(u(x),u(y),u(w),u(h),gp=gpar(fill=col,col=NA))
paint <- function(p,x,y,w,h,dpi) {
  pushViewport(viewport(u(x),u(y),u(w),u(h)))
  zdraw(p,dpi)
  popViewport()
}
heading <- function(n,region,title,info) {
  grid.rect(gp=gpar(fill=paper,col=NA))
  label(paste("A F R I C A      /     ",n,"      +      ",region),15,284,11,2,accent)
  label(title,14,267,42,1,ink,"left","serif")
  label(info,405,282,11,2,ink,"right")
  box(210,254,390,.22,accent)
}
footer <- function(a,b) {
  box(210,26,390,.22,accent)
  label(a,15,19,11,2)
  label(b,15,11,10.5)
  label("EQUAL EARTH     /     17°E",405,15,10,2,accent,"right")
}
ink <- "#F6EEE6"
accent <- "#F4B365"
paper <- "#10192C"
sheet <- zcompose(pair,function(p,dpi) {
  heading("03","TANZANIA AND KENYA","The Rift at last light","LOOKING NORTH    /    16° ABOVE THE HORIZON")
  for(i in 1:2) {
    y <- c(198,89)[i]
    paint(p[[i]],233,y,343,101,dpi)
    label(c("I","II")[i],15,y+28,29,1,accent,"left","serif")
    label(c("Clear","Haze")[i],15,y+12,21,1,ink,"left","serif")
    label(c("100%","24%")[i],15,y-4,13,2,accent)
    label("transmission",15,y-11,11)
    label("per grid span",15,y-18,11)
  }
  for(i in 3:8) {
    x <- 246+(i-3)*27
    box(x,268,7,4,inks[i])
    label(m[i],x+5,268,10,2)
  }
  label("m",405,268,10,2,ink,"right")
  footer("NOAA ETOPO 2022   /   Height above EGM2008   /   3 km cells   /   Height ×34   /   Shading ×11",
  "Both views use the same two lights. The lower view simulates haze along the camera axis. The swatches show colours before lighting and haze.")
})
zsave(sheet, 'savanna.pdf', 420, 297, dpi=320)
zsave(sheet, 'savanna.png', 420, 297, dpi=135)
