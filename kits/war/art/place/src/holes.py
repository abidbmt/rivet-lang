"""What a bullet leaves, drawn by numbers: a small dark hole in a pale torn rim, wider where it comes out of a board, and a
crater in plaster or stone.   python3 art/place/src/holes.py art/place"""
import sys

import numpy as np
from PIL import Image

SIDE, FINE = 128, 4
N = SIDE * FINE
at = (np.arange(N) + 0.5) / N * 2 - 1
X, Y = np.meshgrid(at, at)
FAR, ROUND = np.hypot(X, Y), np.arctan2(Y, X)


def ragged(rng, waves, rough):
    """A line round the middle, 1 on the average and rougher the more waves it has."""
    line = np.ones_like(ROUND)
    for wave in range(1, waves + 1):
        line += rough / wave ** 0.6 * rng.normal() * np.cos(wave * ROUND + rng.uniform(0, 2 * np.pi))
    return line


def eased(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def grains(rng, low, high):
    """Even noise, `low` pixels wide and `high` pixels long."""
    small = rng.normal(size=(max(N // high, 2), max(N // low, 2))).astype(np.float32)
    return np.asarray(Image.fromarray(small).resize((N, N), Image.BICUBIC))


def saved(name, color, clear):
    whole = np.dstack([np.clip(color, 0, 255), np.clip(clear, 0, 1) * 255]).astype(np.float32)
    # Each pixel weighs as much as it covers, or the edge would be dark.
    whole[..., :3] *= whole[..., 3:] / 255
    small = whole.reshape(SIDE, FINE, SIDE, FINE, 4).mean((1, 3))
    small[..., :3] /= np.maximum(small[..., 3:] / 255, 1e-3)
    # What can't be seen has the rim's color, for a screen mixes it in from afar.
    rim = small[(small[..., 3] > 60) & (small[..., 3] < 200)][:, :3].mean(0)
    small[small[..., 3] < 1, :3] = rim
    Image.fromarray(np.clip(small + 0.5, 0, 255).astype(np.uint8), "RGBA").save(f"{sys.argv[1]}/{name}.png")


def board(name, seed, hole, wide, long, splinters):
    """Fibres torn up and down along the grain, pale because the weather never reached them, with dark gaps between."""
    rng = np.random.default_rng(seed)
    color, clear = np.zeros((N, N, 3)) + (150, 126, 96), np.zeros((N, N))

    for one in range(splinters):
        beside = np.clip(rng.normal(0, wide * 0.5), -wide, wide)
        # Those in the middle tear farthest, and none as far up as down.
        reach = long * (1 - (beside / wide) ** 2 * 0.75) * rng.uniform(0.35, 1, 2)
        lean, thick = rng.normal(0, 0.05), rng.uniform(0.022, 0.055)
        along = np.where(Y > 0, Y / reach[0], -Y / reach[1])
        off = X - beside - lean * Y
        thin = thick * np.sqrt(np.clip(1 - along, 0, 1))
        inside = eased((thin - np.abs(off)) / 0.012 + 0.5) * (along < 1)
        gap = one % 5 == 4 and abs(beside) < wide * 0.6
        shade = rng.uniform(0.26, 0.4) if gap else rng.uniform(0.7, 1.08) * (0.94 - 0.14 * off / thick)[..., None]
        fibre = np.array([200, 174, 138]) * shade
        color = color * (1 - inside[..., None]) + fibre * inside[..., None]
        clear = np.maximum(clear, inside)

    opening = hole * ragged(rng, 12, 0.13)
    far = np.hypot(X, Y * 0.8)
    color *= (0.45 + 0.55 * eased((far - opening) / (hole * 1.1)))[..., None]
    black = 1 - eased((far - opening * 0.9) / (opening * 0.2))
    color = color * (1 - black[..., None]) + np.array([13, 11, 9]) * black[..., None]
    saved(name, color, np.maximum(clear, black))


def crater(name, seed):
    """A bowl with a broken edge whose upper lip shades it, and crumbs gone round it, pale where the paint is off."""
    rng = np.random.default_rng(seed)
    rough = grains(rng, 26, 26) * 0.5 + grains(rng, 11, 11) * 0.35 + grains(rng, 5, 5) * 0.2
    edge = 0.62 * ragged(rng, 5, 0.07) + 0.13 * rough
    inner = 0.17 * ragged(rng, 4, 0.08) + 0.035 * rough
    bowl = eased((FAR - inner) / (edge - inner))
    lit = 0.62 + 0.38 * bowl + 0.16 * (Y / np.maximum(FAR, 0.05)) * (1 - bowl) + 0.07 * rough
    color = np.array([204, 195, 178]) * lit[..., None]
    clear = 1 - eased((FAR - edge) / 0.05)
    black = 1 - eased((FAR - inner * 0.6) / (inner * 0.8))
    color = color * (1 - 0.85 * black[..., None])
    saved(name, color, clear)


board("hole", 5, 0.17, 0.42, 0.86, 90)
board("torn", 11, 0.21, 0.6, 0.97, 130)
crater("crater", 3)
