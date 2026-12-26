"""The night bend: our own round stadium, a ribbed road that winds up on itself, one car. Frames come out as EXR.
python3 scene4.py shot=a from=0 to=48 w=960 n=20 out=out/n4"""
import sys, time; sys.path.insert(0, '/home/user/look')
import bpy, math, random, numpy as np
from mathutils import Vector, Matrix
t0 = time.time(); arg = dict(a.split('=') for a in sys.argv[1:]); G = lambda k, d: type(d)(arg.get(k, d))
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
from car4 import *
sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.shading_system = True; cy.samples = G('n', 20); cy.use_denoising = True; cy.max_bounces = 4; cy.diffuse_bounces = 0; cy.glossy_bounces = 2; cy.transmission_bounces = 2; cy.transparent_max_bounces = 12; cy.sample_clamp_indirect = 6; cy.use_light_tree = True; sc.render.use_persistent_data = True
UP = np.array([0, 0, 1.]); nz = lambda v: v/np.linalg.norm(v, axis=-1, keepdims=True); sm = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
# ---- the road's line: round to the left, climbing, the second time round further in and above the first
TH = np.linspace(-2.2*math.pi, 3.4*math.pi, 5600); Rr = 430-105*sm(1.2*math.pi, 2.2*math.pi, TH)+16*np.sin(TH*1.5+.4); Zz = 26+165*sm(.25*math.pi, 2.6*math.pi, TH)+7*np.sin(TH*2.1)-40*sm(-.3*math.pi, -1.6*math.pi, TH)*0
PL = np.stack([Rr*np.cos(TH), Rr*np.sin(TH), Zz], 1); SL = np.r_[0, np.cumsum(np.linalg.norm(np.diff(PL, axis=0), axis=1))]; S0 = np.interp(0, TH, SL); SL = SL-S0
TL = nz(np.gradient(PL, SL, axis=0)); QL = nz(np.cross(TL, UP)); BK = math.radians(9); UL = np.cross(QL, TL); QL, UL = QL*math.cos(BK)+UL*math.sin(BK), UL*math.cos(BK)-QL*math.sin(BK); s_of = lambda th: float(np.interp(th*math.pi, TH, SL))
def at(s): s = np.atleast_1d(np.asarray(s, float)); g = lambda A: np.stack([np.interp(s, SL, A[:, k]) for k in range(3)], 1); return g(PL), nz(g(TL)), nz(g(UL))
def on(s, x=0., h=0.):
    """x across the road: to 18 it is flat, then the wall climbs on the outer side, a low lip on the inner."""
    p, t, u = at(s); q = np.cross(t, u); x = np.broadcast_to(np.asarray(x, float), (len(p),)); h = np.broadcast_to(np.asarray(h, float), (len(p),)); rad = np.where(x > 0, 44., 60.)
    a = np.maximum(np.abs(x)-18, 0)/rad; g = np.sign(x); X = np.where(np.abs(x) > 18, g*(18+rad*np.sin(a)), x); Y = rad*(1-np.cos(a)); n = u*np.cos(a)[:, None]-q*(g*np.sin(a))[:, None]; return p+q*X[:, None]+u*Y[:, None]+n*h[:, None], t, n, np.cross(t, n)
def grid(name, P, uv, mat, flip=False, sm_=True):
    a, b = P.shape[:2]; i = np.arange((a-1)*b).reshape(a-1, b)[:, :-1].ravel(); f = np.stack([i, i+1, i+b+1, i+b], 1); f = f[:, ::-1] if flip else f; o = mesh(name, P.reshape(-1, 3), f, mat, sm_)
    l = o.data.uv_layers.new(name='UVMap'); vi = np.empty(len(o.data.loops), int); o.data.loops.foreach_get('vertex_index', vi); l.data.foreach_set('uv', uv.reshape(-1, 2)[vi].astype('f4').ravel()); return o
SA, SB = s_of(-1.05), s_of(2.75)
def ribbon(name, pts, mat, step=5, flip=False, a=None, b=None):
    S = np.arange(a or SA, (b or SB)+.1, step); return grid(name, np.stack([on(S, x, h)[0] for x, h in pts], 1), np.stack(np.broadcast_arrays(np.array([x for x, h in pts], float)[None], S[:, None]), -1), mat, flip)
