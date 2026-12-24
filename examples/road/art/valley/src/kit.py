"""Every shape of the valley by name. A name that several parts share has the part after it: `Oak1Wood`, `Oak1Leaves`."""

import numpy as np
import built as B, plants as P
from heap import Heap

kit = {}


def add(name, parts):
    parts = parts.parts() if isinstance(parts, B.Made) else parts
    kit.update({name + k: h for k, h in parts.items() if h.f})


for name, made in [('Oak1', P.oak(1)), ('Oak2', P.oak(5, 8.0)), ('Oak3', P.oak(9, 10.5)), ('Poplar1', P.poplar(2)), ('Poplar2', P.poplar(3, 12.5)), ('Apple1', P.apple(4)), ('Apple2', P.apple(6)), ('Willow1', P.willow(7)), ('Willow2', P.willow(8))]:
    add(name, dict(zip(('Wood', 'Leaves'), made)))
for k in (1, 2):
    add(f'Bush{k}', {'Leaves': P.bush(10 + k, 1.0 + 0.25 * k)})
    add(f'Hedge{k}', dict(zip(('Bank', 'Leaves'), P.hedge(20 + k))))
    add(f'Low{k}', {'Leaves': P.hedge(30 + k, high=1.4, bank=0, cards=44)[1]})
    add(f'Sward{k}', {'': P.sward(40 + k)})
    add(f'Rough{k}', {'': P.sward(50 + k, high=0.42, dry=0.75)})
    add(f'Corn{k}', {'': P.crop(60 + k, P.CORN)})
    add(f'Stubble{k}', {'': P.crop(70 + k, P.STUBBLE, rows=7, high=0.16)})
add('Verge', {'': P.sward(80, side=2.4, rows=3, high=0.36, dry=0.5)})
for name, cell, wide, high in (('TuftTall', P.TALL, 0.95, 0.75), ('TuftDry', P.DRY, 0.9, 0.7), ('Nettles', P.NETTLE, 0.85, 0.85), ('Reeds', P.REED, 1.1, 1.5), ('Fern', P.FERN, 1.0, 1.0)):
    add(name, {'': P.tuft(cell, wide, high, seed=hash(name) % 1 + len(name))})
add('Cottage', B.cottage())
add('Farmhouse', B.farmhouse())
add('Barn', B.barn())
add('Stable', B.stable())
add('Chapel', B.chapel())
add('Mill', B.mill())
add('Bridge', B.bridge())
add('Cross', B.cross())
for k in (1, 2, 3):
    add(f'Wall{k}', B.yard_wall(100 + k))
add('Fence', B.fence())
add('Gate', B.gate())
add('Pole', B.pole())
add('PoleWires', B.pole_wires())
add('Pylon', B.pylon())
add('PylonWires', B.pylon_wires())
for n in (1, 2):
    add(f'Bale{n}', B.bale(40 + n))
add('Shed', B.shed())
add('Ruin', B.ruin())
add('Silo', B.silo())
add('Tent', B.tent())
add('Hut', B.hut())
add('Sandbags', B.sandbags(120))
add('Sign', B.sign())
add('Mast', B.mast())
