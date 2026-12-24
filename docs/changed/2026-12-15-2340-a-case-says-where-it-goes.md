# A case says where it goes

A guard went from chasing to listening, which the game never meant. The cases say each move, and a wrong one is an error. [States that go somewhere](../tour/06-enums.md#states-that-go-somewhere)

```rivet,before
enum Watch {
    Patrol
    Listen
    Chase
}
```

```rivet,new
enum Watch {
    Patrol -> Listen | Chase
    Listen -> Chase | Patrol
    Chase -> Patrol
}

var watch = Watch.Patrol
watch = .Listen
```
