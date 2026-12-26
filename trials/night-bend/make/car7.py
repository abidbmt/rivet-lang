"""Stag, second shape: low and wide, a crescent front, creased covers pulled tight over big wheels, two side blades, one wide jet. Own shape, own colors."""
import car; from car import *
TR, WS, WZ = 3.30, 1.16, -.75
def body(h=.03):
    x, y, z = np.arange(-.12, 5.6, h), np.arange(-10.4, 9.6, h), np.arange(-2.1, 2.2, h)
    X, Y, Z = [a.astype('f4') for a in np.meshgrid(x, y, z, indexing='ij', sparse=True)]; c = lambda p: curve(y, p)[None, :, None].astype('f4')
    # the middle: a broad low deck, highest behind the driver, falling to a wide tail
    hw = c([(-8.4, 1.55), (-6, 1.75), (-2.4, 1.72), (.8, 1.55), (4, 1.30), (6.4, 1.02), (7.6, .62), (8.0, .2)]); top = c([(-8.4, .42), (-6, .50), (-3.2, .66), (-1.6, .56), (.8, .22), (4, -.22), (6.4, -.66), (8.0, -1.20)]); bot = c([(-8.4, -.62), (-5.5, -1.35), (-2, -1.66), (6, -1.66), (8.0, -1.46)])
    d = smax(loft(X, Z, hw, (top-bot)/2, (top+bot)/2, p=1.9), np.maximum(-8.4-Y, Y-8.0), .1)
    # front covers: a crease along the crown, points that curl in toward the middle
    xf = c([(-3, 2.2), (1, 2.85), (4.8, 3.34), (7.0, 3.12), (8.4, 2.55), (9.1, 2.05)]); fw = c([(-3, .06), (1, .62), (4.6, 1.04), (6.6, .86), (8.2, .48), (9.1, .06)]); ft = c([(-3, -.5), (1.2, .16), (3.9, .92), (5.0, .90), (7.2, .02), (9.1, -1.30)]); fb = c([(-3, -1.3), (4.8, -1.5), (9.1, -1.46)])
    f = np.maximum(loft(X, Z, fw, (ft-fb)/2, (ft+fb)/2, xf, 1.55), np.maximum(-3-Y, Y-9.1))
    # back covers: broad haunches that close low behind the wheel
    xr = c([(-8.8, 2.9), (-7, 3.25), (-4.8, 3.40), (-1.4, 2.75), (2.4, 2.1)]); rw = c([(-8.8, .10), (-7.6, .66), (-6.2, 1.06), (-4.6, 1.20), (-2.2, .86), (0, .42), (2.4, .05)]); rt = c([(-8.8, .30), (-7.6, .70), (-6.2, 1.04), (-4.9, 1.10), (-2.4, .56), (0, .02), (2.4, -.5)]); rb = c([(-8.8, .06), (-7.6, -.50), (-6.6, -1.0), (-4.8, -1.5), (2.4, -1.45)])
    g = np.maximum(loft(X, Z, rw, (rt-rb)/2, (rt+rb)/2, xr, 1.55), np.maximum(-8.8-Y, Y-2.4))
    d = smin(d, f, .55); d = smin(d, g, .8)
    # the sill, and a thin crescent that ties the two front points to the nose
    s_ = np.maximum(loft(X, Z, c([(-4, 2.5), (0, 2.85), (4, 2.6)]), .22, -1.48, 0, 4), np.abs(Y)-4.4); d = smin(d, s_, .3)
    ye = 7.35+.95*smooth(.4, 2.4, X); cr = np.maximum(np.maximum(np.abs(Z+1.42)-.05-.05*np.clip(ye-Y, 0, 2), np.abs(Y-ye+.75)-.75), X-2.5); d = smin(d, cr, .16)
    # side blades: out of the haunches, back and outward, tips turned up
    u = np.clip((X-2.9)/2.35, 0, 1); yl = -5.6-2.6*u**1.15; ch = 1.35*(1-u)+.62; zb = .55+.42*u; bl = np.maximum(np.maximum(np.abs(Z-zb-.05*(Y-yl))-.13*(1-.4*u), np.abs(Y-yl+ch)-ch), np.maximum(2.6-X, X-5.25)); d = smin(d, bl, .24)
    for wy in (AX, -AX): r = np.sqrt((Y-wy)**2+(Z-WZ)**2); d = smax(d, -np.maximum(r-1.57, 2.2-X), .05)
    ch = (((np.abs(Y+.2)/2.3)**2.2+(np.abs(Z+.62-.12*(Y+.2))/.36)**2.2)**(1/2.2)-1)*.36; d = smax(d, -np.maximum(ch, 1.55-X+.5*smooth(-2.6, 1.9, Y)), .10)
    d = smax(d, -np.maximum((((X/.82)**2+((Y+.35)/1.65)**2)**.5-1)*.8, -.5-Z), .06)
    jt = (((np.abs(X)/1.22)**2.6+(np.abs(Z+.10)/.36)**2.6)**(1/2.6)-1)*.36; d = smax(d, -np.maximum(jt, Y+6.4), .05)
    d = smax(d, -1.72-Z, .08)
    v, t, n, _ = marching_cubes(d, 0, spacing=(h, h, h)); v += (x[0], y[0], z[0]); from scipy.sparse import coo_matrix
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); A = coo_matrix((np.ones(len(e)*2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(len(v),)*2).tocsr(); A.data[:] = 1; deg = np.asarray(A.sum(1)); hold = (v[:, 0] < -.05)[:, None]
    for _ in range(7):
        for k in (.5, -.52): v = np.where(hold, v, v+k*(A@v/deg-v))
    return v, t[:, ::-1]
LACQ = LIB+'''
shader lacquer(point OBJ=0,color A=color(0,.20,.09),color B=color(.95,.36,.10),color C=color(.93,.86,.70),output color Col=0,output float Metal=0,output float Rough=.1,output float Height=0,output color Emit=0){
 point p=OBJ; float ax=fabs(p[0]),y=p[1],z=p[2]; float f=fb(p*2);
 // candy green that sinks into black toward the back
 float k=smoothstep(-6.6,3.2,y+.35*z); Col=mix(color(.002,.010,.007),A,pow(k,1.25))*(.92+.16*f); Metal=.55; Rough=.045+.03*f;
 // one copper line: from the nose, parted round the driver, to the jet
 float c0=.95*(1-smoothstep(.9,3.4,y))*smoothstep(-4.6,-2.2,y); float ln=line(ax-c0,.055+.035*(1-smoothstep(-8,-2,y)))*step(ax,1.4)*step(-1.3,z);
 Col=mix(Col,B,ln); Metal=mix(Metal,.9,ln); Rough=mix(Rough,.14,ln);
 float edge=-1.16+.10*sin((y+1.2)*.42); float low=dn(edge-.01,edge+.01,z)*step(1.6,ax); Col=mix(Col,color(.012,.012,.014),low);Metal*=1-low;Rough=mix(Rough,.35,low);
 // shut lines
 float s=1e3; s=min(s,fabs(y-3.5-.12*ax*ax)); s=min(s,fabs(y+3.4+.10*ax*ax)); s=min(s,fabs(y-7.0+.25*ax)); float g=line(s,.015)*(1-ln); Height=-.012*g; Col*=1-.9*g; Rough=mix(Rough,.6,g);
 // lamps lie in the skin: a slit along each front cover, a line behind each blade
 float q=ax-3.36+.20*(y-6.0); float in_=step(5.9,y)*step(y,7.9)*step(-.9,z); float lm=line(q,.05)*in_; float rim=line(q,.12)*step(5.8,y)*step(y,8.0)*step(-.95,z);
 Col=mix(Col,color(.01,.01,.012),rim); Emit=lm*color(.85,.92,1)*42;
 float uu=clamp((ax-2.9)/2.35,0,1); float te=-5.6-2.6*pow(uu,1.15)-2*(1.35*(1-uu)+.62); float tl=step(3.0,ax)*step(y,te+.05)*step(.2,z); Emit+=tl*color(1,.05,.02)*14; Emit+=line(z-edge-.05,.018)*step(2.3,ax)*step(-3,y)*step(y,3)*B*7;
 if((p[0]/.85)*(p[0]/.85)+((y+.35)/1.68)*((y+.35)/1.68)<1&&z<.36){Col=color(.02,.014,.01);Metal=0;Rough=.7;Emit=0;}
 if(ax<1.2&&y<-6.3&&y>-8.36&&fabs(z+.1)<.345){Col=color(.03,.025,.02);Metal=.8;Rough=.4;}}'''
def materials(A=(.0, .30, .10), B=(1., .34, .10), C=(.95, .88, .72)):
    M = car.materials(); M.update(paint=osl('Lacquer', LACQ, A=(*A, 1), B=(*B, 1), C=(*C, 1)), shield=pbr('Shield', (.05, .07, .06), 0, .02, alpha=.22), lamp=pbr('LampW', (1, 1, 1), 0, .2, (.85, .92, 1), 60), tyre=pbr('Tyre', (.013, .013, .014), 0, .5), smoke=pbr('Smoke', (.03, .03, .032), .8, .25), copper=pbr('Copper', (.95, .42, .20), 1, .12), skin=pbr('SkinF', (.42, .23, .15), 0, .5), jet=pbr('Jet', (.1, .3, .2), 0, .5, (1, .62, .22), 30))
    M['paint'].node_tree.nodes['Principled BSDF'].inputs['Coat Weight'].default_value = 1; M['paint'].node_tree.nodes['Principled BSDF'].inputs['Coat Roughness'].default_value = .02; return M
def build(M, h=.03, steer=0.):
    M["shield"] = pbr("Glass7", (.006, .010, .012), .3, .02, alpha=.86); M["ring"] = pbr("Ring", (.1, .05, .02), 0, .3, (1, .42, .10), 9)
    before = set(bpy.data.objects); v, t = body(h)
    for o, s in (('BodyR', 1), ('BodyL', -1)): f = t[(v[:, 0] > -h*1.01)[t].all(1)]; mesh(o, v*(s, 1, 1), f[:, ::-1] if s < 0 else f, M['paint'])
    box('Floor', (4.3, 12.5, .08), (0, -.2, -1.72), M['carbon'], .03); box('Inside', (1.4, 3.1, .2), (0, -.3, -.62), M['leather'], 0)
    # the driver: helmet, goggles, shoulders, arms on the wheel; a low curved shield in front
    lathe('Head', [(-.40+.80*i/24, max(.38*math.sqrt(max(0, 1-(-1+i/12)**2)), .001)) for i in range(25)], M['helmet'], 40, (0, -.95, .92), 'z'); lathe('Stripe', [(-.03, .402), (.03, .402)], M['copper'], 40, (0, -.95, .92), 'x'); g_ = box('Goggle', (.58, .22, .20), (0, -.64, .90), M['visor'], .08); lathe('Jaw', [(-.12, .2), (0, .27), (.14, .29)], M['skin'], 24, (0, -.84, .66), 'z')
    lathe('Chest', [(-.7, .54), (-.3, .60), (.05, .46), (.24, .18)], M['suit'], 32, (0, -1.0, .30), 'z'); box('Seat', (1.0, .3, 1.5), (0, -1.6, .15), M['leather'], .12, (-.2, 0, 0))
    for s in (1, -1): tube('Arm_', [(s*.5, -.95, .36), (s*.62, -.35, .1), (s*.30, .42, .16)], .13, M['suit']); lathe('Glove', [(-.13, .01), (0, .13), (.13, .01)], M['leather'], 16, (s*.29, .46, .18), 'x')
    tube('Wheel', [(.33*math.cos(a), .52+.08*math.sin(a), .16+.26*math.sin(a)) for a in np.linspace(0, 6.283, 20, endpoint=False)], .04, M['black'], closed=True)
    P = lambda a, k: (.86*math.sin(a)*math.cos(k), -.45+(2.3 if math.cos(a) > 0 else 3.6)*math.cos(a)*math.cos(k), .16+(1.04-.30*max(0,-math.cos(a))*math.cos(k))*math.sin(k)+(.24*max(0,-math.cos(a))*math.cos(k))); n, r_ = 64, 14
    mesh('Canopy', [P(2*math.pi*i/n, 1.45*j/r_) for j in range(r_+1) for i in range(n)], [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(r_) for i in range(n)], M['shield'], True, 60); tube('CanopyRim', [P(2*math.pi*i/n, 0) for i in range(n)], .035, M['copper'], closed=True)
    for o in bpy.data.objects:
        if o.name.split(".")[0] in ("Head", "Stripe", "Goggle", "Jaw", "Chest", "Arm_", "Glove", "Wheel", "Seat"): o.location.z -= .34
    # the jet: a copper bell, a dark throat, fire
    def ring(y, a, c, n=72): return [(a*math.copysign(abs(math.cos(q))**(2/2.6), math.cos(q)), y, -.10+c*math.copysign(abs(math.sin(q))**(2/2.6), math.sin(q))) for q in np.linspace(0, 2*math.pi, n, endpoint=False)]
    rs = [ring(*q) for q in ((-6.5, 1.17, .33), (-8.3, 1.18, .34), (-8.78, 1.08, .29), (-8.80, 1.14, .35), (-8.3, 1.30, .43), (-8.0, 1.30, .43))]; n = 72; mesh('Bell', [p for q in rs for p in q], [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(len(rs)-1) for i in range(n)], M['copper'], True, 40); mesh('Fire', ring(-7.0, 1.16, .33), [tuple(range(n))], M['jet'])
    for i in range(-2, 3): box('Vane', (.03, .9, .6), (i*.38, -8.2, -.10), M['smoke'], .01)
    for s in (1, -1):
        for y in (AX, -AX):
            at = (s*TR, y, WZ); w = .46 if y > 0 else .60; g = []
            g.append(lathe('Tyre', [(-w*.8, .90), (-w*1.0, .98), (-w*.98, 1.14), (-w*.82, 1.22), (0, 1.25), (w*.82, 1.22), (w*.98, 1.14), (w*1.0, .98), (w*.8, .90)], M['tyre'], 96, at, sharp=50)); g.append(lathe('Rim', [(w*.8, .91), (w*.98, .88), (w*.9, .82), (-w*.8, .80)], M['copper'], 96, at)); g.append(lathe('Dish', [(w*.74, .81), (w*.4, .6), (w*.44, .3), (w*.7, .14), (w*.8, .001)], M['smoke'], 96, at))
            g.append(lathe('Rim', [(w*.86, .80), (w*.90, .80), (w*.90, .75), (w*.86, .75)], M['ring'], 96, at)); g.append(lathe('Dish', [(w*.80, .76), (w*.92, .55), (w*.98, .26), (w*.98, .001)], M['smoke'], 96, at))
            for i in range(7):
                a = 2*math.pi*i/7; vs = []
                for r, x, wd in ((.10, .76, .05), (.42, .60, .10), (.81, .84, .05)):
                    for e, q in ((.03, -1), (.03, 1), (-.09, 1), (-.09, -1)): b = a+q*wd/r+.7*(r-.12); vs.append((x*w+e, r*math.cos(b), r*math.sin(b)))
                g.append(mesh('Blade', vs, [(j*4+i2, j*4+(i2+1) % 4, (j+1)*4+(i2+1) % 4, (j+1)*4+i2) for j in range(2) for i2 in range(4)], M['chrome'], True, 35)); g[-1].location = at
            for q in g: q.scale = (WS*s if q is not g[0] else WS, WS, WS)
            bpy.context.view_layer.update()
            if y > 0 and steer:
                for q in g: q.matrix_world = Matrix.Translation(at)@Matrix.Rotation(steer, 4, 'Z')@Matrix.Translation(-Vector(at))@q.matrix_world
    e = bpy.data.objects.new('Car', None); bpy.context.scene.collection.objects.link(e)
    for o in set(bpy.data.objects)-before-{e}: o.parent = e
    return e
