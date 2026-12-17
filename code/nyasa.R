# zplot version 2.1.0.9014
library(zplot)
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
height <- rast(nrows=1,ncols=1,crs="+proj=eqearth +lon_0=17 +datum=WGS84 +units=m")
xy <- function(lon,lat) project(cbind(lon,lat),"EPSG:4326",crs(height))
places <- function(lon,lat,label) {
  a <- xy(lon,lat)
  data.frame(x=a[,1],y=a[,2],label=label)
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
input <- archive("nyasa.zip","2dbbe3ee600fb076dda8a0f9a05049724411ba9c6180388f535311685634cd88")
# Check the sign of the supplied raster against the original horizon picks.
raw <- rast(input("lake.tif"))
f <- read.csv(gzfile(input("trackshoremergeUPDATE.csv.gz")))
f <- f[f[[6]]>0,]
a <- as.matrix(f[c("LONG","LAT")])
e <- terra::extract(raw,a)[,1]
stopifnot(all(abs(f[[5]]+f[[6]]-474)<.01),cor(e,f[[5]],use="complete.obs")>.99)
z <- project(raw,crs(height),res=500)
picks <- tabulate(cellFromXY(z,project(a,"EPSG:4326",crs(z))),nbins=ncell(z))
track <- setValues(rast(z),1+(picks>0))
fault <- sf::st_geometry(sf::st_read(input("MAFD.geojson"),quiet=TRUE))
sea <- c("#F5E6B7","#E1AD61","#C3724F","#835170","#47447B","#25486C","#19375B","#0D1F3F","#091528")
bands <- seq(0,800,100)
traces <- zlandscape(z,values=track,altitude=90,perspective=0,exaggeration=1,shading=0,
   width=890,breaks=c(.5,1.5,2.5),colours=c("#416573","#FFE1A4"),ambient=1,rays=0)
dry <- zlandscape(z,values=474-z,width=930,altitude=90,perspective=0,exaggeration=1,
    shading=26,breaks=bands,colours=sea,ambient=.53,rays=28,
    lines=list(list(levels=474-c(200,400,600),width=1.6,colour="#FFF4DCBF")))
wet <- zlandscape(z,values=474-z,width=1740,altitude=34,perspective=.17,bearing=23,
    exaggeration=62,shading=31,breaks=bands,colours=sea,ambient=.56,rays=26,
    lines=list(list(geometry=fault,width=4,colour="#FFEFAC")),
    water=list(level=474,colour="#37BCDF47"))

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
ink <- "#FAF1D8"
paper <- "#102535"
accent <- "#7ACDCA"
sheet <- zcompose(list(traces,dry,wet),function(p,dpi) {
  heading("03","LAKE MALAWI","Beneath the water surface","LAKE NYASA     /     SEISMIC REFLECTION")
  for(i in 1:3) {
    x <- c(52,139,274)[i]
    paint(p[[i]],x,140,c(70,70,178)[i],194,dpi)
    label(c("Survey tracks","Lake floor","Submerged fault traces")[i],x,245,13,2,ink,"centre")
    label(c("Cells with seismic picks","200, 400 and 600 m contours","View from the south-west   /   Height ×62")[i],x,35,11,1,ink,"centre")
  }
  label("Depth",379,211,13,2,ink,"centre")
  label("metres",379,204,10,1,ink,"centre")
  ramp <- colorRampPalette(sea)(256)
  grid.raster(matrix(ramp,ncol=1),u(372),u(139),width=u(7),height=u(112))
  for(k in seq(0,800,100)) label(k,379,195-112*k/800,10)
  label("Fault",380,65,11,2,ink,"centre")
  box(380,59,12,.65,"#FFEFAC")
  footer("Scholz & Lyons (2022), MGDS 330928 and 330929   /   Malawi Active Fault Database, Williams et al. (2022)   /   CC BY-NC-SA 3.0 US",
         "Depth below 474 m. North is up in the two plan views. The blue surface covers the shaded floor and pale fault lines. For education and research only.")
})
zsave(sheet, 'nyasa.pdf', 420, 297, dpi=320)
zsave(sheet, 'nyasa.png', 420, 297, dpi=135)
