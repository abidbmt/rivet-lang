"""The shapes of a model that came to us as a `.rbxm`, for our own drawer.

Such a file names each shape by an id, and the shape itself lies at Roblox. `python3 tools/watch/shapes.py <a .rbxm>` asks
for each through our key, which gives out what is ours, and writes them as `look/shapes/<of the file>.glb`, bones and all.
The name is made of the file's bytes: another version of the file has no shapes until this ran again, and never old ones.
With a number in place of a file it fetches that picture, as `look/pictures/<number>`.
It needs `pip install DracoPy`, and only here: the drawer reads the `.glb`.

How a shape's file is laid out: https://devforum.roblox.com/t/326114. From version 6 on its parts have names and lengths,
and its corners are packed with Draco, which is free."""
import hashlib, json, os, re, struct, subprocess, sys

SHAPES = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "look/shapes")
PICTURES = os.path.join(os.path.dirname(SHAPES), "pictures")


def lies(rbxm):
    """Where the shapes of a `.rbxm` lie, whether anybody fetched them yet or not."""
    with open(rbxm, "rb") as f:
        return os.path.join(SHAPES, hashlib.sha256(f.read()).hexdigest()[:12] + ".glb")


def unpacked(b):
    """LZ4, as a `.rbxm` packs its parts."""
    out, i = bytearray(), 0

    def more(n, i):
        while n >= 15:
            n, i = n + b[i], i + 1
            if b[i - 1] != 255:
                break
        return n, i
    while i < len(b):
        token, i = b[i], i + 1
        n, i = more(token >> 4, i)
        out += b[i:i + n]
        i += n
        if i >= len(b):
            break
        back, i = b[i] | b[i + 1] << 8, i + 2
        n, i = more(token & 15, i)
        for _ in range(n + 4):
            out.append(out[-back])
    return bytes(out)


def words(b, n, at=0):
    out = []
    for _ in range(n):
        size = struct.unpack_from("<I", b, at)[0]
        out.append(b[at + 4:at + 4 + size].decode())
        at += 4 + size
    return out


def meshes(rbxm):
    """The name and the id of each MeshPart in it."""
    with open(rbxm, "rb") as f:
        data = f.read()
    at, kinds, names, ids = 32, {}, [], []
    while at < len(data):
        what, packed, size = struct.unpack_from("<4sII", data, at)
        at += 16
        b = data[at:at + (packed or size)]
        at += packed or size
        b = unpacked(b) if packed else b
        if what == b"INST":
            kind, n = struct.unpack_from("<II", b)
            kinds[kind] = b[8:8 + n], struct.unpack_from("<I", b, 9 + n)[0]
        elif what == b"PROP":
            kind, n = struct.unpack_from("<II", b)
            of, many = kinds[kind]
            if of == b"MeshPart" and b[8:8 + n] == b"Name":
                names = words(b, many, 9 + n)
            elif of == b"MeshPart" and b[8:8 + n] == b"MeshContent":
                there = 9 + n + 4 * many
                ids = words(b, struct.unpack_from("<I", b, there)[0], there + 4)
    if len(names) != len(ids):
        sys.exit(f"{rbxm} has {len(names)} shapes and {len(ids)} ids: one of them lies in the file itself, which this can't read.")
    return list(zip(names, (re.sub(r"\D", "", id) for id in ids)))


def fetched(id):
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    __import__("roblox-run").stopped()
    ask = lambda *more: subprocess.run(["curl", "-sS", "--fail", "--compressed", *more], capture_output=True, check=True).stdout
    return ask(json.loads(ask(f"https://apis.roblox.com/asset-delivery-api/v1/assetId/{id}"))["location"])


