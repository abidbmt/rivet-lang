"""fin4.py files...: glow round what is bright, small flares, the curve."""
import sys, bpy, numpy as np
from scipy.ndimage import gaussian_filter, uniform_filter1d
from PIL import Image
def load(p): i = bpy.data.images.load(p); i.colorspace_settings.name = 'Non-Color'; w, h = i.size; a = np.empty(w*h*4, 'f4'); i.pixels.foreach_get(a); bpy.data.images.remove(i); return a.reshape(h, w, 4)[::-1, :, :3].astype('f4')
EX = 1.
for p in sys.argv[1:]:
    if p.startswith('ex='): EX = float(p[3:]); continue
    c = np.nan_to_num(load(p))*EX; h, w = c.shape[:2]; k = w/1920; b = np.minimum(np.maximum(c-1.4, 0), 24); g = sum(a*gaussian_filter(b, (s*k, s*k, 0)) for s, a in ((3, .16), (13, .10), (48, .045), (150, .012)))
    hb = np.maximum(c-14, 0).clip(0, 30); st = uniform_filter1d(uniform_filter1d(gaussian_filter(hb, (1.2*k, 0, 0)), int(260*k)|1, axis=1), int(160*k)|1, axis=1); c = c+g+st*np.array([.10, .16, .45])*1.2
    A, B, C, D, E = 2.51, .03, 2.43, .59, .14; c = c*.78; c = np.clip(c*(A*c+B)/(c*(C*c+D)+E), 0, 1)**(1/2.2); l = c.mean(-1, keepdims=True); c = np.clip(l+(c-l)*1.12, 0, 1); c = np.clip(c*1.09-.07, 0, 1); Image.fromarray((c*255+.5).astype('u1')).save(p[:-4]+'.jpg', quality=95)
