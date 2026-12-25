# An `and` beside an `or` asks for brackets

`and` goes before `or`, so this always meant what it says after it. But strangers who changed our games had to read such lines twice, and none of our fresh readers read one once. A line without the brackets warns now, and `rivet fix` writes them. [Writing Rivet well](../style.md#lines-that-are-read-once)

```rivet,before
fn fills_seats(rides: bool, second: bool, on_foot: int) -> bool {
    rides and second or on_foot > 0
}
```

```rivet,new
fn fills_seats(rides: bool, second: bool, on_foot: int) -> bool {
    (rides and second) or on_foot > 0
}
```
