"""The racer's car in full detail: a body grown from smooth shapes, and parts turned and bent from numbers.
x right, y forward, z up, studs; the wheels stand where the game has them."""
import bpy, math, numpy as np, os
from skimage.measure import marching_cubes
from mathutils import Vector, Matrix
AX, TR, WR, WZ = 4.8, 2.95, 1.25, -0.95
HERE = os.path.dirname(os.path.abspath(__file__))
smooth = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
def curve(y, pts):
    p = np.array(pts, float); from scipy.interpolate import PchipInterpolator
    return PchipInterpolator(p[:, 0], p[:, 1])(np.clip(y, p[0, 0], p[-1, 0]))
def smin(a, b, k):
    h = np.clip(.5+.5*(b-a)/k, 0, 1); return b*(1-h)+a*h-k*h*(1-h)
smax = lambda a, b, k: -smin(-a, -b, k)
def loft(X, Z, hw, hh, zc, xc=0, p=2.4, flat=None):
    dx, dz = np.abs(X-xc)/hw, np.abs(Z-zc)/hh
    r = (dx**p+dz**p)**(1/p)+1e-6
    return (r-1)*np.minimum(hw, hh)*np.clip(.6+.4*r, 0, 1.5)
def body(h=.035):
    x, y, z = np.arange(-.14, 4.5, h), np.arange(-9.2, 9.0, h), np.arange(-2.2, 2.3, h)
    X, Y, Z = np.meshgrid(x, y, z, indexing='ij', sparse=True); X, Z = X.astype('f4'), Z.astype('f4'); Y = Y.astype('f4')
    c = lambda pts: curve(y, pts)[None, :, None].astype('f4')
    # the hull: a long nose, a waist, a round tail for the jet
    hw = c([(-7.2, .95), (-5, 1.25), (-2, 1.75), (0, 1.85), (2.5, 1.35), (5, 1.0), (7.4, .72), (8.3, .4), (8.62, .1)])
    top = c([(-7.2, .85), (-5, 1.0), (-2.5, .95), (0, .62), (2.5, .38), (5, .12), (7.4, -.35), (8.3, -.62), (8.62, -.85)])
    bot = c([(-7.2, -.95), (-5, -1.3), (-2, -1.6), (3, -1.65), (6, -1.6), (7.6, -1.45), (8.3, -1.25), (8.62, -.95)])
    d = loft(X, Z, hw, (top-bot)/2, (top+bot)/2, p=2.5)
    d = smax(d, np.maximum(-7.2-Y, Y-8.62), .12)
    # the front wings: a crest over the wheel that runs back into the door
    fw = c([(-1.6, .1), (-.4, .32), (1.2, .5), (3, .66), (4.8, .78), (6.4, .62), (7.6, .34), (8.2, .08)])
    ft = c([(-1.6, -.45), (0, -.22), (1.2, .04), (3, .42), (4.6, .68), (5.6, .52), (7, -.2), (8.2, -1.0)])
    fb = c([(-1.6, -1.5), (8.2, -1.5)]); xf = c([(-1.6, 1.9), (0, 2.1), (2, 2.5), (4.8, 2.95), (8.2, 2.35)])
    f = np.maximum(loft(X, Z, fw, (ft-fb)/2, (ft+fb)/2, xf, 2.2), np.maximum(-1.6-Y, Y-8.2))
    # the rear haunches, higher, drawn out into a tail
    rw = c([(-9.0, .05), (-8, .3), (-6.4, .66), (-4.8, .88), (-3, .8), (-1.4, .58), (0.4, .34), (1.6, .1)])
    rt = c([(-9, .62), (-8, .82), (-6.4, 1.0), (-4.6, 1.02), (-3, .74), (-1.4, .3), (.4, -.12), (1.6, -.4)])
    rb = c([(-9, .42), (-8, .05), (-6.6, -1.0), (-4.8, -1.5), (1.6, -1.5)]); xr = c([(-9, 2.75), (-7, 3.0), (-4.8, 2.98), (-1.4, 2.45), (.4, 2.1), (1.6, 1.9)])
    g = np.maximum(loft(X, Z, rw, (rt-rb)/2, (rt+rb)/2, xr, 2.2), np.maximum(-9.0-Y, Y-1.6))
    # low side sills join the four
    sill = loft(X, Z, c([(-4, 2.2), (0, 2.45), (4, 2.3)]), .36, -1.3, 0, 4); sill = np.maximum(sill, np.abs(Y)-4.4)
    d = smin(d, f, .62); d = smin(d, g, .7); d = smin(d, sill, .4)
    # a crease along the flank that catches light, and a fin down the back
    fin = np.maximum(np.maximum(np.abs(X)-c([(-7.6, .07), (-3, .11), (-1.6, .05)]), Z-c([(-7.6, 2.05), (-6.6, 1.95), (-4, 1.25), (-1.6, .8)])), np.maximum(-7.5-(Z-.8)*.45-Y, np.maximum(Y+1.6, .3-Z)))
    d = smin(d, fin, .22)
    # cut out: wheels, air intakes behind the front wheels and on the haunches, the mouth, the cockpit, the jet
    for wy in (AX, -AX):
        r = np.sqrt((Y-wy)**2+(Z-WZ)**2); d = smax(d, -np.maximum(r-1.46, 2.18-X), .07)
    scoop = np.maximum(((np.abs(Y+1.5)/1.05)**3+(np.abs(Z+.42+.18*(Y+1.5))/.36)**3)**(1/3)-1, 1.75-X+.55*smooth(-2.6, -.6, Y))*.4
    d = smax(d, -scoop, .06)
    gill = np.maximum(np.abs(Y-2.7-.35*(Z+.4))-.85, np.abs(Z+.42)-.36); slats = np.abs(((Y-.35*Z)/.44) % 1-.5)*.44-.13
    d = smax(d, -np.maximum(np.maximum(gill, slats), np.maximum(1.4-X, 0)-0.0+(X < 1.4)*1), .03)
    mouth = np.maximum(((np.abs(X)/.62)**2.4+(np.abs(Z+.98)/.3)**2.4)**(1/2.4)-1, (7.3-Y)*1.)*.3
    d = smax(d, -mouth, .06)
    pit = (((X/.86)**2+((Y+.55)/1.75)**2)**.5-1)*.8; d = smax(d, -np.maximum(pit, -.25-Z), .07)
    jet = np.maximum(np.sqrt(X**2+(Z+.05)**2)-.74, Y+5.6); d = smax(d, -jet, .05)
    # lamp pockets in the front wings
    lamp = (((X-xf*0-2.66)/.36)**2+((Z+.28+.5*(Y-6.7))/.32)**2)**.5-1; d = smax(d, -np.maximum(lamp*.33, 6.45-Y), .05)
    d = smax(d, -1.7-Z, .08)
    v, t, n, _ = marching_cubes(d, 0, spacing=(h, h, h)); v += (x[0], y[0], z[0])
    from scipy.sparse import coo_matrix
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); A = coo_matrix((np.ones(len(e)*2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(len(v),)*2).tocsr()
    A.data[:] = 1; deg = np.asarray(A.sum(1)); hold = (v[:, 0] < -.05)[:, None]
    for _ in range(6):
        for k in (.5, -.52): v = np.where(hold, v, v+k*(A@v/deg-v))
    return v, t[:, ::-1]
def mesh(name, v, f, mat, smooth_=True, sharp=None):
    me = bpy.data.meshes.new(name); v = np.asarray(v, float)
    if isinstance(f, np.ndarray):
        me.vertices.add(len(v)); me.vertices.foreach_set('co', v.ravel()); k = f.shape[1]
        me.loops.add(f.size); me.loops.foreach_set('vertex_index', f.ravel()); me.polygons.add(len(f))
        me.polygons.foreach_set('loop_start', np.arange(0, f.size, k)); me.update(calc_edges=True)
    else: me.from_pydata(v.tolist(), [], f); me.update()
    me.polygons.foreach_set('use_smooth', [smooth_]*len(me.polygons))
    if sharp: me.set_sharp_from_angle(angle=math.radians(sharp))
    if mat: me.materials.append(mat)
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); return ob
def lathe(name, prof, mat, n=64, at=(0, 0, 0), axis='x', sharp=35):
    """A turned part: prof is (along, radius)."""
    v, f = [], []
    for a, r in prof:
        for i in range(n):
            t = 2*math.pi*i/n; p = (a, r*math.cos(t), r*math.sin(t)) if axis == 'x' else (r*math.cos(t), a, r*math.sin(t)) if axis == 'y' else (r*math.cos(t), r*math.sin(t), a)
            v.append(p)
    for k in range(len(prof)-1):
        for i in range(n): f.append((k*n+i, k*n+(i+1) % n, (k+1)*n+(i+1) % n, (k+1)*n+i))
    o = mesh(name, v, f, mat, True, sharp); o.location = at; return o
def tube(name, pts, r, mat, n=20, closed=False, res=10):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = n//4; cu.resolution_u = res; cu.use_fill_caps = True
    s = cu.splines.new('NURBS' if not closed else 'NURBS'); s.points.add(len(pts)-1); s.use_endpoint_u = True; s.order_u = 4; s.use_cyclic_u = closed
    for p, q in zip(s.points, pts): p.co = (*q[:3], 1); p.radius = q[3] if len(q) > 3 else 1
    if mat: cu.materials.append(mat)
    ob = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(ob); return ob
def box(name, size, at, mat, bevel=.02, rot=None):
    x, y, z = [s/2 for s in size]; v = [(a*x, b*y, c*z) for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)]
    o = mesh(name, v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], mat, False); o.location = at
    if rot: o.rotation_euler = rot
    if bevel:
        m = o.modifiers.new('b', 'BEVEL'); m.width = bevel; m.segments = 3; m.limit_method = 'NONE'; o.data.polygons.foreach_set('use_smooth', [True]*6); o.modifiers.new('w', 'WEIGHTED_NORMAL')
    return o
