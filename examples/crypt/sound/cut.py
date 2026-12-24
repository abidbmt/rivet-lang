"""Cuts and layers the crypt's sounds and lays them in one file, since Roblox counts uploads of sound.
    python -I cut.py <folder of fetch.py's recordings> <folder to write to>
Writes sheet.ogg, sheet.json (each take's stretch, in seconds) and takes.rivet. All mono, each starts on its first
sample, and all are as loud as each other in their loudest tenth of a second: the game says what is louder."""
import json, os, re, subprocess, sys
from math import gcd
import numpy as np, soundfile as sf
from scipy.signal import butter, sosfiltfilt, resample_poly, lfilter
R = 48000; raw, out = sys.argv[1:3]; C = {}; S = {}; rng = np.random.default_rng(4)

def load(k):
    if k not in C:
        x, r = sf.read(f'{raw}/{k}.flac', always_2d=True, frames=int(75 * sf.info(f'{raw}/{k}.flac').samplerate)); x = x.mean(1); g = gcd(r, R); C[k] = resample_poly(x, R // g, r // g)
    return C[k]
def band(x, lo=None, hi=None): return sosfiltfilt(butter(2, [lo, hi] if lo and hi else lo or hi, 'bandpass' if lo and hi else 'highpass' if lo else 'lowpass', fs=R, output='sos'), x)
def speed(x, by): return x if by == 1 else resample_poly(x, 200, int(round(200 * by)))
def fade(x, up, down): x = x.copy(); a, b = max(int(up * R), 2), max(min(int(down * R), len(x)), 2); x[:a] *= np.linspace(0, 1, a); x[-b:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, b)); return x
def unit(x): return x / np.abs(x).max()
def hit(k, at, long, down=None, share=.2, by=1, lo=None, hi=None, look=.09):
    """From where something strikes, near `at`."""
    x = load(k); i = max(int((at - .02) * R), 0); m = np.abs(x[i:i + int(look * R)]); i = max(i + int(np.argmax(m > share * m.max())) - 30, 0)
    y = x[i:i + int(long * by * R)]; y = speed(band(y, lo, hi) if lo or hi else y, by); return unit(fade(y, .0005, down or long * .6))
def part(k, a, b, up=.02, down=.12, by=1, lo=70, hi=None): return unit(fade(speed(band(load(k)[max(int(a * R), 0):int(b * R)], lo, hi), by), up, down))
def mix(*layers):
    """(sound, how loud in dB, when)"""
    n = max(len(x) + int(t * R) for x, _, t in layers); y = np.zeros(n)
    for x, g, t in layers: i = int(t * R); y[i:i + len(x)] += x * 10 ** (g / 20)
    return y
def swell(x, start=-12):
    """Grows on its way, so that its end is heard to come."""
    return x * 10 ** (np.linspace(start, 0, len(x)) / 20)
def weigh(x):
    """As the ear weighs it: ITU-R BS.1770, at 48 kHz."""
    return lfilter([1., -2., 1.], [1., -1.99004745483398, .99007225036621], lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1., -1.69065929318241, .73248077421585], x))
def loudest(x, over=.1): w = weigh(np.r_[x, np.zeros(int(over * R))]) ** 2; n = int(over * R); c = np.cumsum(np.r_[0, w]); return 10 * np.log10(((c[n:] - c[:-n]) / n).max() + 1e-12)
def level(x, db=-15.):
    for _ in range(4): x = x * 10 ** ((db - loudest(x)) / 20); a = np.abs(x); x = np.where(a > .6, np.sign(x) * (.6 + .32 * np.tanh((a - .6) / .32)), x)
    return x
def add(name, *takes):
    for i, x in enumerate(takes): S[f'{name}{i + 1}'] = level(x)
def ring(tones, long, seed):
    """A struck bar of steel: tones that don't fit together, each a pair that beats."""
    t = np.arange(int(long * R)) / R; r = np.random.default_rng(seed); y = np.zeros(len(t))
    for f, g, d in tones:
        for e in (1, 1 + r.uniform(.0008, .0022)): y += g * np.sin(2 * np.pi * f * e * t + r.uniform(0, 6)) * np.exp(-t / d)
    return unit(fade(y, .0005, .2))

