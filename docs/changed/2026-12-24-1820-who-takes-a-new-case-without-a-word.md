# Who takes a new case without a word

Two helpers added a case to a game's enum, and code that asked for one case took the new one as "the other". No form changes. `rivet uses Verb` now lists each such place, the editor shows them on a case, and `rivet check` says how many there are when a new case breaks a `match`. In a `match` on an enum, name the cases and leave `_` out. [Writing Rivet well](../style.md#choices)

```rivet,before
enum Verb {
    Go
    Hold
}

fn color_of(verb: Verb) -> Color3 {
    if verb == .Go {
        Color3.fromRGB(80, 140, 255)
    } else {
        Color3.fromRGB(230, 80, 80)
    }
}

print(color_of(.Hold))
```

```rivet
enum Verb {
    Go
    Hold
}

fn color_of(verb: Verb) -> Color3 {
    match verb {
        Go => Color3.fromRGB(80, 140, 255)
        Hold => Color3.fromRGB(230, 80, 80)
    }
}

print(color_of(.Hold))
```

Two actions of one `input struct` with the same key or button warn too, since one press does both. Two that are never wanted at once, a driver's and a gunner's, each go in an `input struct` of their own.
