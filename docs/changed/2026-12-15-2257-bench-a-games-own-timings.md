# `bench`: a game's own timings

A timing was a script around `os.clock()`, thrown away after. `rivet bench` runs these, and `rivet test` keeps them working.

```luau,before
local started = os.clock()

for i = 1, 1000 do
	carve(i)
end

print((os.clock() - started) / 1000)
```

```rivet,new
fn carve(seed: int) -> int {
    seed * 31 % 7
}

bench("carving") {
    var seed = 1

    measure {
        seed = carve(seed) + 1
    }

    expect(seed > 0)
}
```