# ---- The blade in the air: a light one is thin and quick, a heavy one low and slow.
steel = lambda by=1: hit('gorering', .23, .3, .28, by=by, lo=3000)
air = [('rope', .18, 1.15), ('rope', 1.62, 1.1), ('rope', 3.14, 1.2), ('foil', .05, .95), ('woodstick', .14, 1.25), ('rope', 7.58, 1.05)]
add('swish', *[mix((part(k, a - .06, a + .2, .03, .12, by, 350), 0, 0), (steel(1 + .05 * i), -19, .05)) for i, (k, a, by) in enumerate(air)])
add('heave', *[mix((part(k, a - .08, a + .3, .05, .2, by, 90), 0, 0), (part(l, b - .06, b + .2, .05, .15, .62, 90), -3, .04), (steel(.8), -17, .1)) for (k, a, by), (l, b) in zip([('woodstick', .17, .62), ('woodstick', 6.17, .6), ('leatherfight', .24, .85), ('pole', .2, .7)], [('rope', .18), ('rope', 3.14), ('rope', 4.74), ('rope', 7.58)])])

# ---- What a light blow is told by: short, high, no steel. By a heavy one: long, low, and steel dragged up with it.
rattle = lambda i, by=1: part(*[('rattle10', .2, .5), ('rattle27', .3, .7), ('rattle10', 0, .22), ('celery', 1.06, 1.45), ('celery', .4, .75)][i % 5], .003, .12, by, 900)
hiss = [('zhiss1', .1, .5, 1.05), ('hissdry11', .45, .85, 1.1), ('exhale4', .03, .36, 1.35), ('hissdry11', .95, 1.4, 1.2), ('zhiss1', .75, 1.2, 1.2)]
add('boneLight', *[mix((part(k, a, b, .012, .16, by, 900), 0, .02), (rattle(i, 1.1), -2, 0)) for i, (k, a, b, by) in enumerate(hiss)])
drag = lambda i, by=1.: swell(part(*[('swordgleam', .5, 1.35), ('scrapes', 1.62, 2.4), ('swordgleam', 1.3, 2.1), ('scrapes', 4.5, 5.2)][i % 4], .12, .06, by, 700), -13)
edge = lambda i, by=1.: part(*[('shing', 1.46, 1.9), ('swordgleam', .5, .95), ('shing', .1, .55), ('scrapes', 1.62, 2.05)][i % 4], .006, .25, by, 2500)
low = lambda k, a, b, by, up=.04, hi=900: swell(part(k, a, b, up, .12, by, 60, hi), -6)
add('boneHeavy', *[mix((low(k, a, b, by), 0, 0), (drag(i, 1.05), -1, .06), (edge(i), -4, 0), (rattle(i, .95), -6, .02)) for i, (k, a, b, by) in enumerate([('aggz2', 1.2, 2.0, .92), ('aggz2', 2.6, 3.4, .95), ('aggz2', 4.6, 5.5, .98), ('zgroan8', .05, .85, .92)])])
chain = lambda i, by=1.: part(*[('soldiergear', .05, .5), ('dogchain', 2.05, 2.5), ('jingle', .28, .7), ('chainshort', .42, .9), ('jingle', 5.05, 5.6)][i % 5], .004, .2, by, 800, 13000)
add('mailLight', *[mix((part(k, a, b, .01, .12, by, 600), 0, 0), (chain(i), -2, 0)) for i, (k, a, b, by) in enumerate([('orcatk7', .1, .5, 1.45), ('grunt16', .02, .3, .9), ('zidle4', .15, .55, 1.4), ('gruntbb', .05, .36, .9), ('orchurt5', .1, .48, 1.5)])])
add('mailHeavy', *[mix((low(k, a, b, by), 0, 0), (drag(i + 1, .92), -1, .06), (edge(i + 1, .95), -4, 0), (chain(i, .9), -5, .02)) for i, (k, a, b, by) in enumerate([('cry2', 1.7, 2.45, .78), ('cry2', 24.0, 24.75, .76), ('cry2', 41.95, 42.7, .78), ('cry2', 49.6, 50.35, .75)])])
add('bruteLight', *[mix((part(k, a, b, .012, .16, by, 220), 0, 0), (chain(i, .85), -5, 0)) for i, (k, a, b, by) in enumerate( [('orcvo4', .08, .5, 1.05), ('trollhurt', .02, .48, 1.1), ('beast8', .2, .62, 1.05), ('seaeffort', .55, 1.0, 1.1)])])
add('bruteHeavy', *[mix((low(k, a, b, by, .08), 0, 0), (drag(i, .85), 0, .08), (edge(i, .85), -3, 0), (chain(i + 1, .8), -5, .03)) for i, (k, a, b, by) in enumerate([('mroar9', .1, 1.15, .9), ('trollgrowl', .2, 1.3, .95), ('orclong', .3, 1.4, .92), ('searoar', .4, 1.5, .92)])])