def ring(name, prof, mat, n=360, flip=False):
    """Turned about the middle of the stadium; uv is (studs round, studs along the profile)."""
    a = np.linspace(0, 2*math.pi, n+1); pr = np.array(prof, float); L = np.r_[0, np.cumsum(np.hypot(*np.diff(pr, axis=0).T))]; P = np.stack([pr[:, 0]*np.cos(a)[:, None], pr[:, 0]*np.sin(a)[:, None], np.broadcast_to(pr[:, 1], (n+1, len(pr)))], -1); return grid(name, P, np.stack(np.broadcast_arrays((a*pr[0, 0])[:, None], L[None]), -1), mat, flip)
AMB, CRI, BLU, VIO, MINT, ICE = (1, .40, .05), (1, .04, .05), (.03, .20, 1), (.30, .05, 1), (.05, 1, .55), (.75, .88, 1)
glow_ = {}
def glow(c, k): return glow_.setdefault((c, k), pbr('Glow%d' % len(glow_), (0, 0, 0), 0, .5, c, k))
# ---- sky: nearly black above, violet and a last red at the edge
W = bpy.data.worlds.new('w'); sc.world = W; W.use_nodes = True; nt = W.node_tree; sk = nt.nodes.new('ShaderNodeScript'); tx = bpy.data.texts.new('sky.osl'); tx.write(LIB+'''shader sky(output color Col=0){vector d=normalize(P);float e=d[2];float c1=fb(point(d[0]/(e+.25)*1.6,d[1]/(e+.25)*1.6,2));color c=mix(color(.42,.035,.16),color(.055,.018,.20),smoothstep(0,.28,e));c=mix(c,color(.004,.005,.030),smoothstep(.18,.75,e));c+=smoothstep(.45,.8,c1)*color(.10,.015,.07)*dn(.1,.7,e);float st=noise("cell",d*330);Col=c*step(-.02,e)+color(.8,.85,1)*step(.9988,st)*smoothstep(.2,.5,e)*.9;}'''); sk.script = tx; import cycles.osl as co; co.update_script_node(sk, print); nt.links.new(sk.outputs[0], nt.nodes['Background'].inputs[0]); nt.nodes['Background'].inputs[1].default_value = G('sky', .8)
# ---- the road
ROAD = LIB+'''
shader road(point UVW=0,output color Col=0,output float Metal=.3,output float Rough=.3,output float Height=0,output color Emit=0){
 float x=UVW[0],y=UVW[1]; float n=fb(point(x*.05,y*.02,1)),f=fb(point(x*.9,y*.25,9)); float plate=noise("cell",floor(x/14+.5),floor(y/42));
 // ribs run with the road, plates are screwed together every 42 studs
 float rib=mod(x,1.25)/1.25; float gap=line(rib-.5,.30); float j=line(mod(y,42)-21,.35); Height=-.16*gap-.12*j; Col=color(.030,.030,.040)*(.6+.5*plate)*(.75+.5*f)*(1-.85*gap)*(1-.8*j); Rough=.24+.16*plate+.18*f;
 float rub=0; for(int i=0;i<4;i++){float c=4+i*7+4*sin(y*.006+i*1.9);rub=max(rub,dn(.3,1.0,fabs(x-c)));rub=max(rub,dn(.3,1.0,fabs(x-c-4.4)));} rub*=smoothstep(.35,.6,f); Col*=1-.6*rub; Rough=mix(Rough,.6,rub*.7);
 // long feathers of light: they leave the flat, sweep up the wall and grow as they climb
 float P0=132; float uu=(x-6)/58; float bend=95*uu*uu+30*uu; float q=mod(y-bend,P0); color warm=mix(color(1,.42,.04),color(1,.03,.035),smoothstep(.25,.95,uu)); color cool=mix(color(.05,.45,1),color(.55,.04,1),smoothstep(.25,.95,uu)); if(mod(floor((y-bend)/P0),8)>3.5)warm=cool; float in_=smoothstep(0,.04,uu)*dn(.96,1,uu);
 for(int i=0;i<3;i++){float w=(9-2.2*i)*pow(max(uu,0),.75); float o=14+i*21; float b=dn(-.25,.25,fabs(q-o)-w*.5)*in_; Emit+=b*warm*(3.6-.7*i)*(1-.6*gap);}
 // edges, and small lamps set in the deck
 Emit+=(dn(.55,.75,fabs(x-69.5))*color(1,.36,.05)*4+dn(.5,.7,fabs(x+40.5))*color(1,.10,.05)*8);
 float lp=dn(.28,.36,fabs(x+19))+dn(.28,.36,fabs(x-1)); Emit+=lp*step(mod(y,22),3.2)*color(.85,.93,1)*9; float bl=step(68,x)*step(x,68.4); Col*=1-bl;}'''
