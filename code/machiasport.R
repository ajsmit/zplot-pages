# zplot version 2.1.0.9036
# C-501, USGS SIR 2009-5120, Appendix 5, Table 5G-1.
library(zplot)
fractures <- data.frame(
  depth = c(5.30, 10.43, 13.55, 13.84),
  dip_direction = c(184, 137, 313, 114),
  strike = c(94, 47, 223, 24), dip = c(23, 83, 86, 26)
)
# Vertical depths in the table refer to land surface. Convert to the casing datum.
az <- 77 * pi / 180
route <- rbind(c(0, 0), 11 * c(sin(az), cos(az)))
below_ground <- c(11.10, 24.37, 32.43, 33.19) * .3048
collar <- 3.3 * .3048
survey <- zborehole(c(0, 0, collar), c(0, fractures$depth), 77,
  section = route, tvd = c(0, collar + below_ground)
)
panel <- zsection(survey,
  structures = fractures, trace_m = 1.45, datum = "m relative to ground",
  title = "Machiasport   /   Borehole C-501"
) |> zaxes(x = c(-1, 11), y = c(-12, 2))
s <- panel$structures
stopifnot(isTRUE(all.equal(s$elevation, -below_ground)))
print(s[, c("depth", "elevation", "dip", "apparent_dip")])
panel <- panel |>
  zmark(-1, 0, "segments", 11, 0, colour = "#849995", linetype = 2) |>
  zmark(10.5, .45, "text", text = "Ground at collar", just = "right", size = 9) |>
  zmark(s$chainage[1:3], s$elevation[1:3], "text",
    text = sprintf("%.2f m", s$depth[1:3]), just = "right", offset_mm = c(-12, 0), size = 9
  ) |>
  zmark(s$chainage[4], s$elevation[4], "text",
    text = "13.84 m", just = "left",
    offset_mm = c(10, -3), size = 9
  )
zsave(panel, "machiasport.pdf", 165, 188)
zsave(panel, "machiasport.png", 165, 188, dpi = 190)