# ---- What it lands on.
thump = lambda db=0, by=1.: hit('lowthud', .04, .16, .12, by=by)
add('onBone', *[mix((hit('celery', a, .2, .12, lo=350), 0, 0), (hit(k, b, .2, .15, by=by), -4, 0), (hit('stonehammer', 0, .09, .06, lo=1500), -10, 0), (thump(by=1.3), -9, 0), (rattle(i, 1.15), -13, .06)) for i, (a, k, b, by) in enumerate([(1.08, 'stick13', .27, .9), (1.2, 'woodsword', .07, .85), (.41, 'stick13', .27, 1.05), (1.36, 'stick7', .13, .85), (5.36, 'woodsword', .07, 1.)])])
add('onMail', *[mix((hit(k, a, .4, .3, by=by), 0, 0), (hit('axeflesh', b, .25, .2), -5, .004), (chain(i, 1.05), -9, .03)) for i, (k, a, by, b) in enumerate([('mailhit', .08, 1, 2.5), ('platehit', .07, .95, 7.3), ('tailmail', .3, 1.1, 4.88), ('mailhit', .08, .88, 9.7), ('platehit', .07, 1.1, .07)])])
add('onFlesh', *[mix((hit('axeflesh', a, .35, .25, by=by), 0, 0), (hit(g, b, .1, .08), -8, 0), (thump(), -6, 0)) for a, by, g, b in [(.07, 1.05, 'gorebig1', .12), (2.5, 1.0, 'gorebig14', .07), (4.88, 1.08, 'gorebig4', .17), (7.3, 1., 'gorebig1', .12), (9.7, 1.1, 'gorebig14', .07)]])
add('onBrute', *[mix((hit('fleshdrop', a, .3, .2, lo=45), -2, 0), (hit('axeflesh', b, .4, .3, by=.78), 0, 0), (hit('slam8', .05, .25, .2), -8, 0)) for a, b in [(7.15, .07), (9.58, 4.88), (13.8, 7.3), (25.88, 9.7)]])
add('onMe', *[mix((hit('axeflesh', b, .22, .16, by=.9, hi=2600), 0, 0), (thump(by=.8), 1, 0), (hit('punchdeep', .03, .15, .1), -3, 0), (part('leather', .3, .62, .004, .2), -9, .02)) for b in (2.5, 4.88, 7.3, .07)])

# ---- The shield and the parry.
add('block', *[mix((hit('shieldhit', a, .38, .3, hi=4200), 0, 0), (hit(k, b, .16, .12, by=.75, hi=3500), -3, 0), (thump(), -8, 0)) for a, k, b in [(.05, 'stick13', .27), (2.6, 'woodbeam', .02), (4.85, 'stick13', .27), (7.37, 'woodsword', .07), (9.73, 'woodbeam', .02)]])
add('blockWeak', *[mix((hit('shieldhit', a, .4, .3, hi=3500), -3, 0), (hit('woodbeam', .02, .55, .3, by=.8), 0, 0), (part('bonewood', c, c + .5, .003, .3, .9, 500), 0, .03)) for a, c in [(.05, .21), (4.85, .4), (7.37, .58)]])
add('broken', *[mix((hit('dungeondoor', a, .7, .5), 0, 0), (hit('woodbeam', .02, .55, .4, by=.65), -2, 0), (hit('shieldhit', b, .6, .5, by=.8), -4, .01), (part('bonewood', .2, 1.2, .003, .5, .8, 300), -5, .05)) for a, b in [(.2, .05), (2.7, 4.85)]])
def parry(i):
    f = [1, 1.06, .95, 1.11][i]; tones = [(1187 * f, .5, .50), (2093 * f, .8, .42), (3322 * f, 1, .36), (4710 * f, .7, .26), (6480 * f, .45, .16), (8850 * f, .25, .09)]
    edge = hit('hitmulti', [0, .32, .73, 0][i], .12, .08, by=[1, 1.04, .97, 1.08][i], lo=1200); body = hit(*[('machete', .01), ('swordmetal', .12), ('machete', 3.49), ('anvil', .02)][i], .45, .35, by=f, lo=500)
    return mix((edge, 0, 0), (body, -1, .001), (ring(tones, 1.5, i), -3, .001), (part('shing', 1.46, 2.1, .01, .4, f, 2500), -12, .03), (thump(by=1.1), -5, 0))
