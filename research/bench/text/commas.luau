-- The collection's most common way to put commas in a number (research/text.md, "What the
-- collection does"): a gsub that takes three digits off the front, again until none is left. The
-- versions of a library that has no grouping of its own write the rich line's number with it, as
-- a game using that library does.
return function(n: number): string
	local formatted = tostring(n)
	while true do
		local k
		formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1,%2")
		if k == 0 then
			return formatted
		end
	end
end
