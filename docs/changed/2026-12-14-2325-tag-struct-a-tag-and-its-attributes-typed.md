# `tag struct`: a tag and its attributes, typed

A misspelt attribute or a wrong type was found by playing. [Tags and attributes](../guides/tags.md)

```luau,before
CollectionService:AddTag(part, "Rock")
part:SetAttribute("hits", 3)
local hits = part:GetAttribute("hits") :: number
```

```rivet,new
tag struct Rock: BasePart {
    hits: int = 3
}

let rock = Rock.add(Part(Parent: workspace), hits: 5)
rock.hits -= 1

for each in Rock {
    print(each.hits)
}
```