def pbr(name, color=(.5, .5, .5), metal=0, rough=.5, emit=None, power=0, alpha=1, spec=.5):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*color, 1); b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough; b.inputs['Alpha'].default_value = alpha
    if emit: b.inputs['Emission Color'].default_value = (*emit, 1); b.inputs['Emission Strength'].default_value = power
    return m
def osl(name, code, metal=0, rough=.5, **par):
    """A material whose color, metalness, roughness, relief and own light come from a program: what is baked into pictures for Roblox."""
    m = pbr(name, metal=metal, rough=rough); t = m.node_tree; b = t.nodes['Principled BSDF']
    s = t.nodes.new('ShaderNodeScript'); tx = bpy.data.texts.new(name+'.osl'); tx.write(code); s.script = tx; s.mode = 'INTERNAL'
    import oslquery; from cycles import osl as co; co.update_script_node(s, lambda a, b: print(a, b))
    o = s.outputs
    if not len(o): raise SystemExit('OSL did not compile: '+name)
    for k, i in (('Col', 'Base Color'), ('Metal', 'Metallic'), ('Rough', 'Roughness'), ('Emit', 'Emission Color'), ('Alpha', 'Alpha')):
        if k in o: t.links.new(o[k], b.inputs[i])
    if 'Emit' in o: b.inputs['Emission Strength'].default_value = 1
    if 'Height' in o:
        bp = t.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = 1; bp.inputs['Distance'].default_value = 1; t.links.new(o['Height'], bp.inputs['Height']); t.links.new(bp.outputs[0], b.inputs['Normal'])
    if 'UVW' in s.inputs: tc = t.nodes.new('ShaderNodeTexCoord'); t.links.new(tc.outputs['UV'], s.inputs['UVW'])
    if 'OBJ' in s.inputs: tc = t.nodes.new('ShaderNodeTexCoord'); t.links.new(tc.outputs['Object'], s.inputs['OBJ'])
    for k, v in par.items():
        if k in s.inputs: s.inputs[k].default_value = v
    return m
