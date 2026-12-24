# Blocks are braces, and a block's last line is its value

```luau,before
local function rarity(roll: number): string
	if roll <= 20 then
		return "rare"
	else
		return "common"
	end
end
```

```rivet,new
fn rarity(roll: int) -> string {
    if roll <= 20 { "rare" } else { "common" }
}

print(rarity(5))
```
