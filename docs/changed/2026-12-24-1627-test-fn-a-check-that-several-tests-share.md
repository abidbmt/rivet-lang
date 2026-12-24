# `test fn`: a check that several tests share

`expect`, `join` and `press` went only straight in a `test`. So a check that nine tests of the depot share gave back a string, and each test compared it with an empty one. A `test fn` holds them itself, and a failure names its line, both values and the test's line. The game is built without it. [A check that several tests share](../guides/testing.md#a-check-that-several-tests-share)

```rivet,before
struct Run {
    left: int
    slowest: number

    fn wrong(self, at_most: number) -> string {
        if self.left > 0 {
            return "{self.left} were left behind"
        }

        if self.slowest > at_most {
            return "took {self.slowest} times the ideal"
        }

        ""
    }
}

test("200 men walk over open ground") {
    expect(Run(left: 0, slowest: 1.2).wrong(1.5) == "")
}
```

```rivet,new
struct Run {
    left: int
    slowest: number
}

test fn check(run: Run, at_most: number) {
    expect(run.left == 0)
    expect(run.slowest <= at_most)
}

test("200 men walk over open ground") {
    check(Run(left: 0, slowest: 1.2), 1.5)
}
```
