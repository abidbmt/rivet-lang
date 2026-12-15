# Text for players: every library in the collection for pain 62

Read on 2026-12-15, beside what Rivet has: `Rich`, text with Roblox's tags read as Rivet compiles and every value in it escaped as the game runs; `rivet.text`'s `grouped`, `short`, `count`, `ordinal`, `listed` and `plural`; and `text` blocks, a game's lines in one block per language ([language.md](../language.md); the decisions [rich text is a type](../decisions/2026-12-15-1311-rich-text-is-a-type-checked-as-rivet-compiles.md), [numbers and counts are rivet.text](../decisions/2026-12-15-1312-numbers-and-counts-are-rivet-text.md) and [a game's lines are text blocks](../decisions/2026-12-15-1433-a-games-lines-are-text-blocks-one-per-language.md)). Pain 62: "Text for players is put together by hand: rich text, numbers, plurals and translations" ([plan.md](../plan.md), rank 47 in [pains/ranking.md](pains/ranking.md)). The sort of the projects no pain covered ([pains/new/projects.tsv](pains/new/projects.tsv)) puts 8 under it: formati, rich-text-stream, Markua, localize, lexi, cldr, formatting and roman-numerals. All 8 are read, and with them every other library in the collection that writes text for players: Nevermore's rich text and number modules, abbreviate, number-manipulator, FormatNumber, AlyaNum and SerikaNum (the last three listed in the census under pain 7, read again), Scribe's `Short`, Hydrogen's `ToSuffixString`, Luix (an editor extension that checks rich text) and Roblox's own translator. All 18 are read; the 17 that run, run the same lines, beside the lines by hand two ways and in Rivet: 20 versions.

The answer first:

- **Only Rivet checks a line before it runs.** A tag left open, a tag Roblox doesn't have, a language without a line, a line that leaves out its value, a Polish count without its `Few` form, a misspelt line: each is an error in Rivet. TypeScript catches a misspelt key in localize's typed keys and nothing else; luau-analyze catches lexi's three slips only when each line is written twice, as a string and as its own type, and in the new solver alone.
- **A player's name breaks the line in 8 of the 11 versions that write one.** The name `<b>Bo</b> & Co` should show as written. Markua, localize, cldr, lexi, Roblox's translator and the line by hand without an escape show `Bo & Co`, its tags taken as Roblox's. formati and rich-text-stream escape the name, but `&` last, so the player sees `&lt;b&gt;Bo&lt;/b&gt;`; formati also drops the bird's colour, since its `font` writes nothing, and its README's own line stops. Only Rivet, Nevermore's `sanitizeRichText` and the careful line by hand show the name. On Roblox, read from a TextLabel's ContentText.
- **Numbers.** Three libraries stop on a value: cldr on any negative number, FormatNumber on 1,234 (`invalid argument #3 to 'clamp'`), Hydrogen on anything from 1,000 up when its places are left out, as its signature allows (`invalid option '%n' to 'format'`). formatting writes -123,456 as `-,123,456`, and 999,999 as `999.999K`. Six libraries show 999,999 as `1M` or `1000K`: a shop would say a player can pay what they can't. Rivet, by hand, cldr and FormatNumber show `999K`.
- **Plurals and other languages.** Rivet, localize and by hand write Polish's three forms right. cldr reads CLDR's rules wrong: Polish 2 and 5 come out as `other` and stop the line, and every English ordinal is `th`, `1th`. Roblox's translator and lexi have no plurals: `1 eggs ready`. localize has no line for Mexico's Spanish, `es-mx`, since it knows only `es-es`, and shows English. A line no language has is the key in localize (`hatch_ready`), a stop in the rest. A line given no value is the key in localize, the line with its `{0}` or `{count:int}` showing in cldr and lexi, a stop in Roblox's translator and by hand.
- **What it costs, on Roblox.** By hand, a rich line takes 1.0 to 1.8 µs, as the server goes; a count 0.09 to 0.14; an ordinal 0.10 to 0.17. Beside by hand on the same server, Rivet takes 1.9 times by hand's time for a rich line, 1.6 for `grouped`, 2.6 for `short`, 6.3 for a count, 9.4 for an ordinal and 10 for a line in a player's language. Its colour's hex is worked out again for every line, a small number is grouped through a format, two matches and a table, and a Mexican player's language is found after 42 comparisons. Of the libraries, formatting and number-manipulator group as fast as by hand; Nevermore writes a rich line in 1.5 times by hand's and an ordinal in 30 times; localize takes 4 to 8 µs a call, cldr 11 to 26, FormatNumber 13.
- **The collection writes its text by hand.** 444 lines of rich text in 76 projects, 49 in 5 of the 25 games, 37 of them with a value put in; one game escapes, only its log lines, since a fix in October 2025 "fix rich text breaking error logs". No game uses a text library. Games group digits with a `gsub` loop (8 lines in 7 games) and add an "s" by hand (7 in 3); 5 games ask Roblox's translator, and 5 turn its automatic translation off.
- **Rivet takes one ask: its text at the speed of by hand.** Each of the six costs within twice by hand's on Roblox, and a half rounded up in `grouped`. Three of the decisions' lines are corrected here. Nothing else: no game writes numbers in words ("1.5 thousand") or reads "5k" back, which libraries offer, and the one game with Roman numerals, Vesteria, lists I to XX and has its one use commented out.

