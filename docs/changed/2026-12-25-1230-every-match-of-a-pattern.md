# Every match of a pattern

Luau's loop over `string.gmatch` was an error with nothing to write instead, so a text was read piece by piece with `string.find`. Now `for` goes over every match, and a pattern with several captures gives them all, counted as the game compiles. [The pieces of a text](../tour/08-collections.md#the-pieces-of-a-text)

```luau,before
for kind, count in string.gmatch("goblin x12, ogre x2", "(%a+) x(%d+)") do
	print(`{count} of {kind}`)
end
```

```rivet,new
for (kind, count) in string.gmatch("goblin x12, ogre x2", "(%a+) x(%d+)") {
    print("{count} of {kind}")
}
```
