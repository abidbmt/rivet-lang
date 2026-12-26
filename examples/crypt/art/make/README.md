# How the bodies and the blows were made

Python with `bpy`, `numpy`, `scipy`, `trimesh` and Pillow. `WORK` names a folder with the files they start from, which aren't kept here: the five models as `.glb` under `obja/glb/`, by the first eight letters of their place on Sketchfab ([credits.toml](../../credits.toml) has each), their pictures under `tex/`, the Universal Animation Libraries under `ual/`, the recordings of Carnegie Mellon as `.bvh` under `rec/`, those of the Open Motion Project under `accad/`, and 100STYLE's `Rushed_*.bvh` with its `Frame_Cuts.csv` under `style/`. Run them from the game's folder.

| Run | It writes |
|---|---|
| `python knight.py` | `make/out/knight.glb`: the coat hangs from new cloth, the fists close, bones by heat |
| `python others.py skeleton bearer brute` | the other three on the same 23 joints |
| `python build.py` | [builds.rivet](../../builds.rivet), how long each body's bones are |
| `python strokes.py` | [strokes.rivet](../../strokes.rivet), the blows, the fall and coming up |
| `python gaits.py` | [gaits.rivet](../../gaits.rivet), whole strides ahead, back, aside and at a run |

After an export, `python3 tools/see_through.py --poses 12 examples/crypt/art/*.glb` says whether a body is open from behind anywhere: Roblox draws only the front of a triangle. The checks run it on each body a pull request changes. `rig.py` leaves out what nobody ever sees (`bared`) and gives an inside to what is seen from behind (`lined`).

Three faults that only a film from near showed, and what makes them:

- **What lies over something else takes its weights from there.** A collar that hangs on the chest while the cloth below it follows the arm lets that cloth through as soon as the arm rises. A plate goes with one bone, and so does what is under it.
- **An eye needs its own picture and a dull surface.** Seven dots of iris and a roughness of 0.08 are a white glow from three metres.
- **A white speck beside a dark edge is a hole.** One sees the lit wall through it.
