# `empty: true`: a test that begins with an empty game

A test begins once the game's top lines have run, so a test of twenty men found the game's 1,200 there, and each began by clearing them away. Now it says so in its first line, and none of those lines has run: nothing is made, and no timer goes on. A test without it begins as before. [An empty game](../guides/testing.md#an-empty-game)

```rivet,before
entity struct Man {
    at: number
}

for i in 1..600 {
    Man.add(at: i)
}

test("one man") {
    for man in Man {
        Man.remove(man)
    }

    Man.add(at: 0)
    expect(Man.len() == 1)
}
```

```rivet,new
entity struct Man {
    at: number
}

for i in 1..600 {
    Man.add(at: i)
}

test("one man", empty: true) {
    Man.add(at: 0)
    expect(Man.len() == 1)
}
```
