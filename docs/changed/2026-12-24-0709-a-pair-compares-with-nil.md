# A pair compares with `nil`

To ask only whether a call that may give a pair gave one, compare it.

```rivet,before
if let (_, _) = string.find("room #4", "#") {
    print("it has a number")
}
```

```rivet,new
if string.find("room #4", "#") != nil {
    print("it has a number")
}
```
