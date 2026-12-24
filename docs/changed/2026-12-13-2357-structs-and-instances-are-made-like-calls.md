# Structs and Instances are made like calls

One form for your own types and Roblox's, with each value named.

```luau,before
local coin = Instance.new("Part")
coin.Name = "Coin"
coin.Anchored = true
coin.Parent = workspace
```

```rivet,new
let coin = Part(Name: "Coin", Anchored: true, Parent: workspace)
print(coin.Name)
```
