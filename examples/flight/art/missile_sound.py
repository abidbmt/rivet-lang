"""The missile's sounds, worked out and not recorded: python3 examples/flight/art/missile_sound.py examples/flight/sounds

missile.ogg: its eye growls on something warm (0.35 to 2.35 s), sings when it holds it (2.6 to 4.6), the motor beside the
wing (4.85 to 7.85), and a flare thrown (8.05 to 8.55). The first two go on without a seam."""
import os
import subprocess
import sys

import numpy as np

RATE = 44100
dice = np.random.default_rng(9)


def band(x, low, high):
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (low / np.maximum(f, 1)) ** 4) / np.sqrt(1 + (f / high) ** 4), len(x))


def ring(seconds, low, high):
    """Noise between two pitches that begins where it ends."""
    n = int(seconds * RATE)
    f = np.fft.rfftfreq(n, 1 / RATE)
    size = np.exp(-((np.log(np.maximum(f, 1)) - np.log(np.sqrt(low * high))) / np.log(high / low)) ** 2 * 2)
    x = np.fft.irfft(size * np.exp(1j * dice.uniform(0, 2 * np.pi, len(f))), n)
    return x / np.abs(x).max()


def buzz(seconds, pitch, tones, wobble):
    """A rough tone of whole waves, so that it joins itself."""
    t = np.arange(int(seconds * RATE)) / RATE
    bend = .35 * np.sin(2 * np.pi * wobble * t)
    x = sum(np.sin(k * (2 * np.pi * pitch * t + bend)) / k ** .8 for k in tones)
    return x / np.abs(x).max()


def joined(x, before=.35, after=.25):
    """With its own end before it and its beginning after it."""
    return np.concatenate([x[len(x) - int(before * RATE):], x, x[:int(after * RATE)]])


t = np.arange(2 * RATE) / RATE
growl = (.6 * buzz(2, 130, range(1, 9), 6) + .5 * ring(2, 300, 900)) * (.75 + .25 * np.sin(2 * np.pi * 26 * t))
sing = (.8 * buzz(2, 410, (1, 2, 3, 5), 11) + .25 * ring(2, 700, 1800)) * (.85 + .15 * np.sin(2 * np.pi * 34 * t))

t = np.arange(3 * RATE) / RATE
white = dice.normal(0, 1, len(t))
motor = band(white, 60, 420) * 1.6 + band(white, 500, 5000) * .9 * np.exp(-t * 1.2)
crackle = np.where(dice.random(len(t)) < .0012, dice.normal(0, 9, len(t)), 0)
motor = (motor + band(crackle, 300, 3500) * 1.5) * np.minimum(t / .02, 1) * np.exp(-t * 1.35) * (1 - np.clip((t - 2.5) / .5, 0, 1))

t = np.arange(int(.5 * RATE)) / RATE
throw = (band(dice.normal(0, 1, len(t)), 90, 700) * np.exp(-t * 28) * 2 + band(dice.normal(0, 1, len(t)), 1500, 7000) * np.exp(-t * 9) * .5) * np.minimum(t / .002, 1)


def even(x, peak):
    return np.tanh(x / np.abs(x).max() * 1.4) / np.tanh(1.4) * peak


gap = np.zeros(int(.2 * RATE))
sheet = np.concatenate([joined(even(growl, .5)), joined(even(sing, .5), .0, .25), even(motor, .9), gap, even(throw, .8), gap])
out = os.path.join(sys.argv[1], 'missile.ogg')
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '5', '-map_metadata', '-1', out], input=sheet.astype('<f4').tobytes(), check=True)
print(round(len(sheet) / RATE, 2), 's')
