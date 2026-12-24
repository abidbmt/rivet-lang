# How the bodies and the blows were made

Python with `bpy`, `numpy`, `scipy`, `trimesh` and Pillow. `WORK` names a folder with the files they start from, which aren't kept here: the five models as `.glb` under `obja/glb/`, by the first eight letters of their place on Sketchfab ([credits.toml](../../credits.toml) has each), their pictures under `tex/`, the Universal Animation Libraries under `ual/`, and the recordings of Carnegie Mellon as `.bvh` under `rec/`. Run them from the game's folder.

| Run | It writes |
|---|---|
| `python knight.py` | `make/out/knight.glb`: the coat hangs from new cloth, the fists close, bones by heat |
| `python others.py skeleton bearer brute` | the other three on the same 23 joints |
| `python build.py` | [builds.rivet](../../builds.rivet), how long each body's bones are |
| `python strokes.py` | [strokes.rivet](../../strokes.rivet), the blows, the fall and coming up |