How it was measured. The counts come from [scripts/text.py](scripts/text.py), run over the collection's clones (output in `research/out/text.tsv`); it reads code that is not a test, a fixture, a type file or a package folder, with comments taken out, and counts the npm packages the benchmarks fetched with the rest. The bug fixes are the 57 that [pains/fixes.py](pains/fixes.py) sampled for pain 62 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read.

The job is the lines of game 26, [Hatchery](../examples/hatchery/README.md), written in each version as its README or docs write them:

```
rich(who, odds)      <b>Ana</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in 12,345
grouped(n)           12345 as 12,345
short(n)             45600000 as 45.6M, never more than there is
count(n)             1 egg, 3 eggs
polish(n)            1 jajko, 2 jajka, 5 jajek
ordinal(n)           1st, 22nd
say(locale, n)       3 eggs ready; 3 huevos listos for es-mx; English for a language the game has none of
roman(n)             2026 as MMXXVI
```

Each version is given the same values: the rich line with three names (`Ana`, `<b>Bo</b> & Co`, `Cy's "best"`), 12 numbers to group and 10 to shorten, counts 0, 1, 2 and 21, Polish counts 1, 2, 5, 12, 22 and 25, 12 ordinals and 5 Roman numerals. Then the slips: a line no language has, and the line with its value left out. Then the costs: one call, 10,000 at a time, the middle of five rounds. What a player sees of the rich line is a TextLabel's ContentText with RichText on, on Roblox.

Each version is a file in [bench/text/](bench/text/) (the roblox-ts ones in [bench/text/ts/src/](bench/text/ts/src/), compiled by roblox-ts 3.0.0), handing [bench/text.luau](bench/text.luau) the library's own calls. A library that writes no numbers writes the rich line's number the collection's way, a `gsub` loop ([bench/text/commas.luau](bench/text/commas.luau)). Rivet's is [bench/text.rivet](bench/text.rivet), built at -O1 as a game is:

```rivet
pub text Line in English {
    RareHatch(who: string, odds: int) => "<b>{who}</b> hatched <font color={GOLD}>a Phoenix</font>, 1 in {grouped(odds)}"
    Ready(eggs: int) => "{count(eggs, "egg")} ready"
}

text Line in Spanish {
    RareHatch(who, odds) => "<b>{who}</b> incubó <font color={GOLD}>un Fénix</font>, 1 de cada {grouped(odds)}"
    Ready(eggs) => "{count(eggs, "huevo listo", "huevos listos")}"
}

text Eggs in Polish {
    Held(eggs) => match plural(eggs) {
        One => "{eggs} jajko"
        Few => "{eggs} jajka"
        Many => "{eggs} jajek"
    }
}

pub fn say(locale: string, n: int) -> Rich {
    Line.Ready(eggs: n).text(language_of_locale(locale) ?? .English)
}
```

[bench/text.sh](bench/text.sh) runs it all ([bench/text.out](bench/text.out)): each checker on the slips, then every version off Roblox with Luau 0.750, interpreted and native, then on Roblox, one Luau execution task per version, each beside the lines by hand on the same server, since Roblox's servers for these tasks come in two speeds ([bench/README.md](bench/README.md), "Two server speeds"). lexi and Roblox's translator make a LocalizationTable, so they run on Roblox only. A last task shows what Roblox makes of rich text with a slip in it.

## What the collection does

| What | Lines | Projects | In the 25 games | Most |
|---|---|---|---|---|
| A string with a rich text tag in it (`"<b>"`, `<font color=...>`) | 444 | 76 | 49 in 5 | roblox-ui-renderer 47, dev-suite 34, claudio 30, Traitor 23 |
| `RichText = true` | 163 | 57 | 12 in 4 | roblox-ui-renderer 21, vide-foundation 11, synthetic 9 |
| An escape (`&lt;`, `&amp;`) | 180 | 42 | 5 in 1 | Roswaal 28, claudio 13, Nevermore 10 |
| Digits grouped by a `gsub` that puts `%1` back (`"%1,%2"`) | 35 | 24 | 8 in 7 | rblx_dev 3, AlyaNum 3, anomaly-grove 2 |
| A list of suffixes (`"K", "M", "B"`) | 8 | 8 | 1 in 1 | zombie-strike, abbreviate, number-manipulator |
| An "s" added when a count isn't 1 (`n == 1 and "" or "s"`) | 75 | 35 | 7 in 3 | claudio 11, rogit 5, anomaly-grove 4 |
| A file that names "st", "nd" and "rd" | 8 files | 5 | 3 in 1 | minershaven 3 |
| Roblox's translator named (`LocalizationService`, `FormatByKey`, `LocalizationTable`) | 251 | 47 | 22 in 5 | vide-foundation 44, Nevermore 36, tree-sitter-luau 18 (a list of Roblox's names) |
| Its automatic translation turned off (`AutoLocalize = false`) | 199 | 42 | 15 in 5 | Jabby in jecs 36, wally 36, pebble 35 |
| A text library required | 21 | 2 | 0 | Nevermore's own 19, vide-topbar 2 |

