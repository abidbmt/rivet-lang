"""Shapes from numbers, and the .glb they go into. Everything is in metres and in Roblox's own axes: x to the right, y up,
z backwards. One unit of the file is one stud."""
import json, math, struct
import numpy as np

STUD = 0.28


def monotone(rows, at):
    """Values between given ones, smooth and without overshoot (monotone cubic). `rows`: x, then the values."""
    s = np.array(rows, float)
    x, y = s[:, 0], s[:, 1:]
    h = np.diff(x)[:, None]
    d = np.diff(y, axis=0) / h
    m = np.zeros_like(y)
    m[0], m[-1] = d[0], d[-1]
    for i in range(1, len(x) - 1):
        w1, w2 = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]
        with np.errstate(divide='ignore', invalid='ignore'):
            m[i] = np.where(d[i - 1] * d[i] > 0, (w1 + w2) / (w1 / d[i - 1] + w2 / d[i]), 0)
    t = np.clip(np.atleast_1d(np.asarray(at, float)), x[0], x[-1])
    k = np.clip(np.searchsorted(x, t, side='right') - 1, 0, len(x) - 2)
    f = ((t - x[k]) / (x[k + 1] - x[k]))[:, None]
    hk = (x[k + 1] - x[k])[:, None]
    return (y[k] * (1 + 2 * f) * (1 - f) ** 2 + m[k] * hk * f * (1 - f) ** 2
            + y[k + 1] * f * f * (3 - 2 * f) + m[k + 1] * hk * f * f * (f - 1))


class Sheet:
    """The one picture all of a model shares: a chart for each piece of skin, in metres, packed at one scale."""

    def __init__(self, pixels):
        self.pixels, self.charts = pixels, {}

    def chart(self, name, a0, a1, b0, b1, scale=1.0):
        self.charts[name] = dict(a0=a0, a1=a1, b0=b0, b1=b1, scale=scale)
        return name

    def pack(self, gap=10):
        def tries(k):
            free, out = [(0, 0, self.pixels, self.pixels)], {}
            for n, c in sorted(self.charts.items(), key=lambda e: -(e[1]['b1'] - e[1]['b0']) * (e[1]['a1'] - e[1]['a0']) * e[1]['scale'] ** 2):
                w = math.ceil((c['a1'] - c['a0']) * c['scale'] * k) + 2 * gap
                h = math.ceil((c['b1'] - c['b0']) * c['scale'] * k) + 2 * gap
                fits = [(min(fw - w, fh - h), y, x) for x, y, fw, fh in free if fw >= w and fh >= h]
                if not fits:
                    return None
                _, y, x = min(fits)
                out[n] = (x, y, w, h)
                left = []
                for fx, fy, fw, fh in free:
                    if x >= fx + fw or x + w <= fx or y >= fy + fh or y + h <= fy:
                        left.append((fx, fy, fw, fh))
                        continue
                    if x > fx: left.append((fx, fy, x - fx, fh))
                    if x + w < fx + fw: left.append((x + w, fy, fx + fw - x - w, fh))
                    if y > fy: left.append((fx, fy, fw, y - fy))
                    if y + h < fy + fh: left.append((fx, y + h, fw, fy + fh - y - h))
                free = [r for i, r in enumerate(left) if not any(j != i and q[0] <= r[0] and q[1] <= r[1] and q[0] + q[2] >= r[0] + r[2] and q[1] + q[3] >= r[1] + r[3] and (q != r or j < i) for j, q in enumerate(left))]
            return out
        low, top = 1.0, 4000.0
        for _ in range(40):
            mid = (low + top) / 2
            low, top = (mid, top) if tries(mid) else (low, mid)
        self.k, self.gap = low, gap
        for n, r in tries(low).items():
            self.charts[n]['rect'] = r
        return low

    def uv(self, name, a, b):
        c = self.charts[name]
        x, y, _, _ = c['rect']
        k = self.k * c['scale']
        return ((x + self.gap + (a - c['a0']) * k) / self.pixels, (y + self.gap + (b - c['b0']) * k) / self.pixels)


