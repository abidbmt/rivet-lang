--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from loop-vars.rivet at -O1. Edit the Rivet file, not this one.
local rivet_thread
do
	local map, files, shift = "1 0 100 1 101 2 102 3 103 5 104 6 108 7 109 8 112 9 113 10 120 15 121 16 123 18 124 19 125 20 126 21 128 0", {"loop-vars.rivet", 0}, debug.info(1, "l") - 7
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
					warn(`slow: the {started} ran {string.format("%.1f", took * 1000)} ms in one go (a frame has 16.7 ms)`)
				end
			end
			if not ok then
				if stopped then
					-- A remote's client hears that it will get no value.
					pcall(stopped, ...)
				end
				local text = `{message}\n  in the {started}`
				error(text, 0)
			end
		end
	end
end
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end
local total: number = 0
local count: number = 0
local biggest: number = 0
@native local function add_up(list: {any})
	local total_ = total
	local count_ = count
	local biggest_ = biggest
	for _, x: number in list do
		count_ += 1
		local _1 = total_ + math.floor(x)
		if _1 * 0 ~= 0 then total = total_; count = count_; biggest = biggest_; rivet_whole("math.floor") end
		total_ = _1
		if x > biggest_ then
			biggest_ = x
		end
	end
	total = total_
	count = count_
	biggest = biggest_
end
task.spawn(rivet_thread("`spawn` at loop-vars.rivet:15", function()
	add_up({1.5, 2.5, 1 / 0, 4.5})
end, true))
task.spawn(rivet_thread("`spawn` at loop-vars.rivet:18", function()
	print(`after a stop part way: total {total}, count {count}, biggest {biggest}`)
	add_up({10.25})
	print(`then: total {total}, count {count}, biggest {biggest}`)
end, true))
return nil
