# The shared clock, read by hand, warns

`workspace.GetServerTimeNow()` gives a bare number that mixes with any other. `Moment.now()` is the same clock, and doesn't.

```rivet,before
let started = workspace.GetServerTimeNow()
```

```rivet,new
let started = Moment.now()
print(Moment.now() - started < 1)
```
