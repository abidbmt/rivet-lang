"""pics.py: the road's plates, the sky, and a white mask, as pictures. numpy only."""
import numpy as np; from PIL import Image; from scipy.ndimage import gaussian_filter
O = '/home/user/bend/art/'; rng = np.random.default_rng(4); W, H = 2048, 1024
x = (np.arange(W)+.5)/W*60; y = (np.arange(H)+.5)/H*84; X, Y = np.meshgrid(x, y); n = lambda sx, sy: (lambda a: (a-a.min())/(a.max()-a.min()))(gaussian_filter(rng.standard_normal((H, W)), (sy, sx), mode='wrap'))
g = np.abs((X % 1.25)/1.25-.5); gap = np.clip(1-(np.abs(g)*1.25)/.19, 0, 1)**.7*0+(np.abs(g)*1.25 < .19)*1.; gap = gaussian_filter(gap, (0, 1.2), mode='wrap'); jo = np.abs((Y % 42)-21); jo = gaussian_filter((jo < .22)*1., (1, 0), mode='wrap')
pl = rng.random((2, 4)); P = pl[(Y//42).astype(int), (X//15).astype(int)]; f = .6*n(3, 14)+.4*n(1.2, 40); st = n(2, 160)
k = (.55+.55*P)*(.7+.6*f)*(1-.85*gap)*(1-.8*jo); c = np.stack([.050*k, .038*k, .030*k], -1); s8 = lambda a: (np.clip(a, 0, 1)**(1/2.2)*255+.5).astype('u1'); Image.fromarray(s8(c)).save(O+'road.png')
ro = .22+.16*P+.20*f+.18*(st > .62); Image.fromarray((np.clip(ro, 0, 1)*255).astype('u1')).save(O+'road-rough.png')
h = -.16*gap-.12*jo; dx = (np.roll(h, -1, 1)-np.roll(h, 1, 1))/(2*60/W); dy = (np.roll(h, -1, 0)-np.roll(h, 1, 0))/(2*84/H); N = np.stack([-dx*.35, dy*.35, np.ones_like(h)], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True); Image.fromarray(((N*.5+.5)*255+.5).astype('u1')).save(O+'road-normal.png')
Image.fromarray(np.full((64, 64), 255, 'u1')).save(O+'white.png'); Image.fromarray(np.full((64, 64), 150, 'u1')).save(O+'metal.png')
# sky: nearly black above, violet and a last red at the edge; the roof's lamps stand in it as bright rows, which the paint mirrors
S = 1024; t = (np.arange(S)+.5)/S*2-1; U, V = np.meshgrid(t, -t); sm = lambda a, b, q: (lambda z: z*z*(3-2*z))(np.clip((q-a)/(b-a), 0, 1))
faces = dict(front=(U, V, -1+0*U), back=(-U, V, 1+0*U), left=(1+0*U, V, U), right=(-1+0*U, V, -U), top=(U, 1+0*U, V), bottom=(U, -1+0*U, -V))
for name, d in faces.items():
    d = np.stack(d, -1); d /= np.linalg.norm(d, axis=-1, keepdims=True); e = d[..., 1]; m = lambda a, b, w: np.array(a)*(1-w)+np.array(b)*w; w = lambda a, b: sm(a, b, e)[..., None]
    c = m((.42, .035, .16), (.055, .018, .20), w(0, .28)); c = m(c, (.004, .005, .030), w(.18, .75))*.55; az = np.arctan2(d[..., 0], d[..., 2])/(2*np.pi)*12; j = np.abs((az % 1)-.5); el = np.degrees(np.arcsin(e))
    b = sm(.20, .14, j)*sm(3.2, 2.4, np.abs(el-37)); c = c+b[..., None]*np.where((np.floor(az) % 2 == 0)[..., None], (1, .85, .62), (.75, .86, 1))
    t_ = np.abs(((az*2+el*.06) % 2)-1); warm = (np.floor((az*2+el*.06)/2) % 2 == 0)[..., None]; band = sm(.55, .85, t_)*sm(-46, -30, el)*sm(-3, -8, el); rib = .35+.65*(np.sin(el*7) > -.4)
    low = np.array((.022, .014, .012))+(band*rib)[..., None]*np.where(warm, (1., .22, .03), (.35, .08, 1.))*.55
    c = np.where(e[..., None] < 0, low, c); rail = sm(1.1, .5, np.abs(el-14))+sm(.8, .3, np.abs(el-17.5)); c = c+rail[..., None]*np.array((1., .45, .08)); star = (rng.random((S, S)) > .9993)*sm(.2, .5, e)*rng.random((S, S)); c = c+star[..., None]*.7; Image.fromarray(s8(c)).save(O+f'sky-{name}.png')
