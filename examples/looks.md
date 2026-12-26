# What a game looks like

Read [CLAUDE.md](CLAUDE.md) beside this if you also change a game's code. How a file becomes a shape in a game is [docs/guides/assets.md](../docs/guides/assets.md). What was tried for a game's look, and its critics, is in `/mnt/project-files/rivet/overhaul/trials/`: `farm-look/`, `corner/`, `crypt/`.

## What is seen is whole

1. **Solid things are closed.** No open edge, no missing back, a core behind stones and leaves. `python3 ../tools/see_through.py shape.glb` finds missing backs. In Blender, leaves need `use_backface_culling`.
2. **Pieces meet.** No gap at a joint, and no piece through another where one can see it.
3. **Nobody stands inside a thing and sees out unseen.** What looks solid stops people and cameras. `tools/drawn.py` compares what is drawn with the rules' boxes.
4. **No pattern gives the rule away.** Fields, trees, rocks and tiles on a grid look like a grid from the first hill.
5. **Lamps are for lamps.** Daylight in a room is painted onto its walls. A lamp that nobody sees shine is off. How many burn is no rule: measure the frame with them and without.
6. **What is far costs less than what is near,** in triangles, copies and lights. `python3 ../tools/weigh.py farm` counts them, and names what nobody can see. A count is no fault by itself: detail goes only when the frame's time says so, where the game is meant to be played, and what is unseen goes first.
7. **It makes sense:** a window somebody could close, a chimney above a hearth, a cupboard with its back to the wall.
8. **No two faces in one place.** They flicker. `weigh.py` names a shape that stands twice in one place, and `trials/farm-look/flicker/doubled.py *.glb` finds two faces of one shape. What is thinner than a pixel flickers too, and a wire breaks into dots: hang it as a `Beam` that is never drawn thinner than a pixel and a half, and the wider, the more one sees through it ([evening/wires.rivet](evening/wires.rivet)).
9. **What grows low throws no shadow.** On Roblox a tuft's shadow is a soft black blot beside it. Short grass round its foot keeps it on the ground.
10. **A tuft is single blades with room between them,** as bright as the ground. A card full of dark leaves, cut off straight by the ground, made the farm's short grass a net of black lines in every film (#977).
11. **A trail of smoke is puffs that never part.** Less than half their width apart, wider apart they are beads. Hardly farther apart far off, since who shot flies past there two seconds later. They drift slowly and live equally long, or some are left alone. What is left over of a frame's way goes to the next frame ([flight/plumes.rivet](flight/plumes.rivet), mended twice).
12. **Words over the ground stand on a dark plate,** or in a dark line of their own. Pale letters with a thin edge read well in a film made here, where unlit ground is dark, and not at all on Roblox, whose haze makes ground, stone and letters the same pale grey ([depot/marks.rivet](depot/marks.rivet), made larger once before the plate came). From far off a sign says less, not smaller.

## The country

The farm, the evening, the road and the depot lie in one valley: hills with dry stone walls, grey stone houses, hedges, woods, fields. It is today: round bales, a power line, a tarred road beside the ruts. Vehicles and weapons are of today too, and old buildings stay old. It has no real country's name, flag or place. Shapes that several games wear are in `../kits/valley`.

## How a body moves

1. **Judge it on a player's own path,** from `tools/here.py`, never on bots that walk straight on. A player presses a new way three times a second, and there it breaks.
2. **Recorded steps go over into each other at the same place in the step.** Cutting to the clip that fits best makes feet slide and hips jump at every new key. Whole strides as loops, all with the left foot down at 0, and the standing foot held: `examples/crypt/gait.rivet`.
3. **Keep tenths of a centimetre, and go through the rows on a curve.** Whole centimetres, or straight lines between rows, shake the head.
4. **What is strapped on goes with its bone:** the joint is worked out from the thing, or the thing from the joint, never each on its own.
5. **Stills say nothing about weight or rhythm.** A judge who saw only stills praised blows that the owner called horrible.

## Judging it

- **On film, never on stills.** Stand still with your own breathing eye and compare frames that follow each other: `trials/farm-look/flicker/flick.py film.mp4`.
- **In ten pictures nobody chose:** above, behind, inside the roof, each room, into the sun and with it, from the edge back. Beside each, what a frame costs.
- **Beside its model,** in the same views, if it is made after something one can see. Words about a thing are not the thing.
- **On the owner's PC.** Films made here have no light and no materials.

## Files

Every model, picture and material has its line in the game's `credits.toml`: maker, source, license, date. A build stops at one without. Free packs whose license allows it only. `rivet assets <game> <place>` uploads to `scratch` in `tools/roblox-test-place.json`, never to the owner's test place. The scripts that make shapes lie beside them, so that anybody can make them again.
