2026-12-24  A player sent away over a save reads why in their language, and the game's words are a `text` block of lines Rivet declares
  before:  -- Rivet's words, in English, for everyone
           "Your progress could not be loaded, so you can't play yet. None of it is lost. ..."
  after:   text SentAway in Spanish {
               Elsewhere => "Tu jardín sigue abierto en otro servidor. ¡Vuelve en unos minutos!"
               OldServer => "Este servidor es de antes de la actualización. ¡Vuelve a entrar!"
               Unreachable => "Roblox no puede abrir tu jardín ahora. ¡Vuelve en unos minutos!"
           }
  why:     The other way was a handler, `on Garden.sent_away |player, why| { player.Kick(...) }`. It asks each game to match
           the reasons, pick the language and remember the kick, and one that forgets keeps a player whose play is lost.
           The block can't forget anything: Rivet checks its lines and still lets the player go.
  undo:    easy: `compiler/src/text/away.rs` holds the words and reads the block, and `let_go` in `rivet_saved_start` shows them
