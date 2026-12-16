# Rebuilding the Cape Town data

The [R example](../../code/peninsula.R) works directly with [the prepared archive](../peninsula.zip). Use the scripts in this directory only to reproduce the data preparation or to investigate changes in the sources.

Create an empty working directory. Copy the four Python scripts, the requirements and the checksums into that directory. Use an isolated Python environment with the packages listed in requirements.txt. The extraction replaces derived files with the same names.

```sh
python3 -m venv env
env/bin/python -m pip install -r requirements.txt
env/bin/python fetch.py
(cd data && shasum -a 256 -c ../snapshot.sha256)
env/bin/python terrain.py
env/bin/python extract.py
env/bin/python trim.py
```

Check the hashes before using the results. BBBike refreshes the city extract and the source tiles may change. A different digest signals a different input. The feature counts and names used by the lesson apply to the published snapshot. For a new survey, review the geometry and select the new street names before rendering.

To use the local files, replace the archive download, verification and extraction block in the R example with `folder <- "."`. Leave the verification in place for the published archive. GeoPackage creation dates can change even for identical features.

The script polygonises the coastline and selects the water polygon that contains a known offshore point. A new region needs a fresh extent, projection, tile range, city extract and water check. Inspect islands and enclosed water before classifying polygons. See the [data notes](../README.md) for source attribution and licensing.
