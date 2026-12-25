# An `if` in a screen stays while its answer does

`if picked.len() > 0 { ... }` destroyed its labels and made new ones each time `picked` was set, also from three squads to three. A game that set it every frame never showed them. Now the block is made again only when the answer changes, so a name may be set as often as you like, with no test around it. So it is with `if let`, with `match`, and with the rows of a `for`. [Lists and choices](../guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
client var picked: [int] = []

client fn keys() -> Frame {
    Frame() {
        if picked.len() > 0 {
            TextLabel(Text: "{picked.len()} picked")
        }
    }
}

client fn look_ahead(is_gone: fn(int) -> bool) {
    if picked.any(|id| is_gone(id)) {
        picked = picked.filter(|id| not is_gone(id))
    }
}
```

```rivet,new
client var picked: [int] = []

client fn keys() -> Frame {
    Frame() {
        if picked.len() > 0 {
            TextLabel(Text: "{picked.len()} picked")
        }
    }
}

client fn look_ahead(is_gone: fn(int) -> bool) {
    picked = picked.filter(|id| not is_gone(id))
}
```
