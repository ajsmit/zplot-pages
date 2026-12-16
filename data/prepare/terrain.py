"""Project the Mapzen elevation tiles to a 25 m display grid in UTM zone 34S."""

import numpy as np
import rasterio as rio
from rasterio.transform import from_origin
from rasterio.warp import reproject, Resampling


def tile(i, j):
    with rio.open(f"data/{i}_{j}.png") as src:
        r, g, b = src.read().astype(float)
        return r * 256 + g + b / 256 - 32768


a = np.block([[tile(i, j) for i in range(2255, 2259)] for j in range(2457, 2462)])
world = 2 * np.pi * 6378137
step = world / 4096
dst = from_origin(249300, 6250050, 25, 25)
z = np.empty((1017, 819), np.float32)
reproject(
    a,
    z,
    src_transform=from_origin(
        2255 * step - world / 2, world / 2 - 2457 * step, step / 256, step / 256
    ),
    src_crs=3857,
    dst_transform=dst,
    dst_crs=32734,
    resampling=Resampling.cubic,
)
print(z.min(), z.max())
with rio.open(
    "height.tif",
    "w",
    driver="GTiff",
    width=z.shape[1],
    height=z.shape[0],
    transform=dst,
    crs=32734,
    dtype=z.dtype,
    count=1,
    compress="deflate",
) as f:
    f.write(z, 1)