LIB = '''
float fb(point p){float s=0,a=.5;point q=p;for(int i=0;i<5;i++){s+=a*noise("perlin",q);q*=2.03;a*=.5;}return s*.5+.5;}
float dn(float a,float b,float x){return 1-smoothstep(a,b,x);}
float line(float d,float w){return 1-smoothstep(w*.5,w,fabs(d));}
'''
PAINT = LIB+'''
shader paint(point OBJ=0,color A=color(0,.17,.21),color B=color(.95,.20,.012),color C=color(.93,.90,.82),string pic="",output color Col=0,output float Metal=0,output float Rough=.2,output float Height=0){
 point p=OBJ; normal n=normalize(transform("object",N)); float ax=fabs(p[0]),y=p[1],z=p[2];
 // the bands: a flash that sweeps back over nose, wings and haunches
 float crest=.55+.10*(8.6-y)+.35*dn(-6,3,y);
 float nose=dn(crest-.012,crest+.012,ax)*step(-6.9,y);
 float bolt=z+.62-.16*(y)+.45*sin(y*.55+.5); float flank=dn(.245,.26,fabs(bolt+.1))*step(1.7,ax);
 float edge=max(line(ax-crest-.07,.05),line(fabs(bolt+.1)-.33,.05)*step(1.7,ax));
 Col=mix(A,B,max(nose,flank)); Col=mix(Col,C,edge);
 float tip=dn(-7.52,-7.5,y)*step(2,ax); Col=mix(Col,color(.52,.50,.47),tip);
 // the number, seen from above on the nose and from the side on the door
 if(pic!=""){ if(n[2]>.35 && fabs(y-5.35)<.95 && ax<.95){color t=texture(pic,(p[0]+.95)/1.9,(y-4.4)/1.9);float a;a=t[0];Col=mix(Col,C,dn(.90,.93,hypot(p[0],y-5.35)));Col=mix(Col,color(.01,.012,.02),(1-t[0])*step(hypot(p[0],y-5.35),.85));}}
 Metal=mix(.55*(1-edge),1,tip); Rough=.17+.05*fb(p*3)+.08*tip;
 // flakes, seams, screws, wear
 float fl=noise("cell",p*70); Col*=mix(1,.8+.5*fl,Metal);
 float s=1e3; s=min(s,fabs(y-3.15)+step(1.9,ax)*9); s=min(s,fabs(y+2.55+.25*z)); s=min(s,fabs(y-7.35)+step(z,-9)); 
 if(z>-.9) s=min(s,fabs(ax-1.62)+step(3.15,y)*9+step(y,1.4)*9); s=min(s,fabs(y-1.35+.3*z)+step(ax,1.62)*9); s=min(s,fabs(y+7.35)+step(ax,1.5)*9);
 s=min(s,fabs(z+1.18)+step(3.2,fabs(y))*9);
 float g=line(s,.026); Height=-.02*g; Col*=1-.93*g; Rough=mix(Rough,.7,g);
 float sc=1e3; if(ax<1.9){sc=min(sc,hypot(y-3.32,mod(ax,.42)-.21));sc=min(sc,hypot(y+2.72+.25*z,mod(ax,.42)-.21));} sc=min(sc,hypot(y+7.2,mod(z,.36)-.18)+step(ax,2)*9);
 float h=dn(.04,.05,sc); Col=mix(Col,color(.62,.6,.56),h);Metal=mix(Metal,1,h);Rough=mix(Rough,.3,h);Height+=.006*h-.012*line(sc-.055,.012)-.01*h*line(noise("cell",floor(y))*0+mod(p[0]*7+y*7,1)-.5,.12);
 float dirt=smoothstep(.45,.75,fb(p*color(3,.9,3)+7))*dn(-1.6,-.5,z); Col=mix(Col,color(.05,.04,.035),dirt*.75);Rough=mix(Rough,.75,dirt*.8);Metal*=1-dirt*.8;
 float scr=line(noise("perlin",p*point(14,.9,14)),.012)*smoothstep(.6,.72,fb(p*2.3+3)); Rough+=.25*scr;
}'''
CARBON = LIB+'''
shader carbon(point OBJ=0,output color Col=0,output float Metal=0,output float Rough=.3,output float Height=0){
 point p=OBJ*11; float a=p[0]+p[2],b=p[1]; int i=(int)floor(a),j=(int)floor(b); int o=(int)mod(i+j,4); float t=(o<2)?mod(a,1):mod(b,1); float c=(o<2)?1:0;
 float r=sin(t*M_PI); Col=mix(color(.012,.013,.016),color(.05,.053,.06),c*.7+.3*r); Rough=.26+.12*(1-c); Metal=.35; Height=.0025*r;}'''
