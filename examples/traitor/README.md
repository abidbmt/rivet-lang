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
[research/large-games/traitor.md](../../research/large-games/traitor.md), pains 68 to 70.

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

Rewritten in Rivet so far, each in place of the Luau it names, which is gone:

| File | What it does | Was |
|---|---|---|
| [remotes.rivet](remotes.rivet) | the two remote folders, checked once at start for the remotes in them | `ReplicatedStorage.Remotes.ClientServer.Crouch` read in each script |
| [character.rivet](character.rivet) | a player's crouch, as an attribute on the Humanoid | `Character/CrouchedStatus` |
| [camera.rivet](camera.rivet) | where each player looks, sent to the others, at most 20 times a second | `Character/ReplicateCameraJoints` |
| [chat.rivet](chat.rivet) | the joined and left lines, as `Rich` text | `Chat/JoinMessage` |
| [maps.rivet](maps.rivet) | the list of maps the clients read | `ReplicateMapList` |
| [settings.rivet](settings.rivet) | a player's settings saved, refused past 10,000 characters | `PlayerData/SaveData` |

Next: each part rewritten in Rivet, by the pains it hits, starting with the round and its states,
hits (pain 68) and what runs every frame (pain 69); then played by the owner against the original.

Its sounds are uploaded by Traitor's maker: a place in another game can't play them until they are
uploaded again, as the game's own.
