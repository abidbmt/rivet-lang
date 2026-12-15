-- localize 2.0.0 (DiscontentDino, ISC), as its README: each language's lines a table of keys,
-- read through a backend; `i18n:t(key, { count = n })` picks `key_one`, `key_few`, `key_other`
-- by CLDR's rules; `ordinal = true` picks `key_ordinal_two`; `{{name}}` puts in a value and
-- `{{odds, number}}` writes a number as the language does; `i18n:formatNumber(n, { notation =
-- "compact" })` gives `1.5K`. A Roblox locale is made a language with robloxLocaleIdToLanguageCode,
-- English when it gives none; one instance for each language.
return function(Packages)
	local Localize = require(Packages.localize)
	local TRANSLATIONS = {
		en_US = {
			translation = {
				hatch = '<b>{{who}}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {{odds, number}}',
				eggs_one = "{{count}} egg",
				eggs_other = "{{count}} eggs",
				ready_one = "{{count}} egg ready",
				ready_other = "{{count}} eggs ready",
				place_ordinal_one = "{{count}}st",
				place_ordinal_two = "{{count}}nd",
				place_ordinal_few = "{{count}}rd",
				place_ordinal_other = "{{count}}th",
			},
		},
		es_ES = {
			translation = {
				ready_one = "{{count}} huevo listo",
				ready_other = "{{count}} huevos listos",
			},
		},
		pl_PL = {
			translation = {
				eggs_one = "{{count}} jajko",
				eggs_few = "{{count}} jajka",
				eggs_many = "{{count}} jajek",
			},
		},
	}
	local backend = {
		read = function(language, namespace)
			local lines = TRANSLATIONS[language]
			return lines and lines[namespace] or {}
		end,
	}
	local made = {}
	local function i18n(language: string)
		local found = made[language]
		if not found then
			found = Localize.new({ language = language, fallbackLanguage = "en_US", backend = backend })
			made[language] = found
		end
		return found
	end
	local english = i18n("en_US")
	local polish = i18n("pl_PL")
	local function of(locale: string)
		return i18n(Localize.robloxLocaleIdToLanguageCode(locale) or "en_US")
	end
	return {
		rich = function(who: string, odds: number): string
			return english:t("hatch", { who = who, odds = odds })
		end,
		grouped = function(n: number): string
			return english:formatNumber(n)
		end,
		short = function(n: number): string
			return english:formatNumber(n, { notation = "compact" })
		end,
		count = function(n: number): string
			return english:t("eggs", { count = n })
		end,
		polish = function(n: number): string
			return polish:t("eggs", { count = n })
		end,
		ordinal = function(n: number): string
			return english:t("place", { count = n, ordinal = true })
		end,
		say = function(locale: string, n: number): string
			return of(locale):t("ready", { count = n })
		end,
		lost = function(locale: string): string
			return of(locale):t("hatch_ready", { count = 3 })
		end,
		bare = function(locale: string): string
			return of(locale):t("ready")
		end,
	}
end
