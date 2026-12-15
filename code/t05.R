# When two colours mean the same value
library(zplot)

# Keep the units with the field
u <- seq(-2,2,length.out=41)
v <- outer(u,u,function(y,x) 14+4*exp(-(x^2+y^2)))
panel <- function(a,title) zplot(a,units="degC",cmap="thermal",
  label="Temperature (°C)",title=title,limits=c(14,20))

# Compare on a common scale
a <- panel(v,"First survey")
b <- panel(v+2,"Second survey")
fig <- zfigure(a,b,share=TRUE,ncol=2,font=9)
print(range(b$z-a$z))

zsave(fig, "t05.png", 176, 115, dpi = 180)

# Suppose the second instrument supplied kelvin. Convert the measurements before calculating the difference and verify the increment in every cell.
kelvin <- v+2+273.15
delta <- kelvin-273.15-v
stopifnot(max(abs(delta-2))<1e-10)
