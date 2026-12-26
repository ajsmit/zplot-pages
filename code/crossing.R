# zplot version 2.1.0.9038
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
z <- crop(height,ext(-1920000,3780000,-3000,1905000))
rivers <- zearth_data(scale=50,layers="rivers",download=TRUE)$geometry$rivers
rivers <- sf::st_set_crs(sf::st_crop(rivers,xmin=-6,xmax=61,ymin=-2,ymax=20),4326)
inks <- c("#122235","#18576A","#3C94A7","#77CED1","#F5D498","#A9B75D","#58896B","#FFAD50","#DA4728","#FFEBCE")
m <- c(-6000,-3500,-1000,-1,0,300,700,1400,2400,4400)
lamps <- data.frame(azimuth=c(303,86),elevation=c(29,25),weight=c(4,2),
                    colour=c("#FFCB86","#77CFFF"),trace=TRUE,radius=c(3,4))
scene <- zlandscape(z,width=4760,perspective=0,altitude=49,
  exaggeration=126,shading=19,transmission=.56,haze="#F9DDAC",base=-6900,wall="#1F3744",
  relief=data.frame(sigma=c(.6,3,14),weight=c(.56,.27,.17)),occlusion=.8,
  lights=lamps,rays=35,bounce=.34,ambient=.36,breaks=m,colours=inks,
  lines=list(list(geometry=rivers,width=2,colour="#134760"),
             list(levels=-200,colour="#E4FFFD",width=1.8)))
profile <- as.numeric(values(z,row=nrow(z),nrows=1))/1000
ll <- project(cbind(xFromCol(z,1:ncol(z)),ymin(z)+1500),crs(z),"EPSG:4326")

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
ink <- "#1C3440"
paper <- "#FFF7E5"
accent <- "#974322"
sheet <- zcompose(scene,function(p,dpi) {
  heading("06","EQUATORIAL AFRICA","Between two oceans","LOOKING NORTH    /    49° ABOVE THE HORIZON")
  for(i in seq_along(m)) {
    x <- 188+22*(i-1)
    box(x,267,6,4,inks[i])
    label(m[i],x+4,267,9.5,2)
  }
  label("m",405,267,10,2,ink,"right")
  w <- min(390,165*nrow(p$data$image)/ncol(p$data$image))
  paint(p,210,169,w,165,dpi)
  X <- function(lon) 210+w*((lon-min(ll[,1]))/diff(range(ll[,1]))-.5)*(1-1/4760)
  Y <- function(km) 58+km*3.8
  x <- X(ll[,1])
  y <- Y(profile)
  for(k in c(-4,-2,0,2,4)) {
    box(210,Y(k),w,.17,"#C4BDAC")
    label(k,210-w/2-2,Y(k),9.5,2,ink,"right")
  }
  grid.polygon(u(c(x,rev(x))),u(c(y,rep(Y(0),length(y)))),gp=gpar(fill="#378394",col=NA))
  grid.polygon(u(c(x,rev(x))),u(c(pmax(y,Y(0)),rep(Y(0),length(y)))),gp=gpar(fill="#BA5A31",col=NA))
  grid.lines(u(x),u(y),gp=gpar(col=ink,lwd=.7))
  for(lon in seq(0,55,5)) label(if(lon==0)"0°" else paste0(lon,"°E"),X(lon),32,9.5,2,ink,"centre")
  label("Height (km)     /     Southern edge at 0.012°S",210-w/2,81,11.5,2)
  for(i in 1:4) label(c("Atlantic Ocean","Congo Basin","East African Rift","Indian Ocean")[i],
     X(c(3,21,33,49)[i]),69,12,3,accent,"centre","serif")
  footer("NOAA ETOPO 2022   /   EGM2008   /   3 km cells   /   Natural Earth rivers   /   White line at 200 m depth   /   Height ×126   /   Shading ×19",
  "The profile follows the front edge of the projected grid. The dark face extends to an arbitrary base at -6.9 km. The view omits the curvature of the Earth.")
})
zsave(sheet, 'crossing.pdf', 420, 297, dpi=320)
zsave(sheet, 'crossing.png', 420, 297, dpi=135)
