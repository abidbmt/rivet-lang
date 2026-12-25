"""Writes a .glb of meshes that were made without Blender. Its places are in metres, and a stud is 0.28 of them."""
import json
import struct

import numpy as np

METRE = 1 / 0.28


class Glb:
    def __init__(self, material):
        self.said = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": []}], "nodes": [], "meshes": [], "accessors": [], "bufferViews": [], "materials": [material]}
        self.held = bytearray()

    def view(self, data):
        self.held.extend(b"\0" * (-len(self.held) % 4))
        self.said["bufferViews"].append({"buffer": 0, "byteOffset": len(self.held), "byteLength": len(data)})
        self.held.extend(data)
        return len(self.said["bufferViews"]) - 1

    def numbers(self, a, kind, **more):
        view = self.view(a.tobytes())
        self.said["accessors"].append({"bufferView": view, "componentType": 5126 if a.dtype == np.float32 else 5125, "count": a.size if kind == "SCALAR" else len(a), "type": kind, **more})
        return len(self.said["accessors"]) - 1

    def picture(self, data, kind, name):
        """The number of a texture with this file's bytes in it."""
        self.said.setdefault("images", []).append({"bufferView": self.view(data), "mimeType": f"image/{kind}", "name": name})
        self.said.setdefault("textures", []).append({"source": len(self.said["images"]) - 1})
        return len(self.said["textures"]) - 1

    def part(self, name, at, out, uv, faces):
        used, faces = np.unique(faces, return_inverse=True)
        at = (at[used] * METRE).astype(np.float32)
        corners = {
            "POSITION": self.numbers(at, "VEC3", min=at.min(0).tolist(), max=at.max(0).tolist()),
            "NORMAL": self.numbers(out[used].astype(np.float32), "VEC3"),
            "TEXCOORD_0": self.numbers(uv[used].astype(np.float32), "VEC2"),
        }
        indices = self.numbers(faces.reshape(-1).astype(np.uint32), "SCALAR")
        self.said["meshes"].append({"name": name, "primitives": [{"attributes": corners, "indices": indices, "material": 0}]})
        self.said["scenes"][0]["nodes"].append(len(self.said["nodes"]))
        self.said["nodes"].append({"name": name, "mesh": len(self.said["meshes"]) - 1})
        print(name, faces.size // 3, "triangles, from", (at.min(0) / METRE).round(3), "to", (at.max(0) / METRE).round(3))

    def save(self, path):
        self.held.extend(b"\0" * (-len(self.held) % 4))
        self.said["buffers"] = [{"byteLength": len(self.held)}]
        text = json.dumps(self.said, separators=(",", ":")).encode()
        text += b" " * (-len(text) % 4)
        with open(path, "wb") as file:
            file.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(self.held)))
            file.write(struct.pack("<I4s", len(text), b"JSON") + text)
            file.write(struct.pack("<I4s", len(self.held), b"BIN\0") + self.held)
