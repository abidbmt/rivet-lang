# A blank line around every block

The owner found the code "bunched together with no empty lines in between, making it harder to read". `rivet fmt` now sets parts apart, and gives a long Instance a line for each property.

```rivet,before
fn finish(won: bool) {
    let label = TextLabel(Text: "The end", Size: UDim2(1, -24, 0, 26), Position: UDim2(0, 12, 0, 8), TextScaled: true)
    if won {
        label.Text = "You won"
    }
    print(label.Text)
}
```

```rivet,new
client fn finish(won: bool) -> TextLabel {
    let label = TextLabel(
        Text: "The end",
        Size: UDim2(1, -24, 0, 26),
        Position: UDim2(0, 12, 0, 8),
        TextScaled: true,
    )

    if won {
        label.Text = "You won"
    }

    label
}
```
