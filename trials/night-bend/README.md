# The night bend, a trial for the race's look

One car slides and leaps through a ribbed bend in a night stadium, on a fixed path, seen by a fixed camera. It asks how much of a rendered film's look Roblox keeps and what a frame costs. It isn't part of the race.

**Where it stands on 26 December 2026.** The first look on a PC ran at its limit, 6.06 ms a frame on average and 99 of 100 under 7.8. Its light and paint differed from the render. The second version changes them and hasn't been looked at on a PC yet: wide fans of fine ribs, darker metal paint, a dark under the car, sparks as shapes. Its film goes through five lights, one each round, to choose from.

**What was learned.** Neon is drawn about three times as bright as its color, so amber turns lemon yellow. The colors go in at about a third.

**To make it again:** Blender's `bpy` runs `make/export_bend.py`, then `make/export_car.py`, `make/pics.py` and `make/smear.py`. The scripts expect to lie in `/home/user/look` and write to `/home/user/bend`. `art/spot.png` is the race's. `rivet assets` uploads to `scratch`, and `skins.py` writes the new ids into the skins. The shapes and pictures themselves aren't kept here.

**Next:** read the second film, keep the light that comes closest, then make the car cheaper: it has 83,000 triangles and there will be several.
