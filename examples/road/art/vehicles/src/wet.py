"""What runs out of a vehicle, on the ground: the ground gets dark, with a ragged edge that is only damp, and shines
where it stands in it.   python3 wet.py ../wet.glb

`Puddle` lies flat round 0, a metre wide. Drawn by rule. Needs numpy and Pillow.
"""
import io
import sys

import numpy as np
from PIL import Image

from glb import Glb

SIZE = 512
luck = np.random.default_rng(4)


def noise(soft):
    """Even noise whose spots are about `soft` pixels wide. Its edges meet."""
    waves = np.hypot(*np.meshgrid(np.fft.fftfreq(SIZE), np.fft.fftfreq(SIZE)))
    made = np.fft.ifft2(np.fft.fft2(luck.standard_normal((SIZE, SIZE))) * np.exp(-2 * (np.pi * soft * waves) ** 2)).real
    return made / made.std()


def step(v, low, high):
    t = np.clip((v - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def saved(picture, kind, mode):
    file = io.BytesIO()
    Image.fromarray(np.round(np.clip(picture, 0, 1) * 255).astype(np.uint8), mode).save(file, kind, **({"quality": 90} if kind == "JPEG" else {}))
    return file.getvalue()


def main(to):
    y, x = np.meshgrid(np.linspace(-1, 1, SIZE), np.linspace(-1, 1, SIZE), indexing="ij")

    # How deep it is: a few pools that ran into one, and tongues where the ground is lower.
    pools = [(-0.12, -0.08, 0.50), (0.24, 0.10, 0.38), (-0.30, 0.26, 0.28), (0.08, -0.40, 0.26), (0.46, -0.16, 0.18), (0.02, 0.44, 0.22)]
    deep = sum(np.exp(-(((x - a) ** 2 + (y - b) ** 2) / r**2)) for a, b, r in pools)
    deep += 0.20 * noise(30) + 0.09 * noise(11) + 0.04 * noise(3)
    deep -= 2.5 * step(np.hypot(x, y), 0.72, 0.97)

    grain = noise(1.1)
    damp = step(deep, 0.30, 0.44)                       # the ground is dark here
    stands = step(deep + 0.12 * noise(7) + 0.10 * grain, 0.72, 1.0)      # and here it stands in it, over all but the highest grains
    cover = damp * (0.50 + 0.05 * grain) + stands * 0.26
    color = np.array([0.105, 0.095, 0.080]) * (1 - stands[..., None]) + np.array([0.040, 0.042, 0.042]) * stands[..., None]
    rough = 0.72 - 0.66 * stands + 0.05 * grain * (1 - stands)

    # The film of water is even, and what is only damp is as uneven as the ground.
    high = 0.6 * grain * (1 - stands) + 1.2 * noise(9) * stands
    dy, dx = np.gradient(high * 0.10)
    normal = np.stack([-dx, dy, np.ones_like(dx)], 2)
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)

    made = Glb({"name": "Wet", "doubleSided": True, "alphaMode": "BLEND"})
    made.said["materials"][0]["pbrMetallicRoughness"] = {
        "metallicFactor": 1,
        "baseColorTexture": {"index": made.picture(saved(np.dstack([color, np.clip(cover, 0, 1)]), "PNG", "RGBA"), "png", "wet-color")},
        "metallicRoughnessTexture": {"index": made.picture(saved(np.stack([np.ones_like(rough), rough, np.zeros_like(rough)], 2), "JPEG", "RGB"), "jpeg", "wet-rough")},
    }
    made.said["materials"][0]["normalTexture"] = {"index": made.picture(saved(normal / 2 + 0.5, "JPEG", "RGB"), "jpeg", "wet-normal")}

    # A flat square.
    square = np.array([(-0.5, 0, -0.5), (0.5, 0, -0.5), (0.5, 0, 0.5), (-0.5, 0, 0.5)], float)
    up, faces = np.tile([0.0, 1, 0], (4, 1)), np.array([(0, 2, 1), (0, 3, 2)])
    uv = square[:, [0, 2]] + 0.5
    made.part("Puddle", square, up, uv, faces)
    made.save(to)
    return color, cover, rough


if __name__ == "__main__":
    color, cover, rough = main(sys.argv[1])