road = osl('Road', ROAD); ribbon('Road', [(x, 0) for x in np.r_[np.linspace(-41, -18, 9), np.linspace(-10, 18, 6), np.linspace(21, 70, 22)]], road)
shell = osl('Shell', LIB+'''shader shell_(point UVW=0,output color Col=0,output float Metal=.6,output float Rough=.35,output float Height=0,output color Emit=0){float f=fb(point(UVW[0]*.1,UVW[1]*.05,3));float j=line(mod(UVW[1],42)-21,.6);Col=color(.05,.05,.062)*(.6+.8*f);Height=.4*j;}''')
S_ = np.arange(SA, SB, 5); ribbon('Belly', [(-41, 0), (-42.5, 1.5), (-43.5, -2), (-34, -9), (-10, -13), (18, -12), (50, -9), (70, -5), (72.5, -1), (72, 2), (70, 0)], shell, flip=True)
def rail(x, h, r, m, step=9): tube('Rail', [tuple(v) for v in on(np.arange(SA, SB, step), x, h)[0]], r, m, n=6, res=1)
rail(71.5, 2.6, .45, glow(AMB, 8)); rail(-42.5, 2.0, .3, glow(CRI, 7)); rail(20, -13.5, .5, glow(VIO, 9)); rail(-14, -14, .5, glow(VIO, 9))
for s in np.arange(SA+20, SB, 84):      # the frame below: ribs that hold the deck
    P = np.stack([on([s], x, h)[0][0] for x, h in ((-44, -1), (-30, -14), (0, -19), (36, -17), (62, -13), (74, -2))]); tube('RibB', [tuple(v) for v in P], 1.5, shell, n=8, res=3)
galv = pbr('Galv', (.10, .10, .12), .8, .4)
def beam(a, b, r, mat, n=8): a, b = Vector(a), Vector(b); d = b-a; o = lathe('Beam', [(0, r), (d.length, r)], mat, n, axis='z'); o.matrix_world = Matrix.Translation(a)@d.to_track_quat('Z', 'Y').to_matrix().to_4x4(); return o
for s in np.arange(SA+20, SB, 168):
    a = on([s], 10, -18)[0][0]
    if a[2] > 14: b = np.array([a[0]*.97, a[1]*.97, -45]); beam(a, b, 2.6, galv, 10); beam(a+(0, 0, -2), b+np.array([-a[1], a[0], 0])*.06, 1.3, galv)
