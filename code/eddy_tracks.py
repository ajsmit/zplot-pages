"""Extract uninterrupted daily paths from one polarity of AVISO+ META4.0 DT.

Run with Python, NumPy and netCDF4. Standard output is a gzip CSV stream.
Input files retain their original order. Check the product, dates, order
and unique daily positions before selecting segments.
"""
import gzip
import sys
from pathlib import Path

import netCDF4
import numpy as np

folder, polarity = sys.argv[1:]
if polarity not in ("cyclonic", "anticyclonic"):
    raise ValueError("Choose cyclonic or anticyclonic")
path = Path(folder) / f"META4_DT_allsat_{polarity}_19930101_20230908.nc"
with netCDF4.Dataset(path) as ds, gzip.open(sys.stdout.buffer, "wt", compresslevel=3) as out:
    if ds.doi != "10.24400/527896/a01-2026.001" or ds["time"].units != "days since 1950-01-01 00:00:00":
        raise ValueError("Check the atlas version and time units")
    out.write("path,day,lon,lat\n")
    n = len(ds.dimensions["obs"])
    start = count = total = previous = 0
    while start < n:
        # End each block before a new network to preserve whole segments.
        end = min(start + 2_000_000, n)
        track = ds["track"][start:end]
        if end < n:
            end = start + np.flatnonzero(track[1:] != track[:-1])[-1] + 1
            track = track[:end-start]
        segment = ds["segment"][start:end]
        time = ds["time"][start:end]
        if any(np.ma.is_masked(x) for x in (track, segment, time)):
            raise ValueError("Missing identifier or day")
        days = np.rint(time).astype("i4")
        if not np.allclose(time, days, rtol=0, atol=1e-7) or days.min() < 15706 or days.max() > 26913:
            raise ValueError("Expected daily dates from January 1993 to September 2023")
        track, segment, days = map(np.asarray, (track, segment, days))
        same = track[1:] == track[:-1]
        pair = same & (segment[1:] == segment[:-1]) & (track[1:] > 0)
        delta = np.diff(days)
        if (start and track[0] <= previous) or np.any(track[1:] < track[:-1]) or np.any(
            same & (segment[1:] < segment[:-1])
        ) or np.any(pair & (delta < 0)):
            raise ValueError("Expected sorted networks, segments and dates")
        previous = track[-1]
        duplicate = pair & (delta == 0)
        valid = (track != 0) & ~np.r_[duplicate, False] & ~np.r_[False, duplicate]
        link = pair & (delta == 1) & valid[:-1] & valid[1:]
        cuts = np.r_[0, np.flatnonzero(~link) + 1, len(days)]
        chosen = np.flatnonzero(np.diff(cuts) > 366)  # elapsed time exceeds 365 days
        if len(chosen):
            lon = ds["longitude"][start:end]
            lat = ds["latitude"][start:end]
            for j in chosen:
                sl = slice(cuts[j], cuts[j+1])
                if any(np.ma.is_masked(v[sl]) or not np.isfinite(v[sl]).all() for v in (lon, lat)):
                    raise ValueError("Missing position")
                count += 1
                total += sl.stop - sl.start
                np.savetxt(out, np.c_[days[sl], lon[sl], lat[sl]], fmt=f"{count},%d,%.9g,%.9g")
        start = end
    print(polarity, n, "records,", count, "paths,", total, "positions", file=sys.stderr)
