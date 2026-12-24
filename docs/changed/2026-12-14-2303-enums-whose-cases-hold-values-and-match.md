# Enums whose cases hold values, and `match`

An enemy that is stunned has a time it wakes; one that walks has none. Leaving out a case is an error. [Enums and match](../tour/06-enums.md)

```luau,before
if enemy.state == "Walking" then
	print("walks")
elseif enemy.state == "Stuned" then -- never true
	print(enemy.wakes)
end
```

```rivet,new
enum Goal {
    Walking
    Stunned(wakes: number)
}

fn say(goal: Goal) -> string {
    match goal {
        Walking => "walks"
        Stunned(wakes) => "wakes at {wakes}"
    }
}

print("{say(.Walking)} {say(.Stunned(5))}")
```