# ---- stands all round, three tiers, people drawn one by one, signs along each front
CROWD = LIB+'''
shader crowd(point UVW=0,float T=0,float seed=0,output color Col=0,output float Metal=0,output float Rough=.9,output color Emit=0){
 float x=UVW[0],vv=UVW[1]; float row=floor(vv/3.7),fv=mod(vv/3.7,1); float o=noise("cell",row,seed)*2.3; float c=floor((x+o)/2.3),fx=mod((x+o)/2.3,1); float a=noise("cell",point(c,row,seed)),b=noise("cell",point(c,row,seed+9)),d=noise("cell",point(c,row,seed+17));
 float bob=.09*sin(T*(7+5*b)+a*40); float cx=fx-.5-(a-.5)*.25, cy=fv-bob; float head=dn(.15,.19,hypot(cx*1.0,(cy-.70)*1.6)); float body=dn(.32,.38,fabs(cx)+.35*max(cy-.38,0))*dn(.52,.58,cy)*step(.0,cy); float arm=(b>.72)?dn(.05,.09,fabs(fabs(cx)-.30-.05*sin(T*9+d*30)))*step(.35,cy)*dn(.92,.97,cy):0;
 color sh=(a<.18)?color(.85,.08,.05):(a<.34)?color(.95,.75,.55):(a<.46)?color(.9,.45,.05):(a<.58)?color(.1,.3,.9):(a<.70)?color(.7,.65,.8):(a<.82)?color(.08,.08,.12):color(.6,.08,.35); color sk=mix(color(.80,.45,.28),color(.30,.14,.08),d);
 color k=color(.012,.01,.02); k=mix(k,sh*.75,body); k=mix(k,sk,max(head,arm)); float empty=step(.95,d); k=mix(k,color(.02,.02,.03),empty);
 float ais=mod(x,96); float walk=step(ais,5); k=mix(k,color(.03,.03,.04),walk); 
 // colored light lies over them in patches
 float w1=noise("perlin",point(x*.0065,vv*.006,seed*3)),w2=noise("perlin",point(x*.0065,vv*.006,seed*3+40)); color wash=mix(color(.05,.09,.85),color(.62,.04,.50),smoothstep(-.25,.25,w1)); wash=mix(wash,color(1.0,.32,.06),smoothstep(.12,.38,w2)); float lit=.62+.38*smoothstep(-.35,.45,noise("perlin",point(x*.008,vv*.01,seed+5)));
 Emit=k*mix(color(.55,.42,.38),wash*1.5,.42)*lit*lit*2.1+walk*step(fv,.12)*step(1.5,ais)*step(ais,3.5)*color(1,.7,.35)*1.3;
 float fl=noise("cell",point(c*1.7,row*3.1,floor(T*9)+seed*5)); Emit+=step(.9988,fl)*head*color(.8,.9,1)*60; Col=k*.15;}'''
SIGNS = [('SALTWIND', (6, 40, 190), (230, 245, 255)), ('QUILLON', (235, 40, 20), (255, 235, 190)), ('heron ion', (250, 165, 10), (60, 5, 30)), ('EMBERLY', (110, 10, 130), (255, 170, 60)), ('PIKELET', (0, 130, 95), (240, 255, 210)), ('STAG 22', (15, 15, 20), (255, 120, 20)), ('Tamsin & Oake', (245, 225, 200), (190, 15, 40)), ('LUMARK', (225, 20, 95), (255, 245, 250))]
def signs(path):
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new('RGB', (8192, 256)); d = ImageDraw.Draw(im); F_ = [f for f in glob.glob('/usr/share/fonts/**/*', recursive=True) if any(k in f for k in ('Caladea-BoldItalic', 'LiberationSans-BoldItalic', 'Carlito-BoldItalic', 'DejaVuSerif-Bold.', 'DejaVuSans-BoldOblique', 'LiberationSerif-BoldItalic'))]
    for i, (t, bg, fg) in enumerate(SIGNS):
        x = i*1024; d.rectangle((x, 0, x+1023, 255), fill=(0, 0, 0)); d.rounded_rectangle((x+14, 12, x+1010, 244), 40 if i % 2 else 8, fill=bg); f = ImageFont.truetype(sorted(F_)[i % len(F_)], 170); f = ImageFont.truetype(sorted(F_)[i % len(F_)], int(170*min(1, 840/d.textlength(t, f)))); d.text((x+512, 128), t, fg, font=f, anchor='mm')
        if i % 3 == 0: [d.ellipse((x+30+k*48, 20, x+42+k*48, 32), fill=fg) for k in range(21)]; [d.ellipse((x+30+k*48, 224, x+42+k*48, 236), fill=fg) for k in range(21)]
    im.save(path)
