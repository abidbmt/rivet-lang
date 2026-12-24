# A sort's `>=`, and a lerp written out, warn

`>=` turns tied items around, and a lerp by hand can miss its end by the last digit. `rivet fix` writes both.

```rivet,before
board.sort(|a, b| a.score >= b.score)
let size = low + (high - low) * t
```

```rivet,new
struct Row {
    score: int
}

let board = [Row(score: 3), Row(score: 9)]
board.sort(|a, b| a.score > b.score)

let size = math.lerp(0.2, 0.9, 1)
print("{board[1].score} {size}")
```
