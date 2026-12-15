--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local Selection = game:GetService("Selection")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local rivet_thread

do
	local map, files, shift = "1 0 161 1 162 2 164 4 165 5 168 8 169 9 170 10 172 12 173 13 176 16 177 13 179 19 180 20 181 21 184 24 193 21 195 50 196 51 197 52 198 53 199 54 201 56 202 57 204 59 205 60 212 61 216 65 217 61 219 68 220 69 223 68 225 72 226 73 229 74 233 78 234 79 236 81 237 82 238 83 241 86 243 88 244 89 247 92 248 93 250 95 251 96 254 99 257 102 258 103 260 105 261 106 264 109 267 0", {"tidy.rivet", 0, "main.rivet", 47}, debug.info(1, "l") - 15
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

	local function trace(message: any): string
		local text = string.gsub(tostring(message), "^(.-):(%d+): ", function(chunk, luau)
			local at = chunk == source and place(tonumber(luau) :: number)
			return if at then `{at}: ` else nil
		end)

		local out = { text }
		local level = 2

		while true do
			local s, l, name = debug.info(level, "sln")

			if s == nil then
				break
			end

			local at = s == source and place(l)

			if at then
				table.insert(out, if name ~= "" then `  at {at}, in {name}` else `  at {at}`)
			end

			level += 1
		end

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

			local ok, message = xpcall(f, trace, ...)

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

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

@native local function line_up(spots: {any})
	local count: number = #spots

	if count < 3 then
		return spots
	end

	local first: vector = spots[1]
	local step: vector = (spots[count] - first) / (count - 1)
	local out: {any} = {}

	for i = 0, count - 1 do
		table.insert(out, first + step * i)
	end

	return out
end

local function snapped(at: vector, grid: number)
	if grid <= 0 then
		return at
	end

	local _1 = math.round(at.X / grid)
	if _1 * 0 ~= 0 then rivet_whole("math.round") end
	local _2 = _1 * grid
	local _3 = math.round(at.Y / grid)
	if _3 * 0 ~= 0 then rivet_whole("math.round") end
	local _4 = _3 * grid
	local _5 = math.round(at.Z / grid)
	if _5 * 0 ~= 0 then rivet_whole("math.round") end
	return Vector3.new(_2, _4, _5 * grid)
end

local toolbar = plugin:CreateToolbar("Tidy") or error("`plugin.CreateToolbar(\"Tidy\")` is nil")
local line_button = toolbar:CreateButton("TidyLineUp", "Space the selected parts evenly between the first and the last", "", "Line up") or error("`toolbar.CreateButton(\"TidyLineUp\", \"Space the selected parts evenly between the first and the last\", \"\", \"Line up\")` is nil")
local snap_button = toolbar:CreateButton("TidySnap", "Move each selected part onto Studio's grid", "", "Snap") or error("`toolbar.CreateButton(\"TidySnap\", \"Move each selected part onto Studio's grid\", \"\", \"Snap\")` is nil")
line_button.ClickableWhenViewportHidden = true
snap_button.ClickableWhenViewportHidden = true

@native local function selected_parts()
	local parts: {any} = {}

	for _, picked in Selection:Get() do
		local part = picked

		if not part:IsA("BasePart") then
			part = nil
		end

		if part ~= nil then
			table.insert(parts, part)
		end
	end

	return parts
end

local function begin(name: string)
	local _6 = ChangeHistoryService:TryBeginRecording(name, name)
	if type(_6) ~= "string" then _6 = nil end
	return _6
end

local function finish(recording: string?)
	local id: string? = recording

	if id ~= nil then
		ChangeHistoryService:FinishRecording(id, Enum.FinishRecordingOperation.Commit, nil)
	end
end

line_button.Click:Connect(rivet_thread("`on` at main.rivet:31", @native function()
	local parts: {any} = selected_parts()

	if #parts < 3 then
		print("Tidy: select three parts or more to line up")
		return
	end

	local spots: {any} = {}

	for _, part in parts do
		table.insert(spots, part.Position)
	end

	local recording: string? = begin("Line up")
	local lined: {any} = line_up(spots)

	for i = 1, #parts do
		(parts[i] or rivet_past_end(parts, i)).Position = lined[i] or rivet_past_end(lined, i)
	end

	finish(recording)
end, true))

snap_button.Click:Connect(rivet_thread("`on` at main.rivet:55", @native function()
	local recording: string? = begin("Snap")

	for _, part in selected_parts() do
		part.Position = snapped(part.Position, plugin.GridSize)
	end

	finish(recording)
end, true))

return {
	["tidy"] = {
		line_up = line_up,
		snapped = snapped,
	},
}
