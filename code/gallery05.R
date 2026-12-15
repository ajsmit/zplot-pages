dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Run from the checkout. The first argument is a Natural Earth cache.
# Install heatwaveR, heatwave3 and vegan to regenerate all examples.
library(zplot)
# Optional local cache supplied as the first script argument.
args <- commandArgs(TRUE)
cache <- if (length(args)) args[1] else tempdir()
dir.create(cache, showWarnings = FALSE, recursive = TRUE)
dir.create("output", showWarnings = FALSE)
fetch <- function(file, url, sha, magic) {
    path <- file.path(cache, file)
    if (!file.exists(path)) download.file(url, path, mode = "wb", quiet = TRUE)
    stopifnot(identical(readBin(path, "raw", length(magic)), as.raw(magic)),
              digest::digest(file = path, algo = "sha256") == sha)
    path
}
natural <- function(name, sha, file = paste0(name, ".zip")) {
    kind <- if (grepl("places", name)) "cultural" else "physical"
    url <- paste0("https://naturalearth.s3.amazonaws.com/", substr(name, 1, 3),
                  "_", kind, "/ne_", name, ".zip")
    path <- fetch(file, url, sha, c(80, 75, 3, 4))
    folder <- tempfile()
    unzip(path, exdir = folder)
    sf::st_read(file.path(folder, paste0("ne_", name, ".shp")), quiet = TRUE)
}
proof <- function(fig, name, width, height, dpi = 210) {
    zsave(fig, paste0("man/figures/", name, ".png"), width, height, dpi)
    zsave(fig, paste0("output/", name, ".pdf"), width, height, 450)
}

draw <- function(fig,name,w,h) {
    if (inherits(fig,"zfigure")) fig$font <- 9
    proof(fig,name,w,h,190)
}

# Both detectors run outside zplot on identical input and thresholds.
data("sst_WA",package="heatwaveR")
daily <- heatwaveR::ts2clm(sst_WA,climatologyPeriod=c("1982-01-01","2011-12-31"))
record <- heatwaveR::detect_event(daily)
d <- record$climatology
flags <- heatwave3::detect_event_array3(d$temp,d$seas,d$thresh,
    outputs=c("event_no","category","intensity"))
hw <- zdaily(data.frame(d[c("t","temp","seas","thresh")],flags))
stopifnot(identical(hw$events$date_start,record$event$date_start),
          identical(hw$events$date_end,record$event$date_end),
          max(abs(hw$events$intensity_max-record$event$intensity_max))<.001)
message(nrow(hw$events)," matching intervals")
a <- zflame(hw,as.Date(c("2010-11-01","2011-05-01")),title="a    Daily sea surface temperature")
b <- zlolli(zevents(record),title="b    Events by peak date",label="Peak intensity (\u00b0C)")
draw(zfigure(a,b,title="Marine heatwaves off Western Australia",
    subtitle="Daily observations in black, seasonal mean in blue and threshold in dashes",
    caption=paste("Red shading marks event exceedances. Pale shading marks other excursions.",
                  "The three largest peaks appear in red. Source: heatwaveR sst_WA, 1982 to 2011 baseline.")),
    "thermal-events",180,158)

# Topographic example using the native 10 m spacing of datasets::volcano.
v <- volcano[,ncol(volcano):1]
elevation <- zplot(v,coords=list(northing=seq(0,by=10,length.out=nrow(v)),
                                 easting=seq(0,by=10,length.out=ncol(v))),
    aspect="equal",x="easting",xlab="Easting (m)",ylab="Northing (m)",units="m",
    cmap=c("#264E4A","#619079","#AFBF90","#ECD6A3","#BE835B","#844B3C"),
    label="Elevation (m)",contours=seq(100,190,5),index_contours=seq(100,180,20),
    contour_colour="#122D34B5",contour_size=7,contour_width=.42,index_width=.9,
    interpolate="cubic",title="a    Elevation")
elevation <- zrelief(elevation,repeat_mm=52)
slope <- zterrain(elevation,"slope")
slope$title <- "b    Slope"
slope$palette <- hcl.colors(256,"YlOrRd",rev=TRUE)
draw(zfigure(elevation,slope,ncol=2,title="Topography of Maunga Whau",
    subtitle="Auckland, New Zealand    /    Local grid coordinates",
    caption="Source: R volcano data on a 10 m grid. Contours every 5 m with 20 m index contours."),
    "terrain",180,158)

