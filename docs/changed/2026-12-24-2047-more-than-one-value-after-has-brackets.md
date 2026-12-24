# More than one value after `??` has brackets

`left ?? size - 2` reads as `(left ?? size) - 2` to one and as `left ?? (size - 2)` to another, and it was always the second. Now the brackets are written, and without them it is an error. `rivet fix` writes what the line did. [Nil](../tour/07-nil.md)

```rivet,before
fn cut(left: int?, size: int) -> int {
    left ?? size - 2
}
```

```rivet,new
fn cut(left: int?, size: int) -> int {
    left ?? (size - 2)
}
```
