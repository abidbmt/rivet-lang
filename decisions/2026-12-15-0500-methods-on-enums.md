2026-12-15  Methods on enums, and an enum that is a trait's: `ore.worth()`, `enum Ore: Priced`
  before:  pub enum Ore {
               Stone
               Copper
           }

           pub fn worth(ore: Ore) -> int {
               match ore {
                   Stone => 1
                   Copper => 3
               }
           }

           coins += (bag[ore] ?? 0) * worth(ore)
  after:   pub enum Ore {
               Stone
               Copper

               fn worth(self) -> int {
                   match self {
                       Stone => 1
                       Copper => 3
                   }
               }
           }

           coins += (bag[ore] ?? 0) * ore.worth()
  why:     rank 7 of step 20: 80 functions in 18 games take one enum and match on it, each named for its enum
           (`ore_name`, `hue_price`, `fitting_cost`) and imported by name beside it, as quarry's screen imports
           `ore_name` and `toughness`. A method comes with its enum, as a struct's does, and the editor lists it
           after `ore.`. The struct's form, unchanged: inside, after the cases; `self` is the case; one without
           `self` is called on the enum's name, `Ore.all()`. `enum Ore: Priced` is a trait's as a struct is, so
           `fn total[T: Priced]` takes `Ore.all()`. The Luau is the function it was, `Ore_worth(ore)`, on the case
           number at -O1, so a method costs nothing more. Not built: methods added from another file (`impl`).
           The games: 67 of the 80 are methods now. The other 13 stay in the file that draws the case (look.rivet,
           water.rivet, arena.rivet), since they read its colours, teams and parts (`side_color` reads look's `RED`,
           `team_of` gives arena's `Team`), and a method is written inside its enum.
  undo:    easy: compiler/src/check/owners.rs, `Owner` in check.rs and check/traits.rs
