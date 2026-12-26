"""smear.py: people and signs as speed draws them, once, after export_bend.py has written them."""
from PIL import Image
import numpy as np
from scipy.ndimage import uniform_filter1d
A = '/home/user/bend/art/'
a = np.asarray(Image.open(A+'people.png').convert('RGB')).astype('f4'); b = uniform_filter1d(a, 46, axis=1, mode='wrap'); Image.fromarray(np.clip(.4*a+.6*b, 0, 255).astype('u1')).save(A+'people.png')
s = np.asarray(Image.open(A+'signs.png').convert('RGB')).astype('f4').copy()
for x in (0, 1024): s[:, x:x+1024] = .45*s[:, x:x+1024]+.55*uniform_filter1d(s[:, x:x+1024], 110, axis=1, mode='nearest')
Image.fromarray(s.astype('u1')).save(A+'signs.png')
