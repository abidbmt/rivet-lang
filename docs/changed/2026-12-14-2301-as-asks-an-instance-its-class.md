# `as?` asks an Instance its class

[Properties, methods and services](../tour/10-instances.md#properties-methods-and-services)

```luau,before
if character and character:IsA("Model") then
	print(character.Name)
end
```

```rivet,new
on workspace.ChildAdded |child| {
    let model = child as? Model ?? return
    print(model.Name)
}
```