signs('/home/user/look/signs4.png')
SIGN = LIB+'''shader sign(point UVW=0,string pic="",float len=46,float h=12,float shift=0,float k=2.6,output color Col=color(.01),output float Rough=.2,output color Emit=0){float a=-UVW[0]/len+shift,b=UVW[1]/h; float i=floor(a); float id=mod(i*3+floor(i/8)*5,8); color c=texture(pic,(id+mod(a,1))/8,clamp(b,.01,.99)); Emit=pow(c,1.6)*k*(.55+.9*noise("cell",i,shift));}'''
crowds = []
for i, (r, z) in enumerate(((506, 66), (556, 150), (610, 236))):
    m = osl('Crowd%d' % i, CROWD, seed=float(i+1)); crowds.append(m); ring('Tier', [(r+3, z+13), (r+92, z+78)], m, flip=True); ring('Front', [(r, z), (r, z+12)], osl('Sign%d' % i, SIGN, pic='/home/user/look/signs4.png', shift=i*3.0, k=G('sign', 2.4)), flip=True)
    ring('Under', [(r+110, z-4), (r+4, z-5), (r, z)], shell, flip=True); ring('Cap', [(r, z+12), (r+3, z+13)], shell, flip=True); ring('Back', [(r+92, z+78), (r+98, z+110)], shell, flip=True)
    a = np.linspace(0, 2*math.pi, 180, endpoint=False); tube('Lip', [((r-.8)*math.cos(b), (r-.8)*math.sin(b), z+13) for b in a], .35, glow((AMB, ICE, AMB)[i], 7), n=5, closed=True, res=2)
    for b in np.arange(0, 2*math.pi, math.pi/28): c_, s__ = math.cos(b), math.sin(b); beam(((r+16)*c_, (r+16)*s__, z-8), ((r+16)*c_, (r+16)*s__, z-96 if i else -45), 1.0, galv, 6)
    if i < 2:
        for b in np.arange(.05, 2*math.pi, math.pi/14): lathe('Down', [(0, .001), (0, 2.0)], glow((1, .55, .2), 14), 10, ((r+60)*math.cos(b), (r+60)*math.sin(b), z+91), 'z')
ring('Wall0', [(500, -45), (505, 62)], shell, flip=True); ring('Roof', [(690, 352), (645, 374), (640, 371), (702, 340)], shell, flip=True)
FLOOR = LIB+'''shader floor_(point UVW=0,output color Col=color(.012,.012,.018),output float Rough=.35,output color Emit=0){float x=UVW[0],y=UVW[1];float n=noise("cell",floor(x/9),floor(y/14));Emit=step(.93,n)*step(.3,mod(x/9,1))*step(.4,mod(y/14,1))*mix(color(1,.45,.1),color(.2,.4,1),step(.965,n))*1.6;}'''
gr = np.stack(np.meshgrid(np.linspace(-720, 720, 9), np.linspace(-720, 720, 9), indexing='ij'), -1); grid('Floor', np.concatenate([gr, np.full((9, 9, 1), -45.)], -1), gr, osl('Floor', FLOOR))
# ---- big lights on the roof's edge: they shine in pools, not everywhere
BANK = '''shader bank(point UVW=0,color L=1,output color Col=color(.02),output color Emit=0){float a=mod(UVW[0],1)-.5,b=mod(UVW[1],1)-.5;Emit=(1-smoothstep(.34,.42,hypot(a,b)))*L*55;}'''
bk = [osl('Bank%d' % i, BANK, L=(*c, 1)) for i, c in enumerate(((1, .86, .66), (.80, .88, 1)))]
def lamp(kind, a, to, power, col, size=1., cone=60, blend=.6):
    l = bpy.data.lights.new('L', kind); l.energy = power; l.color = col; l.shadow_soft_size = size
    if kind == 'SPOT': l.spot_size = math.radians(cone); l.spot_blend = blend
    o = bpy.data.objects.new('L', l); sc.collection.objects.link(o); o.location = Vector(a)
    if to is not None: o.rotation_euler = (Vector(to)-Vector(a)).to_track_quat('-Z', 'Y').to_euler()
    return o
