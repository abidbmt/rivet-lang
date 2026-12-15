--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from test-waits.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread

do
	local map, files, shift = "1 0 161 7 162 8 163 9 164 10 166 12 167 13 168 14 170 16 171 17 172 18 173 19 176 22 180 26 181 27 182 28 185 31 188 34 189 35 191 37 192 38 195 41 196 42 197 41 199 45 200 46 201 47 202 48 206 52 207 53 210 54 211 53 212 55 213 53 214 56 215 53 216 52 218 60 219 0", {"test-waits.rivet", 0}, debug.info(1, "l") - 8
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

local phase: number = 0
local seconds_left: number = 0
local heard: {any} = {}
local last_hit: number = -100

local function start_round(length: number)
	phase = 1
	seconds_left = length

	task.spawn(rivet_thread("`spawn` at test-waits.rivet:16", @native function()
		while seconds_left > 0 do
			task.wait(1)
			seconds_left -= 1
		end

		phase = 2
	end))
end

local function ring_later()
	task.delay(2.5, rivet_thread("`after` at test-waits.rivet:27", function()
		table.insert(heard, "ring")
	end, true))

	table.insert(heard, "now")
end

local function can_hit()
	local now: number = os.clock()

	if now - last_hit < 1 then
		return false
	end

	last_hit = now
	return true
end

@native local function countdown(from: number)
	for i = 1, from do
		task.wait(1)
		table.insert(heard, `{from - i}`)
	end
end

local function round_text()
	local _1 = phase

	if _1 == 0 then
		return "waiting for players"
	elseif _1 == 1 then
		return `{seconds_left} s left`
	else
		return "round over"
	end
end

print("the game runs; its tests do not")
return nil
