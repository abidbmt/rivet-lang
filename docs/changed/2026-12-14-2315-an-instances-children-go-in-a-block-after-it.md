# An Instance's children go in a block after it

[Children in a block](../tour/10-instances.md#children-in-a-block)

```rivet,before
let screen = ScreenGui(Name: "Shop", Parent: gui)
let buy = TextButton(Text: "Buy")
buy.Parent = screen
```

```rivet,new
client {
    let gui = await Players.LocalPlayer!.PlayerGui ?? return

    ScreenGui(Name: "Shop", Parent: gui) {
        let buy = TextButton(Text: "Buy") {
            UICorner(CornerRadius: UDim(0, 6))
        }

        on buy.Activated {
            print("bought")
        }
    }
}
```
