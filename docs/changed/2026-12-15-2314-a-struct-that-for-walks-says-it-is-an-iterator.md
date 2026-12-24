# A struct that `for` walks says it is an `Iterator`

Any struct with a method called `next` could be walked, meant or not. `rivet fix` adds it.

```rivet,before
struct Countdown {
    left: int

    fn next(self) -> int? {
        self.left -= 1
        if self.left < 0 { nil } else { self.left }
    }
}
```

```rivet,new
struct Countdown: Iterator {
    left: int

    fn next(self) -> int? {
        self.left -= 1
        if self.left < 0 { nil } else { self.left }
    }
}

for n in Countdown(left: 3) {
    print(n)
}
```
