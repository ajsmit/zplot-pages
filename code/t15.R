# A figure for a paper
library(zplot)

# Define the comparison
a <- rzarr::zarr_example(example="ostia")
v <- rzarr::zarr_lazy(a,"sea_surface_temperature")
dates <- as.Date(c("2019-11-05","2019-11-25"))
area <- list(lon=c(10.5,13.5),lat=c(-18.5,-15.5))

# Design for the final width
panel <- function(i) {
  p <- zplot(v,at=c(area,list(time=dates[i])),title=format(dates[i],"%d %B"),
    cmap="thermal",limits=c(16,28),contours=20,label="Sea surface temperature (°C)")
  zstipple(p,function(z) z>=24,"At least 24 °C",spacing_mm=2)
}
a1 <- panel(1)
a2 <- panel(2)
fig <- zfigure(a1,a2,ncol=2,share=TRUE,title="The Angola–Benguela front",
  caption="UK Met Office OSTIA, November 2019. White contours mark 20 °C. Grey indicates missing cells.",font=9)
zsave(fig,"front.pdf",180,120,dpi=350)

zsave(fig, "t15.png", 176, 115, dpi = 180)

# Compare the fraction of valid cells at or above 24 °C on each day. How would the answer change if you required valid observations on both dates?
both <- is.finite(a1$z)&is.finite(a2$z)
summary_day <- function(p) c(available=mean(p$z>=24,na.rm=TRUE),
                             common=mean(p$z[both]>=24))
print(rbind(first=summary_day(a1),last=summary_day(a2)))
stopifnot(identical(a1$x,a2$x),identical(a1$y,a2$y))
