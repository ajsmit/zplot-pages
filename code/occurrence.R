dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Beck et al. (2023), https://doi.org/10.1038/s41597-023-02549-6
library(zplot)
library(sf)
library(terra)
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

path <- fetch("kg.tif", paste0("https://data.naturalcapitalalliance.stanford.edu/",
              "download/global/koppen_geiger_climatezones/koppen_geiger_climatezones_1991_2020_1km.tif"),
              "3b5a7ddda98e501d7045a7dc35951d22b486630aee4ac015dde04e0d1216a9d0",
              c(73, 73, 43, 0))
climate <- rast(path)
stopifnot(all(dim(climate) == c(21600, 43200, 1)), is.lonlat(climate))
codes <- c(Af = "#8276D1", Am = "#869FEC", Aw = "#AACFED",
           BWh = "#F8A6A0", BWk = "#F9D4C6", BSh = "#F7C67E", BSk = "#FDE7AD",
           Csa = "#FFEA72", Csb = "#DBCA70", Csc = "#BFA66F",
           Cwa = "#AEE3B8", Cwb = "#75B990", Cwc = "#45947D",
           Cfa = "#D6E592", Cfb = "#97D178", Cfc = "#66AA5B",
           Dsa = "#E895D2", Dsb = "#CA7BAD", Dsc = "#DEB1C9", Dsd = "#A9849F",
           Dwa = "#DDD7F9", Dwb = "#BDBDE4", Dwc = "#9A93BE", Dwd = "#76608C",
           Dfa = "#77D9E8", Dfb = "#A9DFEB", Dfc = "#8EBCC3", Dfd = "#6592AB",
           ET = "#E4E1DA", EF = "#BABDC0")
groups <- rep(letters[1:9], c(3, 4, 3, 3, 3, 4, 4, 4, 2))

# Keith et al., IUCN Global Ecosystem Typology v2.0, CC BY 4.0.
archive <- fetch("urban.tar.bz2",paste0("https://zenodo.org/records/4018314/files/",
    "T7_4_Urban_and_industrial.tar.bz2?download=1"),
    "82cd307bf40ead779a8efdb27e0ad5d024696981ed8128b793a37eca110c0668",c(66,90,104))
name <- "T7.4.IM.orig_v1.0.tif"
untar(archive,files=name,exdir=tempdir())
urban <- rast(file.path(tempdir(),name))
stopifnot(compareGeom(climate,urban))
# Pool mapped presences by block. NoData is unknown. Only explicit zero means absence.
pool <- function(v,n,k) {
    id <- function(j) ((j-1)%/%n%/%k)*(n/k)+((j-1)%%n)%/%k+1
    m <- length(v)/k^2
    hits <- tabulate(id(which(v==1)),m)
    state <- rep(NA_integer_,m)
    state[tabulate(id(which(v==0)),m)==k^2] <- 0L
    state[hits>0] <- 1L
    list(state=state,hits=hits)
}
stopifnot(identical(pool(c(1,NA,0,0,NA,NA,NA,NA,0,0,NA,NA),6,2)$state,c(1L,0L,NA_integer_)))
blocks <- function(r) {
    readStart(r)
    on.exit(readStop(r))
    lapply(seq(1,nrow(r),120),function(i) pool(readValues(r,row=i,nrows=120),ncol(r),10))
}
b <- blocks(urban)
hits <- unlist(lapply(b,"[[","hits"))
occ <- unlist(lapply(b,"[[","state"))
stopifnot(sum(hits)==13779580,!any(occ==0,na.rm=TRUE))
world <- rast(nrow=2160,ncol=4320,crs="EPSG:4326")
v <- climate[cellFromXY(climate,xyFromCell(world,1:ncell(world)))][,1]
v[which(occ==1)] <- 31
stopifnot(all(v[which(hits>0)]==31))
rare <- min(hits[hits>0])
stopifnot(length(v)==ncell(world),all(v[hits==rare]==31))
message(sum(hits==rare)," blocks with ",rare," mapped cells")
p <- zmap(matrix(v,2160,byrow=TRUE),coords=list(lat=yFromRow(world,1:2160),lon=xFromCol(world,1:4320)),
    coast=FALSE,graticule=FALSE,border=FALSE,missing="white",projection="robinson",
    extent=c(-180,180,-57,85),label="K\u00f6ppen\u2013Geiger climate classes and urban occurrence") |>
    zclasses(c(codes,T7.4="#971F24"),groups=c(groups,"urban"))
fig <- zfigure(p,font=8,title="Urban and industrial ecosystems",
    subtitle="Red indicates at least one mapped T7.4 cell per 5 arc minutes. Other colours show climate at the cell centre.",
    caption=paste("Climate 1991 to 2020, Beck et al. (2023). T7.4 major occurrence, Keith et al. (2020),",
                  "doi:10.5281/zenodo.4018314, CC BY 4.0. Unmarked locations have unknown occurrence."))
proof(fig,"occurrence",187,138,720)

# Check single presences at print size, including isolated sites.
# This small synthetic test uses an otherwise empty field at the same resolution.
marks <- cbind(c(920,1100,1300),c(1000,2160,3200))
at <- matrix(NA_real_,2160,4320)
at[marks] <- pool(c(1,rep(NA,99)),10,10)$state
test <- zmap(at,coords=list(lat=yFromRow(world,1:2160),lon=xFromCol(world,1:4320)),
    projection="robinson",extent=c(-180,180,-57,85),coast=FALSE,graticule=FALSE,
    border=FALSE,missing="white",limits=c(0,1),cmap=c("white","#971F24"))
file <- file.path("output","isolated.png")
zsave(zcompose(test,function(data,dpi) zdraw(data,dpi,TRUE)),file,187,100,720)
im <- png::readPNG(file,native=TRUE)
# Native rasters store rows consecutively.
pixels <- which(matrix(as.integer(im),nrow(im),byrow=TRUE)==as.integer(0xff241f97-2^32),arr.ind=TRUE)
centres <- zproject(test,xFromCol(world,marks[,2]),yFromRow(world,marks[,1]))
scale <- min(dim(im)[2:1]/apply(test$outline,2,function(x) diff(range(x))))
expected <- sweep(centres,2,apply(test$outline,2,function(x) mean(range(x))))*scale
expected[,2] <- -expected[,2]
expected <- sweep(expected,2,dim(im)[2:1]/2+.5,"+")
for (i in 1:3) stopifnot(any(abs(pixels[,2]-expected[i,1])<1.5 & abs(pixels[,1]-expected[i,2])<1.5))
print(pixels)
