# Each file names its own types

A game that used `rivet.moves` could not have a `Way` of its own: a `pub` type had one name in the whole game, Rivet's framework counted. So a game gave way to names it had never seen, `Doing`, `Plan`, `Hit`. Now each file names its own types, `pub` or not, as it always named its functions. A file that wants both calls one another way with `as`, and an error says whose it means: `expected Way, and this is rivet.moves.Way`. What a save or a place knows by its name still has one name in the whole game: `saved`, `tag`, `input` and `asset` structs, remotes and `synced` names. [Files](../tour/13-files.md)

```rivet,before
use rivet.moves.{Kit, Way}

struct GuardWay {
    to: Vector3
}

fn club(kit: Kit) -> Way {
    kit.move(1).to
}
```

```rivet,new
use rivet.moves.{Kit, Way as BladeWay}

struct Way {
    to: Vector3
}

fn club(kit: Kit) -> BladeWay {
    kit.move(1).to
}
```
