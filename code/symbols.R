dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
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

sheet <- function(title) {
    p <- zplot(c(0,100),c(0,110),title=title,aspect="equal")
    p$empty <- p$blank <- TRUE
    p
}
p <- sheet("a    Survey and settlement")
symbols <- c("station","survey","settlement","spot","buoy","mooring","gauge","weather",
             "quadrat","woodland","wetland","sounding")
names <- c("Station","Survey mark","Settlement","Spot height","Buoy","Mooring",
           "Tide gauge","Weather station","Quadrat","Woodland","Wetland","Sounding (m)")
for (i in seq_along(symbols)) {
    y <- 110-(i-1)*10
    p <- zsymbol(p,10,y,symbols[i],3.2,fill="#EAC074") |>
        zmark(24,y,"text",text=names[i],just="left",size=8)
}
q <- sheet("b    Lines and boundaries")
kinds <- c("road","rail","stream","seasonal","boundary","fault","contact","cold","warm",
           "transect","habitat","coast")
labels <- c("Road","Railway","Stream","Seasonal stream","Boundary","Thrust fault","Contact",
            "Cold front","Warm front","Transect","Habitat limit","Coastal segment")
for (i in seq_along(kinds)) {
    y <- 110-(i-1)*10
    ink <- switch(kinds[i],stream=,seasonal=,cold="#186DA7",warm="#C04832",
                  habitat="#37815B",coast="#DA8B26","#283B43")
    q <- zline(q,c(2,28),c(y,y),kinds[i],width=if (i%in%c(1,12)) .9 else .32,
               colour=ink,spacing=3.2) |>
        zmark(35,y,"text",text=labels[i],just="left",size=8)
}
r <- sheet("c    Orientation and flow")
r <- zsymbol(r,14,110,"bedding",4.4,strike=0,dip=35) |>
    zsymbol(14,100,"foliation",4.4,dip_direction=90,dip=60) |>
    zmark(34,c(110,100),"text",text=c("Bedding","Foliation"),just="left",size=8)
speeds <- c(0,5,10,50,65,105)
y <- seq(80,30,by=-10)
r <- zbarbs(r,x=rep(7,6),y=y,speed=speeds,bearing=rep(90,6),spacing_mm=0,
            length_mm=7,hemisphere="north") |>
    zmark(34,y,"text",text=paste(speeds,"kn"),just="left",size=8) |>
    zbarbs(x=7,y=20,speed=10,bearing=90,hemisphere="south") |>
    zmark(34,20,"text",text="10 kn south",just="left",size=8) |>
    zvectors(u=1,v=0,x=7,y=0,key=FALSE) |>
    zmark(34,0,"text",text="Current to east",just="left",size=8)
fig <- zfigure(p,q,r,ncol=3,title="Symbols for field observations and maps",font=9,
    subtitle="Project symbols and schematic line styles    /    Wind barbs in knots",
    caption="Wind from the east, northern convention unless marked south. Sounding depths require a stated vertical datum on the map.")
proof(fig,"symbols",185,105)
