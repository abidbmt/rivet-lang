# A tag struct's field can hold an Instance

Two tagged parts were matched by a number kept equal by hand.

```rivet,before
tag struct Lever: BasePart {
    door: int = 1
}
```

```rivet,new
tag struct Lever: BasePart {
    door: BasePart?
}

for lever in Lever {
    let door = lever.door ?? continue
    door.CanCollide = false
}
```
