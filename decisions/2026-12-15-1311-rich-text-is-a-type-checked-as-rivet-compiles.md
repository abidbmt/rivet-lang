2026-12-15  Rich text is a type, `Rich`, read as Rivet compiles; what goes in it is escaped
  before:  let name = player.DisplayName:gsub("[<>&]", escapes)   -- when it isn't forgotten
           label.RichText = true
           label.Text = `<b>{name}</b> won <font color="#{GOLD:ToHex()}">gold</font>`
  after:   fn won(player: Player) -> Rich {
               "<b>{player.DisplayName}</b> won <font color={GOLD}>gold</font>"
           }

           TextLabel(Text: won(player))   -- RichText on
  why:     pain 62. Roblox says nothing of a slip in rich text, checked on 0.751: a tag left open or
           closed out of order shows every tag as written, an unknown tag or colour is dropped, and an
           attribute without quotes shows the whole text raw. Every rich text library in the collection
           was read: raineyraine's formati and synergence's rich-text-stream build tags from calls,
           anexpia's markua parses its own tags as the game runs; Traitor and slither write tags in
           strings. Each escapes only when asked, and the readings show the cost: rich-text-stream
           escapes `&` after `<`, so `<` becomes `&amp;lt;`; formati's stroke writes `"color="`, a quote
           too many; slither puts a skin's id into a tag unescaped. A type makes
           the escape the default instead: a string in a `Rich` is escaped, a `Rich` goes in as it is,
           and a literal is checked against Roblox's own tag list (creator-docs, 922ac3d7). A label given
           a `Rich` turns `RichText` on, so the two can't disagree. In Luau it stays a string, and an
           escape is one `gsub` with a table, done only for values that aren't known as Rivet compiles.
           A `Rich` in a plain string, and one a client sends, are errors; a tag in a plain string warns.
  undo:    medium: compiler/src/check/rich.rs, `Ty::Rich`, `tell` back to a string, the games' labels
           lose `RichText`
