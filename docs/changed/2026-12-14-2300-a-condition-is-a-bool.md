# A condition is a `bool`

`if count then` is true at 0 in Luau, so the slip runs.

```luau,before
if count then
	print("some")
end
```

```rivet,new
let count = 0

if count > 0 {
    print("some")
}
```
