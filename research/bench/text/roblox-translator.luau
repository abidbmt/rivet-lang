-- Roblox's own translator: a LocalizationTable with each line's Source and a translation per
-- language, `table:GetTranslator(locale)`, and `translator:FormatByKey(key, values)`, whose
-- `{odds:num}` writes `12,345.00` (creator-docs, translate-dynamic-content). It has no plurals,
-- so a line is written for every count. Roblox only.
return function(_Packages)
	if __standin then
		return nil
	end
	local LocalizationService = game:GetService("LocalizationService")
	local lines = Instance.new("LocalizationTable")
	lines.SourceLocaleId = "en-us"
	local function line(key: string, source: string)
		lines:SetEntryValue(key, source, "", "en-us", source)
	end
	line("hatch", '<b>{who}</b> hatched <font color="#FFD700">a Phoenix</font>, 1 in {odds:num}')
	line("ready", "{count:int} eggs ready")
	line("grouped", "{n:num}")
	lines:SetEntryValue("ready", "{count:int} eggs ready", "", "es", "{count:int} huevos listos")
	lines.Parent = LocalizationService
	local translators = {}
	local function translator(locale: string): Translator
		local found = translators[locale]
		if not found then
			found = lines:GetTranslator(locale)
			translators[locale] = found
		end
		return found
	end
	local english = translator("en-us")
	return {
		rich = function(who: string, odds: number): string
			return english:FormatByKey("hatch", { who = who, odds = odds })
		end,
		grouped = function(n: number): string
			return english:FormatByKey("grouped", { n = n })
		end,
		say = function(locale: string, n: number): string
			return translator(locale):FormatByKey("ready", { count = n })
		end,
		lost = function(locale: string): string
			return translator(locale):FormatByKey("hatch_ready", { count = 3 })
		end,
		bare = function(locale: string): string
			return translator(locale):FormatByKey("ready", {})
		end,
	}
end