STEEL = LIB+'''
shader steel(point OBJ=0,color A=color(.62,.60,.57),float r=.24,float heat=0,output color Col=0,output float Metal=1,output float Rough=.25,output float Height=0){
 point p=OBJ; float f=fb(p*4), l=noise("perlin",p*point(3,90,3)); Rough=r+.12*f+.04*l; Col=A*(.8+.3*f);
 if(heat>0){float k=clamp((-p[1]-5.6)/2.3+.25*(f-.5),0,1); color c=mix(color(.62,.58,.5),color(.75,.42,.14),smoothstep(0,.35,k)); c=mix(c,color(.45,.12,.30),smoothstep(.35,.6,k)); c=mix(c,color(.08,.16,.45),smoothstep(.6,.85,k)); c=mix(c,color(.12,.12,.13),smoothstep(.88,1,k)); Col=c*(.75+.4*f);} Height=.0012*l;}'''
RUBBER = LIB+'''
shader rubber(point OBJ=0,output color Col=0,output float Metal=0,output float Rough=.8,output float Height=0){
 point p=OBJ; float r=hypot(p[1],p[2]),a=atan2(p[2],p[1])/(2*M_PI); float f=fb(p*6);
 float tr=step(1.19,r); float g=max(line(fabs(p[0])-.16,.045),line(mod(a*44+fabs(p[0])*2.2,1)-.5,.11)*step(.16,fabs(p[0]))); Height=-.045*g*tr; Col=color(.014,.013,.013)*(.7+.8*f)*(1-.6*g*tr); Rough=.62+.25*f;
 float w=dn(.016,.022,fabs(r-1.02)); Col=mix(Col,color(.85,.30,.03),w*(1-tr)); Height+=.006*w+.004*line(mod(r*14,1)-.5,.3)*(1-tr);
 Col=mix(Col,color(.10,.08,.065),.35*smoothstep(.5,.8,f)*tr);}'''
