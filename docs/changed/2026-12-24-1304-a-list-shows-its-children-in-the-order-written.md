# A list shows its children in the order written

Roblox sorts what a `UIListLayout` or `UIGridLayout` lays out by name unless it is told otherwise, so every Frame came above every TextLabel, and ten of our games showed a title below its rows. `SortOrder` is `.LayoutOrder` now where the code says none; `SortOrder: .Name` sorts by name. [Lists and choices](../guides/screens.md#lists-and-choices-for-if-and-match-in-the-tree)

```rivet,before
fn board() -> Frame {
    Frame() {
        UIListLayout(SortOrder: .LayoutOrder)  -- without it, the bar shows above the title
        TextLabel(Text: "Best times")
        Frame(Name: "Bar")
    }
}
```

```rivet,new
fn board() -> Frame {
    Frame() {
        UIListLayout()
        TextLabel(Text: "Best times")
        Frame(Name: "Bar")
    }
}
```
