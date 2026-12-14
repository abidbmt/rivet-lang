# Game 15: Regatta

A lake at sunset with a sandy shore, a wooden dock and eight lanes marked by red buoys, out to a
gold finish line 240 studs away. Draw a boat on your screen: a hull (a free raft of 3 slots, a sloop
of 5 for 20 coins, a clipper of 7 for 60), then sails, oars, a flag and a lantern into its slots.
The screen shows what it costs and how fast it goes in today's wind. Press Launch, and the dock
builds it in the next free lane. Every race has its own wind, from calm to a gale: sails pull with
the wind, oars row the same in any. After 25 seconds the race starts, gusts push each boat a little
each second, and the first three home win 60, 35 and 20 coins, the rest 8. Coins, races and wins are
saved. About 720 lines of Rivet, in seven files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Hulls, fittings, the `Design`, costs, the dock's checks, speed in a wind, prizes, and five tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [captain.rivet](captain.rivet) | The saved `Captain`, the note on each screen, and the leaderboard |
| [water.rivet](water.rivet) | The lake, the dock and the buoys, and each boat built from its design |
| [race.rivet](race.rivet) | `launch`, the races one after another, and three tests on Roblox |
| [screen.rivet](screen.rivet) | Each player's screen, where they draw the boat |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/regatta            # all eight off Roblox, the three that reach it on the stand-in server
cargo run -- test ../examples/regatta --roblox   # and those three on real Roblox too, a whole race among them
cargo run -- place ../examples/regatta           # build/place.rbxl: open it in Studio and press Play
python3 ../tests/roblox/run.py regatta           # the screen on Roblox: draw a boat, press Launch, see it built
```

Saving needs a published place with Studio access to API services on.

The pains it removes (plan.md):

3. **Types are checked only in Studio, never in the running game.** What a client sends is checked
   on the server against its Rivet type, all the way in, before `launch` runs:

```rivet
pub enum Fitting {
    Sail(height: int)
    Oars(pairs: int)
    Flag(color: Color3)
    Lantern
}

pub struct Design {
    name: string?
    hull: Hull
    fittings: [Fitting]
}

@limit(per_second: 1)
pub server remote fn launch(player: Player, design: Design) {
    let captain = Captain.of(player) ?? return
    ...
    match check(design, captain.coins) {
        Ok(price) => { ... }
        Err(why) => tell(player, why)
    }
}
```

```luau
-- what it replaces: the server's check of the same value, by hand
remote.OnServerEvent:Connect(function(player, design)
	if type(design) ~= "table" then return end
	if design.name ~= nil and (type(design.name) ~= "string" or not utf8.len(design.name) or #design.name > 800) then return end
	if design.hull ~= "Raft" and design.hull ~= "Sloop" and design.hull ~= "Clipper" then return end
	if type(design.fittings) ~= "table" or #design.fittings > 200 then return end
	for i, f in design.fittings do
		if type(i) ~= "number" or type(f) ~= "table" then return end
		if f[1] == "Sail" or f[1] == "Oars" then
			if type(f[2]) ~= "number" or f[2] % 1 ~= 0 or f[2] ~= f[2] then return end
		elseif f[1] == "Flag" then
			if typeof(f[2]) ~= "Color3" or f[2].R ~= f[2].R or f[2].G ~= f[2].G or f[2].B ~= f[2].B then return end
		elseif f[1] ~= "Lantern" then
			return
		end
	end
	-- and still a key nobody reads, a hole in the list or a 10,000-item list gets through
	launch(player, design)
end)
```

4. **No real cases with data.** A `Fitting` is a case with its own values, sent from the client and
   matched on the server, and every `match` covers every case. The race's `Stage` goes the other way,
   to every screen: `.Racing(wind: 3, seconds: 12, finished: 1, boats: 4)`.

11. **A client can send a remote anything.** The client's values go packed into one buffer laid out
    by the type, and the server's reading takes back only what the type allows: a case past the last,
    a NaN colour, a list past 200 items or past the bytes sent, a byte left over, a table instead of a
    buffer are all dropped without an error. The design above is 25 bytes.

It also uses what earlier games built: saved structs (21), `@limit` (16), Results (8), generic
functions (10, `without_last`), screens that follow a `var` (40), and tests on Roblox with test
players (28).