add('parry', *[parry(i) for i in range(4)])
add('clank', *[mix((hit(k, a, .3, .2, lo=250), 0, 0), (hit('hitmulti', b, .1, .08, by=.9), -5, 0), (hit('slidecuts', c, .28, .2, lo=2000), -9, .01)) for k, a, b, c in [('stonebar', 0, 0, .15), ('stonehammer', 0, .32, 2.26), ('stone15', 0, .73, 4.34), ('stonebar', 0, .32, 8.49), ('stone41', .01, 0, 10.82)]])

# ---- Voices: ours, and theirs when struck and when they fall.
man = [('pain132', .06, .6, 1.), ('gruntbb', .05, .42, 1.), ('grunt317', .6, .95, 1.), ('grunt16', .02, .32, .95), ('pain132', .06, .5, 1.12)]
add('manHurt', *[part(k, a, b, .006, .15, by, 110) for k, a, b, by in man])
add('manEffort', *[part(k, a, b, .01, .12, by, 130) for k, a, b, by in [('grunt16', .02, .26, 1.08), ('gruntbb', .05, .3, 1.12), ('grunt317', .6, .85, 1.1), ('grunt16', .02, .3, .9)]])
add('manHeave', *[part(k, a, b, .015, .2, by, 110) for k, a, b, by in [('shout9', .04, .6, 1.), ('grunt317', .58, 1.0, .92), ('shout9', .04, .6, 1.09)]])
fall = lambda k, a, by=1.: hit(k, a, .8, .5, by=by)
add('manDown', *[mix((part('deathb', a, b, .01, .4, by, 100), 0, 0), (fall('fallconc', .14), -4, .42), (chain(0), -12, .45)) for a, b, by in [(.02, 1.1, 1.), (2.95, 4.0, 1.05)]])
add('manCalls', *[part('deathb', a, b, .05, .3, by, 120) for a, b, by in [(.8, 1.7, 1.), (3.25, 4.3, 1.08), (2.55, 3.0, .97)]])
add('boneHurt', *[mix((part(k, a, b, .006, .14, by, 700), 0, 0), (rattle(i + 2, 1.2), -5, 0)) for i, (k, a, b, by) in enumerate([('exhale4', .05, .35, 1.6), ('hissdry11', .5, .8, 1.5), ('specimen4', .1, .5, 1.3)])])
def heap(i): r = np.random.default_rng(20 + i); return mix((fall('fallconc', .14, 1.3), -7, .05), *[(hit(*[('celery', 1.08), ('stick13', .27), ('woodsword', .07), ('celery', .58), ('stick7', .13), ('rattle27', .01), ('celery', 1.36)][j % 7], .12, .1, by=r.uniform(.85, 1.35), lo=300), -1.1 * j - r.uniform(0, 4), .02 + .075 * j + r.uniform(0, .05)) for j in range(11)], (rattle(i), -8, .5))
add('boneFalls', *[mix((heap(i), 0, 0), (part(k, a, b, .01, .4, by, 600), -8, 0)) for i, (k, a, b, by) in enumerate([('zhiss1', .1, .9, .9), ('hissdry11', .5, 1.5, .9), ('specimen4', .1, 1., .9)])])
add('mailHurt', *[part(k, a, b, .006, .15, by, 120) for k, a, b, by in [('zidle4', .16, .5, 1.25), ('orchurt5', .12, .5, 1.), ('orcatk7', .3, .7, 1.05)]])
add('mailFalls', *[mix((part(k, a, b, .01, .5, by, 90), 0, 0), (fall('armorfall', .64), -1, .45), (chain(i, .85), -8, .5)) for i, (k, a, b, by) in enumerate([('orcpain5', .1, 1.2, .95), ('zgroan8', .05, 1.1, .9), ('orcpain5', 1.45, 2.4, .95)])])
add('bruteHurt', *[part(k, a, b, .006, .2, by, 60) for k, a, b, by in [('trollhurt', .02, .6, .95), ('orchurt5', .1, .6, .75), ('trollhurt', .02, .55, 1.08)]])
add('bruteFalls', *[mix((part(k, a, b, .01, .7, by, 50), 0, 0), (fall('falldirt', .08, .8), 0, 1.), (thump(by=.6), 0, 1.), (chain(3, .8), -10, 1.05)) for k, a, b, by in [('trolldeath', .02, 1.6, .92), ('mdeath121', .08, 1.6, .75)]])

