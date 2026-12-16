# zplot version 2.1.0.9001
# Check the assumptions of a linear model
# Does a straight line describe how the stopping distance of a car increases with
# its speed? Look for patterns in the residuals.

# Load the package
library(zplot)

# Fit the model to the cars dataset that comes with R
model <- lm(dist ~ speed, data = cars)

# Draw the residuals, the fitted values and the leverage
fig <- zdiagnostics(model)

# Save the figure (width and height in mm)
zsave(fig, "diagnostics.png", width = 170, height = 130, dpi = 210)
