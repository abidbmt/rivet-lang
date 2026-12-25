"""Writes grows.rivet: where each tree and house of growth.glb stands, so that one can fly into what one sees.

    python3 examples/flight/art/stands.py

It reads the drawn shapes themselves, which land.py made: a tree is 4 points, a house 24.
"""
import collections
import json
import os
import re
import struct

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))

# The letters of heights.rivet: the quote, `<`, the backslash and the braces mean something in Rivet.
LETTERS = [chr(c) for c in range(35, 127) if chr(c) not in '<\\{}']
CELL = 100
# growth.glb is in studs, a hundred times smaller, and turned round as Roblox reads such a file.
METRES = np.array([-1, 1, -1]) * 100 * .28
HEAD = """-- Written by art/stands.py from the drawn trees and houses: where each stands. stands.rivet reads it.

-- A strip of an island, 100 m from north to south. Each of its squares that has something begins with two letters for
-- which square it is, and two for how many follow. A tree is three letters: how far in the square to the east and to the south, in
-- 88ths of it, and how high it is, in quarters of a metre. A house has two more before its height: half as wide and half
-- as deep, in quarters too.
pub struct Strip {
    trees: string
    houses: string
}

pub struct Grows {
    name: string
    strips: [Strip]
}

pub let GROWS = [
"""


def shapes():
    data = open(os.path.join(HERE, 'growth.glb'), 'rb').read()
    long = struct.unpack('<I', data[12:16])[0]
    said, rest = json.loads(data[20:20 + long]), data[28 + long:]
    for mesh in said['meshes']:
        parts = mesh['primitives'][0]
        spots = said['accessors'][parts['attributes']['POSITION']]
        view = said['bufferViews'][spots['bufferView']]
        points = np.frombuffer(rest, np.float32, spots['count'] * 3, view.get('byteOffset', 0) + spots.get('byteOffset', 0)).reshape(-1, 3)
        yield mesh['name'].split('_')[0], points * METRES, said['accessors'][parts['indices']]['count'] / spots['count']


def letter(value):
    return LETTERS[int(np.clip(value, 0, 87))]


def strip(things):
    """The letters of one strip: `things` are its squares, each with the letters of what stands there."""
    text = ''
    for cell in sorted(things):
        many = len(things[cell])
        text += letter(cell // 88) + letter(cell % 88) + letter(many // 88) + letter(many % 88) + ''.join(things[cell])
    return text


def main():
    heights = open(os.path.join(HERE, '..', 'heights.rivet')).read()
    wide = {name: int(size) for name, size in re.findall(r'Table\(name: "(\w+)", .*?wide: (\d+)', heights)}
    kinds = {name: (collections.defaultdict(lambda: collections.defaultdict(list)), collections.defaultdict(lambda: collections.defaultdict(list))) for name in wide}
    counts = collections.Counter()
    for name, points, shape in shapes():
        tree = shape == 2.25
        each = points.reshape(-1, 4 if tree else 24, 3)
        low, high = each.min(1), each.max(1)
        middle = each[:, :3].mean(1) if tree else (low + high) / 2
        # They are drawn from a metre under the ground.
        tall = high[:, 1] - low[:, 1] - 1
        for (x, _, z), h, half in zip(middle + wide[name] / 2, tall, (high - low) / 2):
            code = letter(x % CELL / CELL * 88) + letter(z % CELL / CELL * 88)
            code += (letter(round(h * 4)) if tree else letter(round(half[0] * 4)) + letter(round(half[2] * 4)) + letter(round(h * 4)))
            kinds[name][0 if tree else 1][int(z // CELL)][int(x // CELL)].append(code)
            counts['trees' if tree else 'houses'] += 1
    with open(os.path.join(HERE, '..', 'grows.rivet'), 'w') as out:
        out.write(HEAD)
        for name, (trees, houses) in kinds.items():
            out.write(f'    Grows(name: "{name}", strips: [\n')
            for z in range(-(-wide[name] // CELL)):
                out.write(f'        Strip(trees: "{strip(trees[z])}", houses: "{strip(houses[z])}"),\n')
            out.write('    ]),\n')
        out.write(']\n')
    print(dict(counts))


main()
