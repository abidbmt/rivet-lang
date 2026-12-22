--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from rich-colours.av at -O1. Edit the Anvil file, not this one.
local anvil_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function anvil_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function anvil_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
end

local JOINED: Color3 = Color3.fromRGB(100, 207, 100)

local function joined(name: string)
	return `<font color="{anvil_hex(JOINED)}">{anvil_rich(name)} has joined the server.</font>`
end

local function left(name: string)
	return `<font color="{anvil_hex(JOINED)}">{anvil_rich(name)} has left the server.</font>`
end

return nil
