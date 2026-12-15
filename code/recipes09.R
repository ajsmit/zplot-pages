# Numerical comparisons and examples of user-supplied statistical summaries.
library(zplot)
out <- "output/candidate"
dir.create(out,showWarnings=FALSE,recursive=TRUE)
same <- function(a,b) isTRUE(all.equal(a,b,check.attributes=FALSE))

# Supply a Gaussian probability density with explicit bandwidths in cm.
x <- iris$Petal.Length
y <- iris$Petal.Width
gx <- seq(-.25,8.25,length.out=151)
gy <- seq(-.55,3.25,length.out=101)
kernel <- function(grid,sample,bw) dnorm(outer(grid,sample,"-")/bw)/bw
density <- tcrossprod(kernel(gy,y,.15),kernel(gx,x,.3))/length(x)
stopifnot(abs(sum(density)*diff(gx)[1]*diff(gy)[1]-1)<1e-4)
p <- zplot(density,coords=list(y=gy,x=gx),xlab="Petal length (cm)",ylab="Width (cm)",
           label="Density (per square cm)",title="Bivariate density") |>
    zbands(breaks=c(.03,.08,.16,.32,.64))

# A frequency polygon with the histogram counts. Include empty bins.
h <- hist(x,breaks=seq(0,7,.25),plot=FALSE)
q <- zstairs(h$breaks,h$counts,colour="#718D9D",title="Frequency polygon",
             ylab="Number of flowers",xlab="Petal length (cm)") |>
    zmark(h$mids,h$counts,"line",colour="#BD452A",width=.45)
stopifnot(sum(q$marks[[1]]$y)==nrow(iris))

# Nested boxes at stated sample quantiles and dots ranked within bins.
groups <- split(x,iris$Species)
r <- zplot(c(0,4),c(.5,7.25),title="Central 50%, 75% and 87.5%",ylab="Petal length (cm)")
r$empty <- TRUE
attr(r$x,"ticks") <- list(at=1:3,labels=names(groups))
for (j in seq_along(groups)) {
    a <- groups[[j]]
    lower <- c(.0625,.125,.25)
    w <- c(.12,.21,.3)
    r <- zmark(r,j-w,quantile(a,lower),"rect",j+w,quantile(a,1-lower),
               colour="white",fill=c("#B4D9D3","#60A99F","#1D6B69")) |>
        zmark(j-.28,median(a),"segments",j+.28,colour="white",width=.5)
}
bin <- round(x/.25)*.25
rank <- ave(seq_along(bin),bin,FUN=seq_along)
s <- zplot(bin,rank,type="scatter",title="Observations in 0.25 cm bins",
           xlab="Petal length (cm)",ylab="Position within bin")
stopifnot(all(tapply(rank,bin,max)==as.numeric(table(bin))))
zsave(zfigure(p,q,r,s,ncol=2,font=8),file.path(out,"recipes.png"),185,146,180)

# Use an independently written Surfer ASCII fixture with a known plane.
file <- tempfile(fileext=".grd")
writeLines(c("DSAA","4 3","100 130","200 220","0 7",
             "0 1 2 3","2 3 1.70141e38 5","4 5 6 7"),file)
map <- zgis(file)
expected <- outer(0:2,0:3,function(i,j) 2*i+j)
expected[2,3] <- NA_real_
stopifnot(same(map$x,seq(100,130,10)),same(map$y,seq(200,220,10)),same(map$z,expected))
copy <- tempfile(fileext=".grd")
zwrite_gis(map,copy,"GSAG")
v <- scan(copy,skip=5,quiet=TRUE)
v[v>1e30] <- NA_real_
stopifnot(same(matrix(v,3,4,byrow=TRUE),expected))

# The section at longitude 18 E must equal the corresponding column of
# every monthly field. Ensemble agreement uses available members only.
lon <- seq(12,24,.25)
lat <- seq(-36,-26,.25)
t <- as.Date("2024-01-01")+0:30
z <- outer(outer(lat,lon,function(y,x) sin(y+x/3)),0:30,function(a,t) a+cos(t/6))
at <- list(lat=lat,lon=lon,time=t)
a <- zplot(z,coords=at,index=list(time=12),units="K",label="Simulated anomaly (K)",
           cmap="anomaly",limits=c(-2,2))
members <- outer(a$z,c(-.75,-.25,.25,.75),"+")
members[1:10,,1] <- NA
agreement <- apply(members>0,1:2,mean,na.rm=TRUE)
a <- zstipple(a,agreement>=.75,"At least 75% positive",by_position=TRUE)
b <- zplot(z,coords=at,at=list(lon=18),units="K",label=a$label,cmap="anomaly",limits=c(-2,2))
stopifnot(same(b$z,z[,25,]),same(a$z[,25],b$z[,12]),
          all(a$patterns[[1]]$mask==(rowSums(members>0,dims=2,na.rm=TRUE)>=
                                          .75*rowSums(is.finite(members),dims=2))))
a <- zmark(a,18,range(lat),"line",colour="black")
zsave(zfigure(a,b,ncol=2,share=TRUE,font=8,title="Simulated field and section at 18 E"),
      file.path(out,"section.png"),185,101,200)
message("Density, histogram, Surfer grid, agreement and section checks passed.")

# Compare all vertices in a horizontal slice and vertical section with
# the same selections from a labelled array in zplot.
v <- array(seq_len(5*7*4),c(5,7,4))
xy <- list(y=seq(0,40,10),x=seq(0,60,10),depth=seq(0,30,10))
plan <- zplot(v,coords=xy,index=list(depth=2))
section <- zplot(v,coords=xy,index=list(y=3),x="x",y="depth")
for (key in c("z","y")) {
    s <- zvolume(v,xy$x,xy$y,xy$depth,slices=if (key=="z") list(z=2) else list(y=3))
    part <- s$data$parts[[1]]
    grid <- if (key=="z") plan else section
    j <- match(part$xyz[,1],grid$x)
    i <- match(part$xyz[,if (key=="z") 2 else 3],grid$y)
    stopifnot(nrow(part$xyz)==length(grid$z),same(part$values,grid$z[cbind(i,j)]))
}
message("The horizontal slice and vertical section match the labelled array.")
# The unused legend entry retains its named ink even in an empty facet.
d <- data.frame(season=factor(c("Wet","Dry"),levels=c("Wet","Dry","Both")),
                group=factor(c("A","B"),levels=c("A","B","C")),x=1:2,y=2:1)
f <- zfacet(d,"x","y","season","group",colours=c(A="#246792",B="#CC6600",C="#634B77"))
dst <- file.path(out,"facets.svg")
zsave(f,dst,180,142)
svg <- readLines(dst,warn=FALSE)
stopifnot(sum(grepl(">C</text>",svg,fixed=TRUE))==3,
          sum(grepl("#634B77",svg,fixed=TRUE))>=3)
message("Three facets retain the unused level and its colour.")
