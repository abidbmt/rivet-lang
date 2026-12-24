# A game's lines are `text` blocks, one for each language

A missing key or value in a translation was found by a player. Now a line left out, or a value it doesn't show, stops the build. [Translations](../guides/text.md#translations)

```luau,before
local ok, text = pcall(translator.FormatByKey, translator, "Full", { holds = 3 })
label.Text = if ok then text else "Your basket holds 3 eggs"
```

```rivet,new
text Say in English {
    Full(holds: int) => "Your basket holds <b>{holds}</b> eggs"
}

text Say in Spanish {
    Full(holds) => "Tu cesta lleva <b>{holds}</b> huevos"
}

print(Say.Full(holds: 3).text(.Spanish))
```
