# How the bodies and the blows were made

Python with `bpy`, `numpy`, `scipy`, `trimesh` and Pillow. `WORK` names a folder with the files they start from, which aren't kept here: the five models as `.glb` under `obja/glb/`, by the first eight letters of their place on Sketchfab ([credits.toml](../../credits.toml) has each), their pictures under `tex/`, the Universal Animation Libraries under `ual/`, and the recordings of Carnegie Mellon as `.bvh` under `rec/`. Run them from the game's folder.

| Run | It writes |
|---|---|
| `python knight.py` | `make/out/knight.glb`: the coat hangs from new cloth, the fists close, bones by heat |
| `python others.py skeleton bearer brute` | the other three on the same 23 joints |
| `python build.py` | [builds.rivet](../../builds.rivet), how long each body's bones are |
| `python strokes.py` | [strokes.rivet](../../strokes.rivet), the blows, the fall and coming up |

After an export, `python3 tools/see_through.py --poses 12 examples/crypt/art/*.glb` says whether a body is open from behind anywhere: Roblox draws only the front of a triangle. The checks run it on each body a pull request changes. `rig.py` leaves out what nobody ever sees (`bared`) and gives an inside to what is seen from behind (`lined`).
