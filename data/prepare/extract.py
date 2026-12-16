"""Prepare a metric Cape Peninsula extract. Requires osmium, geopandas, pyproj and shapely."""

from collections import defaultdict
from pathlib import Path
import osmium as osm
import geopandas as gp
import shapely as sh
from pyproj import Transformer

source = Path("data/city.osm.pbf")
out = Path("data/peninsula.gpkg")
out.unlink(missing_ok=True)
bounds = (249300, 6224625, 269775, 6250050)
box = sh.box(*bounds)
clip = box.buffer(500, join_style=2)
tr = Transformer.from_crs(4326, 32734, always_xy=True)
layers = defaultdict(list)


def add(layer, geom, kind, name="", level=0):
    for obj in sh.get_parts(geom):
        if obj.is_empty:
            continue
        if obj.geom_type == "GeometryCollection":
            add(layer, obj, kind, name, level)
        elif obj.geom_type in ["LineString", "Polygon", "Point"]:
            layers[layer].append((obj, kind, name, level))


def write(layer):
    data = gp.GeoDataFrame(
        layers[layer], columns=["geometry", "kind", "name", "zlevel"], crs=32734
    )
    print(layer, len(data), data.kind.value_counts().to_dict(), flush=True)
    data.to_file(out, layer=layer, driver="GPKG")


factory = osm.geom.WKBFactory()


def xy(o):
    return sh.transform(o, tr.transform, interleaved=False)


for w in osm.FileProcessor(str(source)).with_locations().with_areas():
    t = w.tags
    name = t.get("name", "")
    nat = t.get("natural")
    if w.is_node():
        if not name:
            continue
        k = (
            t.get("railway")
            or t.get("place")
            or nat
            or t.get("tourism")
            or t.get("aerialway")
            or t.get("man_made")
        )
        if k not in [
            "station",
            "halt",
            "suburb",
            "neighbourhood",
            "peak",
            "lighthouse",
            "cape",
            "beach",
            "saddle",
            "viewpoint",
            "locality",
        ]:
            continue
        pt = sh.Point(tr.transform(w.location.lon, w.location.lat))
        if pt.within(box):
            add("sites", pt, k, name)
    elif w.is_way():
        k = t.get("highway")
        if nat == "coastline":
            k = "coast"
        elif t.get("aerialway") == "cable_car":
            k = "cable"
        elif t.get("railway") == "rail" and t.get("service") not in (
            "yard",
            "siding",
            "spur",
            "crossover",
        ):
            k = "rail"
        elif t.get("waterway") in ["river", "stream", "canal"]:
            k = "stream"
        elif not k or t.get("area") == "yes":
            continue
        if k.endswith("_link"):
            k = k[:-5]
        if k in ("unclassified", "living_street", "pedestrian"):
            k = "residential"
        if k in ("track", "bridleway"):
            k = "path"
        if k not in [
            "motorway",
            "trunk",
            "primary",
            "secondary",
            "tertiary",
            "residential",
            "path",
            "rail",
            "coast",
            "stream",
            "cable",
            "service",
            "footway",
        ]:
            continue
        if k == "footway" and t.get("footway") in ("sidewalk", "crossing"):
            continue
        try:
            g = xy(sh.from_wkb(factory.create_linestring(w)))
        except RuntimeError:
            continue
        if not clip.intersects(g):
            continue
        level = t.get("layer", "0")
        level = int(level) if level.lstrip("-").isdigit() else 0
        if t.get("bridge") == "yes":
            level = max(1, level)
        if t.get("tunnel") == "yes":
            level = min(-1, level)
        g = g.intersection(clip)
        if k == "coast":
            add("coast", g, k)
        elif k in ("path", "footway"):
            if (k == "path" or name) and level == 0:
                add("walks", g, k, name)
        else:
            add("network", g, k, name, level)
    elif w.is_area():
        k = t.get("landuse") or nat or t.get("leisure")
        if "building" in t:
            k = "building"
        if k not in [
            "building",
            "forest",
            "wood",
            "water",
            "reservoir",
            "wetland",
            "park",
            "cemetery",
            "recreation_ground",
            "garden",
            "golf_course",
            "pitch",
            "beach",
            "quarry",
            "industrial",
            "vineyard",
            "orchard",
            "sports_centre",
            "stadium",
        ]:
            continue
        try:
            g = sh.from_wkb(factory.create_multipolygon(w))
            if not sh.intersects(g, sh.box(18.27, -34.11, 18.53, -33.85)):
                continue
            g = xy(g)
        except RuntimeError:
            continue
        if not clip.intersects(g):
            continue
        if not g.is_valid:
            g = sh.make_valid(g)
        if k == "building" and (
            not g.intersects(sh.box(260500, 6242000, 262500, 6244000)) and g.area < 3000
        ):
            continue
        if k != "building" and g.area < 750:
            continue
        for obj in sh.get_parts(g.intersection(clip)):
            if obj.geom_type == "Polygon":
                add("buildings" if k == "building" else "land", obj, k, name)
for key in list(layers):
    write(key)
coast = sh.union_all([g for g, *_ in layers["coast"]])
polys = sh.get_parts(sh.polygonize(sh.get_parts(sh.union_all([coast, clip.boundary]))))
water = [g for g in polys if g.contains(sh.Point(250000, 6240000))][0]
add("ocean", water, "ocean")
write("ocean")