The games' rich text is in Traitor (23 lines), slither (21), price-point, TreasureIsland and brickblast. 37 of the 49 put a value into the tags: slither's ``eliminating <font color="#fff">${enemy.name}</font>``, Traitor's `` `<font color='#{JOIN_COLOR:ToHex()}'>` .. player.Name .. " has joined the server.</font>" ``. Traitor is the one game that escapes, in its log lines alone, since its commit 226e039 (2025-10-01), "fix rich text breaking error logs", which added `EscapeRichText`, `&` first, from a DevForum answer.

Of the escapes in the collection that turn both `&` and `<`, 23 places in 20 projects do `&` first or in one pass with a table. Two do it last: formati's and rich-text-stream's (and rich-text-stream's npm copy).

The games' grouping is the same `gsub` loop or a reverse and a `gsub` (anomaly-grove, price-point, TreasureIsland, zombie-strike, Vesteria, bonk-blocks, slither). Their plurals are anomaly-grove's four, zombie-strike's one and Traitor's English-only `Plural`. The five games that ask Roblox's translator: Vesteria's localization module and chat (`FormatByKey`), minershaven's `Translate.lua`, zombie-strike's `FormatByKey` in a `pcall` with a second translator to fall back on, TreasureIsland's typewriter and price-point's copy of TopbarPlus.

The 57 sampled fixes: 19 fix rich text in a UI or a tool (Traitor 5, Iris 3, alloy 3, centurion 2, purse's two that turn `AutoLocalize` off for an icon, slither, matter, conch, TopbarPlus); 14 are Roblox's translator loading, replicating or swapping language (Nevermore 13, TopbarPlus); 10 fix a number's text (abbreviate 4, number-manipulator 2, Nevermore 2, Hydrogen, conch); 14 match a word alone. Hydrogen's is [ad25804](https://github.com/teamhydrogen/hydrogen/commit/ad25804039), "Fix error from variable rename", which renamed the number in `` (`%.{DecimalPlaces}f` or "%.3f"):format(Number / v) `` and kept the bug below.

## The libraries

| Library | A game writes | Rich text | Numbers | Plurals | Languages |
|---|---|---|---|---|---|
| by hand | `"<b>" .. escape(who) .. "</b>"`, a `gsub` loop, `n == 1` | its own escape | its own | its own rules | a table a language, `string.format` |
| **Rivet** | `Line.RareHatch(who: who, odds: odds)`, `count(n, "egg")` | `Rich`: tags read as it compiles, values escaped | `grouped`, `short` | `count`, `plural` by CLDR 48 | `text` blocks, checked as it compiles |
| [formati](https://github.com/raineyraine/formati/blob/d6e526c/src/init.luau) 1.0.2 | `` `{f(who):bold()}` `` | tags by calls; escapes by default, `&` last | | | |
| [rich-text-stream](https://github.com/synergence/rich-text-stream/blob/b68d6fa/src/index.ts) 2.1.3 | `rich().addEscaped(who).bold().add(...)` | tags by calls; `addEscaped`, `&` last | | | |
| [Markua](https://github.com/anexpia/markua/blob/594b82c/src/standalone/init.luau) 1.0.0 | `Markua.ProcessText("<b>" .. who .. "</b> <gold>...</gold>")` | the game's own tags, each a function; no escape | | | |
| Nevermore's [RichTextUtils](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5/src/richtext/src/Shared/RichTextUtils.lua) and [NumberLocalizationUtils](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5/src/clienttranslator/src/Shared/Numbers/NumberLocalizationUtils.lua) | `sanitizeRichText(who)`, `localize(n, "en-us")` | an escape, `&` first | a locale's separators, `abbreviate`, ordinals | | its JSONTranslator, through Roblox's |
| [localize](https://github.com/DiscontentDino/localize) 2.0.0 | `i18n:t("ready", { count = n })` | no escape | `formatNumber`, compact | `_one`, `_few` keys by CLDR | 18 languages, a backend each |
| [lexi](https://github.com/daimond113/lexi/blob/5c1c385/pkgs/lib/src/init.luau) 0.1.0 | `lexicon.ready({ count = n })` | no escape | Roblox's `{n:num}` | none | the source language, the rest from Roblox's cloud |
| [cldr](https://github.com/wo-der/cldr) 1.1.0 | `Numbers.FormatDecimal(locale, n)` | no escape | CLDR's data | `pluralForm(n)` | CLDR's locales |
| Roblox's translator | `translator:FormatByKey("ready", { count = n })` | no escape | `{n:num}`, two decimals | none | a LocalizationTable |
| [formatting](https://github.com/R-unic/rbx-formatting/blob/6fd3413/src/index.ts) 1.0.3 | `commaFormat(n)`, `abbreviate(n)` | | yes | | |
| [number-manipulator](https://github.com/alihsaas/number-manipulator/blob/96f8816/init.lua) 1.1.5 | `formatNum(n)`, `NumAbbr.new():abbreviate(n)` | | yes | | |
| [abbreviate](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46/abbreviate) 3.0.5 | `Abbreviator.new():numberToString(n)` | | yes | | |
| FormatNumber 3.0.9-b3 | `FormatStandard(n)`, `FormatCompact(n)` | | yes | | |
| [Scribe](https://github.com/ericplane/Scribe) 2.9.0 | `Scribe.Short(n)` | | short only | | |
| [Hydrogen](https://github.com/teamhydrogen/hydrogen/blob/a9f70c9/src/Util/FunctionLib.luau) | `FunctionLib:ToSuffixString(n)` | | short only | | |
| [AlyaNum](https://github.com/evilbocchi/alyanum) 1.2.0, [SerikaNum](https://github.com/evilbocchi/serikanum) 1.6.1 | `AlyaNum.toSuffix(n)`, `OnoeNum.new(n):toSuffix()` | | short only, of big numbers | | |
| [roman-numerals](https://github.com/Rimuy/rbx-roman-numerals/blob/9f50418/src/index.ts) 1.0.2 | `toNumeral(n)` | | Roman numerals | | |
| [Luix](https://github.com/ericplane/Luix) 1.5.5 | an editor extension | completes tags in `Text = "..."`; warns when `RichText = true` is missing | | | |

FormatNumber is Blockzez's module, typed for roblox-ts as `@rbxts/format-number` by MonzterDev; Scribe is a player data library, and its `Short` is run through the module it hands the number to, `Internal/Big`. Nevermore's JSONTranslator needs its ServiceBag and Roblox's cloud: read, not run.

## What each wrote

From [bench/text.out](bench/text.out). Off Roblox and on it the versions wrote the same; what a player sees is from Roblox.

### The rich line, and what a player sees

| Version | `Ana` | `<b>Bo</b> & Co` | `Cy's "best"` | The bird's colour |
|---|---|---|---|---|
| by hand, escaped | right | right | right | yes |
| by hand, not escaped | right | **`Bo & Co`** | right | yes |
| **Rivet** | right | right | right | yes |
| formati | right | **`&lt;b&gt;Bo&lt;/b&gt; & Co`** | **`Cy&apos;s &quot;best&quot;`** | **dropped** |
| rich-text-stream | right | **`&lt;b&gt;Bo&lt;/b&gt; & Co`** | **`Cy's &quot;best&quot;`** | yes |
| Markua | right | **`Bo & Co`** | right | yes |
| Nevermore | right | right | right | yes |
| localize | right | **`Bo & Co`** | right | yes |
| lexi | right | **`Bo & Co`** | right | yes |
| cldr | right | **`Bo & Co`** | right | yes |
| Roblox's translator | right | **`Bo & Co`** | right | yes |

lexi and Roblox's translator write the number with `{odds:num}`, Roblox's only grouping, which always adds two decimals: `1 in 12,345.00`.

- **formati's escape runs twice over.** `escape` turns `<` into `&lt;` and then every `&` into `&amp;`, its own included ([L134-L143](https://github.com/raineyraine/formati/blob/d6e526c/src/init.luau#L134-L143)); rich-text-stream's `addEscaped` the same. Its `font(props)` keeps the props and `stringify` never writes them, so no `<font>` comes out; its stroke reads `th` and `tr` where its types say `thickness` and `transparency`, and writes `"color="`, a quote too many.
- **formati's README line stops.** `` `This is {f("formatted"):bold()} text!` `` gives `attempt to call a string value`: the constructor sets the shared metatable's `__tostring` to a string, the text as it was when made.
- **Markua's tags are the game's.** It has none until the game registers them, and leaves any it doesn't know, Roblox's included, as written: a name with `<gold>` in it would be coloured.

### Numbers

| Version | -123,456 | 1,234.5 and 1,235.5 | 1e15 |
|---|---|---|---|
| by hand | `-123,456` | `1,234.5`, `1,235.5` | `1,000,000,000,000,000` |
| **Rivet** | `-123,456` | **`1,234`, `1,236`** | the same |
| Nevermore, localize, number-manipulator, abbreviate, FormatNumber | `-123,456` | `1,234.5`, `1,235.5` | the same |
| formatting | **`-,123,456`** | `1,234.5` | the same |
| cldr | **stops**: `invalid use of '%' in replacement string` | `1,234.5` | the same |
| Roblox's translator | `-123,456.00` | `1,234.50` | `.00` after each |

Rivet's `grouped` writes no places by default and rounds with `string.format("%.0f")`, which takes a half to the even number: 1,234.5 is `1,234`, 1,235.5 is `1,236`. Its comment says "rounded to the nearest".

| Version | 1,234 | 12,345 | 999,999 | 45,600,000 | 1e15 | -1,500 | 0.5 |
|---|---|---|---|---|---|---|---|
| by hand | `1.23K` | `12.3K` | `999K` | `45.6M` | `1Qd` | `-1.5K` | `0.5` |
| **Rivet** | `1.23K` | `12.3K` | `999K` | `45.6M` | `1Qd` | `-1.5K` | `0` |
| Nevermore | `1.23K` | `12.3K` | **`1M`** | `45.6M` | `1,000,000B` | `-1.5K` | `0.5` |
| localize | `1.2K` | `12.3K` | **`1M`** | `45.6M` | `1000T` | `-1.5K` | `0.5` |
| cldr | `1K` | `12K` | `999K` | `45M` | `1,000T` | **stops** | `0.5` |
| formatting | `1.234K` | `12.345K` | **`999.999K`** | `45.6M` | `1Qd` | `-1,500` | `0.5` |
| number-manipulator | `1K` | `12K` | **`1000K`** | `46M` | `1000T` | `-2K` | `0` |
| abbreviate | `1.23k` | `12.34k` | `999.99k` | `45.60M` | `1.00Qd` | `-1.50k` | `0.50` |
| FormatNumber | **stops**: `invalid argument #3 to 'clamp'` | `12K` | `999K` | `45M` | `1000T` | `-1.5K` | `0.5` |
| Scribe | `1.23K` | `12.34K` | **`1.00M`** | `45.60M` | `1.00Qa` | `-1.50K` | `0.50` |
| Hydrogen | **stops**: `invalid option '%n' to 'format'` | stops | stops | stops | stops | `-1500` | `0.5` |
| AlyaNum, SerikaNum | `1.23K` | `12.35K` | **`1000K`** | `45.6M` | `1Qd` | `-1.5K` | `0.5` |

abbreviate's README says `numberToString(999)` is `999`; it is `999.00`. Hydrogen's `(`%.{DecimalPlaces}f` or "%.3f")` is always the first string, so with no places it is `%.nilf`.

### Plurals, ordinals and languages

| Version | Polish 1, 2, 5, 22 | Ordinals 1, 2, 11, 22 | es-mx, 1 and 3 | fr-fr, which the game hasn't | A line no language has | The line with its value left out |
|---|---|---|---|---|---|---|
| by hand | jajko, jajka, jajek, jajka | 1st, 2nd, 11th, 22nd | `1 huevo listo`, `3 huevos listos` | English | stops | stops: `missing argument #2` |
| **Rivet** | the same | the same | the same | English | doesn't compile | doesn't compile |
| localize | the same | the same | **English** | English | **`hatch_ready`** | **`ready`** |
| cldr | jajko, **stops, stops**, **stops** | **1th, 2th, 11th, 22th** | the same as by hand | English | stops | **`{0} huevos listos`** |
| lexi, on a server | | | **`1 eggs ready`**, `3 eggs ready` | English | stops: `attempt to call a nil value` | **`{count:int} eggs ready`** |
| Roblox's translator | | | **`1 huevos listos`**, `3 huevos listos` | **stops**: `Key ready not found for locale fr-fr` | stops | stops: `Parameter index "0" was out of range of empty array` |
| Nevermore | | 1st, 2nd, 11th, 22nd | | | | |

- **cldr's plural rules are misread.** Its rules are CLDR's old syntax, `i mod 10 in 2..4 and i mod 100 not in 12..14`, and its parser turns `mod` and `in` into symbols but not `not in`. Polish 2 and 5 come out `other`, which the game has no word for; English ordinals are all `other`.
- **localize's languages are 18, by code.** `robloxLocaleIdToLanguageCode("es-mx")` is nil: it maps `es-es` alone of Spanish. A game falls back to English for a Mexican player.
- **Roblox's translator finds `es` for `es-mx`, and nothing for French.** A translator from `LocalizationTable:GetTranslator("fr-fr")` with no French line stops; it does not fall back to the source.
- **lexi on a server is the game's own language.** It asks the player's translator, which a server has none of, and its other languages come from Roblox's cloud translations, which a Luau execution task has none of either. A value left out shows the line as written.

### What Roblox makes of a slip

On Roblox, the ContentText of a TextLabel with RichText on:

| Slip | Written | What the player sees | Rivet |
|---|---|---|---|
| A tag left open | `<b>Ana hatched a Phoenix` | **`<b>Ana hatched a Phoenix`**, every tag as written | ``error[rich]: `<b>` is never closed`` |
| Tags closed out of order | `<i><b>Ana</i></b> hatched a Phoenix` | **the same, as written** | ``error[rich]: `</i>` closes `<i>` while `<b>` is open inside it`` |
| A tag Roblox doesn't have | `<b>Ana</b> hatched <fnt color="#FFD700">a Phoenix</fnt>` | `Ana hatched a Phoenix`, **the colour gone**, nothing said | ``error[rich]: rich text has no tag `<fnt>` `` |
| An attribute without quotes | `<font color=#FFD700>` | **every tag as written** | ``error[rich]: `color`'s value in rich text is in quotes or a `{value}` `` |
| A colour that isn't one | `<font color="#GGGGGG">` | **every tag as written** | `error[rich]: a colour in rich text is # and six hex digits, ...` |
| An `&` alone | `<b>Bo & Co</b> hatched a Phoenix` | `Bo & Co hatched a Phoenix`, right | ``error[rich]: `&` starts an escape in rich text``, help: `` `&amp;` writes `&` `` |
| `<sub>`, which Luix offers | `H<sub>2</sub>O` | `H2O`, **the tag gone** | ``error[rich]: rich text has no tag `<sub>` `` |

Four of the seven slips show the player every tag of the line; two lose a tag with nothing said. Rivet stops all seven as it compiles ([bench/text.out](bench/text.out) for Roblox, each a `rivet check` of a line in a `Rich`). The `&` alone Roblox shows right; Rivet asks for `&amp;`, as Roblox's page writes it (creator-docs 922ac3d, ui/rich-text.md, "Escape forms"), since `&lt;` and its like would be read as escapes.

## Before it runs

Each checker on the same slips ([bench/text/wrong/](bench/text/wrong/), [bench/text/ts/wrong/](bench/text/ts/wrong/), and six copies of text.rivet that `text.sh` makes):

| Checker | A misspelt line | A line without its value | A line given half its values | A tag left open | A language without a line |
|---|---|---|---|---|---|
| **Rivet** | ``error[no-member]: `Line` has no case `RareHach` ``, help: ``did you mean `RareHatch`?`` | ``error[text]: the Spanish line `Ready` never shows `eggs` `` | an error, as for any call | ``error[rich]: `<b>` is never closed, and Roblox shows every tag of a rich text that leaves one open as written`` | ``error[text]: the Spanish lines `Line` have no line for `Ready` `` |
| TypeScript 5.5.3, localize's typed keys | `Argument of type '"redy"' is not assignable to parameter of type ...` | nothing | nothing | nothing | nothing |
| luau-analyze 0.750, lexi | `'Lexicon' type function errored at runtime: ... expected self to be a singleton, but got string instead`, and every line, right or not, `does not have key` | the same | the same | nothing | |
| luau-analyze, lexi with each line cast to its own type | ``Key 'redy' not found in table`` | `Argument count mismatch. Function expects 1 argument, but none are specified` | ``Table type '{ who: string }' not compatible with type '{ odds: number, who: string }' because the former is missing field 'odds'`` | nothing | |
| luau-analyze, localize | nothing | nothing | nothing | nothing | |
| luau-analyze, formati's README line | it stops as it runs; nothing | | | | |

Rivet also stops a tag Roblox doesn't have (``error[rich]: rich text has no tag `<fnt>`, and Roblox leaves out a tag it doesn't know with nothing said``, help: ``did you mean `<font>`?``) and a Polish count without a form (``error[text]: a count in Polish can be `Few` too, and this `match plural(n)` has no arm for it``). TypeScript also stops rich-text-stream's README, which calls `.italics()`: `Property 'italics' does not exist on type 'RichTextStream'. Did you mean 'italic'?`. The old solver says nothing of any of them. lexi's README asks for a flag, `FFlagDebugLuauStringSingletonBasedOnQuotes`, that Luau 0.750 doesn't have, or for each line cast to its own singleton type, which is each line written twice.

## Speed

On Roblox, µs a call, the middle of five rounds of 10,000. Each version ran in its own task beside the lines by hand; in brackets, its time over by hand's on that server. The first row is by hand's own, from Rivet's task.

| Version | A rich line | grouped | short | count | ordinal | A line in es-mx | Roman |
|---|---|---|---|---|---|---|---|
| by hand, in Rivet's task | 1.09 | 0.82 | 0.25 | 0.09 | 0.10 | 0.18 | 0.59 |
| by hand unescaped | 0.92 (0.7×) |  |  |  |  |  |  |
| **Rivet** | 2.08 (1.9×) | 1.32 (1.6×) | 0.65 (2.6×) | 0.58 (6.3×) | 0.99 (9.4×) | 1.87 (10.3×) |  |
| formati | 3.66 (3.6×) |  |  |  |  |  |  |
| rich-text-stream | 3.85 (2.9×) |  |  |  |  |  |  |
| Markua | 3.14 (2.6×) |  |  |  |  |  |  |
| Nevermore | 1.65 (1.5×) | 1.23 (1.4×) | 1.11 (4.2×) |  | 3.66 (29.8×) |  |  |
| localize | 5.74 (4.5×) | 4.29 (4.8×) | 7.86 (25.6×) | 4.08 (36.1×) | 4.07 (37.3×) | 4.03 (22.0×) |  |
| lexi | 2.85 (2.4×) |  |  |  |  | 1.71 (9.9×) |  |
| cldr | 11.24 (10.2×) | 12.53 (14.4×) | 19.45 (59.3×) | 16.94 (158.3×) | 25.83 (248.3×) | 14.67 (72.6×) |  |
| Roblox's translator | 2.51 (2.3×) | 1.70 (2.1×) |  |  |  | 1.67 (9.5×) |  |
| formatting |  | 0.85 (1.0×) | 0.55 (2.3×) |  |  |  |  |
| number-manipulator |  | 1.10 (0.9×) | 0.79 (2.1×) |  |  |  |  |
| abbreviate |  | 0.91 (1.1×) | 2.06 (8.6×) |  |  |  |  |
| FormatNumber |  | 13.24 (15.7×) | 13.18 (35.9×) |  |  |  |  |
| Scribe |  |  | 1.42 (5.2×) |  |  |  |  |
| Hydrogen |  |  | stops |  |  |  |  |
| AlyaNum |  |  | 0.83 (3.0×) |  |  |  |  |
| SerikaNum |  |  | 0.62 (2.2×) |  |  |  |  |
| roman-numerals |  |  |  |  |  |  | 2.04 (3.0×) |

By hand's own times differ from server to server by up to 1.8 times (a rich line 0.99 to 1.76 µs, a count 0.085 to 0.144), which is why each version is weighed against by hand on its own server. Hydrogen stops on 45.6M, as above. The times off Roblox, interpreted and native, are in [bench/text.out](bench/text.out) too.

- **Nothing is fast at everything.** formatting and number-manipulator group as fast as by hand, and Nevermore's rich line is 1.5 times by hand's, but Nevermore's ordinal is 30 times: each call looks for the locale's rule again, and for `en-us`, which isn't a key, runs a `string.match` and a `string.lower` on each of its 24 languages ([ResolveLocaleUtils.lua](https://github.com/Quenty/NevermoreEngine/blob/3e652188c5/src/clienttranslator/src/Shared/Utils/ResolveLocaleUtils.lua)).
- **The translation libraries are the slow ones.** localize takes 4 to 8 µs a call, 22 to 37 times by hand's for a count, an ordinal or a line in a player's language; cldr 11 to 26 µs, up to 248 times; FormatNumber 13 µs. lexi and Roblox's translator take 1.7 µs for a line in a player's language, 10 times by hand's.
- **Rivet is in the middle.** It takes 1.6 to 2.6 times by hand's for the rich line and the numbers, and 6 to 10 times for a count, an ordinal and a line in a player's language. It is faster than every library at a count and an ordinal. It is slower than Nevermore at a rich line; than formatting, number-manipulator, abbreviate and Nevermore at grouping; than formatting, number-manipulator and SerikaNum at `short`; and than lexi and Roblox's translator at a line in a player's language, 1.87 µs against their 1.7.

## Rivet

Rivet is the one version that writes every line right and checks each before it runs. What it costs is the speed: two to ten times by hand's on Roblox. The pieces, off Roblox, interpreted (`-O2`, the Luau Rivet writes):

| Piece | µs |
|---|---|
| `rivet_hex(GOLD)`, the colour's hex, for every line | 0.53 |
| `grouped(3, 0, English)`: a `string.format` with a format built for the call, a `string.match` whose two results go through a table (`rivet_tuple`), and a second match for the sign | 0.56 |
| `language_of_locale("es-mx")`: `string.lower`, 7 `string.sub`s for Chinese, a match, then 42 comparisons to reach Spanish | 0.70 |
| `Line_text({"Ready", n}, 40)`, a table for the line, then the language's function | 2.0, with its count and escape |
| `tostring(3) .. " eggs"`, by hand's count | 0.09 |

Each piece does what by hand does, the long way. None of it is a check: the checks are all as Rivet compiles.

## What Rivet takes

**Its text at the speed of by hand.**

- **Missing.** On Roblox, beside by hand on the same server: a rich line takes 2.08 µs in Rivet, 1.09 by hand; `grouped` 1.32 and 0.82; `short` 0.65 and 0.25; a count 0.58 and 0.09; an ordinal 0.99 and 0.10; a line in a player's language 1.87 and 0.18 ([bench/text.out](bench/text.out)).
- **Done.** A colour that is a `let` in a `Rich` has its hex worked out once, as the program loads. `grouped` of a whole number with no places goes through no format and no table. A tuple from a call that may be nil, `let (a, b) = f() ?? (x, y)`, is unpacked without a table. `language_of_locale` is one table read on the locale's first part, after the Chinese ones. A line whose language is written, `Line.Ready(eggs: n).text(.English)`, calls that language's function with the values, with no table for the line. A value Rivet knows has nothing to escape, the result of `grouped` or `short`, isn't escaped again. `grouped` rounds a half up, as the libraries that round do (Nevermore, abbreviate, Scribe), and its comment says so.
- **Proof.** [bench/text.sh](bench/text.sh) on Roblox: each of Rivet's six costs within twice by hand's beside it, and its answers unchanged but `grouped(1234.5)`, which is `1,235`.

Nothing else. The libraries offer Roman numerals, compact numbers in words, a number read back from "5k", byte sizes, dates and units, and Markua's own tags. No game in the collection writes numbers in words or reads one back; Vesteria lists Roman numerals I to XX ([utilities.lua](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ReplicatedStorage/modules/utilities.lua#L15)) and its one use is commented out. lexi's lines-as-types are what Rivet's text blocks are already, checked in both solvers' place by the compiler.

## Read, not run

- **Nevermore's JSONTranslator** loads a game's lines from JSON into a LocalizationTable and formats with Roblox's `FormatByKey` through a ServiceBag, Blend and Rx: Roblox's translator, which runs above, with Nevermore's loading around it. 13 of the 57 sampled fixes are its loading and swapping.
- **Luix** is a VS Code extension: it completes tags inside `Text = "..."`, adds the closing tag, picks colours, and warns when a props table with tags lacks `RichText = true`. It reads string literals only, so a line built from values is never checked, and it offers `<sub>`, `<sup>` and `<comment>`, which Roblox's tag list doesn't have (creator-docs 922ac3d, ui/rich-text.md).

## Reliability

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | npm a month |
|---|---|---|---|---|---|---|---|---|---|
| [formati](https://github.com/raineyraine/formati) | 251 | 134 | MIT | 2025-11-29 | 0 | 1 | 3 of 31 | yes | 63 |
| [rich-text-stream](https://github.com/synergence/rich-text-stream) | 193 | 0 | ISC | 2021-05-29 | 0 | 1 | 2 of 8 | none | 99 |
| [Markua](https://github.com/anexpia/markua) | 422 | 283 | MIT | 2026-07-02 | 4 | 1 | 0 of 4 | none | |
| [Nevermore RichTextUtils](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/richtext) | 30 | 0 | MIT | 2026-11-25 | 9 | 3 | 4 of 25 | yes | |
| [Nevermore clienttranslator](https://github.com/Quenty/NevermoreEngine/tree/3e652188c5/src/clienttranslator) | 2,803 | 2,529 | MIT | 2026-12-11 | 129 | 6 | 38 of 355 | yes | |
| [localize](https://github.com/DiscontentDino/localize) | 4,496 | 0 | ISC | 2026-11-02 | 28 | 1 | 7 of 49 | no | 95 |
| [lexi](https://github.com/daimond113/lexi) | 333 | 0 | MIT in its manifests | 2025-10-05 | 0 | 2 | 0 of 6 | no | |
| [cldr](https://github.com/wo-der/cldr) | 2,225 | 0 | MIT | 2025-02-25 | 0 | 1 | 1 of 10 | none | 63 |
| [formatting](https://github.com/R-unic/rbx-formatting) | 457 | 168 | ISC (package.json) | 2025-03-21 | 0 | 1 | 0 of 4 | yes | 46 |
| [number-manipulator](https://github.com/alihsaas/number-manipulator) | 90 | 0 | ISC (package.json) | 2025-08-25 | 0 | 2 | 3 of 10 | none | 147 |
| [abbreviate](https://github.com/OverHash/Roblox-TS-Libraries/tree/8a3ce46001/abbreviate) | 275 | 174 | MPL-2.0 (package.json) | 2026-01-04 | 10 | 3 | 8 of 47 | none | 10,753 |
| FormatNumber | 1,954 | 0 | Apache-2.0 (package.json) | 2022-10-04 | 0 | 1 | 1 of 2 | none | 256 |
| [Scribe](https://github.com/ericplane/Scribe) | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes | |
| [Hydrogen](https://github.com/teamhydrogen/hydrogen) | 1,437 | 40 | MIT | 2026-08-03 | 31 | 2 | 27 of 69 | yes | |
| [AlyaNum](https://github.com/evilbocchi/alyanum) | 2,322 | 4,984 | MIT | 2026-08-24 | 64 | 5 | 21 of 107 | yes | 41 |
| [SerikaNum](https://github.com/evilbocchi/serikanum) | 687 | 10,390 | MIT | 2026-08-24 | 18 | 2 | 6 of 62 | yes | 305 |
| [roman-numerals](https://github.com/Rimuy/rbx-roman-numerals) | 84 | 0 | MIT | 2022-05-06 | 0 | 2 | 0 of 6 | none | 106 |
| [Luix](https://github.com/ericplane/Luix) (TypeScript) | 20,451 | 457 | MIT | 2026-10-17 | 27 | 3 | 2 of 25 | none | |

From [scripts/reliability.py](scripts/reliability.py); lines and tests are Luau lines, Luix's TypeScript. abbreviate is archived. Scribe's and Hydrogen's are the whole library's, of which this note runs one function.

- **The libraries that carry the bugs above have no tests of them.** formati's tests check each tag on the word "raw" and never an escape; for its font and stroke they are `warn("auto PASS for <font>, no tests written")`. rich-text-stream, cldr, number-manipulator, FormatNumber and roman-numerals have no tests; localize has a generator and none. Nevermore's number modules are tested, and none of their answers stopped.
- **Most are one person's and quiet.** 8 of the 18 had no commit in the last year; 7 are one author's.

## Found on the way

- **The decisions' readings.** [Rich text is a type](../decisions/2026-12-15-1311-rich-text-is-a-type-checked-as-rivet-compiles.md) says of formati, rich-text-stream and Markua: "Each escapes only when asked." formati escapes by default, the same wrong way as rich-text-stream; its `font` writes nothing; Nevermore's `sanitizeRichText`, which escapes right, wasn't named. [Numbers and counts](../decisions/2026-12-15-1312-numbers-and-counts-are-rivet-text.md) says every library that writes numbers or plurals was read, and names three; there are twelve, three of which stop on a number. [A game's lines](../decisions/2026-12-15-1433-a-games-lines-are-text-blocks-one-per-language.md) calls lexi unlicensed, "so only counted"; its manifests say MIT, so it runs here. It says cldr has plural rules; cldr misreads them.
- **cldr stops on a negative number.** `FormatDecimal(locale, -1234567)` stops with `invalid use of '%' in replacement string`: its minus sign goes into a `gsub` replacement as it is.

## So

Rivet writes every line right and checks each before it runs; no library does both, and most do neither. The collection's games write their text by hand; one escapes, and only its log lines, after rich text broke them. What Rivet lacks is speed: its text is two to ten times by hand's, from pieces that redo at every call what is known as it compiles.
