2026-12-15  A game's lines are `text` blocks, one per language, checked as Rivet compiles
  before:  -- LocalizationTable entries made in Studio, then on each side:
           local ok, translator = pcall(LocalizationService.GetTranslatorForPlayerAsync, LocalizationService, player)
           local ok2, text = pcall(translator.FormatByKey, translator, "Full", { holds })
           label.Text = if ok and ok2 then text else `Your basket holds {holds} eggs`
  after:   pub text Say in English {
               Full(holds: int) => "Your basket holds <b>{count(holds, "egg")}</b>"
           }

           text Say in Spanish {
               Full(holds) => "Tu cesta lleva <b>{count(holds, "huevo", "huevos")}</b>"
           }

           tell(player, Say.Full(holds: 3))   -- in the language of the player it goes to
  why:     pain 62, the rest of it. Weighed on the sheet against Roblox's tables and its automatic
           translation, on Hatchery's code. Roblox's tables take `{1:int}` but no plurals, a missing key
           raises (Nevermore's clienttranslator notes, 3e65218), a translator takes 20 to 30 s to load,
           keys are strings nothing checks, and translating a label "removes rich text formatting tags"
           (creator-docs 922ac3d7, ui/rich-text.md); automatic translation is the same, and guesses. Every
           library in the collection that answers it was read: DiscontentDino's localize (string keys,
           `_one`/`_other` suffixes, a missing key gives the key back, types only in roblox-ts), daimond113's
           lexi (typed keys for Vide, no licence, so only counted), wo-der's cldr (plural rules, no keys),
           and the games' own: zombie-strike's FormatByKey in pcall with a backup translator, vesteria's and
           minershaven's tables, Traitor's English-only Plural. None checks that a language has every line
           or every value, and none keeps tags. A block per language does, as Rivet compiles: the lines are
           an enum, so a line is a value a remote sends and a synced var holds, and it is shown where a
           `Rich` is wanted in its reader's language, on a client its own player's, in a client remote the
           receiver's; the server shows none by itself. Plural, ordinal, number and list rules are CLDR 48's
           for Roblox's 46 languages, written into framework/language.rivet by tools/cldr.py, and `rivet.text`
           takes `language:`, which a block gives its calls. A label given a `Rich` gets `AutoLocalize`
           off, since Roblox's pass would take the tags out. A language block costs no new keyword:
           `text` is a word before a name, as `saved` is.
  undo:    medium: compiler/src/text.rs and check/lines.rs, `Ty::OwnEnum` lines back to strings,
           Hatchery's say.rivet and spanish.rivet back into its files
