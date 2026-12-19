# Requires zplot 2.1.0.9031 or later
# A thousand kilometres from shore
# Every circle has a radius of 1,000 km around one of six cities. Why do they
# have different shapes and sizes on the page? The distances are equal on the
# Earth, and the differences come from the Robinson projection. The circles
# ignore the coastline, so parts of them cross the land.
library(zplot)
cache <- Sys.getenv("ZPLOT_CACHE", tools::R_user_dir("zplot", "cache"))
dir.create(cache, recursive = TRUE, showWarnings = FALSE)
town <- c("Lisbon","Dakar","Recife","Cape Town","New York","Reykjavík")
lon <- c(-9.14,-17.45,-34.88,18.42,-74.01,-21.94)
lat <- c(38.72,14.72,-8.05,-33.93,40.71,64.15)
p <- zbasemap(projection="robinson",extent=c(-95,47,-50,80),central_longitude=-24,
  coast=FALSE,graticule=TRUE,border=FALSE) |>
  zearth(scale=50,layers=c("land","coast","lakes"),cache=cache,download=TRUE,key=FALSE,
         colours=c(land="#E7D5AD",ocean="#D7EEF0",lakes="#D7EEF0",coast="#547176"))
for (i in seq_along(lon))
  p <- zcircle(p,lon[i],lat[i],1000,colour="#B04024",width_mm=.55)
p <- zsymbol(p,lon,lat,"station",2.6,fill="white") |>
  znames(labels=town,size=9,offset=matrix(rep(c(0,4),6),ncol=2,byrow=TRUE))
fig <- zfigure(p,title="A thousand kilometres from shore",font=12,
  subtitle="08    /    A common distance from six Atlantic cities",
  caption="Red circles mark 1,000 km from approximate city centres on WGS84. Natural Earth, 1:50 million. Robinson projection centred on 24°W.")

zsave(fig, "m08.png", 168, 133, dpi = 242)
zsave(fig, "m08.pdf", 168, 133, dpi = 600)
