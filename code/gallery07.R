dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Install heatwaveR and heatwave3 to regenerate the event comparisons.
library(zplot)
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
          identical(hw$events$date_peak,record$event$date_peak),
          all(sign(hw$events$intensity_max)==sign(record$event$intensity_max)),
          max(abs(hw$events$intensity_max-record$event$intensity_max))<.001)
message(nrow(hw$events)," matching intervals")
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

map <- zbasemap(projection="mercator",extent=c(107,119,-33,-26),graticule=FALSE)
locate <- function(x,window=NULL) {
    e <- transform(x$events,site="Western Australia",depth=0,lon=112.625,lat=-29.375)
    d <- transform(x$daily,site="Western Australia",depth=0)
    j <- which.max(e$intensity_max)
    f <- zevent_view(map,e,d,"Western Australia",0,e$event_no[j],window=window)
    stopifnot(identical(e[j,],f$selected))
    f
}
a <- locate(hw)
b <- locate(zevents(record))
stopifnot(a$selected$date_peak==b$selected$date_peak,
    a$selected$intensity_max>0,abs(a$selected$intensity_max-b$selected$intensity_max)<.001)
print(a$selected)
# Find an intensity peak on a day other than the warmest day of the event.
peaks <- vapply(seq_len(nrow(hw$events)),function(i) {
    e <- hw$events[i,]
    k <- which(d$t>=e$date_start & d$t<=e$date_end)
    as.numeric(d$t[k[which.max(d$temp[k])]])
},numeric(1))
j <- which(peaks!=as.numeric(hw$events$date_peak))[1]
stopifnot(is.finite(j))
f <- zflame(zevents(hw$events[j,],hw$daily),range(hw$events$date_start[j]-7,hw$events$date_end[j]+7))
stopifnot(tail(f$marks,1)[[1]]$x==as.numeric(record$event$date_peak[j]))
no_events <- zlolli(zevents(data.frame()))
stopifnot(tail(no_events$marks,1)[[1]]$text=="No events")
empty <- locate(hw,as.Date(c("1979-01-01","1979-02-28")))
for (k in c("scientific","monochrome")) {
    fig <- zmosaic(zstyle(a,k),zstyle(empty,k),ncol=2)
    proof(fig,paste0("linked-",k),170,183)
}
t <- 1:192
a <- zspectrum(sin(t*pi/12)+.3*sin(t*pi/4),unit="hour",title="Hourly observations")
b <- zphase(sin(t*pi/24),cos(t*pi/24)*.65,title="Velocity components")
c <- zcorrelation(setNames(iris[1:4],c("SL","SW","PL","PW")),title="Iris measurements")
d <- zternary(as.matrix(iris[1:3]),normalise=TRUE,title="Relative dimensions",labels=c("SL","SW","PL"))
proof(zfigure(a,b,c,d,ncol=2,font=8),"special",174,145)
proof(zdiagnostics(lm(dist~speed,cars)),"diagnostics",170,130)