class Solid:
    """One part: corners, faces, and for each corner of a face where it lies on the sheet, as (chart, a, b)."""

    def __init__(self, name, kind='Skin', crease=35, hinge=None):
        self.name, self.kind, self.crease = name, kind, crease
        self.hinge = hinge if hinge is not None else np.eye(4)
        self.v, self.f, self.t = [], [], []

    def add(self, verts, faces, spots):
        """`spots`: for each face its corners' (chart, a, b)."""
        n = len(self.v)
        self.v += [tuple(map(float, p)) for p in verts]
        self.f += [tuple(n + i for i in f) for f in faces]
        self.t += spots

    def flat(self, verts, faces, chart):
        """Faces that all have one plain colour: the middle of a small chart."""
        self.add(verts, faces, [[(chart, 0.5, 0.5)] * len(f) for f in faces])

    def outward(self, start=0):
        """Turns the faces from `start` on so they look out of the shape they close."""
        v = np.array(self.v)
        total = 0.0
        for f in self.f[start:]:
            for i in range(1, len(f) - 1):
                total += np.dot(v[f[0]], np.cross(v[f[i]], v[f[i + 1]]))
        if total < 0:
            self.flip(start)

    def flip(self, start=0):
        for i in range(start, len(self.f)):
            self.f[i], self.t[i] = self.f[i][::-1], self.t[i][::-1]

    def triangles(self):
        """Corners as Roblox takes them: place, normal and spot of each, and three numbers a triangle."""
        v = np.array(self.v)
        tris, spots = [], []
        for f, t in zip(self.f, self.t):
            for i in range(1, len(f) - 1):
                a, b, c = f[0], f[i], f[i + 1]
                if np.linalg.norm(np.cross(v[b] - v[a], v[c] - v[a])) > 1e-9:
                    tris.append((a, b, c))
                    spots.append((t[0], t[i], t[i + 1]))
        tris = np.array(tris)
        face = np.cross(v[tris[:, 1]] - v[tris[:, 0]], v[tris[:, 2]] - v[tris[:, 0]])
        size = np.linalg.norm(face, axis=1)
        way = face / size[:, None]
        key = {}
        weld = np.arange(len(v)) if self.crease >= 180 else np.array([key.setdefault(tuple(np.round(p * 5000).astype(int)), len(key)) for p in v])
        near = {}
        for i, t in enumerate(tris):
            for c in t:
                near.setdefault(weld[c], []).append(i)
        least = math.cos(math.radians(self.crease))
        places, normals, marks, index, seen = [], [], [], [], {}
        for i, t in enumerate(tris):
            for c, spot in zip(t, spots[i]):
                all_of = np.array(near[weld[c]])
                like = all_of[way[all_of] @ way[i] > least]
                n = face[like].sum(axis=0)
                n = n / np.linalg.norm(n)
                k = (weld[c], tuple(np.round(n, 3)), spot[0], round(spot[1], 5), round(spot[2], 5))
                if k not in seen:
                    seen[k] = len(places)
                    places.append(v[c]); normals.append(n); marks.append(spot)
                index.append(seen[k])
        return np.array(places), np.array(normals), marks, np.array(index)


def hinge(at, along, up=(0, 1, 0)):
    """The frame of a part that turns: its x lies along the hinge."""
    x = np.array(along, float); x /= np.linalg.norm(x)
    z = np.cross(x, up); z /= np.linalg.norm(z)
    y = np.cross(z, x)
    m = np.eye(4)
    m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = x, y, z, at
    return m


