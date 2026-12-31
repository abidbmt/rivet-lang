# Our parts, and what Roblox has of its own

Some parts do what Roblox does too. Ours is only worth its lines where it is better, and that shows when both do the same job on real Roblox: the same place, the same keys, a delay and lost messages where a network is in it, and somebody who knows Roblox's way tunes Roblox's side.

**A part that wasn't tried against Roblox's is only repaired.** Nothing large is built on it until then. `python3 tools/against.py` names those, and a new file in this folder that stands neither in the table nor below it fails `lint`.

| Ours | Roblox's own | Tried on | What came out |
|---|---|---|---|
| `act`, `motion`, `sending`, `walks`: players' own actions at once | Server Authority | not yet | Expected: Roblox's up to about 20 players, ours for hundreds. In the farm's fight, with 2, 8 and 20 |
| `figure`, `figures`, `feet`, `gaits`, `steps`, `swings`, `hands`, `upper`, `reload`, `prone`, `fall`, `skeleton`, `own_body`, `person`, `worn`, `by_hand`, `by_hand_moves`: how bodies move | Animation Graphs and one clip on any rig | not yet | The same soldier and the same knight, judged by eye without knowing which is which. The movements of `by_hand` are whole clips, so an `Animator` could play them too: they are the ones to try it with |
| `others`: how others are shown | How Roblox shows the characters and cars of others | not yet | Ours won against easing written by hand, which isn't Roblox's |
| `ways`: a way for many at once | `PathfindingService` | not yet | Ours won against a library's search. The service took 166 ms for one way, and its `Path.Blocked` never came |
| `walk`: one player's walk | The Character Controller Library, and the Humanoid | not yet | One course with stairs, a slope, a gap and a low wall |
| `boxes`, `shapes`: what a bullet meets | `workspace:Raycast` | not yet | A ray of Roblox's that hits takes 0.97 µs. Nobody timed ours beside it |
| `daylight`, `sky`: haze by day | `Atmosphere` | not yet | At night it turns black, seen on 24 December 2026, so ours takes it away |
| `sound`, behind walls and in rooms | Acoustic Simulation | not yet | Roblox moves a sound to the middle of the wall. A real wall moves it too, to an edge, so neither is right yet |
| `sound`, in the open | `AudioEmitter` and `AudioListener` as they are | 26 December 2026 | **Ours.** One person pointed at the shooter 11 times of 12, and 6 of 12 with Roblox's |
| `car`, `engine`, `driveline`, `motor`: many simple cars | Springs, hinges and wheels | 24 December 2026 | **Ours**: 40 cars take a server 1.2 to 1.6 ms a step, Roblox's 3.7 to 5.6. Where things hang, lean or are towed, Roblox's |
| `figure`: arms and legs that reach a mark | four `IKControl`s on one soldier who comes up over a wall | 30 December 2026 | **Ours.** Hands and feet end within 2 mm of each other. Ours takes 39 µs a soldier, Roblox's 47 beside our own planning, and is known only after the physics and only for now, so no bullet can ask where a man was. Animation Graphs weren't tried |
| `spring`: what follows a goal that moves | `TweenService` | [15 December 2026](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/moves.md) | **Roblox's** for whatever goes from here to there: 100 doors cost nothing a frame, and 139 to 228 µs in Luau. A tween can't change its goal on the way, and there ours stays |
| `parts`: who is in an area | `GetPartBoundsInBox` | [15 December 2026](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/hits.md) | **Roblox's** is faster, 12 µs against 55 for one area. Ours stands on it, and lets go of the dead and the destroyed by itself |
| `loading`: the first picture | `ContentProvider:PreloadAsync` | 25 December 2026 | **Ours**: after Roblox's, no shape wore its picture for 0.3 s |

**Ours stands on Roblox's own and adds to it:** `camera`, `crowd`, `effect`, `eye`, `gaze`, `hits`, `keycap`, `lives`, `mesh`, `note`, `players`, `scope`, `sector`, `settings`, `skyline`, `steer`, `stored`, `typed`, `wardens`, `window`, `worlds`.

**Nothing found of Roblox's that does the same:** `bullet`, `causes`, `credits`, `dials`, `each`, `goals`, `here`, `holds`, `language`, `laws`, `melee`, `metre`, `moves`, `music`, `numbers`, `prelude`, `random`, `reopened`, `rifle`, `round`, `seen`, `text`, `thumb` (in a game without Roblox's characters), `time`, `turns`, `witness`. That is as of 28 December 2026: whoever finds something gives the part a row.
