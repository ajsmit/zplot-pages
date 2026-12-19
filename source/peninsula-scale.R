# Compare two selection rules over the same area at the same magnification.
blocks <- read_map("blocks")
street <- read_map("streets")
compare <- function(scale) {
  kept <- zfeatures(blocks, scale, min_mm2 = 1)
  print(table(attr(kept, "selection")$reason))
  heading <- sprintf("Rule for 1:%s    /    %d retained", format(scale, big.mark = ","), nrow(kept))
  zbasemap(bounds = c(260950, 261800, 6242600, 6243250), crs = 32734,
           title = heading, background = "#F6F3ED") |>
    zlayer(land[land$name %in% "Company's Garden", ], colour = NA, fill = "#C4DDB3") |>
    zlayer(kept, colour = "#244859", fill = "#557383", width_mm = .07) |>
    znetwork(street, "kind", "zlevel", width_mm = 1.65, colour = "#AC9778",
             fill = "#FFFDF7", major = "#EBB153") |>
    zaxes(xticks = c(261100, 261400, 261700), yticks = c(6242700, 6243000, 6243200),
          xlabels = c("261.1", "261.4", "261.7"), ylabels = c("6242.7", "6243.0", "6243.2"),
          fixed = TRUE) |>
    zlabels(xlab = "Easting (km)", ylab = "Northing (km)")
}
selection <- zfigure(compare(10000), compare(75000), ncol = 2, font = 9)
zsave(selection, "cape-scale.png", 204, 96, dpi = 230)