for i in range(12):
    b = 2*math.pi*(i+.35)/12; c = np.array([648*math.cos(b), 648*math.sin(b), 392]); d = nz(np.array([-c[0], -c[1], -330.])); q = nz(np.cross(d, UP)); u = np.cross(q, d); P = np.stack([np.stack([c+q*x+u*y for y in (-11, 11)]) for x in (-32, 32)]); grid('Bank', P, np.array([[(0, 0), (0, 3)], [(9, 0), (9, 3)]], float), bk[i % 2], flip=False)
    for x in (-24, 24): beam(c+q*x-d*3-u*11, c+q*x-d*3-UP*36, .9, galv, 6)
    b2 = b+.42; to = (440*math.cos(b2), 440*math.sin(b2), 40); lamp('SPOT', c-UP*4, to, G('flood', 1.5e7), ((1, .80, .56), (.62, .74, 1))[i % 2], 6, 13, .8)
for i in range(10): b = 2*math.pi*i/10; lamp('POINT', (497*math.cos(b), 497*math.sin(b), 58), None, 5e4, (AMB, CRI, VIO)[i % 3], 3)
# ---- lit shapes in the middle: a comet, a sun, a whirl, a stack of rings. Our own, no words on them
def neon(P, c, k=16, r=.9, closed=False): tube('Neon', [tuple(v) for v in P], r, glow(c, k), n=6, closed=closed, res=4)
def frame(b, r, z): c = np.array([r*math.cos(b), r*math.sin(b), z]); o = nz(np.array([c[0], c[1], 0.])); q = np.cross(UP, o); return lambda x, y: c+q*x+UP*y
for i, b in enumerate(np.arange(0, 2*math.pi, 2*math.pi/8)):
    f = frame(b+.2, 215 if i % 2 else 235, 92+30*(i % 3)); beam(f(0, -20), f(0, -140), 1.6, galv, 8); k = i % 4
    if k == 0:
        for j, c in enumerate((AMB, CRI, (1, .75, .3), CRI, AMB)): e = (j-2)*6.; neon([f(-8-70*u-abs(e)*.8, e*(1-.75*u)+26*u*u) for u in np.linspace(0, 1, 9)], c, 14)
        neon([f(6+13*math.cos(a), 13*math.sin(a)) for a in np.linspace(0, 6.283, 20, endpoint=False)], (1, .85, .5), 20, 1.2, True); neon([f(6+7*math.cos(a), 7*math.sin(a)) for a in np.linspace(0, 6.283, 14, endpoint=False)], (1, .85, .5), 20, 1.0, True)
    if k == 1:
        for j in range(16): a = j*math.pi/8; l = 40 if j % 2 else 28; neon([f(17*math.cos(a), 17*math.sin(a)), f(l*.8*math.cos(a), l*.8*math.sin(a)), f(l*math.cos(a), l*math.sin(a))], AMB if j % 2 else CRI, 15)
        neon([f(12*math.cos(a), 12*math.sin(a)) for a in np.linspace(0, 6.283, 20, endpoint=False)], (1, .8, .3), 20, 1.3, True)
    if k == 2: [neon([f((4+11*u)*math.cos(u*4+w), (4+11*u)*math.sin(u*4+w)) for u in np.linspace(0, 2.6, 30)], c, 14) for w, c in ((0, BLU), (2.09, VIO), (4.19, (.9, .1, .7)))]
    if k == 3: [neon([f(26*math.cos(a)*(1-.10*j), -34+j*15+5*math.sin(a)) for a in np.linspace(0, 6.283, 22, endpoint=False)], (CRI, AMB, (1, .8, .3), AMB, CRI)[j], 15, .9, True) for j in range(5)]
print('place', round(time.time()-t0, 1), flush=True)
# ---- the car
K = .75; M = materials(); CAR = arg.get('car', 'stag')
if CAR == 'stag6': import car6; hero = car6.build(car6.materials(), G('h', .035)); JETS = [(0, -8.7, -.06, .58)]
elif CAR == 'stag7': import car7; hero = car7.build(car7.materials(), G('h', .035)); JETS = [(-.62, -8.5, -.10, .33), (0, -8.5, -.10, .36), (.62, -8.5, -.10, .33)]
elif CAR == 'stag8': import car8; hero = car8.build(car8.materials(), G('h', .035)); JETS = [(-.62, -8.5, -.10, .33), (0, -8.5, -.10, .36), (.62, -8.5, -.10, .33)]
elif CAR == 'stag9': import car9; hero = car9.build(car9.materials(), G('h', .035)); JETS = [(-.49, -8.5, .32, .33), (0, -8.5, .32, .36), (.49, -8.5, .32, .33)]
elif CAR == 'stag': hero = build(M, G('h', .035)); JETS = [(0, -8.7, -.06, .58)]
else:
    import cars5; hero = cars5.build(CAR, G('h', .035)); J = list(hero['jets']); JETS = [(J[i], J[i+1]-.75, J[i+2], J[i+3]*.85) for i in range(0, len(J), 4)]
