"""Generalise the transport lines at street and regional scales."""

import geopandas as gp
import shapely as sh
from pathlib import Path

f = "data/peninsula.gpkg"
out = Path("layers.gpkg")
out.unlink(missing_ok=True)


def put(g, name, tol=0):
    g = g.copy()
    if tol:
        g.geometry = g.geometry.simplify(tol)
    g[["geometry", "kind", "name", "zlevel"]].to_file(out, layer=name)


def get(k):
    return gp.read_file(f, layer=k)


for k in ["ocean", "coast", "sites", "land"]:
    put(get(k), k, 1 if k != "sites" else 0)
n = get("network")
b = get("buildings")
r = sh.box(260950, 6242600, 261800, 6243250)
put(b[b.intersects(r)], "blocks")
put(b[b.area > 6000], "large")
put(n[n.intersects(r)], "streets")
roads = n[n.kind != "service"].copy()
roads.loc[(roads.kind == "rail") & (roads.name == "") & (roads.length < 45), "kind"] = (
    "yard"
)
put(roads[roads.kind != "yard"], "network", 2)
walk = get("walks")
put(walk[(walk.length > 200) & (walk.name != "")], "trails", 2)
print(out.stat().st_size)