# ---- Somebody has noticed you.
add('boneWakes', *[mix((rattle(i), 0, 0), (rattle(i + 1, .9), -2, .22), (part(k, a, b, .15, .3, by, 700), -3, .15)) for i, (k, a, b, by) in enumerate([('zhiss1', .1, 1.0, .85), ('hiss4', .35, 1.2, 1.1)])])
add('mailWakes', *[mix((part(k, a, b, .08, .35, by, 90), 0, .05), (chain(i, .9), -5, 0)) for i, (k, a, b, by) in enumerate([('zidle4', .15, 1.3, .85), ('specimen2', 1.35, 2.2, .85)])])
add('bruteWakes', *[mix((part(k, a, b, .06, .9, by, 40), 0, 0), (part(l, c, c + 1.6, .3, .7, .7, 40), -6, .3)) for k, a, b, by, l, c in [('mroar9', .05, 2.9, .85, 'trollgrowl', .3), ('trolltaunt', .05, 2.7, .82, 'mroar9', .3)]])

# ---- Steps: ours on stone, bare bone, mail, and the brute. A run lands harder; how much louder is the game's.
def step(k, a, long=.2, by=1., lo=45, hi=None): return hit(k, a, long, long * .6, by=by, lo=lo, hi=hi)
grit = lambda i, by=1.2: hit('steploop', [.6, 1.71, 2.84, 3.94, 5.02, 6.11][i % 6], .18, .14, by=by, lo=900)
add('step', *[mix((step('boot', a), 0, 0), (grit(i), -13, .005)) for i, a in enumerate([.33, .96, 1.59, 2.23, 2.84, 3.48])])
add('run', *[mix((step('boot', a, .17, 1.05), 0, 0), (step('boot', a, .12, .8, 45, 300), -4, 0), (grit(i, 1.35), -11, .004)) for i, a in enumerate([4.09, 4.73, 5.34, 5.98, 2.84, 1.59])])
add('creep', *[mix((step(k, a, .3, by, 80), 0, 0), (grit(i, 1.), -8, .02)) for i, (k, a, by) in enumerate([('conc2', .02, 1.), ('conc5', .02, 1.05), ('conc2', .18, .95), ('conc5', .02, .92)])])
add('boneStep', *[mix((step('talon', a, .12, by, 500), 0, 0), (hit('stick13', .27, .06, .05, by=1.5, lo=1200), -12, 0), (rattle(i, 1.4), -13, .03)) for i, (a, by) in enumerate([(1.21, 1.), (2.06, .95), (2.96, 1.05), (3.09, 1.), (4.03, .9), (4.89, 1.)])])
add('mailStep', *[mix((step('boot', a, .2, .88), 0, 0), (chain(i, 1. + .04 * i), -6, .02)) for i, a in enumerate([.64, 1.26, 1.89, 2.52, 3.15])])
add('bruteStep', *[mix((step('boot', a, .35, .6), 0, 0), (thump(by=.62), 1, 0), (hit('stone41', .01, .16, .1, hi=1200), -9, .004), (chain(i, .75), -13, .05)) for i, a in enumerate([.33, 1.59, 2.84, 4.09])])
add('guard', *[mix((part('leather', a, a + .28, .01, .15), 0, 0), (hit('stick13', .27, .1, .08, by=.6, hi=1800), -8, .05)) for a in (.18, .32, .48)])
add('breath', *[part('gasp1', a - .08, a + .75, .1, .3, 1, 200) for a in (.97, 3.84, 8.81, 10.39, 18.07, 21.66)])
add('heart', part('heart', 1.28, 2.05, .02, .15, 1, 30))

