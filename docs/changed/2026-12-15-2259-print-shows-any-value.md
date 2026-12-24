# `print` shows any value

Luau prints a table as `table: 0x...`. Rivet writes the value as you would. [Strings](../tour/01-first-script.md#strings)

```rivet,before
print("{spot.X}, {spot.Y}")
```

```rivet,new
struct Row {
    name: string
    points: int
}

print([Row(name: "Ana", points: 3)])
print(["Ana": 9, "Cy": 4])
```
