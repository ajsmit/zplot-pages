dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Simulated survey with separate hydraulic heads on each side of a fault.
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

set.seed(503)
x <- seq(1,399,2)
y <- seq(1,239,2)
wells <- expand.grid(x=seq(20,380,40),y=seq(20,220,40))
wells$x <- wells$x+runif(nrow(wells),-10,10)
wells$y <- wells$y+runif(nrow(wells),-10,10)
fault <- function(y) 173+.23*y
block <- function(x,y) 1+(x>fault(y))
head_m <- function(x,y) 86+.044*x+8*sin(y/60)+24*(block(x,y)-1)
observed <- with(wells,head_m(x,y))
region <- with(wells,block(x,y))
target <- outer(y,x,function(y,x) block(x,y))
surface <- function(separate,title) {
    p <- zgrid(wells$x,wells$y,observed,x,y,"idw",radius=95,
               region=if (separate) region else rep(1,length(region)),
               target=if (separate) target else target*0+1,
               cmap=rev(hcl.colors(256,"YlGnBu")),limits=c(80,140),
               units="m",label="Hydraulic head (m)",aspect="equal",title=title,
               xlab="Easting (m)",ylab="Northing (m)")
    zmark(p,wells$x,wells$y,fill="white",size=1.3,width=.15) |>
        zline(fault(y),y,"boundary",width=.45,colour="#90284C") |>
        zmark(c(0,400),120,"line",width=.32,colour="#132D40") |>
        zmark(c(12,388),127,"text",text=c("A","B"),size=7.5,face=2,halo="white")
}
a <- surface(FALSE,"a    All nearby wells")
b <- surface(TRUE,"b    Wells in the same fault block")
stopifnot(max(b$z[target==1])<=max(observed[region==1])+1e-8,
          min(b$z[target==2])>=min(observed[region==2])-1e-8)
upper <- zfigure(a,b,ncol=2,share=TRUE,font=9,title="Groundwater across a fault",
    subtitle="Simulated well observations    /    Inverse distance weighting within 95 m")
at <- x
ground <- function(x) 149+.025*x+7*cos(x/53)
line <- cbind(c(0,400),120)
location <- c(55,142,267,348)
rocks <- c(Sand="#EDB658",Clay="#994969",Gravel="#357C79")
profile <- function(i) {
    x0 <- location[i]
    h <- zborehole(c(x0,120,ground(x0)),seq(0,100,10),
                   if (i%%2) 90 else 270,seq(4,24,2),line,2)
    stopifnot(all(h$inside),tail(h$tvd,1)<100)
    zsection(h,c(0,28,if (i==2) 74 else 62),c(28,62,100),
             names(rocks),rocks,exaggeration=1,datum="m")
}
section <- zplot(at,ground(at),xlab="Distance from A (m)",ylab="Elevation (m)",
                 title="c    Section A to B",colour="#493D31") |>
    zaxes(x=c(0,400),y=c(30,190),fixed=TRUE)
section <- zmark(section,c(at,rev(at)),c(ground(at),rep(30,length(at))),
                 "polygon",colour=NA,fill="#EEE8DB") |>
    zmark(at,ground(at),"line",colour="#493D31",width=.48) |>
    zline(rep(fault(120),2),c(30,ground(fault(120))),"boundary",colour="#90284C")
for (i in seq_along(location)) {
    bore <- profile(i)
    section$marks <- c(section$marks,bore$marks)
}
for (k in 1:2) {
    j <- which(block(x,120)==k)
    section <- zmark(section,x[j],b$z[60,j],"line",colour="#13639B",width=.6)
}
section <- zmark(section,c(16,94,160),179,"segments",c(26,104,170),179,colour=rocks,width=2.3) |>
    zmark(c(31,109,175),179,"text",text=names(rocks),size=8,just="left") |>
    zmark(c(245,267),179,"line",colour="#13639B",width=.6) |>
    zmark(273,179,"text",text="Hydraulic head",size=8,just="left")
lower <- zfigure(section,font=9,caption=paste("Dashed lines mark the fault. The section uses the nearest grid row in b.",
    "Four deviated boreholes show logged intervals. The gap marks missing core. All elevations use a local datum."))
proof(zmosaic(upper,lower,ncol=1,heights=c(1.1,1)),"geology",180,181,190)
