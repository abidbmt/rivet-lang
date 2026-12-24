# Methods on enums

A price for each ore was a function beside the enum, named for it by hand. [Methods](../tour/06-enums.md#methods)

```rivet,before
fn ore_worth(ore: Ore) -> int {
    match ore {
        Stone => 1
        Iron => 5
    }
}
```

```rivet,new
enum Ore {
    Stone
    Iron

    fn worth(self) -> int {
        match self {
            Stone => 1
            Iron => 5
        }
    }
}

print(Ore.Iron.worth())
```
