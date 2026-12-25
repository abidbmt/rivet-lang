"""A wheel without air, bent from the finished one.   python3 flat.py ../heron.glb ../truck.glb ../flat.glb

The tyre stands on the ground with its wall folded under the rim, and the rim is a part of its own, which goes on
turning. The tyre is there in three turns of its tread, each a third of a bar further: shown in turn they roll, and the
place where it is pressed flat stays at the bottom. They have the finished wheel's pictures, so none are saved here.
Needs numpy.
"""
import json
import struct
import sys

import numpy as np

from glb import METRE, Glb

TURNS = 3

# Metres: where the tyre leaves the rim, how much lower the hub stands without air, and the bars round it.
WHEELS = {"Heron": (0.285, 0.16, 22), "Truck": (0.25, 0.135, 24)}


def read(path):
    data = open(path, "rb").read()
    long = struct.unpack("<I", data[12:16])[0]
    said, held = json.loads(data[20 : 20 + long]), data[28 + long :]

    def numbers(which):
        a = said["accessors"][which]
        view = said["bufferViews"][a["bufferView"]]
        wide = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
        kind = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[a["componentType"]]
        return np.frombuffer(held, kind, a["count"] * wide, view.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, wide)

    node = next(n for n in said["nodes"] if n["name"] == "Wheel")
    one = said["meshes"][node["mesh"]]["primitives"][0]
    at, out, uv = (numbers(one["attributes"][k]).astype(np.float64) for k in ("POSITION", "NORMAL", "TEXCOORD_0"))
    return at / METRE, out, uv, numbers(one["indices"]).reshape(-1, 3).astype(int)


def pieces(at, faces):
    """The number of the piece that each corner belongs to: corners at one place are one."""
    _, same = np.unique(np.round(at, 5), axis=0, return_inverse=True)
    same = same.reshape(-1)
    of = np.arange(same.max() + 1)
    while True:
        least = of[same[faces]].min(1)
        new = of.copy()
        for k in range(3):
            np.minimum.at(new, same[faces[:, k]], least)
        if (new == of).all():
            return of[same]
        of = new


def turned(v, angle):
    c, s = np.cos(angle), np.sin(angle)
    return np.stack([v[:, 0], c * v[:, 1] - s * v[:, 2], s * v[:, 1] + c * v[:, 2]], 1)


def bent(v, rim, low, wide):
    """The hub is at 0 and y is up. The ground is `wide - low` under it."""
    x, y, z = v.T
    r, a = np.hypot(y, z), np.arctan2(z, -y)
    ground = (wide - low) / np.maximum(np.cos(a), 1e-3)
    ground = np.where(np.cos(a) > 0, ground, 9.0)

    # Rounded where the tread meets the ground, or it would have an edge there.
    left = -np.log(np.exp(-60 * ground) + np.exp(-60 * wide)) / 60
    share = np.clip((r - rim) / (wide - rim), 0, None)
    pressed = np.clip(1 - (left - rim) / (wide - rim), 0, 1)
    r2 = np.where(r > rim, rim + share * (left - rim), r)

    # The wall that has no more room goes out to both sides, most in its middle, and the tread lies wider.
    folds = np.sin(np.pi * np.clip(share, 0, 1)) ** 0.8 * 0.062 + 0.018 * np.clip(share, 0, 1)
    x2 = x + np.sign(x) * np.minimum(np.abs(x) / 0.08, 1) * pressed * folds * 1.5
    return np.stack([x2, -np.cos(a) * r2, np.sin(a) * r2], 1)


def outs(v, n, f):
    """How a surface's directions turn when `f` bends it."""
    e = 1e-4
    j = np.stack([(f(v + e * d) - f(v - e * d)) / (2 * e) for d in np.eye(3)], 2)
    made = np.einsum("nij,nj->ni", np.linalg.pinv(j).transpose(0, 2, 1), n)
    return made / np.maximum(np.linalg.norm(made, axis=1, keepdims=True), 1e-9)


def main(heron, truck, to):
    made = Glb({"name": "Vehicle", "doubleSided": True})

    for name, path in (("Heron", heron), ("Truck", truck)):
        rim, low, bars = WHEELS[name]
        at, out, uv, faces = read(path)
        wide = np.hypot(at[:, 1], at[:, 2]).max()
        piece = pieces(at, faces)
        far = np.zeros(piece.max() + 1)
        np.maximum.at(far, piece, np.hypot(at[:, 1], at[:, 2]))
        rubber = far[piece[faces[:, 0]]] > rim + 0.03
        made.part(f"{name}Rim", at, out, uv, faces[~rubber])

        for turn in range(TURNS):
            angle = 2 * np.pi / bars * turn / TURNS
            here, n = turned(at, angle), turned(out, angle)
            f = lambda v: bent(v, rim, low, wide)
            made.part(f"{name}Tyre{turn + 1}", f(here), outs(here, n, f), uv, faces[rubber])

    made.save(to)


main(*sys.argv[1:4])
