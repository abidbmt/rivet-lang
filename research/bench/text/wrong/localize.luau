--!strict
-- localize in Luau, as its README: the same three slips as ts/wrong/localize.ts.
local Localize = require("./localize")

local i18n = Localize.new({
	language = "en_US",
	backend = {
		read = function(_language, _namespace)
			return {
				hatch = "<b>{{who}} hatched a Phoenix, 1 in {{odds, number}}",
				ready_one = "{{count}} egg ready",
				ready_other = "{{count}} eggs ready",
			}
		end,
	},
})

local a = i18n:t("redy", { count = 3 })
local b = i18n:t("ready")
local c = i18n:t("hatch", { odds = 12345 })
return { a, b, c }
