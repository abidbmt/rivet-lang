"""export_car.py: car7.py as art/car.glb with its paint in pictures, at the size it has on the track."""
import sys, time; sys.path.insert(0, '/home/user/look')
import bpy, math, numpy as np
from mathutils import Matrix
from mathutils.kdtree import KDTree
from PIL import Image
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.engine = 'CYCLES'; sc.cycles.shading_system = True; sc.cycles.samples = 4; sc.cycles.use_denoising = False
import car7, glbw; OUT = '/home/user/bend/art/'; K = .75; M = car7.materials(); car7.build(M, .03); t = time.time()
R = bpy.data.objects['BodyR']; R.parent = None; bpy.context.view_layer.update()
hi = R.data; hv = np.empty(len(hi.vertices)*3, 'f4'); hi.vertices.foreach_get('co', hv); hv = hv.reshape(-1, 3); hn = np.empty(len(hv)*3, 'f4'); hi.vertices.foreach_get('normal', hn); hn = hn.reshape(-1, 3); from scipy.spatial import cKDTree; tree = cKDTree(hv)
bpy.context.view_layer.objects.active = R; R.select_set(True); m = R.modifiers.new('d', 'DECIMATE'); m.ratio = 17000/len(hi.polygons)*(.5 if len(hi.polygons[0].vertices) == 4 else 1); bpy.ops.object.modifier_apply(modifier='d')
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=.004); bpy.ops.object.mode_set(mode='OBJECT'); print('low', len(R.data.polygons), time.time()-t)
nt = M['paint'].node_tree; sh = next(n for n in nt.nodes if n.type == 'SCRIPT'); out = next(n for n in nt.nodes if n.type == 'OUTPUT_MATERIAL'); em = nt.nodes.new('ShaderNodeEmission'); nt.links.new(em.outputs[0], out.inputs[0]); tex = nt.nodes.new('ShaderNodeTexImage'); nt.nodes.active = tex; sc.render.bake.margin = 6
def bake(o):
    im = bpy.data.images.new('b', 2048, 2048, float_buffer=True, alpha=False); im.colorspace_settings.name = 'Non-Color'; tex.image = im; nt.links.new(sh.outputs[o], em.inputs[0]); bpy.ops.object.bake(type='EMIT'); a = np.empty(2048*2048*4, 'f4'); im.pixels.foreach_get(a); return a.reshape(2048, 2048, 4)[::-1, :, :3]
s8 = lambda a: (np.clip(a, 0, 1)**(1/2.2)*255+.5).astype('u1'); l8 = lambda a: (np.clip(a, 0, 1)*255+.5).astype('u1')
col, met, rou, emi = [bake(o) for o in ('Col', 'Metal', 'Rough', 'Emit')]; e = emi.max(-1); on_ = np.clip(e/6, 0, 1)[..., None]; hue = emi/np.maximum(e, 1e-4)[..., None]; col = col*(1-on_)+hue*on_
Image.fromarray(s8(col*(.52+.48*on_))).save(OUT+'body.png'); Image.fromarray(l8(rou[..., 0]*1.0+.05)).save(OUT+'body-rough.png'); Image.fromarray(l8(np.clip(met[..., 0]*1.5, 0, 1))).save(OUT+'body-metal.png'); Image.fromarray(l8(np.clip(e/42, 0, 1)**.5)).save(OUT+'body-glow.png'); print('baked', time.time()-t)
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); G = {}
back = {id(v): k for k, v in M.items()}; names = {v.name: k for k, v in M.items()}
for o in list(sc.objects):
    if o.name.startswith('BodyL') or o.type not in ('MESH', 'CURVE') or not o.data.materials: continue
    e_ = o.evaluated_get(dg); me = e_.to_mesh(); me.calc_loop_triangles(); n = len(me.loop_triangles)
    if not n: continue
    lt = np.empty(n*3, int); me.loop_triangles.foreach_get('loops', lt); vt = np.empty(n*3, int); me.loop_triangles.foreach_get('vertices', vt); c = np.empty(len(me.vertices)*3, 'f4'); me.vertices.foreach_get('co', c); cn = np.empty(len(me.loops)*3, 'f4'); me.corner_normals.foreach_get('vector', cn); W = np.array(o.matrix_world); v = c.reshape(-1, 3)[vt]@W[:3, :3].T+W[:3, 3]; nn = cn.reshape(-1, 3)[lt]@np.linalg.inv(W[:3, :3]); flip = np.linalg.det(W[:3, :3]) < 0
    if flip: v, nn = [q.reshape(-1, 3, 3)[:, ::-1].reshape(-1, 3) for q in (v, nn)]
    if o.name == 'BodyR':
        uv = np.empty(len(me.loops)*2, 'f4'); me.uv_layers[0].data.foreach_get('uv', uv); uv = uv.reshape(-1, 2)[lt]; nn = hn[tree.query(v)[1]]; r = lambda a: a.reshape(-1, 3, a.shape[1])[:, ::-1].reshape(-1, a.shape[1]); v, nn, uv = r(v), -r(nn), r(uv); G['BodyR'] = [(v, nn, uv)]; G['BodyL'] = [(r(v*(-1, 1, 1)), r(nn*(-1, 1, 1)), r(uv))]
    else: G.setdefault(names[o.data.materials[0].name].title(), []).append((v, nn, np.zeros((len(v), 2), 'f4')))
    e_.to_mesh_clear()
