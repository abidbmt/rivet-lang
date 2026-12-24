# A screen shows a change made through another name

A property or a block follows a `var` it reads. It was told of `rows[1].coins += 1`, which says the name `rows`, and never of the same change made through a loop's name, a `let`'s, or a function given the row: the screen went on showing the old coins, and nothing warned. Now it shows the change, whatever name makes it. A counter kept only so that a screen would follow can go: Frontier had one. [Properties that follow](../guides/screens.md#properties-that-follow)

```rivet,before
struct Row {
    name: string
    coins: int = 0
}

var rows = [Row(name: "Ana"), Row(name: "Bo")]
var changes = 0

fn first_text() -> string {
    let _ = changes  -- read only so that the label follows
    "{rows[1].name}: {rows[1].coins} coins"
}

fn first_label() -> TextLabel {
    TextLabel(Text: first_text())
}

fn pay_all() {
    for row in rows {
        row.coins += 5
    }

    changes += 1
}
```

```rivet,new
struct Row {
    name: string
    coins: int = 0
}

var rows = [Row(name: "Ana"), Row(name: "Bo")]

fn first_label() -> TextLabel {
    TextLabel(Text: "{rows[1].name}: {rows[1].coins} coins")
}

fn pay_all() {
    for row in rows {
        row.coins += 5
    }
}
```
