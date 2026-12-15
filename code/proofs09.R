# Supply a Natural Earth cache containing the 10m land and coastline archives.
# Run at actual size on paper with scaling disabled. The observations are simulated.
library(zplot)
out <- "output/proofs"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
coast <- zearth_data(10,layers=c("land","coast"),cache=commandArgs(TRUE)[1])
base <- function(extent,style,km,at) {
    zbasemap(projection="mercator",extent=extent,coast=FALSE,graticule=FALSE) |>
        zearth(coast,key=FALSE) |>
        zcartography(style,north="true",scale_km=km,at=at) |>
        zframe(interval=if (km<50) .25 else 1,label_interval=if (km<50) .5 else 2,
               width_mm=.8)
}
survey <- base(c(14,24,-37,-31),"marine",100,c(15,-36)) |>
    zroute(c(16,18,21,23),c(-33,-35,-35.7,-34.9),colour="#AA4727",width=.4) |>
    zsymbol(c(16,18,21,23),c(-33,-35,-35.7,-34.9),"station",2.6,fill="#F9B351") |>
    zmark(c(16,18,21,23),c(-33,-35,-35.7,-34.9),"text",text=LETTERS[1:4],size=7,offset=c(0,3.1)) |>
    zsymbol(17.4,-32.4,"buoy",3,fill="white") |>
    znames(c(18.43,22.46),c(-33.92,-34.18),c("Cape Town","Mossel Bay"),size=7)
geology <- base(c(18.5,21.5,-34,-32),"topographic",25,c(18.77,-33.78)) |>
    zline(c(19.2,19.85,20.6,21.3),c(-33.88,-33.4,-33.2,-32.3),"fault",
          colour="#943730",width=.35,spacing=4) |>
    zline(c(18.94,19.35,20.05,20.8),c(-33.25,-32.85,-32.8,-32.1),"contact",
          colour="#345765",width=.38) |>
    zsymbol(c(19,19.7,20.4),c(-32.5,-33,-32.65),"bedding",4,strike=c(30,70,10),dip=c(20,45,65)) |>
    zsymbol(c(20,20.9),c(-33.7,-33.27),"foliation",4,strike=c(55,135),dip=c(35,80))
weather <- base(c(12,32,-40,-26),"thematic",250,c(14,-38)) |>
    zline(c(14,17,20,21),c(-34,-33,-34,-36),"cold",colour="#306998",spacing=5) |>
    zline(c(21,25,28,31),c(-36,-36,-35,-33),"warm",colour="#C74B32",spacing=5) |>
    zbarbs(x=c(15,20,23,27,30,25),y=c(-30,-29,-32,-30,-28,-38),
           speed=c(10,15,25,35,5,50),bearing=c(270,300,320,30,180,90),
           spacing_mm=0,length_mm=6,hemisphere="south")
titles <- c("Agulhas Bank survey","Cape Fold Belt structures","Southern Africa winds")
keys <- c("Circles A to D mark stations along the survey route. The diamond marks a buoy.",
          "Ticks show dip direction and numbers give dip in degrees. Open triangles mark foliation. Teeth mark a thrust fault. The plain line marks a contact.",
          "Barbs point upwind. A half barb represents 5 kn, a full barb 10 kn and a flag 50 kn. Triangles mark the cold front and semicircles the warm front.")
for (i in 1:3) for (width in c(85,180)) {
    fig <- zfigure(list(survey,geology,weather)[[i]],title=titles[i],
        subtitle="Simulated observations   /   Mercator",
        caption=paste0(keys[i],"\nNatural Earth, 1:10 million."),font=if (width==85) 8 else 10)
    stem <- file.path(out,paste0(c("survey","geology","weather")[i],"-",width))
    for (ext in c(".pdf",".svg"))
        zsave(fig,paste0(stem,ext),width,if (width==85) 108 else 177)
    # Retain vector geometry and text. The sheets contain no embedded rasters.
    s <- readLines(paste0(stem,".svg"),warn=FALSE)
    stopifnot(!any(grepl("<image",s)))
    pattern <- gregexpr("#[0-9a-fA-F]{6}(?![0-9a-fA-F])",s,perl=TRUE)
    regmatches(s,pattern) <- lapply(regmatches(s,pattern),function(x) {
        if (!length(x)) return(character())
        grey(drop(c(.2126,.7152,.0722)%*%col2rgb(x))/255)
    })
    writeLines(s,paste0(stem,"-grey.svg"))
    stopifnot(system2("gs",c("-q","-dBATCH","-dNOPAUSE","-sDEVICE=pdfwrite",
        "-sColorConversionStrategy=Gray",paste0("-sOutputFile=",stem,"-grey.pdf"),
        paste0(stem,".pdf")))==0)
}
