2026-12-15  Numbers and counts for players are `rivet.text`: grouped, short, count, ordinal, listed
  before:  local function addComas(n)   -- vesteria; R-unic's commaFormat is the same
               return tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse()   -- -123456: "-,123,456"
           end

           amount .. (amount == 1 and " coin" or " coins")
  after:   use rivet.text.{grouped, short, count, ordinal, listed}

           grouped(-123456)            -- "-123,456"
           short(999_999)              -- "999K"
           count(geese, "goose", "geese")
           ordinal(22)                 -- "22nd"
           listed(["Ana", "Bo", "Cy"]) -- "Ana, Bo and Cy"
  why:     pain 62. Every library that writes numbers or plurals was read: R-unic's rbx-formatting,
           wo-der's cldr, DiscontentDino's localize, and the games' own (vesteria, zombie-strike,
           Traitor, and five of ours). The reverse-and-gsub comma trick puts a comma after a minus sign;
           rbx-formatting's `"%.3f"` shows 999,999 as `999.999K`; localize rounds to the nearest as Intl
           does (its own note: 9999.95 becomes 1万), so 999,999 is `1M`, which in a shop says a player
           can afford what they can't.
           `short` keeps three digits and rounds down. These are functions, not forms: nothing in them
           needs the compiler, as `rivet.time.clock` didn't. Plural rules beyond English, as cldr and
           localize carry, come with translations.
  undo:    easy: framework/text.rivet
