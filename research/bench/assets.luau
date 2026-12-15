-- Pain 49: an image's id by its name, in every way the collection names one, and on a label.
--   "by name": the id of one named image, asked for 100,000 times. By hand it is the string
--     itself, and Rivet writes the same string where a game reads an `Image` field (`Bell.coin`
--     becomes "rbxassetid://86471768414552" in tests/roblox/assets' build). The rest read the
--     module a tool wrote, as the tool wrote it in a project of the collection: Tarmac's nested
--     table (slither) and flat table (Lydie's icons), asphalt's nested table (photobooth),
--     tungsten's flat table (vitre); or call a library that finds an icon by its name at run time
--     (lucide-roblox, and the module rbx-iconify writes, from its own test).
--   "on a label", on Roblox only: one of two images, by turns, put on an ImageLabel, 10,000 times:
--     `Image` as a string; `ImageContent` as a Content made each time or made once; and the
--     libraries that give a sprite set `ImageRectOffset` and `ImageRectSize` too.
-- Built and run by research/bench/run.sh assets.
local n = 100_000
local shows = 10_000

local TarmacSlither = require(Packages.TarmacSlither)
local TarmacLydie = require(Packages.TarmacLydie)
local AsphaltPhotobooth = require(Packages.AsphaltPhotobooth)
local TungstenVitre = require(Packages.TungstenVitre)
local Lucide = require(Packages.Lucide)
local iconify = require(Packages.Iconify)

-- Each version: { name, id() -> string, show(label) or nil }. The sheet rbx-iconify points at is
-- uploaded by another tool, which keeps its id in a table of sheets by number (its README).
local iconifySheets = { [1] = "rbxassetid://14884183308" }
local LUCIDE = { [true] = "server", [false] = "rewind" }
local ICONIFY = { [true] = "lucide:x", [false] = "lucide:chevron-down" }
local IDS = { [true] = "rbxassetid://14884183308", [false] = "rbxassetid://14884183395" }
local versions = {
	{
		"by hand, and Rivet's `Image` field",
		function()
			return "rbxassetid://14884183308"
		end,
	},
	{
		"Tarmac, nested (slither)",
		function()
			return TarmacSlither.images.skins.snake_awesome_body
		end,
	},
	{
		"Tarmac, flat (Lydie's icons)",
		function()
			return TarmacLydie.activity
		end,
	},
	{
		"asphalt, nested (photobooth)",
		function()
			return AsphaltPhotobooth.processed.dark.logo
		end,
	},
	{
		"tungsten, flat (vitre)",
		function()
			return TungstenVitre.Cross
		end,
	},
	{
		"lucide-roblox, `GetAsset`",
		function()
			return Lucide.GetAsset("server", 48).Url
		end,
		function(label, odd)
			local asset = Lucide.GetAsset(LUCIDE[odd], 48)
			label.Image = asset.Url
			label.ImageRectSize = asset.ImageRectSize
			label.ImageRectOffset = asset.ImageRectOffset
		end,
	},
	{
		"rbx-iconify, its module",
		function()
			return iconifySheets[iconify("lucide:x", "default").sheet]
		end,
		function(label, odd)
			local icon = iconify(ICONIFY[odd], "default")
			label.Image = iconifySheets[icon.sheet]
			label.ImageRectOffset = icon.offset
			label.ImageRectSize = icon.size
		end,
	},
}

local function middle(f)
	local times = {}
	for _ = 1, 9 do
		table.insert(times, f())
	end
	table.sort(times)
	return times[5]
end

for _, version in versions do
	local id = version[2]
	local length = 0
	local us = middle(function()
		local start = os.clock()
		for _ = 1, n do
			length += #id()
		end
		return (os.clock() - start) / n * 1e6
	end)
	assert(length > 0)
	print(string.format("by name | %s | %.4f us | %s", version[1], us, id()))
end

if __standin then
	return
end

local made = { [true] = Content.fromUri(IDS[true]), [false] = Content.fromUri(IDS[false]) }
local shown = {
	{
		"by hand, `Image` as a string",
		function(label, odd)
			label.Image = IDS[odd]
		end,
	},
	{
		"`ImageContent`, a Content made each time",
		function(label, odd)
			label.ImageContent = Content.fromUri(IDS[odd])
		end,
	},
	{
		"`ImageContent`, a Content made once",
		function(label, odd)
			label.ImageContent = made[odd]
		end,
	},
}
for _, version in versions do
	if version[3] then
		table.insert(shown, { version[1] .. ", with its sprite", version[3] })
	end
end

for _, version in shown do
	local show = version[2]
	local label = Instance.new("ImageLabel")
	local us = middle(function()
		local start = os.clock()
		for i = 1, shows do
			show(label, i % 2 == 1)
		end
		return (os.clock() - start) / shows * 1e6
	end)
	print(string.format("on a label | %s | %.3f us | %s", version[1], us, label.Image))
	label:Destroy()
end