def number(path, text='22'):
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new('L', (1024, 1024), 255); d = ImageDraw.Draw(im)
    f = ImageFont.truetype(NUMFONT, 700) if NUMFONT else ImageFont.load_default(700)
    d.text((512, 512), text, 0, font=f, anchor='mm'); im = im.convert('RGB'); im.save(path); return path
import glob
NUMFONT = next((f for f in glob.glob('/usr/share/fonts/**/*.ttf', recursive=True) if 'Bold' in f and 'Italic' in f or 'BoldOblique' in f), None)
def materials(A=(0, .17, .21), B=(.95, .20, .012), pic=None):
    pic = pic or number(HERE+'/num.png')
    return dict(paint=osl('Paint', PAINT, A=(*A, 1), B=(*B, 1), pic=pic), carbon=osl('Carbon', CARBON), steel=osl('Steel', STEEL), chrome=pbr('Chrome', (.86, .84, .80), 1, .07), gold=pbr('Brass', (.95, .55, .16), 1, .2),
                heat=osl('Heat', STEEL, heat=1.0, r=.2), rubber=osl('Rubber', RUBBER), black=pbr('Black', (.01, .01, .012), 0, .55), glass=pbr('Glass', (.02, .035, .045), 0, .03, alpha=.42),
                lens=pbr('Lens', (1, .9, .7), 0, .1, (1, .82, .55), 26), red=pbr('Tail', (.6, .01, .01), 0, .15, (1, .03, .015), 14), jet=pbr('Jet', (.1, .3, .6), 0, .5, (.35, .72, 1), 22), hot=pbr('Hot', (.1, .02, 0), 0, .6, (1, .25, .04), 9),
                leather=pbr('Leather', (.16, .045, .02), 0, .5), helmet=pbr('Helmet', (.9, .87, .8), .1, .15), visor=pbr('Visor', (.02, .02, .03), .9, .06), suit=pbr('Suit', (.75, .72, .66), 0, .8))
