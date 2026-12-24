# A struct that isn't `pub` is its file's own

Two files of a game could not both have a `struct Body`, though neither showed it to anybody, so one of them became `RoadBody`. Now a struct, an enum, a trait or a `type` that isn't `pub` belongs to its file, as a function always did. `pub` types, `saved` and `player` structs, and remotes still have one name in the whole game: Roblox and saved data know them by it. [Files](../tour/13-files.md)

```rivet,before
-- road.rivet, in a game whose vehicle.rivet has a `Body` too
struct RoadBody {
    weight: int
}
```

```rivet,new
-- road.rivet, in a game whose vehicle.rivet has a `Body` too
struct Body {
    weight: int
}
```
