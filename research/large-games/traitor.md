# What makers of hidden-role and tactical shooters struggled with

Read on 15 December 2026 for plan step 22's tactical shooter, before any of Traitor! is ported. Traitor is the game ported; its kind's games ([../large-games.md](../large-games.md)) are Counter-Strike, Rainbow Six Siege, Call of Duty, Insurgency Sandstorm, Escape from Tarkov, PUBG, Fortnite, Redliner and Project Apex (Roblox), and Traitor's own ancestor, Garry's Mod's Trouble in Terrorist Town.

Roblox's sources come first, since they met the same engine, and the first of them is Traitor itself: [Skekdog/Traitor](https://github.com/Skekdog/Traitor/tree/af1798d8adf577623cd0dd06b52e8d8dd035a6c0) (MPL-2.0, 2024-04-27 to 2026-12-02, 4,038 commits, 864 whose message says "fix") and its round library, [Skekdog/RoundRule](https://github.com/Skekdog/RoundRule/tree/87a817a2173cd203fbdb64d29636bdc063943c31) (MIT, 728 commits, 95 fixes, 4,254 lines), a git submodule the game needs and whose README opens: "The second evolution of RoundHandler, because apparently it's quite hard to get right." Every fix message of both was read. Then the DevForum's threads on judging hits, Roblox's own laser tag tutorial, and the makers of the other games: Riot on VALORANT, Ubisoft on Siege, Valve's patch notes for Counter-Strike 2, Blizzard's GDC talk on Overwatch and the creator of Trouble in Terrorist Town. Neither Redliner's nor Project Apex's developers have a post the search found.

Each difficulty: what was hard, with its source and date; whether it holds on Roblox; what Anvil could do.

## Rounds and what they leave behind

