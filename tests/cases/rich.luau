--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from rich.av at -O1. Edit the Anvil file, not this one.
local anvil_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function anvil_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function shout(name: string, coins: number)
	return `<b>{anvil_rich(name)}</b> wins <font color="#ffd700" size="{coins * 10}">{coins} coins</font>`
end

local function as_rich(text: string)
	return anvil_rich(text)
end

print(shout("<Ana> & 'Bo'", 3))
print(as_rich("<Ana> & 'Bo'"))
local line: string = "a &lt; b<br/>c &#65; <!-- not shown --><uc>loud</uc>"
print(line)
print(line .. anvil_rich("<Ana> & 'Bo'"))
print(anvil_rich("<Ana> & 'Bo'") .. line)
local either: string = if string.len("<Ana> & 'Bo'") > 3 then anvil_rich("<Ana> & 'Bo'") else line
print(either)
local fixed: string = `<i>{"1 &lt; 2"}</i>`
print(fixed)
print("<b>Ana</b> wins")
return nil
