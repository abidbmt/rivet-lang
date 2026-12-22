-- Rivet (text.rivet, as the compiler writes it at -O1): the lines a `text` block in English with
-- one in Spanish, and one in Polish whose line names each form `plural` gives; the name in the
-- rich line a `string` in a `Rich`, escaped as it runs; `rivet.text`'s grouped, short, count and
-- ordinal. A line no language has, or a line that leaves out its value, doesn't compile, so it
-- never runs (text.sh shows what `rivet check` says); Rivet has no Roman numerals.
return function(Packages)
	local r = require(Packages.Game["rivet-program"])
	local function unwritten()
		error("not run: Rivet doesn't compile it (rivet check, above)", 2)
	end
	return {
		rich = r.rich,
		grouped = r.group,
		short = r.shorten,
		count = r.counted,
		polish = r.polish,
		ordinal = r.place,
		say = r.say,
		lost = unwritten,
		bare = unwritten,
	}
end
