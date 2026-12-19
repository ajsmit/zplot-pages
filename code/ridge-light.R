# zplot version 2.1.0.9032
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
z <- crop(height,ext(2922000,4110000,-4704000,-3864000))
lamps <- data.frame(azimuth=c(268,98),elevation=c(31,27),colour=c("#FF8248","#398EEE"),
                    weight=c(5,4),trace=TRUE,radius=c(1.5,3))
inks <- c("#201144","#353579","#246988","#51999D","#84C6AD","#F6D898","#ED794D","#F6EBBF")
m <- seq(-7000,0,1000)
relight <- function(b,engine="cpu") zlandscape(z,altitude=51,exaggeration=21,
    shading=12,breaks=m,colours=inks,lights=lamps,ambient=.21,rays=36,occlusion=.85,
    perspective=.16,bounce=b,engine=engine,width=3670)
direct <- relight(0)
glow <- relight(.6)
# Extract the same window from each finished image so rays extend beyond the detail.
detail <- function(p) {
  p$data$image <- p$data$image[1470:2749,580:1489]
  p
}
views <- list(glow,detail(direct),detail(glow))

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
paper <- "#0D1420"
ink <- "#EBFAEF"
accent <- "#FAB177"
sheet <- zcompose(views,function(p,dpi) {
  heading("05","SOUTHWEST INDIAN OCEAN","Light below the surface","LOOKING NORTH    /    51° ABOVE THE HORIZON")
  paint(p[[1]],159,144,292,207,dpi)
  n <- ncol(p[[1]]$data$image)
  r <- min(292/3670,207/n)
  grid.rect(u(159+(2109.5-1835.5)*r),u(144+((n+1)/2-1034.5)*r),u(1280*r),u(910*r),
            gp=gpar(fill=NA,col="#FFFFFF9A",lwd=.85))
  for(i in 1:2) {
    y <- 196-(i-1)*102
    paint(p[[i+1]],356,y,98,71,dpi)
    label(c("A     /    No reflection","B     /    One reflection")[i],307,y+43,12,2,accent)
  }
  for(i in 1:8) {
    x <- 54+31*(i-1)
    box(x,37,27,4,inks[i])
    label(m[i]/1000,x,44,11,2,ink,"centre")
  }
  label("km",18,37,11,2)
  label("Illustrative lighting",307,41,11,2,accent)
  footer("Southwest Indian Ridge    /    NOAA ETOPO 2022    /    Height above EGM2008    /    3 km cells    /    Height ×21    /    Shading ×12",
  "Two coloured lights illuminate the relief. The main view and B include diffuse reflection from nearby slopes at a strength of 0.6. Swatches show the unlit colours.")
})
zsave(sheet, 'ridge-light.pdf', 420, 297, dpi=320)
zsave(sheet, 'ridge-light.png', 420, 297, dpi=135)