def write_glb(path, solids, sheet, materials, points=()):
    """`materials`: name -> dict(color=(r, g, b, a) as light adds up, or pictures=dict(color=, normal=, rough=) of PNG or
    JPEG bytes). `points`: (name, 4x4 frame), which become Attachments."""
    blob, views, access, images, textures = bytearray(), [], [], [], []

    def view(data):
        while len(blob) % 4:
            blob.append(0)
        views.append(dict(buffer=0, byteOffset=len(blob), byteLength=len(data)))
        blob.extend(data)
        return len(views) - 1

    def numbers(a, kind, of, ends=False):
        one = dict(bufferView=view(a.tobytes()), componentType=of, count=len(a), type=kind)
        if ends:
            one['min'], one['max'] = a.min(0).tolist(), a.max(0).tolist()
        access.append(one)
        return len(access) - 1

    def picture(data):
        kind = 'image/png' if data[:4] == b'\x89PNG' else 'image/jpeg'
        images.append(dict(bufferView=view(data), mimeType=kind))
        textures.append(dict(source=len(images) - 1))
        return dict(index=len(textures) - 1)

    mats, which = [], {}
    for name, m in materials.items():
        pbr = dict(metallicFactor=m.get('metal', 0.0), roughnessFactor=m.get('rough', 0.5))
        one = dict(name=name, pbrMetallicRoughness=pbr)
        if 'pictures' in m:
            p = m['pictures']
            pbr.update(baseColorTexture=picture(p['color']), metallicRoughnessTexture=picture(p['rough']), metallicFactor=1.0, roughnessFactor=1.0)
            one['normalTexture'] = picture(p['normal'])
        elif 'picture' in m:
            pbr['baseColorTexture'] = picture(m['picture'])
            one['alphaMode'] = 'BLEND'
        else:
            pbr['baseColorFactor'] = list(m['color'])
            if m['color'][3] < 1:
                one['alphaMode'] = 'BLEND'
        which[name] = len(mats)
        mats.append(one)

    # A .glb looks the other way than Roblox, and Rivet turns it back.
    half = np.diag([-1.0, 1.0, -1.0, 1.0])
    meshes, nodes, told = [], [], []
    for s in solids:
        places, normals, marks, index = s.triangles()
        inside = np.linalg.inv(s.hinge)
        p = ((places @ inside[:3, :3].T + inside[:3, 3]) / STUD) @ half[:3, :3]
        n = normals @ inside[:3, :3].T @ half[:3, :3]
        att = dict(POSITION=numbers(p.astype('<f4'), 'VEC3', 5126, True), NORMAL=numbers(n.astype('<f4'), 'VEC3', 5126))
        uv = np.array([sheet.uv(*m) if m[0] is not None else m[1:] for m in marks], '<f4')
        att['TEXCOORD_0'] = numbers(uv, 'VEC2', 5126)
        meshes.append(dict(name=s.name, primitives=[dict(attributes=att, indices=numbers(index.astype('<u4'), 'SCALAR', 5125), material=which[s.kind])]))
        frame = s.hinge.copy()
        frame[:3, 3] /= STUD
        nodes.append(dict(name=s.name, mesh=len(meshes) - 1, matrix=(half @ frame @ half).T.reshape(-1).tolist()))
        told.append((s.name, len(index) // 3))
    # The points belong to the first part, which stands where the model does.
    first = len(nodes)
    for name, frame in points:
        frame = np.array(frame, float).copy()
        frame[:3, 3] /= STUD
        nodes.append(dict(name=name, matrix=(half @ frame @ half).T.reshape(-1).tolist()))
    if len(nodes) > first:
        nodes[0]['children'] = list(range(first, len(nodes)))
    doc = dict(asset=dict(version='2.0', generator='solid.py'), scene=0, scenes=[dict(nodes=list(range(first)))], nodes=nodes,
               meshes=meshes, materials=mats, accessors=access, bufferViews=views, buffers=[dict(byteLength=0)])
    if images:
        doc.update(images=images, textures=textures)
    while len(blob) % 4:
        blob.append(0)
    doc['buffers'][0]['byteLength'] = len(blob)
    text = json.dumps(doc, separators=(',', ':')).encode()
    text += b' ' * (-len(text) % 4)
    with open(path, 'wb') as out:
        out.write(struct.pack('<4sII', b'glTF', 2, 12 + 8 + len(text) + 8 + len(blob)))
        out.write(struct.pack('<I4s', len(text), b'JSON') + text)
        out.write(struct.pack('<I4s', len(blob), b'BIN\0') + bytes(blob))
    return told
