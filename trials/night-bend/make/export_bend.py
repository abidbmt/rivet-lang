"""export_bend.py: the night bend of scene4.py as art/bend.glb and pictures, and the film's own path as keys.rivet. Usage: python3 export_bend.py"""
import sys, re, math; sys.argv = ['scene4.py', 'n=1']
src = open('/home/user/look/scene4.py').read(); OUT = '/home/user/bend/'
exec(src[:src.index('# ---- the car\n')])
from PIL import Image
def hue(uu, cool): t = float(sm(.25, .95, uu)); a, b = (((.05, .45, 1), (.55, .04, 1)) if cool else ((1, .42, .04), (1, .03, .035))); return np.array(a)*(1-t)+np.array(b)*t
# the film's path: the same car and camera as in the two shots, 24 a second
K = .75; arg['shot'] = 'g'; V = 595/24.; START = s_of(-.35)
body = src[src.index('def line_x'):src.index("F0, F1 = G('from'")]; exec(body)
C = lambda v: (v[0], v[2], -v[1]); o = ['-- Made by export_bend.py: where the film\'s car and camera stand, 24 times a second.', '']
for name, shot, a, b in (('SLIDE', 'g', 0, 73), ('LEAP', 'e', 74, 128)):
    F0, F1 = a, b
    for who in ('CAR', 'EYE'):
        rows = []
        for f in range(a, b+1):
            s, x, c, T_, N_, Q_ = pose(f)
            if who == 'CAR': p, r, u, k = c, Q_, N_, -T_
            else: p, to, up, fov = look(f, shot); k = nz(p-to); r = nz(np.cross(up, k)); u = np.cross(k, r)
            rows.append('    CFrame.fromMatrix(Vector3(%.3f, %.3f, %.3f), Vector3(%.5f, %.5f, %.5f), Vector3(%.5f, %.5f, %.5f)),' % (*C(p), *C(r), *C(u)))
        o += [f'pub let {name}_{who}: [CFrame] = [', *rows, ']', '']
    tint = []
    for f in range(a, b+1):
        s = START+V*f; x = line_x(s); uu = (x-6)/58; y = s-(95*uu*uu+30*uu); n = math.floor(y/132); q = y-n*132; g_ = sum((1-.19*i)*max(0, 1-abs(q-14-i*21)/11) for i in range(3)); c = hue(uu, (n % 8) > 3.5)*(.3+.7*min(1, g_)); tint.append('    Color3(%.3f, %.3f, %.3f),' % tuple(np.clip(c, 0, 1)**(1/2.2)))
    o += [f'pub let {name}_TINT: [Color3] = [', *tint, ']', '']
    o += [f'pub let {name}_WIDE = %.2f' % math.degrees(2*math.atan(math.tan(math.radians(fov)/2)*9/16)), '']
