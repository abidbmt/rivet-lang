--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from rich-chat.rivet, the client's part, at -O1. Edit the Rivet file, not this one.
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local rivet_thread

do
	local map, files, shift = "1 0 200 1 202 3 203 4 209 5 212 4 214 8 215 9 221 10 222 11 223 12 224 13 227 16 228 17 229 16 231 20 232 21 233 22 235 23 252 24 255 27 258 0", {"rich-chat.rivet", 0}, debug.info(1, "l") - 10
	local source = debug.info(1, "s")
	local starts, lines

	-- The Rivet place, as `file:line`, of one of this module's Luau lines.
	local function place(luau: number): string?
		if starts == nil then
			starts, lines = {}, {}

			for at, line in string.gmatch(map, "(%d+) (%d+)") do
				table.insert(starts, tonumber(at))
				table.insert(lines, tonumber(line))
			end
		end

		local low, high, found = 1, #starts, 0

		while low <= high do
			local mid = (low + high) // 2

			if starts[mid] <= luau - shift then
				found, low = mid, mid + 1
			else
				high = mid - 1
			end
		end

		local line = lines[found]

		if line == nil or line == 0 then
			return nil
		end

		for i = #files - 1, 1, -2 do
			if files[i + 1] < line then
				return `{files[i]}:{line - files[i + 1]}`
			end
		end

		return nil
	end

	-- The framework's lines are its own: a stop names the game's.
	local function framework(at: string): boolean
		return string.find(at, "^rivet[/.]") ~= nil
	end

	local function trace(message: any): string
		local out = {}
		local first = nil
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at and not framework(at) then
				first = first or at
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)

			if at and first and framework(at) then
				at = first
			end

			return if at then `{at}: ` else nil
		end)

		table.insert(out, 1, text)
		return table.concat(out, "\n")
	end

	-- On Roblox, a stop's first line (its Rivet place and message) is the
	-- error, which the Error Report counts by its text; the rest goes just
	-- before it as a structured warning, which the Report counts by its
	-- template. Off Roblox there is no LogService:Warn, and a stop is whole.
	local logs = nil

	pcall(function()
		local service = game:GetService("LogService")

		if service.Warn ~= nil then
			logs = service
		end
	end)

	local slow, begin, finish = {}, debug.profilebegin, debug.profileend

	-- The Developer Console's Luau heap names memory by this category.
	local setcategory, resetcategory = debug.setmemorycategory, debug.resetmemorycategory

	function rivet_thread(
		started: string,
		f: (...any) -> ...any,
		timed: boolean?,
		stopped: ((...any) -> ())?,
		heard: number?
	): (...any) -> ()
		return function(...)
			local t = 0

			if timed then
				if begin then
					begin(started)
				end

				t = os.clock()
			end

			if setcategory then
				setcategory(started)
			end

			local ok, message = xpcall(f, trace, ...)

			if setcategory then
				resetcategory()
			end

			if timed then
				local took = os.clock() - t

				if finish then
					finish()
				end

				if took > 0.004 and t - (slow[started] or -1000) >= 30 then
					slow[started] = t
					local ms = string.format("%.1f", took * 1000)

					if logs == nil or not pcall(logs.Warn, logs, "slow: the " .. started .. " ran {ms} ms in one go (a frame has 16.7 ms)", { ms = ms }) then
						warn(`slow: the {started} ran {ms} ms in one go (a frame has 16.7 ms)`)
					end
				end
			end

			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end

				local text = `{message}\n  in the {started}`
				local first, rest = string.match(text, "^([^\n]*)\n(.*)$")

				if first ~= nil and logs ~= nil and pcall(logs.Warn, logs, "{stop}\n{more}", { stop = first, more = rest }) then
					error(first, 0)
				end

				error(text, 0)
			end
		end
	end
end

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

local function rivet_child(x: Instance, name: string, class: string): Instance?
	local c = x:FindFirstChild(name)

	if c ~= nil and c:IsA(class) then
		return c
	end

	return nil
end

local GOLD: Color3 = Color3.fromRGB(255, 219, 12)

local function general()
	local channels = TextChatService:FindFirstChild("TextChannels")

	if channels == nil then
		return nil
	end

	local _1 = channels:FindFirstChild("RBXGeneral")
	if _1 ~= nil and not _1:IsA("TextChannel") then _1 = nil end
	return _1
end

local function leveled(name: string, level: number)
	local channel = general()

	if channel == nil then
		return
	end

	local line: string = `<font color="{rivet_hex(GOLD)}"><b>{rivet_rich(name)}</b> has reached Lvl.{level}!</font>`
	channel:DisplaySystemMessage(line)
	channel:DisplaySystemMessage(`<i>{rivet_rich(name)}</i> waves`, "Wave")
	channel:DisplaySystemMessage(rivet_rich(name))
end

local function shown(message)
	return `<b>{message.PrefixText}</b> {message.Text}`
end

do
	TextChatService.MessageReceived:Connect(rivet_thread("`on` at rich-chat.rivet:21", function(message)
		message.PrefixText = `<font color="{rivet_hex(GOLD)}">[VIP]</font> {message.PrefixText}`

		do
			local _2 = Instance.new("TextLabel")
			_2.AutoLocalize = false
			_2.RichText = true
			_2.Text = shown(message)
			local _3
			local it = Players.LocalPlayer

			if it ~= nil then
				_3 = rivet_child(it, "PlayerGui", "PlayerGui")
			else
				_3 = nil
			end

			_2.Parent = _3
		end

		TextChatService:DisplayBubble(workspace, message.Text)
	end, true))

	leveled("<Ana>", 12)
end

return nil
