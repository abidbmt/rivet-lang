# Rivet warns of a likely slip

Code that checks but is probably wrong, or takes a Luau way where Rivet has a form, now gives a warning that names the fix, and `rivet check` fails on it. [Errors explained](../errors.md)

```rivet,before
let text = "ready"

if text == "ready" {
    print("go")
}

let unused = 5
```

```rivet,new
let text = "ready"

if text == "ready" {
    print("go")
}
```
