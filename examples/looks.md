# What a game looks like

Read [CLAUDE.md](CLAUDE.md) beside this if you also change a game's code. How a file becomes a shape in a game is [docs/guides/assets.md](../docs/guides/assets.md). What was tried for a game's look, and its critics, is in `/mnt/project-files/rivet/overhaul/trials/`: `farm-look/`, `corner/`, `crypt/`. That folder holds the films and pictures; the texts' originals are in the private repository, under the same names.

## What is seen is whole

1. **Solid things are closed.** No open edge, no missing back, a core behind stones and leaves. `python3 ../tools/see_through.py shape.glb` finds missing backs. In Blender, leaves need `use_backface_culling`.
2. **Pieces meet.** No gap at a joint, and no piece through another where one can see it.
3. **Nobody stands inside a thing and sees out unseen.** What looks solid stops people and cameras. `tools/drawn.py` compares what is drawn with the rules' boxes.
4. **No pattern gives the rule away.** Fields, trees, rocks and tiles on a grid look like a grid from the first hill. **Bare hills are no answer to that:** the farm's got fields halved again and again at uneven places, so that no line goes on past its neighbour, and what stands up shows more than what is painted, since one sees a slope flat.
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

## Judging it

- **On film, and never on stills alone.** Stand still with your own breathing eye and compare frames that follow each other: `trials/farm-look/flicker/flick.py film.mp4`.
- **In ten pictures nobody chose:** above, behind, inside the roof, each room, into the sun and with it, from the edge back. Beside each, what a frame costs.
- **Beside its model,** in the same views, if it is made after something one can see. Words about a thing are not the thing.
- **From every frame of a step,** when two ways to walk, stop or turn are compared. How bad one looks depends on where in his step a soldier begins it: over 8 stops the wrong cause was blamed, over 40, one from each frame of two steps, the new way was plainly worse (15 over 100 degrees between the thighs, before 2; 2026-12-26).
- **Alone first, from its hard sides:** `python3 tools/alone.py examples/farm hedgea /tmp/hedge` draws one thing against a low sun, from behind, far away and in a dark room, in about a minute, and films it. It showed within a day that a soldier lies on his elbows after all, which joints read as numbers had denied. How it stands among the others is the game's own film's to show.
- **In the end on the owner's PC.** The drawer here has light, materials and haze close to Roblox's, but not Roblox's own clouds, and `tools/CLAUDE.md` names what else it leaves out.
- **Without the PC, one view of a model:** Roblox draws the picture of an uploaded model through a camera in it named `ThumbnailCamera`. It shows shapes, pictures and leaves as they are, under a light of its own, without sky or haze: `trials/corner/src/shot.py`.

## Real examples

- **Many, never one alone.** What five or more films share is how the thing goes; how far they differ is the room ours has. Each is first proven to show the right thing: a flourish was once taken for a blow. Look for the deed done in earnest: a man who shows a weapon off moves unlike one who strikes with it.
- **Where people, vehicles and aircraft are found:** the films of the US military on dvidshub.net, most of them in the public domain. A web search limited to that site finds them. The page of each names the file (`DOD_110916959`) and the day it was posted, and opens to `curl -L -A "Mozilla/5.0"` with anything behind the number (`/video/922815/x`). The film is then at `https://d34w7g4gy10iej.cloudfront.net/video/<year and month, 2504>/<file>/<file>.mp4`. archive.org has old films, and reenactments. YouTube answers no script, and we don't get round that: send the owner a short list of links.
- **What comes up under a true name may still be drawn by a computer.** Look at a picture every second before you measure anything.
- **Lay them out first:** one picture every eighth of a second for people, with the second written in it. How long something takes, and what comes before what, is read off that better than by any program. `tools/beside.py --body` reads joints of who stands and of nobody who crawls.
- **Heights and lengths:** a helmet is about 28 cm long, seen from the side and from no farther away than what you measure. Read so, a length is good to about 5 cm.
- **Then ours among them, from two sides** (`tools/figure.py`, `tools/among.py`), and only then the change.

## Files

Every model, picture and material has its line in the game's `credits.toml`: maker, source, license, date. A build stops at one without. Claude brings in only free packs whose license allows it, for numbers and tables in them too. What the owner brings in is their decision: say where it comes from and what Roblox may do, and keep it out of this repository. `rivet assets <game> <place>` uploads to `scratch` in `tools/roblox-test-place.json`, never to the owner's test place. The scripts that make shapes lie beside them, so that anybody can make them again.
