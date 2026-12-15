-- cldr 1.1.0 (wo-der, MIT; Blockzez's CLDRTools, "Undocumented!"), as its README: a Locale from
-- its language and territory, `Numbers.FormatDecimal(locale, n)` and
-- `Numbers.FormatCompactDecimal(locale, n)` from CLDR's data; `Texts.FormatPluralizedText(locale,
-- forms, n)` picks a line by `locale.numbers.pluralForm(n)` and puts the number in for `{0}`.
-- An ordinal's form is `locale.numbers.ordinalForm(n)`; its words are the game's. The game's lines
-- are a table for each language it has, English for the rest. text.sh mounts the CLDR data of
-- English, Spanish and Polish alone: the rest is 8.5 MB.
return function(Packages)
	local CLDR = require(Packages.cldr)
	local english = CLDR.Locale.new("en", "US")
	local polish = CLDR.Locale.new("pl", "PL")
	local LINES = {
		en = { ready = { one = "{0} egg ready", other = "{0} eggs ready" } },
		es = { ready = { one = "{0} huevo listo", other = "{0} huevos listos" } },
	}
	local LOCALES = { en = english, es = CLDR.Locale.new("es", "MX") }
	local ORDINALS = { one = "{0}st", two = "{0}nd", few = "{0}rd", other = "{0}th" }
	local function language(locale: string): string
		local code = string.sub(locale, 1, 2)
		return if LINES[code] then code else "en"
	end
	return {
		rich = function(who: string, odds: number): string
			return CLDR.Texts.FormatText(
				'<b>{0}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {1}',
				who,
				CLDR.Numbers.FormatDecimal(english, odds)
			)
		end,
		grouped = function(n: number): string
			return CLDR.Numbers.FormatDecimal(english, n)
		end,
		short = function(n: number): string
			return CLDR.Numbers.FormatCompactDecimal(english, n)
		end,
		count = function(n: number): string
			return CLDR.Texts.FormatPluralizedText(english, { one = "{0} egg", other = "{0} eggs" }, n)
		end,
		polish = function(n: number): string
			return CLDR.Texts.FormatPluralizedText(polish, { one = "{0} jajko", few = "{0} jajka", many = "{0} jajek" }, n)
		end,
		ordinal = function(n: number): string
			return (string.gsub(ORDINALS[english.numbers.ordinalForm(n)], "{0}", tostring(n)))
		end,
		say = function(locale: string, n: number): string
			local code = language(locale)
			return CLDR.Texts.FormatPluralizedText(LOCALES[code], LINES[code].ready, n)
		end,
		lost = function(locale: string): string
			local code = language(locale)
			return CLDR.Texts.FormatPluralizedText(LOCALES[code], LINES[code].hatch_ready, 3)
		end,
		bare = function(locale: string): string
			return CLDR.Texts.FormatText(LINES[language(locale)].ready.other)
		end,
	}
end
