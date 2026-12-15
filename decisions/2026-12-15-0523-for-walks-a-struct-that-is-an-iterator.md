2026-12-15  `for` walks a struct that says it is an `Iterator`, not any struct with a `next`
  before:  -- ports/jecs/jecs.rivet
           pub struct Query2[A, B] {
               world: World
               ...

               fn next(self) -> (int, A, B)? {
                   ...
               }
           }

           for (e, p, v) in query2(world, position, velocity) {
               set(world, e, position, p + v * DT)
           }
  after:   pub struct Query2[A, B]: Iterator {
               world: World
               ...

               fn next(self) -> (int, A, B)? {
                   ...
               }
           }

           for (e, p, v) in query2(world, position, velocity) {
               set(world, e, position, p + v * DT)
           }
  why:     plan.md's first condensing pass, question 6: a name that secretly changes what code does. A method named
           `next` made a struct walkable by `for`, and nothing at the struct said so; a `next` written wrong was found
           only at a `for`, and one meant for something else, a queue's next turn, made it walkable by chance. Now
           that traits are built, a struct says what it is after `:`, as `struct Ware: Priced` does, so a walk says it
           there and a wrong `next` is an error at the struct. `Iterator` is the word Rust, Kotlin, Java and Python use
           for exactly this; it is Rivet's own trait, since what `next` gives is the struct's to say and a trait
           can't take a type yet, and a game that declares its own `Iterator` keeps it. No game walks a struct; the
           jecs port's two queries and three cases do, and read as well. The Luau is the same.
  undo:    easy: check/traits.rs `iterator`; check.rs `for_next`
