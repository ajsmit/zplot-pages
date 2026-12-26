# zplot version 2.1.0.9038
# Carbon dioxide uptake by one Quebec plant in the CO2 experiment
# These observations describe one plant. The fitted curve is descriptive.
library(zplot)
plant <- subset(datasets::CO2, Plant == "Qn1")
fig <- zplot(plant, "conc", "uptake",
  type = "scatter"
) |>
  zlabels(
    xlab = "CO₂ concentration (µL/L)",
    ylab = "Uptake (µmol m⁻² s⁻¹)",
    title = "Carbon dioxide uptake"
  ) |>
  zfit(method = "loess", span = 1, level = .95)
zsave(fig, "plant-fit.png", 136, 95, dpi = 225)
