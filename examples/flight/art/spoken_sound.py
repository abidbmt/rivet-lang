"""What the aircraft says, by a free voice: python3 examples/flight/art/spoken_sound.py <voice>.onnx examples/flight/sounds

spoken.ogg: "Pull up! Pull up!" (0.1 to 1.2 s). It needs `pip install piper-tts numpy` and the voice en_US-ljspeech-high from
https://huggingface.co/rhasspy/piper-voices, which learned from recordings in the public domain."""
import io
import os
import subprocess
import sys
import wave

import numpy as np
from piper_tts import PiperVoice, SynthesisConfig

voice = PiperVoice.load(sys.argv[1])
out = io.BytesIO()

with wave.open(out, "wb") as file:
    # Even and without feeling, as a machine warns. Without the commas it swallows the last sound of "up".
    voice.synthesize_wav("Pull, up. Pull, up.", file, syn_config=SynthesisConfig(length_scale=1.05, noise_scale=.3, noise_w_scale=.3))

out.seek(0)

with wave.open(out) as file:
    rate = file.getframerate()
    x = np.frombuffer(file.readframes(file.getnframes()), np.int16) / 32768

# As it comes through an earphone: no deep, little high, and pressed so that it stands over the air and the burner.
f = np.fft.rfftfreq(len(x), 1 / rate)
x = np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (350 / np.maximum(f, 1)) ** 6) / np.sqrt(1 + (f / 5000) ** 8), len(x))
x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * .8) * .75

loud = np.flatnonzero(np.abs(x) > .02)
x = x[loud[0]:loud[-1]]
x[-200:] *= np.linspace(1, 0, 200)
gap = np.zeros(int(.1 * rate))
sheet = np.concatenate([gap, x, gap])
print(f"spoken from 0.1 to {.1 + len(x) / rate:.2f} s")
to = os.path.join(sys.argv[2], "spoken.ogg")
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(rate), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "6", to], input=sheet.astype(np.float32).tobytes(), check=True)