open(OUT+'keys.rivet', 'w').write('\n'.join(o))
# ---- the feathers of light as strips, one for each rib, so the ribs stay dark between them. The film's shutter draws each
# out by the 12.4 studs that the car goes while it is open: so it is as long here, and fades to both ends.
BLUR, NEON = 12.4, .36
def lights():
    P0 = 132; bands = {}
    for n in range(int(SA//P0)-1, int(SB//P0)+2):
        for x in np.arange(.625, 70, 1.25):
            uu = (x-6)/58
            if not .02 < uu < .97: continue
            bend = 95*uu*uu+30*uu; cool = (n % 8) > 3.5
            for i in range(3):
                w = (9-2.2*i)*uu**.75; y = n*P0+14+i*21+bend; A = min(1, w/BLUR)*(1-.19*i); p, L = abs(w-BLUR)/2, (w+BLUR)/2
                if not (SA < y-L and y+L < SB): continue
                e = np.r_[np.linspace(-L, -p, 4), 0, np.linspace(p, L, 4)]
                for a, b in zip(e[:-1], e[1:]):
                    m = abs(a+b)/2; f = 1 if m <= p else (L-m)/(L-p); d = 1-math.exp(-2.6*A*f); q = round(d*7)
                    if q: bands.setdefault((cool, min(int(uu*8), 7), q), []).append((x, y+a, y+b))
    for (cool, k, q_), L in bands.items():
        L = np.array(L); m = pbr('Band', (0, 0, 0)); m['tone'] = [*(hue((k+.5)/8, cool)*q_/7*NEON), 1]
        q = [on(L[:, j], L[:, 0]+d, .05)[0] for j, d in ((1, -.44), (1, .44), (2, .44), (2, -.44))]; P = np.stack(q, 1); ob = mesh('Glow', P.reshape(-1, 3), np.arange(len(P)*4).reshape(-1, 4), m, False); ob['key'] = 'Band'
lights()
L = np.arange(SA//22*22+1.6, SB, 22.)
for x in (-19, 1): P = np.stack([on(L+a, x+b, .06)[0] for a, b in ((-1.6, -.3), (-1.6, .3), (1.6, .3), (1.6, -.3))], 1); mesh('Deck', P.reshape(-1, 3), np.arange(len(P)*4).reshape(-1, 4), glow((.85, .93, 1), 9), False)
for x, w, c, k in ((69.5, .7, AMB, 8), (-40.5, .65, CRI, 8)): S = np.arange(SA, SB, 5); grid('Edge', np.stack([on(S, x-w, .06)[0], on(S, x+w, .06)[0]], 1), np.zeros((len(S), 2, 2)), glow(c, k))
# ---- pictures for the people, drawn flat by the same program
def flat(shader, name, w, h, px, py, **par):
    s2 = bpy.data.scenes.new('flat'); s2.render.engine = 'CYCLES'; s2.cycles.shading_system = True; s2.cycles.samples = 6; s2.cycles.use_denoising = False; s2.render.resolution_x, s2.render.resolution_y = px, py; s2.view_settings.view_transform = 'Standard'
    m = osl('Flat', shader, **par); me = bpy.data.meshes.new('q'); me.from_pydata([(0, 0, 0), (w, 0, 0), (w, h, 0), (0, h, 0)], [], [(0, 1, 2, 3)]); l = me.uv_layers.new(name='UVMap')
    for i, c in enumerate(((0, 0), (w, 0), (w, h), (0, h))): l.data[i].uv = c
    me.materials.append(m); ob = bpy.data.objects.new('q', me); s2.collection.objects.link(ob); cam = bpy.data.objects.new('qc', bpy.data.cameras.new('qc')); cam.data.type = 'ORTHO'; cam.data.ortho_scale = max(w, h); cam.location = (w/2, h/2, 10); s2.collection.objects.link(cam); s2.camera = cam; s2.render.filepath = OUT+'art/'+name; s2.render.image_settings.file_format = 'PNG'; bpy.ops.render.render(write_still=True, scene='flat')
flat(CROWD, 'people.png', 221.8, 110.9, 2048, 1024, seed=1.)
im = Image.new('RGB', (2048, 1024)); src_ = Image.open('/home/user/look/signs4.png')
for i in range(8): im.paste(src_.crop((i*1024, 0, i*1024+1024, 256)), ((i % 2)*1024, (i//2)*256))
im.save(OUT+'art/signs.png')
for i, (r, z) in enumerate(((506, 66), (556, 150), (610, 236))):
    n = int(2*math.pi*r/46); P, U = [], []
    for j in range(n):
        d = (j*3+j//8*5+i*3) % 8; u0, v0 = (d % 2)/2, 1-(d//2+1)/4
        for k in range(3):
            a = [2*math.pi*(j+(k+e)/3)/n for e in (0, 1)]; u = [u0+.5*(1-(k+e)/3) for e in (0, 1)]
            P += [((r-.15)*math.cos(a[e]), (r-.15)*math.sin(a[e]), z+h) for e, h in ((0, 0), (1, 0), (1, 12), (0, 12))]; U += [(u[0], v0), (u[1], v0), (u[1], v0+.25), (u[0], v0+.25)]
    f = np.arange(len(P)).reshape(-1, 4)[:, ::-1]; ob = mesh('Board', np.array(P), f, shell, False); l = ob.data.uv_layers.new(name='UVMap'); vi = np.empty(len(ob.data.loops), int); ob.data.loops.foreach_get('vertex_index', vi); l.data.foreach_set('uv', np.array(U)[vi].astype('f4').ravel()); ob['key'] = 'Signs'
# ---- one mesh for each stuff and place
def lum(m): b = m.node_tree.nodes['Principled BSDF']; return tuple(b.inputs['Emission Color'].default_value)[:3]
tones = {}; groups = {}
for o_ in list(sc.collection.objects):
    if o_.type not in ('MESH', 'CURVE') or not o_.data.materials: continue
    n, m = o_.name.split('.')[0], o_.data.materials[0]
    if n in ('Front', 'Floor'): continue
    if n == 'Bank':
        P = np.array([v.co for v in o_.data.vertices]); A, B, D = P[0], P[2]-P[0], P[1]-P[0]; pts = []; fs = []
        for i in range(9):
            for j in range(3): c = A+B*(i+.5)/9+D*(j+.5)/3; pts += [c+B/9*.4*math.cos(q)+D/3*.4*math.sin(q) for q in np.arange(12)*math.pi/6]; fs.append(tuple(range(len(pts)-12, len(pts))))
        c = np.mean(P, 0); nn = np.cross(B, D); fs = fs if nn@(-c) > 0 else [f[::-1] for f in fs]; o_ = mesh('Lamp', np.array(pts), fs, glow((1, .92, .80), 55), False); n, m = 'Lamp', o_.data.materials[0]
    if o_.get('key') == 'Band': t = m['tone']; col = tuple(round(t[j]*t[3], 4) for j in range(3)); g = 'Glow_%d_%d_%d' % tuple(int(255*min(1, max(c, 0))**(1/2.2)) for c in col)
    elif m.name.startswith('Glow'): g = 'Glow_%d_%d_%d' % tuple(int(255*min(1, max(c, 0))**(1/2.2)) for c in np.array(lum(m))*NEON*1.35)
    elif n == 'Road': g = 'Road'
    elif n == 'Tier': g = 'People'
    elif o_.get('key') == 'Signs': g = 'Signs'
    else: g = 'Metal'
    groups.setdefault(g, []).append(o_)
dg = bpy.context.evaluated_depsgraph_get(); allv = 0; keep = []
def emit(name, V, N, U):
    global allv
    allv += len(V)//3; keep.append((name, V, N, U)); print('mesh', name, len(V)//3)
done_ = []; sides = {}
for g, obs in groups.items():
    V, N, U = [], [], []
    for o_ in obs:
        e = o_.evaluated_get(dg); me = e.to_mesh(); me.calc_loop_triangles(); nt_ = len(me.loop_triangles)
        if not nt_: e.to_mesh_clear(); continue
        lt = np.empty(nt_*3, int); me.loop_triangles.foreach_get('loops', lt); vt = np.empty(nt_*3, int); me.loop_triangles.foreach_get('vertices', vt); co_ = np.empty(len(me.vertices)*3, 'f4'); me.vertices.foreach_get('co', co_); cn = np.empty(len(me.loops)*3, 'f4'); me.corner_normals.foreach_get('vector', cn); M_ = np.array(o_.matrix_world); v = co_.reshape(-1, 3)[vt]@M_[:3, :3].T+M_[:3, 3]; n_ = cn.reshape(-1, 3)[lt]@M_[:3, :3].T
        if me.uv_layers: uv = np.empty(len(me.loops)*2, 'f4'); me.uv_layers[0].data.foreach_get('uv', uv); uv = uv.reshape(-1, 2)[lt]
        else: uv = np.zeros((nt_*3, 2), 'f4')
        if g == 'Road': uv = uv/np.array([60, 84.])
        if g == 'People': uv = uv/np.array([221.8, 110.9])
        if g == 'Metal': uv = uv/40
        if o_.name.split('.')[0] in ('Tier', 'Under', 'Cap', 'Back', 'Wall0', 'Roof'): v, n_, uv = [q.reshape(-1, 3, q.shape[1])[:, ::-1].reshape(-1, q.shape[1]) for q in (v, -n_, uv)]
        if o_.name.split('.')[0] in ('Belly', 'Edge', 'Glow', 'Deck', 'Road', 'Lamp'): sides[o_.name.split('.')[0]] = n_.mean(0).round(2).tolist()
        V.append(v); N.append(n_); U.append(uv); e.to_mesh_clear()
    V, N, U = np.concatenate(V), np.concatenate(N), np.concatenate(U); k = len(V)//3; parts = max(1, math.ceil(k/15000), 8 if g in ('Road', 'Metal', 'People') else 1)
    done_.append((g, V, N, U, parts))
for g, V, N, U, parts in done_:
    c = V.reshape(-1, 3, 3).mean(1); a = np.arctan2(c[:, 1], c[:, 0]); order = np.argsort(a, kind='stable') if g != 'Road' else np.arange(len(a)); rows = 72
    cuts = np.array_split(order, parts) if g != 'Road' else [np.arange(j*(len(a)//rows//parts+1)*rows, min(len(a), (j+1)*(len(a)//rows//parts+1)*rows+rows)) for j in range(parts)]
    for j, idx in enumerate(cuts):
        ii = (idx[:, None]*3+np.arange(3)).ravel(); u = U[ii]
        emit(f'{g}_{j+1}', V[ii], N[ii], u-np.floor(u.min(0)))
print('sides', sides); import glbw; glbw.write(OUT+'art/bend.glb', keep); print('all', allv, len(keep))
