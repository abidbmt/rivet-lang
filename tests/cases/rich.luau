--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from rich.rivet at -O1. Edit the Rivet file, not this one.
local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function shout(name: string, coins: number)
	return `<b>{rivet_rich(name)}</b> wins <font color="#ffd700" size="{coins * 10}">{coins} coins</font>`
end

local function as_rich(text: string)
	return rivet_rich(text)
end

print(shout("<Ana> & 'Bo'", 3))
print(as_rich("<Ana> & 'Bo'"))
local line: string = "a &lt; b<br/>c &#65; <!-- not shown --><uc>loud</uc>"
print(line)
print(line .. rivet_rich("<Ana> & 'Bo'"))
print(rivet_rich("<Ana> & 'Bo'") .. line)
local either: string = if string.len("<Ana> & 'Bo'") > 3 then rivet_rich("<Ana> & 'Bo'") else line
print(either)
local fixed: string = `<i>{"1 &lt; 2"}</i>`
print(fixed)
print("<b>Ana</b> wins")
return nil
