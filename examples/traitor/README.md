# Large game: Traitor!

A tactical shooter of hidden roles, ported (plan.md, step 22). Each round, a few players are
Traitors, who must kill everyone else; the rest are Innocents, and one may be a Detective, who
must find the Traitors first. Corpses are searched, DNA is traced, credits buy items. Other modes:
Framed, Infection, Prop Hunt, Elimination and Flood Escape, on eight maps.

The original is [Skekdog/Traitor](https://github.com/Skekdog/Traitor) at `af1798d`
(2026-12-02), with its round library [Skekdog/RoundRule](https://github.com/Skekdog/RoundRule) at
`87a817a`: 4,038 and 728 commits, about 52,000 lines of Luau. Traitor is under the Mozilla Public
License 2.0 ([LICENSE.md](LICENSE.md)), RoundRule under MIT
([LICENSE-RoundRule](LICENSE-RoundRule)); the maps are given by their makers with no limits
([CREDITS.md](CREDITS.md)). Every Luau file here is the original's, unchanged.

What its kind's makers struggled with came first:
[research/large-games/traitor.md](https://github.com/abidbmt/rivet-lang/blob/afc07e2e24/research/large-games/traitor.md), pains 68 to 70.

## Where the port is

`rivet convert game/build.project.json examples/traitor` wrote it, in 17 seconds:

- [main.rivet](main.rivet) starts the server: each module Traitor's own server script required,
  `use "@game/..."`, in its order.
- `place/` holds the rest as the original has it: 459 Luau files, the maps as `.rbxm`, the models,
  sounds and screens as `.rbxmx`, and each service's settings (`place/Workspace.rbxmx`: gravity 50,
  and streaming off, since Traitor's code reads the whole map at once).

- [fall_damage.rivet](fall_damage.rivet) is the first part in Rivet: Traitor!'s
  `ServerScriptService/Character/FallDamage.luau`, over the kept `RoundHandler`, whose rounds and
  participants Rivet reads with the types `ReplicatedStorage/API/Types.luau` gives them.

On a real server of the check place, `require(ServerScriptService.Rivet.main)` starts all of it:
the map loads and the round waits in Preparing for players. A Luau execution task makes no
`TextChatService.TextChannels`, which a live server makes, so a check makes them first.

Next: each part rewritten in Rivet, by the pains it hits, starting with the round and its states,
hits (pain 68) and what runs every frame (pain 69); then played by the owner against the original.

Its sounds are uploaded by Traitor's maker: a place in another game can't play them until they are
uploaded again, as the game's own.
