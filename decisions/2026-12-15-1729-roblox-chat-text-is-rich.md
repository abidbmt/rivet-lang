2026-12-15  Roblox's chat text is a `Rich`: system messages and bubbles take one, a message's `Text` is one
  before:  client fn say_in_chat(text: string) {
               general.DisplaySystemMessage(text)
           }

           say_in_chat("{who.Name} has reached Lvl.{level}!")      -- no colour: a Rich was error[wrong-type]
  after:   client fn say_in_chat(text: Rich) {
               general.DisplaySystemMessage(text)
           }

           say_in_chat("<font color={LEVEL_UP}><b>{who.Name} has reached Lvl.{level}!</b></font>")
  why:     The chat shows rich text, so where Roblox reads it is a `Rich`, checked as Anvil compiles,
           and a string given there is escaped, as for any `Rich`. Sources (2026-12-15):
           DisplaySystemMessage shows tags and Roblox doesn't escape them (DevForum, 2024-03-13, a
           Roblox engineer answering; escaping them on 2025-01-29 was reverted the same day);
           TextChatMessage.PrefixText "supports Rich Text" and the chat window gives `Text` a font
           tag (creator-docs 922ac3d); a player's `<` comes in `Text` as `&lt;` (DevForum, 2024), so
           `Text` and `PrefixText` read as `Rich` too and go into another `Rich` unescaped. A bubble
           shows a message's `Text`, and the docs give DisplayBubble one. `SendAsync` stays a
           string: it is a player's words, and Roblox escapes them. Made in tools/roblox-api.py
           (`OVERRIDES`, `RICH_PROPS`), so the daily watch keeps it. A `Rich` where a string is
           wanted now says why in its help. Vesteria's level-up and pufferfish lines are in the
           original's colours and bold. `anvil convert` reads these as strings, as Luau has them.
  undo:    easy: four lines of tools/roblox-api.py and api.txt written again
