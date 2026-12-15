--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from rich-labels.rivet at -O1. Edit the Rivet file, not this one.
local rivet_rich

do
	local escapes = {["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;"}

	function rivet_rich(text: string): string
		return (string.gsub(text, "[&<>\"']", escapes))
	end
end

local function rivet_hex(colour: Color3): string
	return string.format("#%02x%02x%02x", math.floor(colour.R * 255 + 0.5), math.floor(colour.G * 255 + 0.5), math.floor(colour.B * 255 + 0.5))
end

local GOLD: Color3 = Color3.fromRGB(255, 215, 0)

local function shout(name: string)
	return `<b>{rivet_rich(name)}</b> wins <font color="{rivet_hex(GOLD)}">gold</font>`
end

local gui = Instance.new("ScreenGui")
gui.Name = "Board"

do
	do
		local _1 = Instance.new("TextLabel")
		_1.Name = "Given"
		_1.AutoLocalize = false
		_1.RichText = true
		_1.Text = shout("Ana")
		_1.Parent = gui
	end

	do
		local _2 = Instance.new("TextLabel")
		_2.Name = "Written"
		_2.RichText = true
		_2.Text = `<i>{"Bo"}</i> &amp; co`
		_2.Parent = gui
	end

	do
		local _3 = Instance.new("TextLabel")
		_3.Name = "Plain"
		_3.Text = "<b>" .. "Cy" .. "</b>"
		_3.Parent = gui
	end
end

gui.Parent = workspace
local label = Instance.new("TextLabel")
label.Parent = gui
label.RichText = true
label.AutoLocalize = false
label.Text = shout("Dee")
local plain = gui:FindFirstChild("Plain")

if plain ~= nil and not plain:IsA("TextLabel") then
	plain = nil
end

if plain ~= nil then
	plain.RichText = true
	plain.AutoLocalize = false
	plain.Text = shout("Eve")
end

return nil