fl = pbr('Flame', (0, 0, 0)); nt = fl.node_tree
fl = osl('Flame', '''shader flame(point UVW=0,output color Emit=0,output float Alpha=0){float k=UVW[1]/9; float e=pow(fabs(dot(normalize(I),N)),1.4); Alpha=e*pow(max(1-k,0),1.4)*.75; Emit=mix(color(1,.85,.6)*9,color(1,.22,.03)*5,smoothstep(0,.35,k))*(.8+.2*sin(k*40));}''')
for jx, jy, jz, jr in JETS:
    L_f = 9 if len(JETS) == 1 else 7; o = lathe('Fl', [(-L_f*u, max(jr*(1-u)**.6*(1+.5*u), .004)) for u in np.linspace(0, 1, 12)], fl, 32, (jx, jy, jz), 'y'); l = o.data.uv_layers.new(name='UVMap'); co_ = np.array([v.co[1] for v in o.data.vertices]); vi = np.empty(len(o.data.loops), int); o.data.loops.foreach_get('vertex_index', vi); l.data.foreach_set('uv', np.stack([vi*0., -co_[vi]*9/L_f], 1).astype('f4').ravel()); o.parent = hero
def rider(kind, a, to, power, col, size, cone=60): o = lamp(kind, a, to, power, col, size, cone); o.parent = hero; return o
for s in (1, -1): rider('SPOT', (s*2.93, 7.4, -.1), (s*3.4, 40, -5.5), 3.2e4, (.82, .91, 1), .25, 34)
rider('POINT', (0, -12.5, .2), None, 1.6e3, (1, .45, .12), .8); rider('AREA', (-9, 3, 11), (0, 0, 0), G('key', 2600.), (1, .72, .45), 1).data.size = 7; rider('AREA', (10, -7, 8), (0, 0, 0), G('rim', 3600.), (.35, .45, 1), 1).data.size = 6
rs = random.Random(3); sparks = []
for k in range(4):
    g = []
    for i in range(30):
        x0 = rs.choice((-1, 1))*rs.uniform(1.6, 2.4); y0 = -6.4; vx, vz, l = x0*rs.uniform(-.1, .9), rs.uniform(.05, .55), rs.uniform(3, 17); st = rs.uniform(0, .6); g.append(tube('Spark', [(x0+vx*u*l*.5, y0-u*l*1.6, -2.05+vz*l*u-.35*l*u*u*vz*1.6) for u in np.linspace(st, 1, 5)], rs.uniform(.008, .022), glow((1, .50, .14), 22), n=4, res=2)); g[-1].parent = hero
    sparks.append(g)
wheels = [c for c in hero.children if c.name.split('.')[0] in ('Tyre', 'Rim', 'Dish', 'Blade')]
shot = arg.get('shot', 'a'); V = 595/24.; START = s_of(G('start', -.35)); cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.clip_end = 5000; cam.data.sensor_width = 36
def line_x(s): return 30+9*math.sin(s/310+.6)
def pose(f):
    s = START+V*f; x = line_x(s); c, T_, N_, Q_ = [a[0] for a in on([s], x)]; yaw = math.radians({'g': 30, 'e': 16}.get(shot, 9)+5*math.sin(f*.11)); T_, Q_ = T_*math.cos(yaw)-Q_*math.sin(yaw), Q_*math.cos(yaw)+T_*math.sin(yaw); 
    if shot == 'e': v_ = (f-101)/19.; pt = math.radians(1.5-7.5*v_) if abs(v_) < 1 else 0.; T_, N_ = T_*math.cos(pt)+N_*math.sin(pt), N_*math.cos(pt)-T_*math.sin(pt); c = c+N_*5.*max(0., 1-v_*v_)
    return s, x, c+N_*2.2*K, T_, N_, Q_
