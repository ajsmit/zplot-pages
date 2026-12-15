dir.create("man/figures", recursive=TRUE, showWarnings=FALSE)
# Reproduce the candidate figures with the installed package.
library(zplot)
out <- "output/candidate"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
save <- function(p,name,w=186,h=128) {
    zsave(p,file.path(out,paste0(name,".pdf")),w,h,300)
    zsave(p,file.path(out,paste0(name,".png")),w,h,180)
}
x <- 10*seq_len(ncol(volcano))
y <- 10*seq_len(nrow(volcano))
a <- zsurface(volcano,x,y,values=outer(y,x,function(y,x) cos(y/260)*x/100),
              title="a    Simulated field",label="Anomaly",cmap="anomaly",limits=c(-6,6))
b <- zsurface(volcano,x,y,wire=TRUE,title="b    Elevation grid",label="Elevation (m)")
v <- seq(-2.4,2.4,length.out=29)
u <- outer(outer(v,v,function(y,x) (x+.6*sin(2*y))^2+.7*y^2),v,
           function(r,z) exp(-r-z^2))
vol <- function(title,...) zvolume(u,v,v,v,...,title=title,label="Simulated grade",limits=c(0,1))
c <- vol("c    Orthogonal slices",slices=list(y=15,x=15,z=15))
d <- vol("d    Grade above 0.2",type="blocks",level=.2)
e <- vol("e    Isosurface at 0.2",type="iso",level=.2,lighting=TRUE)
set.seed(312)
xyz <- matrix(runif(7200,-2,2),ncol=3)
grade <- exp(-(xyz[,1]+.6*sin(2*xyz[,2]))^2-.7*xyz[,2]^2-xyz[,3]^2)
f <- zobjects(points=xyz,values=grade,limits=c(0,1),size=.52,
              title="f    Samples and boreholes",label="Simulated grade",down=TRUE)
for (x0 in c(-1,1)) {
    survey <- zborehole(c(x0,0,2.4),0:4,90,10,rbind(c(-2,0),c(2,0)))
    f <- zobjects(f,as.matrix(survey[c("x","y","tvd")])-cbind(0,0,rep(2.4,5)),
                  cbind(1:4,2:5),size=.7,colour="#C54527")
}
save(zmosaic(zcamera(a,exaggeration=3),zcamera(b,exaggeration=3),c,d,e,f,ncol=3),"scenes",210,165)

# Petal length and width in the iris data supplied with R.
a <- zempirical(iris$Petal.Length,group=iris$Species,rug=TRUE,xlab="Petal length (cm)")
b <- zfit(iris$Petal.Length,iris$Petal.Width,xlab="Petal length (cm)",ylab="Petal width (cm)",
          title="Fitted mean and 95% confidence band")
c <- zhalfeye(iris$Petal.Length,xlab="Petal length (cm)",title="Median and central intervals")
d <- zreduce(iris$Petal.Length,iris$Petal.Width,iris$Sepal.Width,
             seq(0,7,.5),seq(0,2.6,.2),label="Mean sepal width (cm)",
             xlab="Petal length (cm)",ylab="Petal width (cm)",missing="white")
save(zlayout(c("AAB","CCD"),A=a,B=b,C=c,D=d,widths=c(1,1,2)),"distributions",198,142)
save(zjoint(iris$Petal.Length,iris$Petal.Width,"Length (cm)","Width (cm)"),"joint",145,145)
save(zpairs(iris[1:3]),"pairs",180,180)
save(zcluster(as.matrix(scale(iris[seq(1,150,20),1:4])),cmap="anomaly",
              label="Standard deviations from the mean",limits=c(-2.5,2.5)),"cluster",125,108)
a <- zinterval(1:5,1:5,c(.7,1,2,3.7,4),1:5+.25,1:5-.4,1:5+.8,title="Asymmetric intervals") |>
    zcurve(function(x) x+.2*sin(3*x),colour="#BC4337") |> zreference(vertical=3,lty=3)
b <- zstairs(c(0,1,2,3,5,7,8),c(2,3,NA,2,1,5),title="Irregular sampling")
c <- zstack(1:7,cbind(A=1:7,B=c(3,4,2,NA,3,4,5)),title="Cumulative totals")
d <- zeventplot(list(East=c(1,3,6),West=c(3,4,7)),title="Sampling dates")
save(zfigure(a,b,c,d,ncol=2,font=8),"intervals")
p <- zbasemap()
for (y in seq(-60,60,30)) for (x in seq(-150,150,30))
    p <- zcircle(p,x,y,850,colour="#388188",width=.22)
p <- zroute(p,c(144,-122),c(36,48),colour="#CC4A27",width=.65)
save(zfigure(p,title="Equal distances on the Equal Earth projection",
             caption="Circles of radius 850 km and a geodesic across the date line. Coastlines from maps."),"routes",180,115)

lat <- seq(-32,-22,length.out=84)
lon <- seq(16,27,length.out=96)
frame <- function(i) {
    z <- outer(lat,lon,function(y,x) 95*exp(-((y+27+sin(x*.7))^2+(x-18-.6*i)^2)/6))
    zstipple(zmap(z,coords=list(lat=lat,lon=lon),projection="mercator",coast=FALSE,
                  graticule=FALSE,label="Rainfall (mm)",limits=c(0,100),cmap="Viridis"),
             function(z) z>60,"Above 60 mm",colour="white")
}
m <- zmovie(frame,as.Date("2020-02-23")+0:11,title="Simulated rainfall")
zanimate(m,file.path(out,"rain.png"),fps=3,width=110,height=122,dpi=135)
for (i in 1:12) zsave(zstill(m,i),file.path(out,sprintf("day%02d.png",i)),110,122,135)
a <- frame(3)
a$limits <- c(2,70)
a <- znorm(zscale(a,under="#333333",over="#B63F23"),"power",.4)
b <- a
b$key <- "right"
save(zlayout("AB",A=zfigure(a,font=8),B=zfigure(b,font=8)),"keys",190,115)
