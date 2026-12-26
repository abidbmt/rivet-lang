"""Our racing car for the night track: long hull, blades over the wheels, open cockpit, one tall fin. Own shape, own colors."""
import car; from car import *
def body(h=.03):
    x, y, z = np.arange(-.12, 4.3, h), np.arange(-10.6, 10.6, h), np.arange(-2.1, 2.9, h)
    X, Y, Z = [a.astype('f4') for a in np.meshgrid(x, y, z, indexing='ij', sparse=True)]; c = lambda p: curve(y, p)[None, :, None].astype('f4')
    hw = c([(-8.0, .84), (-5.5, 1.15), (-2.4, 1.42), (.6, 1.36), (4, 1.02), (7.4, .62), (9.4, .30), (10.3, .05)]); top = c([(-8.0, .66), (-5, 1.0), (-2.6, 1.02), (.6, .50), (4, .08), (7.4, -.46), (9.4, -.92), (10.3, -1.16)]); bot = c([(-8, -.80), (-5, -1.35), (-2, -1.6), (5, -1.62), (8, -1.5), (10.3, -1.24)])
    d = smax(loft(X, Z, hw, (top-bot)/2, (top+bot)/2, p=2.2), np.maximum(-8.0-Y, Y-10.3), .1)
    # front covers: they start behind the door, rise over the wheel and run out into a long low point
    xf = c([(-2.6, 1.7), (1, 2.5), (4.8, 2.98), (7.2, 2.92), (9.3, 2.55)]); fw = c([(-2.6, .06), (1.0, .42), (4.6, .74), (7, .48), (9.3, .05)]); ft = c([(-2.6, -.6), (1.4, .16), (4.2, .62), (5.6, .52), (7.4, -.28), (9.3, -1.2)]); fb = c([(-2.6, -1.3), (4.8, -1.52), (9.3, -1.36)])
    f = np.maximum(loft(X, Z, fw, (ft-fb)/2, (ft+fb)/2, xf, 2.05), np.maximum(-2.6-Y, Y-9.3))
    # back covers: broad over the wheel, drawn out behind it, low
    xr = c([(-10.3, 3.35), (-8, 3.18), (-4.8, 2.98), (-1.4, 2.4), (2.0, 1.9)]); rw = c([(-10.3, .04), (-8.4, .34), (-6.4, .74), (-4.6, .94), (-2.4, .72), (0, .36), (2.0, .05)]); rt = c([(-10.3, .92), (-8.6, .98), (-6.6, 1.06), (-4.6, .98), (-2.4, .55), (0, -.05), (2.0, -.5)]); rb = c([(-10.3, .84), (-8.4, .30), (-6.8, -.80), (-4.8, -1.5), (2.0, -1.45)])
    g = np.maximum(loft(X, Z, rw, (rt-rb)/2, (rt+rb)/2, xr, 2.1), np.maximum(-10.3-Y, Y-2.0))
    d = smin(d, f, .5); d = smin(d, g, .75); s_ = np.maximum(loft(X, Z, c([(-4, 2.2), (0, 2.42), (4, 2.3)]), .2, -1.5, 0, 4), np.abs(Y)-4.4); d = smin(d, s_, .3)
    # the head rest runs into one tall fin
    fin = np.maximum(np.maximum(X-c([(-9.0, .05), (-6, .12), (-3.2, .30), (-1.9, .34)]), Z-c([(-9.0, 2.55), (-8.2, 2.45), (-6.4, 1.92), (-3.4, 1.42), (-1.9, 1.2)])), np.maximum(-8.9-Y+(2.5-Z)*.55*0+np.maximum(0, 1.6-Z)*.9, np.maximum(Y+1.9, .2-Z))); d = smin(d, fin, .3)
    for wy in (AX, -AX): r = np.sqrt((Y-wy)**2+(Z-WZ)**2); d = smax(d, -np.maximum(r-1.40, 2.15-X), .05)
    ch = (((np.abs(Y+.5)/2.0)**2.4+(np.abs(Z+.72-.10*(Y+.5))/.40)**2.4)**(1/2.4)-1)*.4; d = smax(d, -np.maximum(ch, 1.2-X+.3*smooth(-2.6, 1.6, Y)), .12)
    # cockpit, open; the jet; lamp slots in the front covers
    d = smax(d, -np.maximum((((X/.80)**2+((Y+.35)/1.65)**2)**.5-1)*.8, -.5-Z), .06); d = smax(d, -np.maximum(np.sqrt(X**2+(Z+.06)**2)-.66, Y+6.2), .05)
    lm = ((((X-2.93)/.30)**2+((Z+.02+.42*(Y-6.6))/.17)**2)**.5-1)*.17; d = smax(d, -np.maximum(lm, 6.3-Y), .03); d = smax(d, -1.72-Z, .08)
    v, t, n, _ = marching_cubes(d, 0, spacing=(h, h, h)); v += (x[0], y[0], z[0]); from scipy.sparse import coo_matrix
    e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); A = coo_matrix((np.ones(len(e)*2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(len(v),)*2).tocsr(); A.data[:] = 1; deg = np.asarray(A.sum(1)); hold = (v[:, 0] < -.05)[:, None]
    for _ in range(8):
        for k in (.5, -.52): v = np.where(hold, v, v+k*(A@v/deg-v))
    return v, t[:, ::-1]
LACQ = LIB+'''
shader lacquer(point OBJ=0,color A=color(0,.20,.09),color B=color(.95,.36,.10),color C=color(.93,.86,.70),output color Col=0,output float Metal=0,output float Rough=.1,output float Height=0){
 point p=OBJ; float ax=fabs(p[0]),y=p[1],z=p[2]; float f=fb(p*2);
 Col=A*(.85+.3*f); 
 // one mark: a copper blade that opens from the nose, splits round the driver and closes on the fin
 float w=.05+.052*(10.2-y)*dn(-1,10,y)*1.25; w=(y<1.8)?mix(.0,w,smoothstep(-9.5,2.2,y))+.0:w; float in_=(y>-2.4&&y<4.8)?.30*w*smoothstep(4.8,2.2,y)*0:0; float hull=step(ax,1.55)*step(-1.2,z);
 float m=dn(-.012,.012,ax-w)*hull; float e=line(ax-w-.07,.045)*hull*step(-8,y);
 float c0=2.95-.05*(y-5)*(y-5)*step(5,y)-.03*(y-5)*(y-5)*step(y,5); float t2=dn(-.012,.012,fabs(z-(.12*(y+5.5)-.32))-.10-.014*(y+9)); t2*=step(2.2,ax)*step(y,1.2)*step(-9.6,y);
 m=max(m,t2); Col=mix(Col,B*(.85+.3*f),m); Col=mix(Col,C,e*(1-m)); Metal=.45*(1-e)+.35*m; Rough=.09+.05*f;
 float low=dn(-1.38,-1.36,z); Col=mix(Col,color(.012,.012,.014),low);Metal*=1-low;Rough=mix(Rough,.35,low);
 float s=1e3; s=min(s,fabs(y-3.4-.12*ax*ax)); s=min(s,fabs(y+3.3+.10*ax*ax)); s=min(s,fabs(y-7.6+.2*ax)); float g=line(s,.016); Height=-.012*g; Col*=1-.9*g; Rough=mix(Rough,.6,g);
 if((p[0]/.83)*(p[0]/.83)+((y+.35)/1.68)*((y+.35)/1.68)<1&&z<.42){Col=color(.02,.014,.01);Metal=0;Rough=.7;}}'''
def materials(A=(.0, .15, .062), B=(.95, .30, .07), C=(.93, .86, .70)):
    M = car.materials(); M.update(paint=osl('Lacquer', LACQ, A=(*A, 1), B=(*B, 1), C=(*C, 1)), shield=pbr('Shield', (.05, .07, .06), 0, .02, alpha=.22), lamp=pbr('LampW', (1, 1, 1), 0, .2, (.85, .92, 1), 60), tyre=pbr('Tyre', (.013, .013, .014), 0, .5), smoke=pbr('Smoke', (.03, .03, .032), .8, .25), copper=pbr('Copper', (.95, .42, .20), 1, .12), skin=pbr('SkinF', (.42, .23, .15), 0, .5), jet=pbr('Jet', (.1, .3, .2), 0, .5, (1, .62, .22), 30))
    M['paint'].node_tree.nodes['Principled BSDF'].inputs['Coat Weight'].default_value = 1; M['paint'].node_tree.nodes['Principled BSDF'].inputs['Coat Roughness'].default_value = .02; return M
def build(M, h=.03, steer=0.):
    before = set(bpy.data.objects); v, t = body(h)
    for o, s in (('BodyR', 1), ('BodyL', -1)): f = t[(v[:, 0] > -h*1.01)[t].all(1)]; mesh(o, v*(s, 1, 1), f[:, ::-1] if s < 0 else f, M['paint'])
    box('Floor', (3.9, 13, .08), (0, -.4, -1.72), M['carbon'], .03); box('Inside', (1.4, 3.1, .2), (0, -.3, -.62), M['leather'], 0)
    # the driver: helmet, goggles, shoulders, arms on the wheel; a low curved shield in front
    lathe('Head', [(-.40+.80*i/24, max(.38*math.sqrt(max(0, 1-(-1+i/12)**2)), .001)) for i in range(25)], M['helmet'], 40, (0, -.95, .92), 'z'); lathe('Stripe', [(-.03, .402), (.03, .402)], M['copper'], 40, (0, -.95, .92), 'x'); g_ = box('Goggle', (.58, .22, .20), (0, -.64, .90), M['visor'], .08); lathe('Jaw', [(-.12, .2), (0, .27), (.14, .29)], M['skin'], 24, (0, -.84, .66), 'z')
    lathe('Chest', [(-.7, .54), (-.3, .60), (.05, .46), (.24, .18)], M['suit'], 32, (0, -1.0, .30), 'z'); box('Seat', (1.0, .3, 1.5), (0, -1.6, .15), M['leather'], .12, (-.2, 0, 0))
    for s in (1, -1): tube('Arm_', [(s*.5, -.95, .36), (s*.62, -.35, .1), (s*.30, .42, .16)], .13, M['suit']); lathe('Glove', [(-.13, .01), (0, .13), (.13, .01)], M['leather'], 16, (s*.29, .46, .18), 'x')
    tube('Wheel', [(.33*math.cos(a), .52+.08*math.sin(a), .16+.26*math.sin(a)) for a in np.linspace(0, 6.283, 20, endpoint=False)], .04, M['black'], closed=True)
    a = np.linspace(-1.25, 1.25, 30); sh = np.stack([np.stack([(.84-.05*k)*np.sin(a), -.35+(1.72-.42*k)*np.cos(a), .43-.07*np.cos(a)+k*(.52*np.cos(a)**.6)], 1) for k in np.linspace(0, 1, 6)]); n = 30
    mesh('Shield', sh.reshape(-1, 3), [(j*n+i, j*n+i+1, (j+1)*n+i+1, (j+1)*n+i) for j in range(5) for i in range(n-1)], M['shield']); tube('ShieldRim', [tuple(p) for p in sh[-1]], .022, M['chrome'])
    # the jet: a copper bell, a dark throat, fire
    lathe('Bell', [(-7.6, .70), (-8.0, .80), (-8.5, .76), (-8.9, .62), (-8.92, .57), (-8.5, .66), (-7.9, .66), (-6.4, .64)], M['copper'], 96, (0, 0, -.06), 'y'); lathe('Fire', [(-7.2, .001), (-7.2, .64)], M['jet'], 40, (0, 0, -.06), 'y'); lathe('Cone', [(-8.3, .001), (-7.9, .13), (-7.3, .22)], M['chrome'], 32, (0, 0, -.06), 'y')
    for s in (1, -1):
        box('LampR', (.50, .05, .16), (s*2.93, 6.52, .0), M['lamp'], .05, (-.4, 0, 0)); box('TailL', (.05, 1.1, .07), (s*3.30, -9.55, .78), M['red'], .02, (.02, 0, s*.07))
        for i in range(3): tube('Pipe', [(s*1.3, .9-.55*i, -.62), (s*2.0, .7-.55*i, -.66), (s*2.42, -.1-.55*i, -.86), (s*2.5, -2.2-.2*i, -.98)], .12, M['copper'])
        tube('Stalk', [(s*1.0, .9, .42), (s*1.25, .9, .72)], .03, M['chrome']); lathe('Mirror', [(-.2, .001), (-.12, .12), (0, .16), (.02, .14), (.02, .001)][::-1], M['chrome'], 32, (s*1.3, .85, .8), 'y')
        for y in (AX, -AX):
            at = (s*TR, y, WZ); w = .44 if y > 0 else .56; g = []
            g.append(lathe('Tyre', [(-w*.8, .90), (-w*1.0, .98), (-w*.98, 1.14), (-w*.82, 1.22), (0, 1.25), (w*.82, 1.22), (w*.98, 1.14), (w*1.0, .98), (w*.8, .90)], M['tyre'], 96, at, sharp=50)); g.append(lathe('Rim', [(w*.8, .91), (w*.98, .88), (w*.9, .82), (-w*.8, .80)], M['copper'], 96, at)); g.append(lathe('Dish', [(w*.74, .81), (w*.4, .6), (w*.44, .3), (w*.7, .14), (w*.8, .001)], M['smoke'], 96, at))
            for i in range(7):
                a = 2*math.pi*i/7; vs = []
                for r, x, wd in ((.10, .76, .05), (.42, .60, .10), (.81, .84, .05)):
                    for e, q in ((.03, -1), (.03, 1), (-.09, 1), (-.09, -1)): b = a+q*wd/r+.7*(r-.12); vs.append((x*w+e, r*math.cos(b), r*math.sin(b)))
                g.append(mesh('Blade', vs, [(j*4+i2, j*4+(i2+1) % 4, (j+1)*4+(i2+1) % 4, (j+1)*4+i2) for j in range(2) for i2 in range(4)], M['chrome'], True, 35)); g[-1].location = at
            for q in g[1:]: q.scale.x = s
            bpy.context.view_layer.update()
            if y > 0 and steer:
                for q in g: q.matrix_world = Matrix.Translation(at)@Matrix.Rotation(steer, 4, 'Z')@Matrix.Translation(-Vector(at))@q.matrix_world
    e = bpy.data.objects.new('Car', None); bpy.context.scene.collection.objects.link(e)
    for o in set(bpy.data.objects)-before-{e}: o.parent = e
    return e