# ---- The crypt, and what comes.
def loop(k, a, b, over=1.5, lo=40, by=1.):
    """Its end runs into its beginning."""
    x = speed(band(load(k)[int(a * R):int(b * R)], lo), by); n = int(over * R); t = np.linspace(0, 1, n); return np.r_[x[-n:] * np.sqrt(1 - t) + x[:n] * np.sqrt(t), x[n:-n]]
add('fire', loop('fire', 1, 13.5, 1., 250)); add('wind', loop('windhowl', 1, 24, 3., 50, .85))
add('drip', *[hit(k, a, .4, .3, lo=600) for k, a in [('drips', .95), ('drips', 3.82), ('drips', 1.42), ('dripdes5', .06), ('dripdes5', .28)]])
add('drum', *[mix((hit(k, a, 2.6, 2., by=by, hi=1800), 0, 0), (hit('drum3', .16, .8, .6, by=.8, hi=900), -4, 0)) for k, a, by in [('drum3', .16, 1.), ('drum3', .16, .92)]])
add('horn', mix((part('whistle12', .05, 1.5, .1, .5, .6, 200), 0, 0), (part('whistledist', .02, 1.6, .2, .6, .62, 150), -5, .1), (part('mroar9', .1, 2.4, .3, .9, .7, 50), -5, .1)))
add('host', *[part('charge', a, a + 3.6, .1, 1.6, .9, 100) for a in (8.4, 16.0)])
add('chest', mix((part('tomb', .1, 2.9, .05, .4, 1, 45), 0, 0), (hit('chest', 1.09, .8, .5), -2, 2.7)))
add('gate', part('tomb', 5.9, 8.6, .05, .8, .85, 40)); add('found', mix((part('shing', .1, .8, .003, .5, 1., 1500), 0, 0), (part('leather', .3, .7, .01, .2), -8, 0)))

add('splash', *[fade(part('puddle', t - .03, t + .4, .004, .25, by, 180), .002, .2) for t, by in [(.9, 1.), (2.36, 1.08), (3.86, .95), (5.3, 1.), (13.9, 1.05), (22.3, .97)]])

parts, at, rows = [np.zeros(R // 5)], .2, {}
for n, x in S.items(): rows[n] = [round(at, 4), round(at + len(x) / R, 4)]; parts += [x, np.zeros(int(.12 * R))]; at += len(x) / R + int(.12 * R) / R
y = np.concatenate(parts).astype(np.float32); os.makedirs(out, exist_ok=True)
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(R), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '7', out + '/sheet.ogg'], input=y.tobytes(), check=True)
json.dump(rows, open(out + '/sheet.json', 'w'), indent=0); kinds = {}
for n, r in rows.items(): kinds.setdefault(re.sub(r'\d+$', '', n), []).append(r)
snake = lambda n: re.sub(r'([A-Z])', r'_\1', n).lower()
lay = lambda name, rs: f'    {name}: [(number, number)] = [' + (', '.join(f'({a:.4f}, {b:.4f})' for a, b in rs) + ']' if len(rs) < 4 else '\n' + ''.join(f'        ({a:.4f}, {b:.4f}),\n' for a, b in rs) + '    ]')
open(out + '/takes.rivet', 'w').write('-- Where each sound lies in the one uploaded file, from and to, in seconds. Written by sound/cut.py.\n\npub struct Takes {\n' + '\n\n'.join(lay(snake(n), r) for n, r in kinds.items()) + '\n}\n\npub client let TAKES = Takes()\n')
print(len(rows), 'takes of', len(kinds), 'sounds,', round(at, 1), 's,', os.path.getsize(out + '/sheet.ogg') // 1024, 'KB')
def says(x):
    F = np.abs(np.fft.rfft(weigh(x))) ** 2; f = np.fft.rfftfreq(len(x), 1 / R); c = np.cumsum(F) / F.sum(); e = np.convolve(x * x, np.ones(480) / 480, 'same'); return f'{len(x) / R:4.2f}s peak {20 * np.log10(np.abs(x).max()):5.1f} loud {loudest(x):5.1f} mid {f[np.searchsorted(c, .5)]:5.0f} Hz ({f[np.searchsorted(c, .1)]:.0f}-{f[np.searchsorted(c, .9)]:.0f}) loudest at {np.argmax(e) / R:.2f}'
np.savez(out + '/cut.npz', **S)
if '--say' in sys.argv:
    for n, x in S.items(): print(f'{n:12s}', says(x))
