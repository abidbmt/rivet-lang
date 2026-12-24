# Type aliases: `type Shots = [Player: int]`

A long type was written again wherever it was used.

```rivet,before
let arrows: [Player: [Vector3]] = [:]
let spells: [Player: [Vector3]] = [:]
```

```rivet,new
type Shots = [Player: [Vector3]]

let arrows: Shots = [:]
let spells: Shots = [:]
print(arrows.len() + spells.len())
```
