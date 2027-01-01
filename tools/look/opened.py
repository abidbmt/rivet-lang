"""Opens a picture that is squeezed as BC1 (DXT1), as an NVIDIA card does, and writes it as a PNG for the drawer.

    python3 -I tools/look/opened.py <picture.tex or .dds> <out.png>

Roblox's own sky (`rbxasset://textures/sky/sky512_*.tex`) comes squeezed like this. Each block of 4 by 4 dots keeps two colors,
and the card makes two more between them. Green is rounded in a way of its own there: read off the road's sky, where 993 of
1,000 dots then follow one curve, and 930 with the books' way. Roblox's pictures stay out of this repository.
"""

import struct
import sys

import numpy as np
from PIL import Image


def opened(raw: bytes) -> np.ndarray:
    """The largest size of a squeezed picture: height, width, three colors from 0 to 255."""
    if raw[:4] != b"DDS " or raw[84:88] != b"DXT1":
        raise SystemExit("This isn't a picture squeezed as BC1.")
    high, wide = struct.unpack("<2I", raw[12:20])
    down, across = (high + 3) // 4, (wide + 3) // 4
    blocks = np.frombuffer(raw[128 : 128 + down * across * 8], np.uint8).reshape(
        down, across, 8
    )
    ends = blocks[..., :4].copy().view("<u2").astype(int)
    which = blocks[..., 4:].astype(int)
    kept = np.stack([ends >> 11, ends >> 5 & 63, ends & 31], -1)
    full = np.stack(
        [
            kept[..., 0] << 3 | kept[..., 0] >> 2,
            kept[..., 1] << 2 | kept[..., 1] >> 4,
            kept[..., 2] << 3 | kept[..., 2] >> 2,
        ],
        -1,
    )

    def third(near: int, far: int) -> np.ndarray:
        """The color one third of the way from `near` to `far`."""
        out = (2 * kept[:, :, near] + kept[:, :, far]) * 22 // 8
        green, apart = full[:, :, near, 1], full[:, :, far, 1] - full[:, :, near, 1]
        out[..., 1] = (
            256 * green + np.trunc(apart / 4).astype(int) + 128 + apart * 80
        ) // 256
        return out

    four = (ends[..., 0] > ends[..., 1])[..., None]
    half = full.sum(2) // 2
    colors = np.stack(
        [
            full[:, :, 0],
            full[:, :, 1],
            np.where(four, third(0, 1), half),
            np.where(four, third(1, 0), 0),
        ],
        2,
    )
    out = np.zeros((down, 4, across, 4, 3), int)
    for y in range(4):
        for x in range(4):
            pick = (which[..., y] >> 2 * x & 3)[..., None, None]
            out[:, y, :, x] = np.take_along_axis(colors, pick, 2)[:, :, 0]
    return (
        out.reshape(down * 4, across * 4, 3)[:high, :wide].clip(0, 255).astype(np.uint8)
    )


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as file:
        Image.fromarray(opened(file.read())).save(sys.argv[2])
