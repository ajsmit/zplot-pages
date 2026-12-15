dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Simulated seasonal temperatures on a geographic grid.
library(zplot)
lon <- seq(12,18,by=.1)
lat <- seq(-35,-31,by=.1)
t <- 1:24
depth <- seq(0,150,5)
surface <- outer(lat,lon,function(y,x) 18-.66*(x-12)+1.1*cos(y*2+x)+.22*(y+32))
surface[1,1] <- NA
cube <- function(d) array(outer(c(surface),d,"+"),c(dim(surface),length(d)))
p <- zmap(surface,coords=list(lat=lat,lon=lon),units="degC",label="Temperature (degC)",
    projection="mercator",cmap="thermal",coast=FALSE,graticule=TRUE) |>
    zmissing() |>
    zlayer(data.frame(lon=c(13,16),lat=c(-34,-32)),source_crs=4326,type="lines",colour="#254B63") |>
    zlayer(data.frame(lon=c(13,16),lat=c(-34,-32)),source_crs=4326,fill="white") |>
    znames(13,-34,"West",offset=matrix(c(-6,4),1))
example_session <- zexplore(p,series=cube(2*sin(t*pi/6)),time=as.Date("2020-01-01")+30*(t-1),
    profiles=cube(-7*(1-exp(-depth/50))),depth=depth,layers=c("Route","Stations"),
    source="Simulated temperature (degC)",attribution="zplot example. Depth in metres.")
s <- example_session
s <- zaction(s, action = "zoom", x = c(1500030.1384393612,1839554.5853588455), y = c(-4010486.6687593074,-3739559.8579984009))
s <- zaction(s, action = "reset")
s <- zaction(s, action = "contours", levels = c(15,16,17,18), colour = "#ffffff", width = c(0.80000000000000004))
s <- zaction(s, action = "layer", name = "Route", position = 2L, visible = TRUE)
s <- zaction(s, action = "label", name = "West", x = c(3.7487297579732664), y = c(6.521670107586087))
s <- zaction(s, action = "vertex", x = c(13.605648622485894), y = c(-33.918027555793273))
s <- zaction(s, action = "vertex", x = c(16.303809080272924), y = c(-32.487065104790169))
s <- zaction(s, action = "select", x = c(16.303809080272924), y = c(-32.487065104790169))
zsave(zviews(s),"man/figures/explorer.png",width=200,height=160,dpi=210)
