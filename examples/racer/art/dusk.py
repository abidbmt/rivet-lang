# dusk.py: the bay's evening sky as six pictures of a cube, 1024 wide: `python3 dusk.py`. The four sides differ only in
# their clouds between the edges, so that any side fits beside any other, however Roblox turns them. The sun is Roblox's.
import os, numpy as np
from PIL import Image
N = 1024; here = os.path.dirname(os.path.abspath(__file__)) + '/dusk/'
# The color by height over the horizon, in degrees.
STOPS = [(-90, (70, 96, 120)), (-6, (150, 140, 142)), (-1, (240, 190, 148)), (2, (255, 204, 150)), (8, (250, 184, 142)), (17, (222, 164, 156)), (30, (158, 146, 176)), (48, (100, 122, 172)), (90, (62, 90, 146))]

def noise(px, py, seed):
    g = np.random.default_rng(seed).random((N//py+2, N//px+2)); y, x = np.mgrid[0:N, 0:N].astype(float); y /= py; x /= px
    i, j = y.astype(int), x.astype(int); f = y-i; h = x-j; f = f*f*(3-2*f); h = h*h*(3-2*h)
    return (g[i, j]*(1-h)+g[i, j+1]*h)*(1-f) + (g[i+1, j]*(1-h)+g[i+1, j+1]*h)*f

def color(deg): return np.stack([np.interp(deg, [a for a, _ in STOPS], [c[k] for _, c in STOPS]) for k in range(3)], -1)
def clouds(seed): return sum(noise(px, py, seed+k)*w for k, (px, py, w) in enumerate([(300, 60, .44), (140, 30, .27), (64, 16, .17), (28, 9, .12)]))
def save(im, name): Image.fromarray(np.clip(im + np.random.default_rng(1).random((N, N, 1)) - .5, 0, 255).astype(np.uint8)).save(here+name+'.png')

v, u = np.mgrid[0:N, 0:N]; u = (u+.5)/N*2-1; v = 1-(v+.5)/N*2
deg = np.degrees(np.arctan2(v, np.sqrt(1+u*u))); edge = np.clip((1-np.abs(u))*3.2, 0, 1); edge = edge*edge*(3-2*edge)
for n, name in enumerate(['front', 'back', 'left', 'right']):
    im = color(deg); c = clouds(n*11+3); up = np.roll(c, 9, 0)
    thick = np.clip((c-.52)*6, 0, 1)*edge*np.clip((deg-3)/6, 0, 1)*np.clip((44-deg)/14, 0, 1)
    lit = np.clip((up-c)*9+.5, 0, 1)[..., None]    # the lower side catches the low sun
    im = im*(1-.72*thick[..., None]) + .72*thick[..., None]*(np.array([150, 116, 144])*(1-lit) + np.array([255, 196, 158])*lit)
    save(im, name)
high = np.degrees(np.arctan2(1, np.sqrt(u*u+v*v))); save(color(high), 'top'); save(color(-high), 'bottom')