def look(f, shot):
    s, x, c, T_, N_, Q_ = pose(f); u = f-F0
    if shot == 'a': p, t, n, q = [a[0] for a in on([s-21+.5*math.sin(u*.05)], x-3, 6.2)]; to = on([s+34], x+2, 6.5)[0][0]; return p, to, nz(UP*.6+n*.4), 74
    if shot == 'b': p, t, n, q = [a[0] for a in on([s+13.5-.10*u], x-11.5+.05*u, 1.5)]; return p, c+N_*1.3-T_*1.5+Q_*1.5, nz(UP*.6+n*.4), 62
    if shot == 'g': p, t, n, q = [a[0] for a in on([s-15], x-13, 3.0)]; return p, c+N_*1.2+T_*4+Q_*2, nz(UP*.5+n*.5), 66
    if shot == 'e': p, t, n, q = [a[0] for a in on([s+15], x-12, 7.5)]; return p, c-N_*.4, nz(UP*.7+n*.3), 60
    if shot == 'c': p, t, n, q = [a[0] for a in on([START+V*(F0+(F1-F0)*.55)], -22, 3.2)]; return p, c+N_*3+T_*2, UP, 30
    if shot == 'd': m_ = START+V*(F0+(F1-F0)*.5); e = on([m_], 0)[0][0]; o = nz(np.array([e[0], e[1], 0.])); p = -o*(215-u*1.1)+UP*170+np.cross(UP, o)*(95-u*.7); return p, e*.92+UP*34, UP, 62
F0, F1 = G('from', 0), G('to', 1); step = G('step', 1); W_ = G('w', 960); sc.render.resolution_x, sc.render.resolution_y = W_, W_*9//16; sc.render.fps = 24
hero.rotation_mode = cam.rotation_mode = 'QUATERNION'; pq = [None, None]; bpy.context.preferences.edit.keyframe_new_interpolation_type = 'LINEAR'; w0 = [w.rotation_euler.x for w in wheels]
def key(o, i, m, f):
    l, q, s = m.decompose()
    if pq[i] is not None and pq[i].dot(q) < 0: q.negate()
    pq[i] = q; o.location = l; o.rotation_quaternion = q; o.keyframe_insert('location', frame=f); o.keyframe_insert('rotation_quaternion', frame=f)
for f in range(F0-1, F1+2):
    s, x, c, T_, N_, Q_ = pose(f); m = Matrix((Q_, T_, N_)).transposed().to_4x4(); m.translation = c; hero.scale = (K,)*3; key(hero, 0, m, f)
    p, to, up, fov = look(f, shot); z = nz(p-to); xx = nz(np.cross(up, z)); m = Matrix((xx, np.cross(z, xx), z)).transposed().to_4x4(); m.translation = p; key(cam, 1, m, f); cam.data.angle = math.radians(fov)
    for w, r in zip(wheels, w0): w.rotation_euler.x = r-f*.75; w.keyframe_insert('rotation_euler', index=0, frame=f)
sc.render.use_motion_blur = arg.get('blur', '1') == '1'; sc.render.motion_blur_shutter = G('shutter', .5); sc.render.image_settings.file_format = 'OPEN_EXR'; sc.render.image_settings.color_depth = '16'; sc.render.image_settings.exr_codec = 'ZIP'; sc.view_settings.view_transform = 'Raw'
print('ready', round(time.time()-t0, 1), flush=True)
for f in range(F0, F1, step):
    sc.frame_set(f)
    for k, g in enumerate(sparks):
        for o in g: o.hide_render = not (k == f % 4 and (shot == 'g' or shot == 'e' and abs(f-101) > 15 or shot == 'b' and 14 < f-F0 < 34 or shot == 'a' and 26 < f-F0 < 40))
    for m in crowds: next(n for n in m.node_tree.nodes if n.type == 'SCRIPT').inputs['T'].default_value = f/24
    sc.render.filepath = f"{arg.get('out', '/home/user/look/out/n4')}-{shot}{f:04d}.exr"; t1 = time.time(); bpy.ops.render.render(write_still=True); print('done', shot, f, round(time.time()-t1, 1), flush=True)
