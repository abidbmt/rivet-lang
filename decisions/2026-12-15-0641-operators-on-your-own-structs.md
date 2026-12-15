2026-12-15  Operators on your own structs: a method named by its operator, `fn +(self, other: Money) -> Money`
  before:  value struct Load {
               stone: int
               iron: int
           }

           fn add_loads(a: Load, b: Load) -> Load {
               Load(stone: a.stone + b.stone, iron: a.iron + b.iron)
           }

           cart = add_loads(cart, Load(stone: 1, iron: 4))
  after:   value struct Load {
               stone: int
               iron: int

               fn +(self, other: Load) -> Load {
                   Load(stone: self.stone + other.stone, iron: self.iron + other.iron)
               }
           }

           cart += Load(stone: 1, iron: 4)
  why:     rank 14 of the language's ranking (L8), the last of step 20's: half the standard languages have it
           (Rust, Swift, Kotlin, Luau's metatables), and "`+` does not work on V and V" was the error. The
           method is named by its operator, as Swift's `static func +` and Luau's `__add` name it by the
           sign, not a word to learn (Kotlin's `plus`, Rust's `Add::add`). It goes inside the struct or enum
           like any method, takes `self` and the value on its right, of any type (`wage * 2` with
           `fn *(self, times: int)`), and must give back a value. `fn -(self)` is `-a`, beside `fn -(self,
           other)`. `+ - * / // % ^` are built; `a += b` comes from `+` with nothing more. The struct goes
           first: `2 * wage` is an error whose help says so, as no method of `int` can be written. The
           Luau is a direct call of the method, `Money_add(a, b)`, named after Luau's metamethods: no
           metatable, no lookup, the speed of `add_loads(a, b)`. `==` stays a value struct's own (by
           value) and a plain struct's (the same one): a method that makes `==` mean anything else would
           make two equal values that a map tells apart. `<` and the other comparisons are planned: one
           `fn <` has to give `>` too, which is `<` with its sides swapped, and Rivet runs a line's values in
           the order they are written; a method, `a.before(b)`, does it until then. A trait's operator,
           `trait Summed { fn +(self, other: Self) -> Self }`, is planned too.
  undo:    easy: the operator names in `fn_decl` (syntax/parser.rs, grammar `fn_name`), `op_method`,
           `op_call`, `operator_signature` and `not_operator` (check.rs), the names in luau.rs
