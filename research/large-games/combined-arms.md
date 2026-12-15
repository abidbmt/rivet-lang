# Combined arms at scale: what its makers struggled with

The study plan.md step 22 asks for before the combined-arms large game ([examples/salient](../../examples/salient/README.md)) starts. Read 15 December 2026. Roblox games first, since they met the same engine. Each difficulty: what was hard, its source and date; whether it holds on Roblox; what Rivet could do.

Most of what the community writes is in forums, not post-mortems. Where a source is a player's report or a fan wiki rather than the makers, it says so.

## On Roblox

**1. Vehicles that Roblox's physics replicates rubber-band past about ten.** "In experiences with 10 or more vehicles that consist of multiple assemblies, the vehicles begin to rubber-band or appear to teleport", from overloaded replication; the only way out named is client-owned vehicles, which lose accurate collisions ([DevForum, 2025-01-15](https://devforum.roblox.com/t/3381709); no staff answer). The replies send a vehicle's state packed in a buffer and rebuild it on each client, "complicated to create manually".
- *Holds on Roblox:* it is Roblox.
- *Rivet:* a vehicle is data on the server, an `entity struct`, and each client draws it from what is sent: the compiler already packs a remote's values (pain 13). What is missing is choosing **who** is sent each vehicle (2, below).

