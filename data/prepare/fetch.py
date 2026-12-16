"""Fetch the public inputs into a new directory. Retain checksums of the actual downloads."""

from pathlib import Path
from hashlib import sha256
from urllib.request import urlopen

folder = Path("data")
folder.mkdir()
sources = {
    "city.osm.pbf": "https://download.bbbike.org/osm/bbbike/CapeTown/CapeTown.osm.pbf"
}
for i in range(2255, 2259):
    for j in range(2457, 2462):
        sources[f"{i}_{j}.png"] = (
            f"https://s3.amazonaws.com/elevation-tiles-prod/terrarium/12/{i}/{j}.png"
        )
with (folder / "sources.tsv").open("w") as report:
    for filename, url in sources.items():
        with urlopen(url, timeout=120) as response:
            data = response.read()
        if filename.endswith(".png") and not data.startswith(b"\x89PNG\r\n\x1a\n"):
            raise ValueError(f"Expected a PNG tile at {url}")
        if filename.endswith(".pbf") and b"OSMHeader" not in data[:64]:
            raise ValueError(f"Expected an OpenStreetMap extract at {url}")
        (folder / filename).write_bytes(data)
        print(filename, sha256(data).hexdigest(), url, sep="\t", file=report)
