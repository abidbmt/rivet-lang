2026-12-15  A function that gives an Instance follows what it is given, and a `let` in it follows what it read
  before:  client fn label(text: string) -> TextLabel {
               TextLabel(Text: text, TextScaled: true)
           }

           label("Round {round}")                        -- set once: stays "Round 1"

           client fn plane_row(plane: Plane) -> Frame {
               let owned = Logbook.mine.owned.has(plane)

               Frame(Name: "{plane}") {
                   if owned { ... } else { ... }          -- made once: stays "Buy"
               }
           }
  after:   label("Round {round}")                        -- "Round 2" after `round += 1`

           if owned { ... } else { ... }                 -- made again when the plane is bought

           -- Luau: the call gives the value with a function that works it out again
           -- and the sets it follows; a `let` becomes a function its readers call
           local function label(text: string, size: UDim2, text_get, text_sets)
               local function _2()
                   local text: string = if text_get then text_get() else text
                   _1.Text = text
               end

               anvil_follow_given(_1, _2, text_sets)
           end

           local function _6()
               return `Round {round}`
           end

           label(_6(), UDim2.new(1, 0, 0, 30), _6, { anvil_shows[1] })
  why:     Tailwind's HUD stayed at 0 while the plane flew, and the owner found it in Studio; the
           same slip sat in 10 games' screens (apiary, bazaar, beacons, clocktower, fairground,
           fray, hatchery, regatta, summit, vesteria): lines a helper wrote, `let`s they read.
           A helper is how a screen is written well, so it must mean what the label in place
           means. Only a function that gives an Instance, and `let`s in it or in an Instance's
           block, follow: a `let` in a remote or handler is a value taken at that moment, and
           a `Moment` stays the moment it was. A value that changes something can't be worked
           out again, so it is set once and warns (`set_once`), as does a value given to a
           parameter that takes many. A call with nothing that changes passes nothing extra.
  undo:    medium: follow.rs's `through`, luau.rs's `Given` and `Again`, runtime GIVEN
