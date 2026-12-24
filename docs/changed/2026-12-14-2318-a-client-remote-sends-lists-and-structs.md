# A client remote sends lists and structs

```rivet,before
client remote fn show_row(name: string, made: int)   -- one call for each row
```

```rivet,new
struct Row {
    name: string
    made: int
}

client var board: [Row] = []

client remote fn show_board(rows: [Row]) {
    board = rows
}

show_board.all([Row(name: "Ana", made: 3)])

client {
    print(board.len())
}
```