def build(M, h=.035, steer=0.0):
    """Gives an empty that carries the whole car."""
    before = set(bpy.data.objects); v, t = body(h)
    for o, s in (('BodyR', 1), ('BodyL', -1)):
        w = v*(s, 1, 1); keep = v[:, 0] > -h*1.01; f = t[keep[t].all(1)]; mesh(o, w, f[:, ::-1] if s < 0 else f, M['paint'])
    # under the car, and the splitter
    for s in (1, -1):
        box('Vane', (.05, 1.5, .5), (s*.45, -6.3, -1.45), M['carbon'], .01, (.18, 0, 0)); box('Vane', (.05, 1.5, .5), (s*1.1, -6.2, -1.45), M['carbon'], .01, (.18, 0, 0))
    box('Floor', (4.2, 13.2, .1), (0, -.1, -1.72), M['carbon'], .03); box('Splitter', (3.0, 1.3, .07), (0, 7.55, -1.64), M['carbon'], .03); box('Inside', (2.4, 3.4, .5), (0, -.6, -1.05), M['black'], 0)
    # the mouth: a chrome lip and bars
    ring = [(.66*math.copysign(abs(math.cos(a))**.83, math.cos(a)), 8.28-.5*abs(math.cos(a))**3, -.98+.33*math.copysign(abs(math.sin(a))**.83, math.sin(a))) for a in np.linspace(0, 2*math.pi, 40, endpoint=False)]
    tube('Lip', ring, .055, M['chrome'], closed=True)
    for z in (-1.13, -.98, -.83): tube('Bar', [(-.6, 7.55, z), (0, 7.8, z), (.6, 7.55, z)], .022, M['steel'])
    lathe('Badge', [(0, .13), (.05, .12), (.06, .001)], M['gold'], 24, (0, 7.72, -.98), 'y')
    # the glass over the driver, its frame, the driver
    n, k = 40, 20; vs, fs = [], []
    for j in range(k+1):
        e = math.pi/2*j/k
        for i in range(n):
            a = 2*math.pi*i/n; y = math.sin(a); vs.append((.84*math.cos(a)*math.cos(e)**.8, -.55+(1.78 if y > 0 else 1.72)*y*math.cos(e)**.75-.35*math.sin(e), .52-.1*y*(1 if y > 0 else -1.6)+.88*math.sin(e)))
    for j in range(k):
        for i in range(n): fs.append((j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i))
    mesh('Canopy', vs, fs, M['glass']); rim = vs[:n]; tube('Rim', rim, .05, M['chrome'], closed=True)
    arc = [vs[j*n+k0] for k0, js in ((38, range(0, k+1, 2)),) for j in js]; tube('Bow', arc, .025, M['steel']); tube('Bow', [(-x, y, z) for x, y, z in arc], .025, M['steel'])
    lathe('Head', [(-.36+.72*i/20, max(.36*math.sqrt(max(0, 1-(-1+i/10)**2)), .001)) for i in range(21)], M['helmet'], 32, (0, -.75, .62), 'z')
    b = lathe('Face', [(-.13+.26*i/8, .368-.01*abs(i-4)) for i in range(9)], M['visor'], 32, (0, -.72, .64), 'z')
    lathe('Chest', [(-.6, .52), (-.2, .56), (.05, .42), (.16, .2)], M['suit'], 32, (0, -.8, .1), 'z'); box('Seat', (.95, .3, 1.5), (0, -1.5, .05), M['leather'], .12, (-.15, 0, 0))
    tube('Hoop', [(.3*math.cos(a), .35+.1*math.sin(a), .28+.26*math.sin(a)) for a in np.linspace(0, 6.283, 16, endpoint=False)], .035, M['leather'], closed=True)
    # the jet: ring, petals, blades, a light deep inside
    lathe('Collar', [(-7.05, .80), (-7.3, .84), (-7.42, .80), (-7.42, .72), (-7.1, .70), (-5.7, .70)], M['chrome'], 72, (0, 0, -.05), 'y')
    for i in range(16):
        a = 2*math.pi*(i+.5)/16; w = math.pi/16*.94; vs = []
        for y, r, th in ((-7.3, .74, .05), (-7.8, .70, .045), (-8.35, .60, .03)):
            for rr in (r, r-th):
                for q in np.linspace(-w, w, 5): vs.append((rr*math.cos(a+q), y, rr*math.sin(a+q)))
        fs = []
        for s in range(2):
            for q in range(4): A, B = s*10+q, (s+1)*10+q; fs += [(A, A+1, B+1, B), (A+5, B+5, B+6, A+6)]
            fs += [(s*10, (s+1)*10, (s+1)*10+5, s*10+5), (s*10+4, s*10+9, (s+1)*10+9, (s+1)*10+4)]
        fs += [(20+q, 21+q, 26+q, 25+q) for q in range(4)]
        o = mesh('Petal', vs, fs, M['heat'], True, 40); o.location = (0, 0, -.05)
    for i in range(18):
        a = 2*math.pi*i/18; o = box('Blade', (.13, .3, .52), (.38*math.cos(a), -6.5, -.05+.38*math.sin(a)), M['steel'], .01); o.rotation_euler = Matrix.Rotation(-a+math.pi/2, 3, 'Y').to_euler(); o.rotation_euler.rotate_axis('Z', .7)
    lathe('Cone', [(-7.0, .001), (-6.85, .09), (-6.5, .16), (-6.2, .17)], M['steel'], 32, (0, 0, -.05), 'y'); lathe('Fire', [(-6.1, .001), (-6.1, .7)], M['jet'], 32, (0, 0, -.05), 'y'); lathe('Ember', [(-6.9, .69), (-7.0, .66), (-7.1, .69)], M['hot'], 48, (0, 0, -.05), 'y')
    for s in (1, -1):
        # side pipes, four to a side, out of the flank and along the sill
        for i in range(4):
            y = 1.15-.42*i; tube('Pipe', [(s*1.55, y+.5, -.62), (s*2.05, y+.45, -.62), (s*2.66, y+.25, -.8-.02*i), (s*2.88, y-.3, -1.02), (s*2.88, y-1.2, -1.06), (s*2.88, -2.35-.16*i, -1.04+.04*i)], .125, M['heat'] if 0 else M['chrome'])
        lathe('Muffle', [(-2.9, .23), (-2.8, .27), (-1.3, .27), (-1.2, .22)], M['steel'], 32, (s*2.88, .15, -1.04), 'y')
        # lamps under glass, tail lamps, mirrors, a filler cap, a hook, an aerial
        for j, (dx, r) in enumerate(((-.0, .2),)): lathe('Lamp', [(6.62, .001), (6.64, r*.5), (6.70, r)], M['lens'], 32, (s*2.66, 0, -.26), 'y'); lathe('Bezel', [(6.6, r+.06), (6.74, r+.06), (6.74, r), (6.6, r-.02)], M['chrome'], 32, (s*2.66, 0, -.26), 'y')
        lathe('TailLamp', [(-8.98, .001), (-8.96, .06), (-8.80, .115), (-8.6, .13)], M['red'], 24, (s*2.77, .0, .55), 'y'); lathe('TailRing', [(-8.62, .15), (-8.72, .15), (-8.72, .11)], M['chrome'], 24, (s*2.77, 0, .55), 'y')
        tube('Stalk', [(s*1.15, 1.0, .55), (s*1.35, 1.0, .8), (s*1.55, .95, .92)], .03, M['chrome']); lathe('Mirror', [(-.18, .001), (-.12, .12), (0, .17), (.02, .15), (.02, .001)][::-1], M['chrome'], 32, (s*1.62, .8, .95), 'y')
        for y in (1.75, 3.6): lathe('Latch', [(0, .11), (.05, .11), (.06, .08), (.06, .001)], M['steel'], 24, (s*1.05, y, .38 if y < 2 else .26), 'z')
    lathe('Cap', [(0, .2), (.09, .2), (.11, .15), (.11, .001)], M['gold'], 32, (.55, -2.95, .98), 'z')
    # four wheels: tyre, turned rim, blades like a turbine's, a spinner, the brake behind
    for s in (1, -1):
        for y in (AX, -AX):
            at = (s*TR, y, WZ); w = .46 if y > 0 else .54; g = []
            g.append(lathe('Tyre', [(-w*.8, .80), (-w, .92), (-w*1.02, 1.05), (-w*.9, 1.19), (-w*.72, 1.243), (0, 1.25), (w*.72, 1.243), (w*.9, 1.19), (w*1.02, 1.05), (w, .92), (w*.8, .80)], M['rubber'], 96, at, sharp=60))
            g.append(lathe('Rim', [(w*.7, .70), (w*.95, .84), (w*.9, .80), (w*.35, .72), (-w*.8, .72)], M['chrome'], 72, at))
            if s < 0: g[-1].scale.x = -1
            for i in range(12):
                a = 2*math.pi*i/12; vs = []
                for r, x, wd in ((.14, .62, .07), (.40, .70, .10), (.74, .52, .13)):
                    for e, q in ((0, -1), (0, 1), (-.09, 1), (-.09, -1)): b = a+q*wd/r*.5+.5*(r-.14); vs.append((s*(x*w*1.0+e+.05*q), r*math.cos(b), r*math.sin(b)))
                fs = [(k*4+i2, k*4+(i2+1) % 4, (k+1)*4+(i2+1) % 4, (k+1)*4+i2) for k in range(2) for i2 in range(4)]; q = mesh('Spoke', vs, fs, M['gold'], True, 35); q.location = at; g.append(q)
            q = lathe('Hub', [(w*.4, .17), (w*.75, .17), (w*.95, .12), (w*1.15, .05), (w*1.18, .001)], M['chrome'], 32, at); g.append(q); q.scale.x = s
            q = lathe('Disc', [(.05, .62), (.0, .62), (.0, .001)], M['steel'], 48, at); g.append(q); q = box('Caliper', (.2, .3, .5), (at[0]+s*.03, y+.5, WZ+.1), pbr('Cal', (.8, .1, .01), 0, .3), .05); g.append(q)
            if y > 0 and steer:
                R = Matrix.Translation(at)@Matrix.Rotation(steer, 4, 'Z')@Matrix.Translation(-Vector(at)); bpy.context.view_layer.update()
                for q in g: q.matrix_world = R@q.matrix_basis
            tube('Arm', [(s*1.0, y+.5, -.9), (s*TR, y+.1, -.8)], .06, M['steel']); tube('Arm', [(s*1.0, y-.5, -.9), (s*TR, y-.1, -.8)], .06, M['steel'])
    e = bpy.data.objects.new('Car', None); bpy.context.scene.collection.objects.link(e)
    for o in set(bpy.data.objects)-before-{e}: o.parent = e
    return e
