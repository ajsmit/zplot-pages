dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
library(zplot)
library(sf)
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

window <- c(-128, -120, 35, 42)
# Clip well outside the displayed extent so no artificial edge is visible.
clip <- function(x) {
    g <- st_geometry(x)
    g <- st_crop(st_set_crs(g, NA), xmin = -129, xmax = -119, ymin = 34, ymax = 43)
    st_set_crs(g, 4326)
}
land <- clip(natural("10m_land",
    "e547d749445eaa0964aba76738090ec88f5e63c4585122170f98c67a7ea922dc"))
rivers <- clip(natural("10m_rivers_lake_centerlines",
    "ded71b01870855ccfe19b51f2ec14c9bb48fae23c0e9f3c11974d426433b5c38"))
sha <- c("3518068d1e8019cea99be06b5de6a7c5cb960cd4f9b4ff9937141062da5cdf92",
"42bfea8a29cba6b5e6b50d27b77797bc0f7b233c1726611c247f80300b91f35b",
"01cd0996a41722a042c54b065228527b7e2de24528a9270ed4bbc3649ad6609b",
"eb85d4b9a14afa0eb7cf4e4f0cfe4ff6fad626814691f7732f4b2d440140733a",
"fd3b849181a0f721ffbb72b15eeee1a5f2b14d63451ff246c77fe9e72aecf6de",
"747dec458c971f197d12c6eaede3788876ce14e1c56c70fe48cb2b482d33b5f1",
"4f5163c3df6949f18ef5880f6800922172865031c8500c170546d081af6d7021")
# NDBC station coordinates from station_page.php?station=<id>.
site <- data.frame(id=c(46012,46013,46014,46022,46026,46028,46042),
    lat=c(37.356,38.235,39.225,40.716,37.750,35.763,36.787),
    lon=-c(122.881,123.317,123.980,124.540,122.838,121.900,122.408))
daily <- function(i) {
    f <- fetch(paste0(site$id[i],".gz"),paste0("https://www.ndbc.noaa.gov/data/historical/stdmet/",
        site$id[i],"h2021.txt.gz"),sha[i],c(31,139))
    conn <- gzfile(f,"rt")
    on.exit(close(conn))
    a <- read.table(conn,skip=2)
    a <- subset(a,V1==2021 & V2==7 & V3==23)
    w <- subset(a,V6<=360 & V7<99)
    c(temp=mean(a$V15[a$V15<999]),u=mean(-w$V7*sin(w$V6*pi/180)),v=mean(-w$V7*cos(w$V6*pi/180)))
}
site <- cbind(site,t(vapply(1:7,daily,numeric(3))))
print(site)
f <- fetch("sea.nc",paste0("https://www.ncei.noaa.gov/data/sea-surface-temperature-optimum-interpolation/",
    "v2.1/access/avhrr/202107/oisst-avhrr-v02r01.20210723.nc"),
    "e934ddd2b352c6ce9bdc95c0f85cec84199867001f2cbb4ce4d07746b8d2172a",c(137,72,68,70))
nc <- ncdf4::nc_open(f)
stopifnot(as.Date(nc$dim$time$vals,origin="1978-01-01")==as.Date("2021-07-23"))
ix <- which(nc$dim$lon$vals>232 & nc$dim$lon$vals<240)
iy <- which(nc$dim$lat$vals>35 & nc$dim$lat$vals<42)
lon <- nc$dim$lon$vals[ix]-360
lat <- nc$dim$lat$vals[iy]
slice <- function(k) t(ncdf4::ncvar_get(nc,k,c(ix[1],iy[1],1,1),c(length(ix),length(iy),1,1)))
sst <- slice("sst")
anomaly <- slice("anom")
err <- slice("err")
ncdf4::nc_close(nc)
pts <- st_as_sf(expand.grid(lat=lat,lon=lon),coords=c("lon","lat"),crs=4326)
band <- sst
band[lengths(st_is_within_distance(pts,land,dist=100000))==0] <- NA
blank <- sst*NA_real_
u <- outer(lat,lon,function(y,x) .18*sin(y*2)*cos(x*2))
v <- outer(lat,lon,function(y,x) -.22-.18*cos(y*2)*sin(x*2))
u[!is.finite(sst)] <- v[!is.finite(sst)] <- NA
fields <- list(blank,band,blank,anomaly,sqrt(u^2+v^2),err)
labels <- c("Water (\u00b0C)","SST (\u00b0C)","Wind (m/s)","Anomaly (\u00b0C)","Speed (m/s)","Error (\u00b0C)")
titles <- c("Buoys","Within 100 km","Buoy wind","SST anomaly","Simulated flow","SST error")
pal <- c("thermal","thermal","Viridis","anomaly","tide","Viridis")
panels <- lapply(1:6,function(i) {
    edges <- c(if (i>3) "bottom",if (i%%3==1) "left")
    p <- zmap(fields[[i]],coords=list(lat=lat,lon=lon),projection="mercator",extent=window,
        coast=FALSE,graticule=FALSE,key="right",missing="white",label=labels[i],cmap=pal[i],
        limits=list(c(10,19),c(10,19),c(0,12),c(-4,4),c(0,.45),NULL)[[i]],
        title=paste0("(",letters[i],") ",titles[i])) |>
        zlayer(land,fill="#F2EFDA",colour="#283739",width_mm=.14) |>
        zlayer(rivers,colour="#77ACC6",width_mm=.105) |>
        zframe(style="plain",interval=1,label_interval=c(2,1),grid=TRUE,sides=as.character(edges))
    if (i%in%c(1,3)) {
        value <- if (i==1) site$temp else sqrt(site$u^2+site$v^2)
        k <- is.finite(value)
        stopifnot(all(value[k]>=p$limits[1] & value[k]<=p$limits[2]))
        ink <- p$palette[1+round(255*(value[k]-p$limits[1])/diff(p$limits))]
        p <- zmark(p,site$lon[k],site$lat[k],size=2.5,width=.18,fill=ink)
        if (i==3) p <- zvectors(p,site$u[k],site$v[k],site$lon[k],site$lat[k],
            reference=10,length_mm=5,spacing_mm=0)
    }
    if (i==5) p <- zvectors(p,u,v,reference=.4,length_mm=3.1,spacing_mm=3.4,colour="white")
    p
})
stopifnot(sum(is.finite(site$temp))==5,sum(is.finite(site$u+site$v))==6,
    all(vapply(panels,function(p) {
        identical(c(p$lon,p$lat),window) && identical(p$outline,panels[[1]]$outline) &&
            identical(p$layers,panels[[1]]$layers)
    },logical(1))))
fig <- do.call(zfigure,c(panels,list(ncol=3,font=7.4,title="California coast    /    23 July 2021",
    subtitle="Daily mean buoy observations and NOAA sea surface temperature (SST). Panel (e) shows simulated currents.",
    caption="NOAA NDBC and OISST v2.1    /    Natural Earth land and rivers    /    Mercator projection")))
proof(fig,"coastal07",187,143,260)
