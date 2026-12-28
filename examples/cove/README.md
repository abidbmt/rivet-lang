# Game 16: Cove

A long beach in the afternoon sun, between the dunes and the sea, with palms, driftwood and a
detector stand. Everyone carries a metal detector. Take it out (1) and walk: it beeps, its lamp
flashes and the bars at the bottom of the screen fill faster the nearer you are to treasure buried
in the sand. Click to dig. Within reach, a chest rises out of the sand and opens on what was down
there: a bottle cap (1 coin), an old coin (5), a silver ring (15), a gold doubloon (40) or, rarely, a
pirate crown (120). Too far, and you get a puff of sand. A dug treasure is buried again somewhere
else 10 seconds later. Coins buy better detectors at the stand's button (60, 200, 600), which hear
treasure from further off: 22, 32, 44 and 60 studs. Coins, finds and the detector are saved, and the
finds name your title, from Beachcomber to Pirate's bane. About 740 lines of Rivet, in eight files:

| File | What it holds |
|---|---|
| [rules.rivet](rules.rivet) | Finds, what each is worth and how often it is buried, detector ranges and prices, beeps by distance, titles, and four tests off Roblox |
| [look.rivet](look.rivet) | Colours |
| [comber.rivet](comber.rivet) | The saved `Comber` with its leaderboard columns, the `Digger` each player is while here, and `upgrade` |
| [beach.rivet](beach.rivet) | The beach, the sea, dunes, palms, driftwood and the detector stand |
| [treasure.rivet](treasure.rivet) | What is buried where, `dig`, the chest that rises and opens, and two tests on Roblox |
| [detector.rivet](detector.rivet) | The detector each new character gets, the beeps, and a test on Roblox |
| [screen.rivet](screen.rivet) | Each player's screen |
| [main.rivet](main.rivet) | The start |

```sh
cd compiler
cargo run -- test ../examples/cove            # all seven off Roblox, the three that reach it on the stand-in server
cargo run -- test ../examples/cove --roblox   # and those three on real Roblox too: digs that pay once, a detector that beeps
cargo run -- place ../examples/cove           # build/place.rbxl: open it in Studio and press Play
```

Saving needs a published place with Studio access to API services on.

The pains it removes ([pains.md](../../pains.md)):

19. **`WaitForChild` can wait forever, and `FindFirstChild` chains need a `nil` check at every step.**
    A character, a player's `Backpack` and `PlayerGui` are Roblox's own children, typed, and what
    may not be there yet is waited for with `await`, which ends if the thing it waits on is
    destroyed and warns with its Rivet line after 5 seconds:

```rivet
on player.CharacterAdded |body| {
    let character = await body as? Character ?? return
    let pack = await player.Backpack ?? return     -- Roblox makes a new one for each character
    make_detector(player, pack)
    character.Humanoid.WalkSpeed = 18
}
```

```rivet
let root = player.Character?.HumanoidRootPart ?? return nil
```

17. **A call waits and the world changes.** A wait gives `nil` when what it waits on is destroyed,
    so a chest that sinks before a slow client has its parts ends the wait instead of holding it:

```rivet
client remote fn unearthed(chest: Model, find: Find) {
    let whole = await chest as? Chest ?? return    -- its parts may reach this client after the model
    whole.Base.Glow.Brightness = 3
}
```

1. **A `nil` you didn't expect.** `player.Character` is `nil` while there is no character or one of
   its parts is missing, so `character.HumanoidRootPart` is never a `nil` by surprise.

It also uses 21 (saving), 40 (the screen follows `Comber.mine` and the beeps), 11 and 16 (`upgrade`
is checked and limited), and 28 (tests, three of them on real Roblox with test players).
