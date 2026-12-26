"""A small .glb writer: parts by name, each with corners (V, N, U per triangle corner, Blender's axes)."""
import json, struct, numpy as np
def write(path, parts):
    J = dict(asset=dict(version='2.0', generator='glbw.py'), scene=0, scenes=[dict(nodes=[])], nodes=[], meshes=[], accessors=[], bufferViews=[], buffers=[]); B = bytearray()
    def acc(a, ct, ty, target, mm=False):
        while len(B) % 4: B.append(0)
        J['bufferViews'].append(dict(buffer=0, byteOffset=len(B), byteLength=a.nbytes, target=target)); B.extend(a.tobytes()); d = dict(bufferView=len(J['bufferViews'])-1, componentType=ct, count=len(a), type=ty)
        if mm: d.update(min=a.min(0).tolist(), max=a.max(0).tolist())
        J['accessors'].append(d); return len(J['accessors'])-1
    for name, V, N, U in parts:  # half a turn, since Rivet turns a file's front, +Z, to Roblox's, -Z
        N = N/np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9); V = V[:, [0, 2, 1]]*(-1, 1, 1); N = N[:, [0, 2, 1]]*(-1, 1, 1); c = (V.min(0)+V.max(0))/2; V = V-c; U = np.stack([U[:, 0], 1-U[:, 1]], 1)
        q, inv = np.unique(np.round(np.concatenate([V, N, U], 1), 4).astype('f4'), axis=0, return_inverse=True); inv = inv.reshape(-1).astype('u4')
        at = dict(POSITION=acc(q[:, :3].copy(), 5126, 'VEC3', 34962, True), NORMAL=acc(q[:, 3:6].copy(), 5126, 'VEC3', 34962), TEXCOORD_0=acc(q[:, 6:8].copy(), 5126, 'VEC2', 34962)); i = acc(inv.reshape(-1, 1).copy(), 5125, 'SCALAR', 34963); J['accessors'][i]['type'] = 'SCALAR'
        J['meshes'].append(dict(name=name, primitives=[dict(attributes=at, indices=i)])); J['nodes'].append(dict(name=name, mesh=len(J['meshes'])-1, translation=c.tolist())); J['scenes'][0]['nodes'].append(len(J['nodes'])-1)
    while len(B) % 4: B.append(0)
    J['buffers'] = [dict(byteLength=len(B))]; j = json.dumps(J).encode(); j += b' '*(-len(j) % 4)
    open(path, 'wb').write(struct.pack('<III', 0x46546C67, 2, 28+len(j)+len(B))+struct.pack('<II', len(j), 0x4E4F534A)+j+struct.pack('<II', len(B), 0x004E4942)+bytes(B))