# Curved survey strips cross the coast. Land covers the water-only marks.
iy <- 0:12
ix <- 0:11
lon <- outer(iy,ix,function(i,j) 13+j*.72+i*.28+.18*sin(i/3))
lat <- outer(iy,ix,function(i,j) -37.9+i*.52+.16*sin(j*.6))
obs <- outer(1:12,1:11,function(i,j) sin((i-j)/4)+.3*cos(j))
obs[1:12,4:5] <- NA
obs[1:6,10] <- NA
coast <- zearth_data(10,layers=c("land","rivers","coast"),cache=cache)
extent <- c(14,25,-37.5,-31.5)
p <- zmesh(obs,lon,lat,projection="mercator",extent=extent,cmap="anomaly",label="Simulated anomaly",
           limits=c(-1.3,1.3),title="a    Oblique survey grid",missing="white") |>
    zmissing(spacing_mm=2.1,width_mm=.11) |> zearth(coast) |>
    zcartography(frame=TRUE,labels="none",north="true",scale_km=100,at=c(15,-36.1))
x <- seq(13,26,length.out=47)
y <- seq(-38,-31,length.out=33)
u <- outer(y,x,function(y,x) -.7+.6*cos((y+35.7)*2)+.25*sin(x))
v <- outer(y,x,function(y,x) .28*sin(x*2)+.25*cos(y))
flow <- zplot(sqrt(u^2+v^2),coords=list(lat=y,lon=x),cmap="tide",label="Simulated speed (m/s)",
              interpolate="bilinear",title="b    Current speed and direction")
q <- zmap(flow,projection="mercator",extent=extent,coast=FALSE,graticule=FALSE) |>
    zvectors(u,v,spacing_mm=5.5,length_mm=3.5,colour="#FFFFFFE8") |>
    zearth(coast) |> zframe(interval=1,label_interval=2,width_mm=.8)
draw(zfigure(p,q,ncol=2,title="South African shelf waters",
    subtitle="Simulated survey coverage and velocity    /    Mercator projection",
    caption="Natural Earth coastline, rivers and land at 1:10 million. Cross-hatching marks unsampled cells."),
    "swath",185,119)

# The vectors, streamlines and rose use the same simulated velocities.
grid <- list(y=y,x=x)
wind <- zplot(8*sqrt(u^2+v^2),coords=grid,cmap=rev(hcl.colors(256,"BluYl")),
              xlab="x (km)",ylab="y (km)",label="Speed (m/s)",interpolate="bilinear")
wind$x <- seq(0,130,length.out=ncol(u))
wind$y <- seq(0,70,length.out=nrow(u))
a <- zbarbs(wind,8*u,8*v,units="m/s",length_mm=5,spacing_mm=9,hemisphere="south")
a$title <- "a    Wind barbs"
b <- zstream(wind,u,v,seeds=as.matrix(expand.grid(x=c(8,64,113),y=seq(5,65,10))),
             steps=240,colour="#1B3648B0")
b$title <- "b    Streamlines"
r <- zrose(c(8*sqrt(u^2+v^2)),c(atan2(-u,-v)*180/pi),breaks=c(0,4,8,12,Inf),
           title="c    Wind origins")
s <- zskewt(c(1000,925,850,700,600,500,400,300,250,200),
            c(23,18,15,7,0,-9,-20,-34,-42,-54),c(19,16,8,3,-10,-20,-27,-44,-52,-60),
            title="d    Temperature and dew point")
draw(zfigure(a,b,r,s,ncol=2,title="Wind and atmospheric structure",
    subtitle="Simulated Southern Hemisphere wind field and vertical sounding",
    caption="Barb values in knots. The red and teal profiles show air temperature and dew point, respectively."),
    "weather",185,201)

# Community observations and compositional data.
data("dune",package="vegan")
data("dune.env",package="vegan")
dist <- vegan::vegdist(dune)
scores <- stats::cmdscale(dist,k=2)
colnames(scores) <- c("Coordinate 1","Coordinate 2")
a <- zordination(scores,dune.env$Management,title="a    Bray-Curtis distances")
b <- zdistribution(rowSums(dune),"box",dune.env$Management,raw=TRUE,title="b    Total abundance score")
most <- order(colSums(dune),decreasing=TRUE)[1:3]
cplot <- zternary(dune[,most],normalise=TRUE,title="c    Relative abundance")
dplot <- zabundance(t(as.matrix(dune[1:9,most])),title="d    Selected sites")
dplot$xlab <- "Site"
dplot$ylab <- ""
draw(zfigure(a,b,cplot,dplot,ncol=2,title="Plant communities in Dutch dune meadows",
    subtitle="Management groups and three common taxa",
    caption="Source: vegan dune and dune.env. Site scores use principal coordinates. The ternary plot uses within-site proportions."),
    "dunes",185,182)