**1. A round's and a life's state carries over.** Traitor's history has 18 of the 26 fixes [lives.md](../lives.md) sorts as a life's or a round's leftovers: red-handed marks, highlights, role colours, spectating, a disguise, the ammo bar, the inventory, grenades in hand before a round, a round ending twice. RoundRule adds more: "fix much participant state carrying over when spawning" ([4a52a6e](https://github.com/Skekdog/RoundRule/commit/4a52a6e), 2025-09-29), "fix corpses not disappearing on respawn" ([74ee97b](https://github.com/Skekdog/RoundRule/commit/74ee97b), 2026-04-04), "fix dc'ed participant corpses not being removed" ([8038e99](https://github.com/Skekdog/RoundRule/commit/8038e99), 2026-02-18).
- *On Roblox:* holds. Nothing ends a round's things but the game's own list ([ResetRound.luau](https://github.com/Skekdog/Traitor/blob/af1798d8adf577623cd0dd06b52e8d8dd035a6c0/Source/Shared/LocalState/ResetRound.luau)).
- *Anvil:* pain 45, already researched; `@life` and its round form land with the lives thread. Traitor is the game that form must carry: its `ResetRound` list and RoundRule's `Participant` are the test.

**2. A player who leaves is a death the round forgets.** "fix onDeath() not triggering on disconnect" ([c9fa142](https://github.com/Skekdog/RoundRule/commit/c9fa142), 2026-10-31), "fix round not ending when final player disconnects" ([d59708f](https://github.com/Skekdog/RoundRule/commit/d59708f), 2025-07-24), "fix disconnected players not being counted properly in pregame phase" ([87a817a](https://github.com/Skekdog/RoundRule/commit/87a817a), 2026-10-31): three paths out of a round (death, leaving, the round ending), each handled where it was remembered.
- *On Roblox:* holds. `Humanoid.Died` and `Players.PlayerRemoving` are separate events.
- *Anvil:* the framework. A round's participant ends one way, whichever of the three ended it, so the win check and the death handlers see one event. Pain 45 again.

**3. The win check runs at the wrong time.** "fix gamemode loading checking for eq not geq for minimum players" ([34dadaf](https://github.com/Skekdog/RoundRule/commit/34dadaf), 2026-02-19), "maybe fix stomp suicide kills not always resulting in traitor wins" ([f64787dd](https://github.com/Skekdog/Traitor/commit/f64787dd), 2026-10-31), "traitor: fix traitors receiving bonus score for dead traitors" ([11fbdd99](https://github.com/Skekdog/Traitor/commit/11fbdd99), 2026-03-22).
- *On Roblox:* holds; it is the game's logic.
- *Anvil:* a check. A round's phases are an enum with a `match` that must cover every phase (pain 60); the win check is a function of the participants alone, so `anvil test` runs it off Roblox on every combination of roles and deaths, which is how these would have been found.

## Hits and what the server trusts

**4. The server can't see the world as the shooter saw it.** Riot, "Peeking into VALORANT's Netcode", Matt deWet and David Straily, 2020-07-28 ([riotgames.com](https://www.riotgames.com/en/news/peeking-valorants-netcode)): players see others where they were, so "the server rewinds" to the time the client sent, with the rewind capped so a high-ping player can't kill someone already in cover. Roblox has no rewind: "Lag compensation with hitscan revisited", 2020-09-09 ([763848](https://devforum.roblox.com/t/lag-compensation-with-hitscan-revisited/763848)), concludes it is "not the easiest thing in the world" with little control of the network, though 60 frames of 20 players' CFrames is about 57 KB. Roblox's laser tag tutorial ([detect hits](https://create.roblox.com/docs/tutorials/curriculums/gameplay-scripting/detect-hits)) detects on the client and checks on the server, against where players are now: the angle, the shooter near the origin, the target near the end, nothing in between. Traitor does the same ([Checks.luau](https://github.com/Skekdog/Traitor/blob/af1798d8adf577623cd0dd06b52e8d8dd035a6c0/Source/API/Item/Behaviour/Checks.luau)): a target within 10 studs of the hit, the shooter's head within 15 studs plus its speed, a raycast against the map's static parts.
- *On Roblox:* holds. The engine keeps no history and interpolates other players on each client.
- *Anvil:* the framework. A history of each character's root, kept by the server a frame at a time, and a check that reads it at the shot's time from `GetServerTimeNow`, capped as Riot caps it. This is the plan's "server judging hits as the shooter saw them", and joins the pain list as 68.

**5. Hand-tuned checks reject good hits, and then the client and server disagree.** "fix hit rejects due to unnormalised hit normals" ([ad5def84](https://github.com/Skekdog/Traitor/commit/ad5def84), 2026-01-24), "seemingly fixed a lot of hit rejects: StaticObscured" ([11ef287e](https://github.com/Skekdog/Traitor/commit/11ef287e), 2025-12-03), "fix over-zealous max distance checks" ([8399ef65](https://github.com/Skekdog/Traitor/commit/8399ef65), 2026-01-17), "fix ammo desync on hit reject" ([f573e15c](https://github.com/Skekdog/Traitor/commit/f573e15c), 2026-04-16), "fix incorrect hit rejection logging" ([2677016f](https://github.com/Skekdog/Traitor/commit/2677016f), 2026-01-24).
- *On Roblox:* holds.
- *Anvil:* a check and the tools. A remote's values are checked by type already (pain 11); a rejected call that the client already acted on (ammo spent) is the client predicting, which Anvil could name: a client change the server can refuse, undone when it does. Rejections are lines `anvil logs` shows with the check that failed (pain 55).

**6. A client predicts a door, and the two drift.** "maybe fixed some sliding door desync" ([f46044c0](https://github.com/Skekdog/Traitor/commit/f46044c0), 2026-01-01), "fixed local door simulation requiring server" ([882db10f](https://github.com/Skekdog/Traitor/commit/882db10f), 2025-10-04), "maybe fixed door flickering" ([2fa1e99f](https://github.com/Skekdog/Traitor/commit/2fa1e99f), 2025-10-05), "fix door spamming leading to chest inversion" ([89f3d492](https://github.com/Skekdog/Traitor/commit/89f3d492), 2025-10-07). Riot's answer for movement is the same shape: the server is the authority, corrections go only to the player who mispredicted.
- *On Roblox:* holds.
- *Anvil:* the framework. A value the server owns, shown at once on the client that changed it and set back if the server says otherwise; Traitor's doors are its first user.

**7. What the server sends arrives in a different order from what it replicates.** Traitor turned Roblox's next-generation replication on and off ([5ca32759](https://github.com/Skekdog/Traitor/commit/5ca32759), off, 2026-04-30; [213c4d2a](https://github.com/Skekdog/Traitor/commit/213c4d2a), on, 2026-07-12) and had to make each screen "next gen replication compliant": the round's end screen stopped reading attributes the server had set and took what it shows from the remote's own values ([96f5d423](https://github.com/Skekdog/Traitor/commit/96f5d423), 2026-07-12), and the round failed to load with a game mode ([bf10812a](https://github.com/Skekdog/Traitor/commit/bf10812a), 2026-07-23).
- *On Roblox:* holds. A remote and a property change made in one step need not arrive together.
- *Anvil:* a form, already half there. A remote carries what the client needs, typed; the `.mine` mirror and the server's state should come with the event that changed them, never apart. Watched in the platform log as replication changes.

**8. Frame rate changes how the game plays.** "fix recoil being tied to fps" ([f76ebf30](https://github.com/Skekdog/Traitor/commit/f76ebf30), 2024-07-25), "fix viewmodel recoil dependent on fps" ([d8392f8d](https://github.com/Skekdog/Traitor/commit/d8392f8d), 2025-07-23), "fix freecam ROTATION still being framerate dependent" ([a17aee84](https://github.com/Skekdog/Traitor/commit/a17aee84), 2025-07-24), "noclip respects fps" ([2a153228](https://github.com/Skekdog/Traitor/commit/2a153228), 2025-07-21), "fix FPS-dependent swimming" ([7b225e88](https://github.com/Skekdog/Traitor/commit/7b225e88), 2025-12-06), whose fix scales a velocity by `(1 / 60) / dt`. VALORANT runs every client and server on the same fixed 128 steps a second for this reason (Riot, above); Overwatch on fixed 16 ms command frames (Tim Ford, "Overwatch Gameplay Architecture and Netcode", GDC 2017, [GDC Vault](https://gdcvault.com/play/1024001)).
- *On Roblox:* holds. Clients run at 60, 144 or 240 frames a second, and code on `RenderStepped` or `Heartbeat` runs once a frame.
- *Anvil:* a check. A value changed every frame by an amount that isn't scaled by the frame's time is a warning, in `every frame` handlers; a fixed step (`every 1/60`) is a form. Joins the pain list as 69.

## Hidden roles

**9. Players find ways to tell who the traitor is.** The creator of Trouble in Terrorist Town, interviewed by Facepunch, 2018-02-16 ([Garry's Mod stories](https://gmod.facepunch.com/news/gmod-stories--trouble-in-terro)): players threw weapons to see who picked them up, so pickups were changed to give traitors "plausible deniability". In Traitor every client has the whole round's state the server sends, and what a client may know of others' roles is kept by hand: "fix dead quick chats visible to living players" ([c267ceaf](https://github.com/Skekdog/Traitor/commit/c267ceaf), 2026-02-20), "fix inverted chat perms" ([1d584e2d](https://github.com/Skekdog/Traitor/commit/1d584e2d), 2026-02-20), "framed: fix target checker not visible to other players" ([551e2ec2](https://github.com/Skekdog/Traitor/commit/551e2ec2), 2025-09-28).
- *On Roblox:* holds. Anything sent to a client can be read (pain 57).
- *Anvil:* a check. What each player may see of another's role is a rule the remotes and the mirror are checked against: a field marked for its owner (or its team) is never sent to anyone else. Pain 57, with Traitor as its first game.

**10. Griefing is a design problem, not a code one.** The same interview: karma was "his attempt" to let the game moderate itself, and trolls are "a problem I have not been able to solve". Traitor has karma too (the `Karma` attribute its player list reads).
- *On Roblox:* holds.
- *Anvil:* nothing; it is the game's design. The port keeps karma as it is.

## The engine and the platform

**11. Roblox changes under a live game.** "fix swim zones cuz roblox broke them" ([1d3eeff4](https://github.com/Skekdog/Traitor/commit/1d3eeff4), 2026-04-08), "fix ui which was broken by roblox" ([59202fb5](https://github.com/Skekdog/Traitor/commit/59202fb5), 2025-09-24), and the README holds the Luau character controller back for four engine bugs (bounciness, UI sinking input, an error on death, an error on platform stand).
- *On Roblox:* holds.
- *Anvil:* pain 67, already: `anvil test --roblox --next`. The engine bugs go to the platform watch: Traitor's `ccl` branch waits on them.

**12. A fork of Roblox's player scripts.** Traitor carries the whole PlayerModule, 11,898 lines with its loader, to change the camera and controls ([player-scripts.md](../player-scripts.md)).
- *On Roblox:* holds.
- *Anvil:* pain 42, already researched. The port keeps the fork as Luau in `place/` until Anvil's camera and controls do what Traitor's changes do; then those changes are Anvil and the fork goes.

**13. Freezing every table broke the game for a day.** "freeze all module tables" ([c7a67222](https://github.com/Skekdog/Traitor/commit/c7a67222), 2026-03-22), then the same day "fix framed errors due to the great freezing" and "fix more table freeze errors", and "don't freeze profile" a week later.
- *On Roblox:* holds. `table.freeze` is checked when a write runs, not before.
- *Anvil:* already answered. A `let` can't be set and a struct's fields are `var` only where written so, checked as Anvil compiles (pains 3, 27).

**14. A map's scripts run before the map has loaded.** "fix map scripts starting before map finishes loading" ([8882754](https://github.com/Skekdog/RoundRule/commit/8882754), 2025-10-31), "fix map scripts running before map has loaded" ([e02cdcd](https://github.com/Skekdog/RoundRule/commit/e02cdcd), 2025-11-02), "fix client map loading" ([33f71771](https://github.com/Skekdog/Traitor/commit/33f71771), 2025-10-31): 67 of Traitor's messages say map loading or loading.
- *On Roblox:* holds. A model cloned into the Workspace reaches each client in pieces.
- *Anvil:* pains 19 and 24. A map is a typed struct of the parts it must have (an asset struct), read once it is whole.

**15. Maps and items by others run against the game's own code.** Traitor exposes an API for map makers (`Source/API`, a Labs place and an SDK published from Lune: 58 messages say compat, SDK or Labs), and keeps a compatibility layer for maps made for another game, "TT2 Compat"; "fix door compat, this fixes asylum one-way doors" ([9a99f0dc](https://github.com/Skekdog/Traitor/commit/9a99f0dc), 2025-10-04). The TTT creator, in the same interview, would clean up his rushed code but changes "could break community addons".
- *On Roblox:* holds.
- *Anvil:* the tools. Anvil already writes typed modules beside a game for Luau that requires it (`tests/requires/`); a game's API for others is those modules, and a change that breaks one is a change of the module's types, which `anvil check` can compare with the last published. Joins the pain list as 70.

**16. Every device needs its own fix.** 75 of Traitor's messages name gamepads, touch, consoles or phones: "fix inventory on gamepads" ([d4b9a263](https://github.com/Skekdog/Traitor/commit/d4b9a263), 2026-08-11), "fix gui selection activating on touchscreen" ([76789e8f](https://github.com/Skekdog/Traitor/commit/76789e8f), 2026-08-26), "fix game not loading on consoles" ([2fbdc352](https://github.com/Skekdog/Traitor/commit/2fbdc352), 2025-10-07).
- *On Roblox:* holds.
- *Anvil:* pain 41, already.

**17. Errors in the live game are invisible.** Traitor puts every warning and error into every player's chat outside Studio ([live.md](../live.md)); 119 messages say "error".
- *On Roblox:* holds.
- *Anvil:* pain 55, `anvil errors` and `anvil logs`, already.

## The other games

**18. Tick rate and its cost.** Riot: 128 ticks a second means a frame in 7.8125 ms, and "a single game would take up an entire CPU core" until they cut the server's work ([VALORANT's 128-Tick Servers](https://technology.riotgames.com/news/valorants-128-tick-servers)). Ubisoft's Siege ran at 30 updates a second when its developers took questions on hit detection ([PC Gamer](https://www.pcgamer.com/rainbow-six-siege-ama-addresses-hit-detection-issues/)).
- *On Roblox:* the engine sets it: physics at 240 Hz, scripts at 60, replication its own.
- *Anvil:* the speed bar. A full server's step is measured for each large game played by many (limit 3); a tactical shooter's is its hit checks and history at 60 a second.

**19. What the shooter sees and hears must come at once.** Counter-Strike 2's patch of November 2023 made "visual and audio feedback from sub-tick input" render on the next frame, and synchronised the server's and clients' random numbers for spread so tracers match the server ([blix.gg](https://blix.gg/?p=7341), quoting Valve's notes). Traitor replicates muzzle flash, recoil and sounds by hand ([53b3fdbe](https://github.com/Skekdog/Traitor/commit/53b3fdbe), [349809bc](https://github.com/Skekdog/Traitor/commit/349809bc), [5119c0e9](https://github.com/Skekdog/Traitor/commit/5119c0e9), April 2026).
- *On Roblox:* holds.
- *Anvil:* a form. A random stream seeded by the server and sent with the round makes the spread the same on both; an effect played on the shooter's client at once and on the others' through the server is one call, not two remotes.

**20. Rushed anti-cheat brings bugs.** Among Us, autumn 2020: "rushing anti-hacks is what caused the bugs", Innersloth's Forest Willard ([Sportskeeda](https://www.sportskeeda.com/among-us/news-among-us-server-updated-catch-hackers)).
- *On Roblox:* holds.
- *Anvil:* the checks a remote gets are the compiler's (pain 11), the same for every remote, tested once.

## What this changes

Joins the pain list (plan.md, after 67):

- **68.** The server can't see the world as a shooter saw it: Roblox keeps no history to rewind, so hits are judged by hand-tuned distances against where players are now.
- **69.** Code run every frame that forgets the frame's length plays differently at each frame rate.
- **70.** Maps and items made by others run against a game's own code, and a change to it breaks them.

To the platform watch: the four engine bugs holding back the Luau character controller (Traitor's README), and next-generation replication's order of remotes and properties.

For the port: Traitor is ported whole, as plan step 22 says; its feature list is the original. Its parts, in lines of Luau: game definitions (modes, roles, items, interactables) 12,271; the PlayerModule fork 11,898; the server 5,459; screens 4,280; the API for map makers 3,100; developer tools 2,334; settings 1,883; actions 1,524; local state 1,281; combat 1,112; RoundRule 4,254; the rest under 1,000 each. Eight maps, all given "with absolutely no limitations on their usage" ([CREDITS.md](https://github.com/Skekdog/Traitor/blob/af1798d8adf577623cd0dd06b52e8d8dd035a6c0/CREDITS.md)). Difficulties 1 to 9 name what the port's Anvil must carry, and each is checked on the ported code as it lands.