**2. Every player is sent everything.** An RTS of 200+ units found bandwidth its first problem: keep units as data, "send arrays instead of dictionaries", `Vector2int16`, updates about every 10 frames ([DevForum, 2024-12-01](https://devforum.roblox.com/t/3281168)). Hundreds of streamed-in Humanoids "raise my received packet amount ... beyond 60KB/s" ([DevForum](https://devforum.roblox.com/t/1228891)). Arma Reforger's replication streams entities to each connection by range (`RplComponent.EnableStreamingForConnection`, [Enfusion API](https://community.bistudio.com/wikidata/external-data/arma-reforger/ArmaReforgerScriptAPIPublic/interfaceRplComponent.html)).
- *Holds on Roblox:* Roblox streams Instances by range, but a game's own remotes go to whoever it names, so bytes grow with players times things.
- *Rivet:* a **new pain**: what each player is sent of the game's own state is picked by hand. A `synced var` goes to everyone. A form that sends each player the part of a list near them, packed, newest only, would answer it. Salient writes it by hand first (`near.rivet`), so the form is judged on that code.

**3. A driver's VehicleSeat sends 4 to 6 kbps.** Holding WASD in a VehicleSeat "more than halves the game's network budget and therefore the total player count per server"; staff, 2025-09-10: "added this report to our list of network physics optimization work" ([DevForum, 2025-06-18](https://devforum.roblox.com/t/3752070)).
- *Holds on Roblox:* yes, until Roblox fixes it (platform watch).
- *Rivet:* an `input struct` already sends a `number` at most 20 times a second, only when it changes. Salient drives with one, with no VehicleSeat, and the bytes are measured.

**4. A server holds 200 players; 700 was a beta that closed.** Everyone may make 200-player servers, with "some performance issues" (Roblox, [2023-04-13](https://devforum.roblox.com/t/2294621)); the 700-player allow-list: "not touching that allow-list anymore because that feature is not stable enough to expand at this time" ([DevForum, 2025-05-29](https://devforum.roblox.com/t/3669484), a reply that reads as internal, with no staff badge).
- *Holds on Roblox:* only Roblox can change it: the platform watch.
- *Rivet:* the target for limit 3 is a full server of 200.

**5. A map too big for one server is split into servers.** Waterloo runs each sector of its map on a server of its own, about 350 players each, 1,500 at monthly events ([GamePressure, 2021-02-22](https://www.gamepressure.com/newsroom/roblox-fan-made-recreation-of-battle-of-waterloo/za2dca)). Foxhole does the same off Roblox: one hex a server, and "I sometimes had to wait in a queue for a few minutes" at the busiest borders ([PC Gamer](https://www.pcgamer.com/its-finally-time-to-try-foxhole-the-tremendous-war-mmo-hitting-10-tomorrow)).
- *Holds on Roblox:* yes; moving players between servers is teleports (pain 51) and sharing a war's state is memory stores and MessagingService (pain 52).
- *Rivet:* no form today. A later stage of Salient: one front, several servers.

**6. A server's cost falls with simpler hitboxes.** Blackhawk Rescue Mission 5's 7.0.4: every vehicle's hitbox lowered in fidelity "for more accurate bullet impacts and decreasing their server performance impact"; 7.0.1: "Attempted to improve server networking performance (more testing required)"; memory near 5 GB at full settings ([fan wiki and NamuWiki](https://roblox-blackhawk-rescue-mission-5.fandom.com/f/t/Updates%20and%20Patch%20Notes), not the makers).
- *Holds on Roblox:* yes.
- *Rivet:* nothing new: Salient's hulls are a few boxes, as data.

**7. Streamed parts leave as `nil` and come back changed.** A streamed-out instance is "parented to nil" ([Creator Hub, streaming](https://create.roblox.com/docs/workspace/streaming)); a model's `PrimaryPart` stays `nil` after it streams back ([DevForum](https://devforum.roblox.com/t/821359)); client-side attributes are lost ([DevForum](https://devforum.roblox.com/t/3837528)).
- *Holds on Roblox:* yes, for any huge map.
- *Rivet:* mostly answered: a tag struct's Instance field reads `nil` until it streams in, `await` waits for it (pain 19). Salient's objectives and vehicles are data, drawn by each client, so nothing of theirs streams.

**8. Server-side raycasts miss what the shooter hit.** Server-only raycasting is the secure way, but "hits show on the client and miss on the server" with latency; the fix is rewinding players to when the shot was fired, and "the server can't get an accurate ping" ([DevForum](https://devforum.roblox.com/t/168495), [DevForum](https://devforum.roblox.com/t/4023578)). A remote for every bullet strains the server ([DevForum](https://devforum.roblox.com/t/820131)).
- *Holds on Roblox:* yes.
- *Rivet:* a shot carries a `Moment` the client read, which every side shares, so the server rewinds to the shooter's moment without guessing ping. A **new pain**: judging a hit where the shooter saw it is written by hand. Salient writes the history and the rewind by hand (`near.rivet`, `guns.rivet`).

**9. Work over cores costs more than it saves when data crosses.** "SharedTables are slower than normal Luau tables", about 10x, a third of it synchronisation ([Parallel Luau v2, Roblox, 2023](https://devforum.roblox.com/t/2399970)); message passing was chosen on purpose.
- *Holds on Roblox:* yes.
- *Rivet:* pain 64, no form yet. Salient measures its step first: work over cores comes in when the step needs it.

## Off Roblox

**10. A shell's path differs between client and server.** War Thunder: client and server now "use the same time sampling rate", so the client's trajectory "will no longer depend on your client's FPS", matching "in 99% of cases" ([War Thunder, 2017-10-06](https://warthunder.com/en/news/5005-development-shell-and-bullet-synchronization-en)). DCS players report missiles that "are not network-synchronized like aircraft or ground units", so most hits show as misses ([DCS forum, 2025](https://forum.dcs.world/topic/380436-weapons-desync/), a player's report).
- *Holds on Roblox:* yes, wherever both sides fly a projectile.
- *Rivet:* one function, with neither side's mark, runs on both (pain 15), stepped on a fixed step. Salient flies a round with `fly_round` on the server and the client alike, at 1/60 s steps, whatever the frame rate. Roblox's `BindToSimulation` and Rivet's planned `every_frame` would give it its own form.

**11. Nobody could test a full server before players filled one.** Squad, 2023: testing server performance was hard because few tools exist at its scale, so the team built its own scale-testing setup ([Squad Q&A, 2023-09](https://www.joinsquad.com/archive/squad-developer-q-a-september-2023-f5848)).
- *Holds on Roblox:* yes: Studio's test server holds a few local players.
- *Rivet:* `rivet test` already plays test players with `join`. Salient's bench joins 200 of them and moves them, and times the server's step and counts each player's bytes, which limit 3 asks for.

**12. More players made a worse game.** Battlefield 2042's 128 players: "too much overall travel time" and fights over flags "too chaotic"; Breakthrough went back to 64 ([PC Gamer](https://pcgamer.com/battlefield-2042-gets-antsy-about-whether-128-players-is-a-good-idea-after-all), [GameRant](https://gamerant.com/battlefield-2042-removing-128-player-mode/)).
- *Holds on Roblox:* a design lesson.
- *Rivet:* nothing. Salient answers it as Squad does: rally points, forward bases and transport put players near the fight, and the front is a line of points taken in order.

**13. A war that wouldn't end.** Foxhole's Charlie war ran over 70 days and 9 million deaths, and the makers cut the victory points needed mid-war ([GamePressure](https://www.gamepressure.com/newsroom/70-days-and-9-million-deaths-dev-had-to-stop-mmo-game-war-on-stea/zc78d9)).
- *Holds on Roblox:* yes, and changing a rule there means publishing (pain 54).
- *Rivet:* nothing new: pain 54. Salient's tickets and timers are `let`s in one file of rules.

**14. A server's frame caps everyone's.** In Arma, "client FPS ... is capped by the server's FPS"; headless clients take AI off the server ([BI feedback tracker](https://feedback.bistudio.com/T163732), a player's report; [BI wiki](https://community.bistudio.com/wiki/Arma_3_Headless_Client)).
- *Holds on Roblox:* a slow server step delays every remote and every replicated part.
- *Rivet:* a handler past 4 ms is reported already. The full-server bench (11) times the whole step.

**15. The one who moves sees first.** Tarkov kicked players at 250 ms or more to cut peeker's advantage ([mein-mmo](https://mein-mmo.de/en/escape-from-tarkov-wants-to-punish-cheaters-could-affect-many-innocents,490276)); Riot's account of where it comes from ([Riot, Valorant](https://www.riotgames.com/en/news/peeking-valorants-netcode)).
- *Holds on Roblox:* yes.
- *Rivet:* nothing; the rewind (8) limits how far back the server goes, 0.3 s in Salient.

**16. Where to spend players.** DCS players suggest capping servers at 20 to 25 and filling the world with AI ([DCS forum](https://forum.dcs.world/topic/229616-reportedlatest-ob-massive-desync-issues-on-large-and-small-missions), a player's opinion); PlanetSide 2 held 1,158 in one battle ([Wikipedia](https://en.wikipedia.org/wiki/PlanetSide_2)).
- *Holds on Roblox:* the 200 cap (4) decides.
- *Rivet:* nothing.

## What joins the pain list

One new pain, 73 in plan.md's list since Salient's first stage, and one the tactical shooter's study found too ([traitor.md](traitor.md)), 68:

- **73. What each player is sent is picked by hand.** A game's own state goes to every player, or the game picks per player and packs by hand, so bytes grow with players times things.
- **68. A hit is judged where the shooter saw it only by hand.** The server keeps where everyone was and rewinds to the shot, with history kept and trimmed by hand.

## What Salient's first stage met in Rivet

Written as Salient was, each with the line that worked around it. None blocked it; each is for the next condensing pass to weigh.

- A line that starts with `.Same` continues the line before it, so a case alone at a line's start is written `Change.Same`.
- No tuple assignment: `(a, b) = f()` is `let (x, y) = f()` and two assignments.
- An enum whose cases hold values can't be compared with `==`: `Outcome` has `winner()` for it.
- `CFrame.PointToObjectSpace` comes back `any`; `frame.Inverse() * v` is typed.
- A field's default can't read another file's `let`, nor a color constant: written as the number or the `Color3`.
- `?? { block }` is not allowed: a helper that gives `string?` and `?? return "..."`.
- `return tell(...)` is an error, since `tell` gives nothing: `tell(...)` then `return`.
- `use` is a keyword, so a field can't be named it (`work`).
- A `synced var` can't start from a function's value: it starts empty and `start_match` fills it.
- `nil` in a pattern is planned, not built: `if let`.
- A file's top-level `on` handlers count as its start-time code for the order of files, so every handler went to main.rivet as a `pub fn` it calls.
- `int += Supply` says "can't be divided", which names the wrong thing: the field became `Supply`.
- `RaycastParams(...)` with properties isn't taken: `RaycastParams.new()` and each field set.
- The stand-in server has no `CFrame.Lerp`, `Vector3.Lerp`, nor a ray at a `WedgePart`: `math.lerp` per axis, and slopes as tilted parts.
- An `input struct` can't send only in a state: the truck's wheel is a client input struct and a `steer` remote.
- A `client struct` isn't a form: a plain struct, used only by client code.
- A remote called from a function of a test file is read as a client's call, without the player: the test's own lines call it.

## What goes to the platform watch

- The 200-player cap and the closed 700-player beta (4).
- VehicleSeat's input traffic, on Roblox's list since 2025-09-10 (3).
