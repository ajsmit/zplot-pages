# zplot version 2.1.0.9033
# An invented coastal survey. Positions are local offsets in metres from a UTM grid point.
library(zplot)
library(sf)
east <- 440000
north <- 6150000
x <- seq(0,1200,5)
y <- seq(0,920,5)
floor_z <- outer(y,x,function(v,u) 1.2*(245-v) + 40*sin(u/180))
map <- zplot(floor_z, coords = list(y = y+north,x = x+east), units = "m",
             aspect = "equal", cmap = c("#E4F6F2","#AFDDE2","#82BACC","#4286AC"),
             limits = c(0,350), contours = seq(50,350,50), contour_width_mm = 0.05821,
             contour_colour = "#32687D94") |>
  zdeclare(crs = 32734)

# Adjacent polygons use identical contact vertices.
coast <- 245+40/1.2*sin(x/180)
boundary <- function(i, shift) {
  if (i==0) return(coast)
  if (i==5) return(rep(920,length(x)))
  245 + shift + 135*i + 39*sin(x/161-i*.64) - 37*cos(x/108+i*.86)
}
rock <- c("sandstone","shale","limestone","conglomerate","granite")
inks <- c("#916538","#5A7F71","#657998","#8B6543","#864D45")
paper <- c("#F3DDA5","#BCD9C3","#C8D8EA","#E9C9AE","#ECA798")
# Split the units at the interpreted fault traces before drawing contacts.
left <- cbind(east+c(200,235,301,406,449,520),north+c(920,822,613,411,305,0))
right <- cbind(east+c(790,835,879,945,1005,1070),north+c(0,287,423,552,777,920))
block <- function(a,b) {
  ring <- rbind(a,b,a[1,])
  st_sfc(st_polygon(list(ring)),crs=32734)
}
west <- cbind(east, north+c(0,920))
eastern <- cbind(east+1200, north+c(920,0))
blocks <- list(block(west,left),block(left,right),block(right,eastern))
for (i in seq_along(rock)) {
  units <- Map(function(area,delta) {

    lo <- boundary(i-1,delta)
    hi <- boundary(i,delta)
    ring <- cbind(east+c(x,rev(x),x[1]),north+c(lo,rev(hi),lo[1]))
    st_intersection(area,st_sfc(st_polygon(list(ring)),crs=32734))
  },blocks,c(30,-26,17))
  unit <- do.call(c,units)
  map <- zlayer(map, unit, formation=rock[i],label=tools::toTitleCase(rock[i]),
                fill=paper[i],colour=inks[i],width_mm=.2)
}
map <- map |>
  zline(east+x,north+coast,"coast",colour="#225A6B",width_mm=.42) |>
  zline(left[1:5,1],left[1:5,2],
        "fault",fault="ball-bar",dip_direction=65,colour="#803D34",spacing_mm =10,
        key="Normal fault") |>
  zline(right[2:6,1],right[2:6,2],
        "fault",fault="thrust",dip_direction=290,colour="#583641",spacing_mm =8,
        key="Thrust") |>
  zline(east+590+74*sin(y/107), north+920-y*.75, "stream", colour="#196586",
        label="Alder River",label_size=12,width_mm=.82,halo="#E0F5F4") |>
  zline(east+x, north+745+36*sin(x/176), "ridge",colour="#704935",
        label="Copper Ridge",label_size=13,halo="#FFEFDD",width_mm=.16) |>
  zline(east+x,north+coast-150/1.2,"submarine",colour="#144661",
        label="150 m isobath", label_size=14, halo="#CBE7EE",width_mm=.18)
sheet <- zsheet(map, "Rock units along a folded coast",
  subtitle="05     /     SIMULATED GEOLOGY     •     ISOBATHS EVERY 50 m",
  scale=4500,ticks=200,key="auto",accent="#935540",
  caption="Illustrative lithologies and structural symbols   •   UTM 34S   •   Depth increases offshore   •   All names and features are fictitious")
report <- zsave(sheet,"formations.pdf",297,297,layout_report=TRUE)
print(subset(report$labels,type=="path"))
stopifnot(sum(report$labels$type=="path" & report$labels$status=="placed") == 3)
zsave(sheet,"formations.png",297,297,dpi=160)
