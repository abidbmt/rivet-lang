2026-12-15  Traits and bounds: `trait Priced`, `struct Ware: Priced`, `fn cheapest[T: Priced]`
  before:  fn cheapest[T](items: [T], price: fn(T) -> int) -> T? {
               var low: T? = nil

               for item in items {
                   if price(item) < (if let l = low { price(l) } else { math.huge }) {
                       low = item
                   }
               }

               low
           }

           let rope = cheapest(wares, |w| w.price())
           let crate = cheapest(crates, |c| c.price())
  after:   trait Priced {
               fn price(self) -> int

               fn label(self) -> string {
                   "{self.price()} coins"
               }
           }

           struct Ware: Priced {
               cost: int

               fn price(self) -> int {
                   self.cost
               }
           }

           fn cheapest[T: Priced](items: [T]) -> T? {
               var low: T? = nil

               for item in items {
                   if item.price() < (low?.price() ?? math.huge) {
                       low = item
                   }
               }

               low
           }

           let rope = cheapest(wares)
           let crate = cheapest(crates)
  why:     plan step 20, rank 4 (L13, bounds) and rank 12 (L4, traits), built together since a bound names a trait. Rust, Go, TypeScript, Swift and Kotlin have both. A struct says what it is where it is declared, `struct Ware: Priced`, as Swift and Kotlin write it, not in Rust's separate `impl Priced for Ware`: a struct's methods all stay inside it, and `:` already reads "is a" in `tag struct Lamp: BasePart`. A struct says so, rather than having the methods by chance as in Go and TypeScript, so a missing or mistyped method is an error at the struct, not at each call, and a default has a struct to go to. A generic function is still one Luau function for every type: the bound's methods come after its own values, one function each, `cheapest(wares, Ware_price, Ware_label)`, and the body calls `T_price(item)`, a local call with no table read and no metatable (Swift's witness tables, unrolled). A default is a generic function of the trait's `Self`; a struct that takes it has a method of its own, `Ware.label`, that calls it with the struct's methods. Not built: a trait as a type, `[Priced]`, which would need each value to carry its methods; things of several kinds in one list are an enum's cases. A bound on a struct's type parameter, an enum that is a trait's (with methods on enums, next), a trait with type parameters and `impl` for a type the game doesn't declare (Planned) wait for a game that needs one. The five generic functions in harbor and quarry keep taking a function: what they read changes from call to call (`|c| c.weight`, `|c| worth(c, 100)`), and a trait names what a type always does.
  undo:    easy: check/traits.rs, and `Binding::Trait`
