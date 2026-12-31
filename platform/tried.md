# What was tried to find out what Roblox does, and failed

Read this before you try a way to find something out, and add yours when it fails: what, why, with which version, and which kind of limit it met. What was found stands elsewhere: [tests/standin](../tests/standin/README.md) has each question with Roblox's answer, [roblox.md](roblox.md) and [luau.md](luau.md) what its pages say, and `python3 tools/parity.py` counts what is still unknown.

**Four kinds of limit, never mixed:**

- **Impossible**: it can't be done that way, whoever tries.
- **Law unclear**: it can be done, and nobody has said with authority whether it may be.
- **A provider's rule**: Roblox's or another service's terms forbid it, or its key doesn't reach that far.
- **Own caution**: Claude chose not to. Another choice is possible, and the reason stands beside it.

**An entry is opened again only for something new:** a new version, a new source, or a wider task. Name it in the entry. Going around a limit comes first: what doesn't need the blocked step goes on.

| What was to be found | The way | Why it failed | Kind | Version, day | What worked instead |
|---|---|---|---|---|---|
| How a loose part moves | A Luau execution task (`tools/roblox-run.py`) | It runs no physics: a part stood still for two seconds, and `PostSimulation` never fired | Impossible | 0.753, 2026-12-31 | A server of the Game Server API: `tools/roblox-server.py` |
| How often a second Roblox moves a part | By its speed, or its speed over its smallest side | Right for cubes, wrong for long boxes and slanting ways | Impossible | 0.753, 2026-12-31 | How much of the box still overlaps itself after a move |
| The same | By its mass | Parts of one size and different weight went alike | Impossible | 0.753, 2026-12-31 | The same |
| The last digit of a falling part's speed | `speed + gravity * time` | Half of the parts were off by one last digit | Impossible | 0.753, 2026-12-31 | By way of the force: mass times gravity, times the time, times one over the mass, each rounded |
| Where a part is when its pace changes within a step | Moving it by the time that passed | A third of the runs were off by a last digit | Impossible | 0.753, 2026-12-31 | Mixing the two places by the share of the time that passed |
| Whether a part lands the same way twice | Two servers, their results side by side | They differ by studs, which looks like chance. They had begun on different ones of four steps | Impossible | 0.753, 2026-12-31 | Eight servers, sorted by the step they began on: with the same one, every bit is the same |
| How high a part bounces, and how it slides | A floor of our own at height 0 in the empty place | The place has a baseplate there, of plastic. Each part landed on both, and the stronger one won: a rule came out that Roblox doesn't have | Impossible | 0.753, 2026-12-31 | `tools/roblox-server.py` clears the place first. Then friction and elasticity mix as Roblox's page says, by weight |
| Whether our answers are Roblox's | Looking for each of Roblox's answers among ours | What came twice, in another order, or after the end passed | Impossible | 2026-12-31 | Every line counts in both directions, and `tests/standin/planted.py` plants faults |
| What only a player's side can say | A server, or a task | It has no player's machine | Impossible | 0.753, 2026-12-31 | The recordings of others (`tests/standin/outside-player.py`), and the real app, which [tests/player](../tests/player/README.md) asks |
| How leaves throw the sun back | All six parts of the light fitted at once, on every dot | Matt light and a metal's shine trade off against each other, and each start ended elsewhere | Impossible | 2026-12-31 | What comes back of the sun alone, as a part of the leaf's color and a white part, in a table by how the eye looks along the leaf and how it stands to the sun: `lit` in `tools/look/src/scene.wgsl` |
| Which picture Roblox lays where a material is scattered (`Organic`) | Laying our picture over the farm's walls at every place and turn | Too little of the wall shows at once, and the light on it isn't even | Impossible | 2026-12-30 | Nothing yet. Known cards 112 to 116 wait for a visit to Studio |
| The same | A picture on the PC's disk, as a `MaterialVariant` in Studio | Studio doesn't load a file there | Impossible | 2026-12-31 | A picture that was uploaded before |
| How long Roblox lets a script run that never ends | The stand-in's own run of the question | It takes longer than a run waits | Impossible | 2026-12-31 | Nothing yet |
| Which corner of the ground gets which of the 99 places of its picture | Trying the usual ways to mix three whole numbers into one, 2 billion of them, against 462 corners read off Studio. Each was judged by whether corners of one place get one number, so the order of the 99 didn't matter | None fits: products with 90 known numbers in all their orders, by xor and by sum; the finishers of murmur, xxhash, pcg, wang, jenkins, splitmix, boost old and new, fnv, crc32 and 20 more, in chains and over packed keys of 32 and 64 bits; the sines of shaders. Counted in cells and in studs, shifted by a half, one and two, whole numbers and floats, 40 ways to come down to 99. A rule that was planted was found. Material, game and content have no part: 40 corners were read twice, none unlike. No period, no sum, no row shows in 462 | Impossible with 462 | 2026-12-31 | Reading the places themselves off cards 112 to 115, some 20,000 of them |
| How Roblox squeezes a picture, from the squeezed file itself | Asking Open Cloud's asset delivery for it by its `contentRepresentationPriorityList` | Roblox's page has the field and names none of its values. Nine that we guessed were refused, a tenth made Roblox make another file, and then we stopped. Values that others found by taking Roblox's loading apart aren't used | Own caution | 2026-12-31 | Roblox's pictures of a screen, where the squeezing shows. Open again when Roblox names the values, on a page or in a post of its staff |

**A rule counts as found only on new data.** Fit it on some, then hold it to parts, seeds and settings that it has never seen, and say how many. What is read off the run itself, such as how many steps a frame took, is named beside the result. A rule that fits only nearly is called near, with its largest fault, and never the same.

**"Roblox isn't repeatable" is a finding like any other.** Before it is said: eight runs, sorted by what each began with. A named cause that nobody has tried is not a cause yet.
