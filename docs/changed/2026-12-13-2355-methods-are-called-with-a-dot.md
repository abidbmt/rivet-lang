# Methods are called with a dot

The compiler knows which is a method, so `:` against `.` is no longer a bug.

```luau,before
part:Destroy()
```

```rivet,new
let part = Part(Parent: workspace)
part.Destroy()
```
