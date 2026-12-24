# A screen follows what it shows

A label was set again by hand after every change. A property follows the values it reads, and so do `for`, `if` and `match` in the tree. [Screens](../guides/screens.md)

```luau,before
for _, row in list:GetChildren() do
	row:Destroy()
end

for i, name in names do
	addRow(list, i, name)
end
```

```rivet,new
client var names: [string] = []

client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Parent: gui) {
        for i in 1..names.len() {
            TextLabel(Text: "{i}. {names[i]}", LayoutOrder: i)
        }

        if names.len() == 0 {
            TextLabel(Text: "Nobody is here yet")
        }
    }

    names.push("Ana")
}
```
