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
rocks <- read_grid("rock-units","e6310a3d6aea675f796360bf251694e08432c2896e93bad967994d1a99893379")
rock_names <- c("Precambrian","Cambrian to Carboniferous¹","Carboniferous to Triassic¹","Jurassic and Cretaceous¹","Igneous rocks","Cenozoic deposits","Other units","Inland water")
rock_col <- c("#C87057","#DF9DA1","#A1BA85","#78ADAD","#6D5678","#F0D092","#AD9476","#386B88")
land <- read_grid("africa-land","b2e184963e069f804f54b3cb5e381c1e0ab811065a962843fafbefab54a61da6")
area <- ext(2268000,3318000,-3354000,-1302000)
island <- crop(land,area)
z <- ifel(is.na(island),0,island)
g <- crop(rocks,area)
codes <- ifel(is.na(island),1,ifel(is.na(g),2,g+2))
finish <- ifel(codes==1,1,ifel(codes==7,2,3))
inks <- c("#133449","#EEE0C0","#BA5B41","#C09970","#94B193","#81BBB8",
          "#77618C","#F6CB85","#AF7E71","#3C7893")
lamps <- data.frame(azimuth=c(305,0),elevation=c(26,50),weight=c(4,2.6),
                    colour=c("#FFDDAB","#8ED8FF"),trace=c(TRUE,FALSE))
view <- function(strength) zlandscape(z,values=codes,breaks=.5+0:10,colours=inks,
    altitude=50,perspective=.45,exaggeration=33,shading=9,lights=lamps,
    materials=list(id=finish,gloss=strength,shininess=c(390,18,35)),
    occlusion=.6,ambient=.39,width=2070)
pair <- list(view(c(0,0,0)),view(c(.76,.3,0)))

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
paper <- "#102433"
ink <- "#FFF5D6"
accent <- "#65D6D2"
sheet <- zcompose(pair,function(p,dpi) {
  heading("04","MADAGASCAR","Two finishes for one island","LOOKING NORTH     /     50° ABOVE THE HORIZON")
  for(i in 1:2) {
    x <- c(98,322)[i]
    paint(p[[i]],x,135,165,210,dpi)
    label(c("I   /   MATTE","II   /   SELECTIVE GLOSS")[i],x,245,11,2,accent,"centre")
  }
  label("Rock units",210,222,20,1,ink,"centre","serif")
  for(i in 1:10) {
    y <- 218-i*10
    box(178,y,6,5,inks[i])
    label(c("Sea","Unclassified land",rock_names)[i],185,y,10.5)
  }
  box(210,103,63,.2,accent)
  label("Illustrative gloss",210,91,16,1,ink,"centre","serif")
  for(i in 1:3) {
    y <- 88-10*i
    label(c("Sea","Igneous units","Other surfaces")[i],178,y,11)
    label(c("0.76","0.30","0.00")[i],242,y,11,2,accent,"right")
  }
  footer("USGS 97-470-A    /    Natural Earth land mask    /    NOAA ETOPO 2022    /    3 km cells    /    Height ×33    /    Shading ×9",
         "¹ Groups include units spanning several periods. The sea surface is flat. Gloss values control the illustration and have no measured geological meaning.")
})
zsave(sheet, 'malagasy.pdf', 420, 297, dpi=320)
zsave(sheet, 'malagasy.png', 420, 297, dpi=135)