def shape(data):
    """A shape's corners, its triangles and what of each bone holds each corner."""
    import DracoPy
    import numpy as np
    if data[:8] not in (b"version ",) or data[8:9] not in (b"6", b"7"):
        sys.exit(f"A shape of {data[:12]}: this reads versions 6 and 7.")
    parts, at = {}, data.index(b"\n") + 1
    while at + 16 <= len(data):
        what, _, size = struct.unpack_from("<8sII", data, at)
        parts[what.rstrip(b"\0")] = data[at + 16:at + 16 + size]
        at += 16 + size
    core = parts[b"COREMESH"]
    mesh = DracoPy.decode(core[4:4 + struct.unpack_from("<I", core)[0]])
    of = {(one["attribute_type"], one["num_components"]): np.asarray(one["data"], np.float32) for one in mesh.attributes}
    out = {"at": of[0, 3], "up": of[4, 3], "uv": of[3, 2], "faces": np.asarray(mesh.faces, np.uint32), "bones": []}
    if b"LODS" in parts:
        # Later triangles are the same shape again, plainer, for far away.
        lods = parts[b"LODS"]
        begins = struct.unpack_from(f"<{struct.unpack_from('<I', lods, 3)[0]}I", lods, 7)
        if len(begins) > 1 and begins[1] > 0:
            out["faces"] = out["faces"][begins[0]:begins[1]]
    if b"SKINNING" in parts:
        skin = parts[b"SKINNING"]
        many = struct.unpack_from("<I", skin)[0]
        held = np.frombuffer(skin, np.uint8, many * 8, 4).reshape(many, 2, 4)
        at = 4 + many * 8
        bones, at = struct.unpack_from("<I", skin, at)[0], at + 4
        first = [struct.unpack_from("<I", skin, at + 60 * k)[0] for k in range(bones)]
        at += 60 * bones
        text = skin[at + 4:at + 4 + struct.unpack_from("<I", skin, at)[0]]
        at += 4 + len(text)
        by = np.zeros((many, 4), np.uint16)
        for k in range(struct.unpack_from("<I", skin, at)[0]):
            _, _, begins, n, _, *own = struct.unpack_from("<5I26H", skin, at + 4 + 72 * k)
            by[begins:begins + n] = np.array(own, np.uint16)[np.minimum(held[begins:begins + n, 0], 25)]
        share = held[:, 1].astype(np.float32)
        by[share == 0] = 0
        out |= {"by": by, "share": share / np.maximum(share.sum(1, keepdims=True), 1), "bones": [text[n:text.index(b"\0", n)].decode() for n in first]}
    return out


def write(shapes, path):
    """A `.glb` with each of them. The drawer turns such a file half round, as Roblox's importer does, so they are turned here."""
    import numpy as np
    blob, views, reads, nodes, made, skins = bytearray(), [], [], [], [], []

    def read(a, what, kind):
        blob.extend(b"\0" * (-len(blob) % 4))
        views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": a.nbytes})
        blob.extend(a.tobytes())
        one = {"bufferView": len(views) - 1, "componentType": kind, "count": a.shape[0] if what != "SCALAR" else a.size, "type": what}
        reads.append(one | ({"min": a.min(0).tolist(), "max": a.max(0).tolist()} if what == "VEC3" else {}))
        return len(reads) - 1
    turned = np.array([-1, 1, -1], np.float32)
    for name, one in shapes:
        has = {"POSITION": read(one["at"] * turned, "VEC3", 5126), "NORMAL": read(one["up"] * turned, "VEC3", 5126), "TEXCOORD_0": read(one["uv"], "VEC2", 5126)}
        node = {"name": name, "mesh": len(made)}
        if one["bones"]:
            has |= {"JOINTS_0": read(one["by"], "VEC4", 5123), "WEIGHTS_0": read(one["share"], "VEC4", 5126)}
            node["skin"] = len(skins)
        made.append({"name": name, "primitives": [{"attributes": has, "indices": read(one["faces"], "SCALAR", 5125), "material": 0}]})
        nodes.append(node)
        skins += [one["bones"]] if one["bones"] else []
    tops = list(range(len(nodes)))
    for k, bones in enumerate(skins):
        skins[k] = {"joints": list(range(len(nodes), len(nodes) + len(bones)))}
        nodes += [{"name": bone} for bone in bones]
    text = json.dumps({"asset": {"version": "2.0", "generator": "tools/watch/shapes.py"}, "scene": 0, "scenes": [{"nodes": tops}], "nodes": nodes, "meshes": made, "materials": [{}],
                       **({"skins": skins} if skins else {}), "accessors": reads, "bufferViews": views, "buffers": [{"byteLength": len(blob)}]}, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    blob.extend(b"\0" * (-len(blob) % 4))
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob)) + struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(blob), b"BIN\0") + blob)


def picture(id):
    import io
    from PIL import Image
    os.makedirs(PICTURES, exist_ok=True)
    one = Image.open(io.BytesIO(fetched(id)))
    clear = "A" in one.getbands()
    path = os.path.join(PICTURES, f"{id}.{'png' if clear else 'jpg'}")
    one.convert("RGBA").save(path) if clear else one.convert("RGB").save(path, quality=90)
    print(f"{path}: {one.width} x {one.height}")


def main():
    asked = sys.argv[1:]
    if not asked or not all(one.endswith(".rbxm") or one.isdigit() for one in asked):
        sys.exit(__doc__)
    os.makedirs(SHAPES, exist_ok=True)
    for id in filter(str.isdigit, asked):
        picture(id)
    for rbxm in (one for one in asked if not one.isdigit()):
        shapes = [(name, shape(fetched(id))) for name, id in meshes(rbxm)]
        write(shapes, lies(rbxm))
        for name, one in shapes:
            print(f"{name}: {len(one['faces'])} triangles, {len(one['bones'])} bones")
        print(lies(rbxm))


if __name__ == "__main__":
    main()
