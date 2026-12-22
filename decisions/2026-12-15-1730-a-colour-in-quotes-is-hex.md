2026-12-15  A Color3 in a rich text colour's quotes is written as hex, as one out of them
  before:  let JOINED = Color3.fromRGB(100, 207, 100)

           fn joined(name: string) -> Rich {
               "<font color='{JOINED}'>{name} has joined the server.</font>"
           }

           -- Luau: <font color="{tostring(JOINED)}">, three numbers Roblox leaves out
  after:   fn joined(name: string) -> Rich {
               "<font color='{JOINED}'>{name} has joined the server.</font>"
           }

           -- Luau: <font color="#64cf64">

           fn joined(name: string) -> Rich {
               "<font color='#{JOINED}'>{name} has joined the server.</font>"
           }

           -- error[rich]: a `Color3` in rich text's `color` is written `#ffd700` by itself,
           --              so its quotes hold nothing else
           --   help: `color={colour}`
  why:     Brief from "Port Traitor! to Anvil". Every Roblox rich text sample quotes its
           attributes, `color='#ff0000'`, so a Luau writer puts a value in the quotes too, and
           got `tostring` of the Color3, a colour Roblox drops with nothing said. The other way,
           an error whose fix takes the quotes off, makes the writer learn a rule for no gain:
           both spellings mean the one colour. A Color3 beside other text, `'#{c}'`, as Traitor!
           writes with `ToHex()`, would give `##64cf64`, so it is an error. A colour as a string
           (`'#{c.ToHex()}'`) is still text, as before.
  undo:    easy: compiler/src/check/rich.rs, `rich_quoted`