def flame(name, k, lg):
    V, N = [], []; n = 14; us = np.linspace(0, 1, 10); 
    for jx, r in ((-.62, .33), (0, .36), (.62, .33)):
        P = lambda u, a: np.array([jx+max(r*k*(1-u)**.6*(1+.5*u), .003)*math.cos(a), -8.4-lg*u, -.1+max(r*k*(1-u)**.6*(1+.5*u), .003)*math.sin(a)]); D = lambda a: np.array([math.cos(a), -.05, math.sin(a)])
        for i in range(9):
            for j in range(n):
                a, b = 2*math.pi*j/n, 2*math.pi*(j+1)/n; q = [(us[i], a), (us[i], b), (us[i+1], b), (us[i+1], a)]
                for t3 in ((0, 2, 1), (0, 3, 2)): V += [P(*q[e]) for e in t3]; N += [D(q[e][1]) for e in t3]
    V, N = np.array(V), np.array(N); c = np.cross(V[1]-V[0], V[2]-V[0]); 
    if c@N[0] < 0: V, N = [q.reshape(-1, 3, 3)[:, ::-1].reshape(-1, 3) for q in (V, N)]
    G[name] = [(V, N, np.zeros((len(V), 2), 'f4'))]
flame('FireA', .60, 2.0); flame('FireB', .82, 3.4); flame('FireC', .98, 5.0); flame('FireD', 1.1, 7.0)
import random
rs = random.Random(3)                # the film's own sparks: four sets, one after the other
for k in range(4):
    V, N = [], []
    for i in range(30):
        x0 = rs.choice((-1, 1))*rs.uniform(1.6, 2.4); vx, vz, l = x0*rs.uniform(-.1, .9), rs.uniform(.05, .55), rs.uniform(3, 17); st = rs.uniform(0, .6); R0 = rs.uniform(.012, .030); P = [np.array((x0+vx*u*l*.5, -6.4-u*l*1.6, -2.05+vz*l*u-.35*l*u*u*vz*1.6)) for u in np.linspace(st, 1, 7)]
        for a, b in zip(P[:-1], P[1:]):
            for j in range(4):
                d = [np.array((math.cos(q), 0, math.sin(q))) for q in (j*math.pi/2, (j+1)*math.pi/2)]; Q = [a+d[0]*R0, a+d[1]*R0, b+d[1]*R0, b+d[0]*R0]; m = (d[0]+d[1])/2; tr = (0, 1, 2, 0, 2, 3) if np.cross(Q[1]-Q[0], Q[2]-Q[0])@m > 0 else (0, 2, 1, 0, 3, 2); V += [Q[e] for e in tr]; N += [m]*6
    G['Spark'+'ABCD'[k]] = [(np.array(V), np.array(N), np.zeros((len(V), 2), 'f4'))]
parts = [(k, np.concatenate([a[0] for a in L])*K, np.concatenate([a[1] for a in L]), np.concatenate([a[2] for a in L])) for k, L in G.items()]
parts = [q for p in parts for q in ([p] if len(p[1]) <= 54000 else [(p[0]+str(i+1), *[a[ix] for a in p[1:]]) for i, ix in enumerate(np.array_split((np.argsort(p[1].reshape(-1, 3, 3).mean(1)[:, 1], kind='stable')[:, None]*3+np.arange(3)).ravel().reshape(-1, 3), 2)) for ix in [ix.ravel()]])]
for p in parts: print('part', p[0], len(p[1])//3)
glbw.write(OUT+'car.glb', parts)
