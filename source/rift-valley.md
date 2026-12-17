The line of earthquakes at 10 km is unusually straight. Of the 1,895 events in the [USGS ComCat selection](https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=2000-01-01&endtime=2026-01-01&minlatitude=-15&maxlatitude=16&minlongitude=27&maxlongitude=45&minmagnitude=4&eventtype=earthquake&orderby=time-asc), 1,711 have that reported depth. The [USGS sometimes assigns 10 km](https://www.usgs.gov/faqs/why-do-so-many-earthquakes-occur-a-depth-10km) when observations give little information about depth. The figure distinguishes those records by colour. Individual records can still represent earthquakes located at 10 km.

Compare the centre map with the section at the same latitude. We retain all events in the geographical window regardless of their distance from the rift. The section combines all longitudes. Symbol diameter increases with the reported magnitude, which can have different definitions between events.

The map shows [USGS geological provinces](https://doi.org/10.3133/ofr97470A) over [NOAA ETOPO 2022](https://doi.org/10.25921/fd45-gt74). Fine lines mark boundaries between provinces. To label a surface, supply projected coordinates and text in `sites`. Omit `z` so that zplot samples the terrain at each location.

### Distinguish observation depth from surface position

Run the full script below to prepare the projected locations. Here we put the epicentres on the terrain by passing horizontal coordinates alone. Compare the resulting map with the section on the right of the sheet.

```r
epicentres <- zlandscape(
  z, altitude = 90, perspective = 0, shading = 11,
  sites = q[c("x", "y", "size", "colour")]
)
print(epicentres)
```
