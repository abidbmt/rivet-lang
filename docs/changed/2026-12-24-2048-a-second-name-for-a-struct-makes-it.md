# A second name for a struct makes it

`type Field = Boxes[Stuff]` could be written where a type goes, and not where the struct is made, so the long name came back there. Now the short one makes it and calls its functions. [Structs](../tour/05-structs.md)

```rivet,before
struct Boxes[T] {
    stuff: [T] = []
}

type Field = Boxes[string]

let field: Field = Boxes()
```

```rivet,new
struct Boxes[T] {
    stuff: [T] = []
}

type Field = Boxes[string]

let field = Field()
```
