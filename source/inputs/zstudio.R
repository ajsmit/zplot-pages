# Draw the initial field (zplot)
field <- zplot(volcano) |> zdeclare(units = "m")
field
session <- zexplore(field, source = "Maunga Whau")
app <- zstudio(session)
class(app)

# Open the interactive view in an R session
if (interactive()) print(app)
