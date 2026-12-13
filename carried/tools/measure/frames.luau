-- The frame counter of tools/measure.py: put after a stage's stand-in and its game's Luau, run by the
-- measuring host (host.cpp), which gives it `measure`. A driver calls `_measure.tick()` where each frame
-- starts, `_measure.sent(...)` and `_measure.received(...)` where a remote carries values, and
-- `_measure.finish(name)` at the end, which prints one line, `MEASURE {…}`, that measure.py reads.
-- It keeps each frame's numbers in lists made before the first frame, so it makes no table and no
-- string while frames run, and what it counts is the game's.
local _measure = {}
do
	-- What these lists take is counted and taken out of every number of the heap below.
	measure.collect()
	local before = measure.heap()
	-- As many frames as the run will have, which measure.py writes ahead of this file.
	local MAX = _measure_max or 10_000
	local times = table.create(MAX, 0)      -- seconds, from one tick to the next
	local made = table.create(MAX, 0)       -- bytes the frame added to the heap, swept or not
	local objects = table.create(MAX, 0)    -- objects and blocks the frame made
	local gc_time = table.create(MAX, 0)    -- seconds in the collector's steps during the frame
	local gc_long = table.create(MAX, 0)    -- the frame's longest step of the collector
	local frames = 0
	local last_t, last_heap, last_swept, last_objects, last_gc = 0, 0, 0, 0, 0
	local started = false
	local live_start = 0
	local sent_calls, sent_bytes, sent_most, received_calls, received_bytes = 0, 0, 0, 0, 0
	local frame_sent = 0
	local most_heap, gc_cycles0, gc_steps0 = 0, 0, 0
	local instrumented = measure.instrumented
	measure.collect()
	local own = measure.heap() - before

	-- Bytes a remote's values carry, as the values themselves: a string its length, a number 8, a
	-- boolean 1, a table or instance 8 (a reference). Not Roblox's bytes on the wire, which add a header
	-- per call and per value and compress; those are read only in Studio (tools/measure/README.md).
	local function payload(...)
		local n = 0
		for i = 1, select("#", ...) do
			local v = select(i, ...)
			local t = type(v)
			n += if t == "string" then #v elseif t == "boolean" then 1 elseif t == "nil" then 1 else 8
		end
		return n
	end

	-- A full collection, and the heap it leaves: what the game holds live.
	function _measure.live()
		measure.collect()
		return measure.heap() - own
	end

	function _measure.start()
		live_start = _measure.live()
		measure.resetpeak()
		if instrumented then
			local gct, steps, _, cycles, swept = measure.gc()
			gc_steps0, gc_cycles0, last_swept, last_gc = steps, cycles, swept, gct
			last_objects = measure.objects()
		end
		last_heap = measure.heap()
		started = true
		last_t = measure.clock()
	end

	function _measure.tick()
		local t = measure.clock()
		if not started then
			_measure.start()
			return
		end
		frames += 1
		local f = frames
		if f > MAX then error("more frames than frames.luau keeps") end
		times[f] = t - last_t
		local heap = measure.heap()
		if instrumented then
			local gct, _, longest, _, swept, most = measure.gc()
			local made_objects, _ = measure.objects()
			made[f] = heap - last_heap + (swept - last_swept)
			objects[f] = made_objects - last_objects
			gc_time[f] = gct - last_gc
			gc_long[f] = longest
			last_swept, last_objects, last_gc = swept, made_objects, gct
			if most > most_heap then most_heap = most end
		end
		if frame_sent > sent_most then sent_most = frame_sent end
		frame_sent = 0
		last_heap = heap
		last_t = measure.clock()
	end

	function _measure.sent(...)
		local n = payload(...)
		sent_calls += 1
		sent_bytes += n
		frame_sent += n
	end

	function _measure.received(...)
		received_calls += 1
		received_bytes += payload(...)
	end

	-- The same, for a driver that counts a message's bytes its own way, as stage 3's counts them as its stand-in
	-- does, for each player it goes to (stages/3-arena-round.luau).
	function _measure.sent_counted(bytes)
		sent_calls += 1
		sent_bytes += bytes
		frame_sent += bytes
	end
	function _measure.received_counted(bytes)
		received_calls += 1
		received_bytes += bytes
	end

	local function sorted(list, n)
		local s = table.create(n)
		for i = 1, n do s[i] = list[i] end
		table.sort(s)
		return s
	end
	-- The value at or above which the slowest share of frames sit: 0.5 the middle, 0.99 the worst 1%.
	local function at(s, share)
		local n = #s
		if n == 0 then return 0 end
		return s[math.clamp(math.ceil(n * share), 1, n)]
	end
	local function sum(list, n)
		local total = 0
		for i = 1, n do total += list[i] end
		return total
	end

	-- `closed`: the last frame was already ended by a tick, as the crowd's loop ends each one.
	function _measure.finish(name, extra, closed)
		if not closed then _measure.tick() end
		local n = frames
		local held_peak = measure.peak()
		local live_end = _measure.live()
		local out = {
			scenario = name,
			native = measure.native,
			instrumented = instrumented,
			frames = n,
			live_start_bytes = live_start,
			live_end_bytes = live_end,
			held_peak_bytes = held_peak - own,
			counter_bytes = own,
		}
		if not instrumented then
			local s = sorted(times, n)
			out.frame_ms_middle = at(s, 0.5) * 1000
			out.frame_ms_worst1 = at(s, 0.99) * 1000
			out.frame_ms_worst01 = at(s, 0.999) * 1000
			-- How many frames are as slow as that or slower: under 10, the reading rests on very few.
			out.frames_in_worst01 = n - math.clamp(math.ceil(n * 0.999), 1, math.max(n, 1)) + 1
			out.frame_ms_most = (s[n] or 0) * 1000
			out.frame_ms_mean = sum(times, n) / math.max(n, 1) * 1000
			out.sent_calls = sent_calls
			out.sent_bytes = sent_bytes
			out.sent_bytes_frame_most = sent_most
			out.received_calls = received_calls
			out.received_bytes = received_bytes
		else
			local m = sorted(made, n)
			local o = sorted(objects, n)
			local g = sorted(gc_time, n)
			local gcl = sorted(gc_long, n)
			local _, steps, _, cycles = measure.gc()
			out.made_bytes_frame_middle = at(m, 0.5)
			out.made_bytes_frame_worst1 = at(m, 0.99)
			out.made_bytes_total = sum(made, n)
			out.objects_frame_middle = at(o, 0.5)
			out.objects_frame_worst1 = at(o, 0.99)
			out.gc_ms_frame_middle = at(g, 0.5) * 1000
			out.gc_ms_frame_worst1 = at(g, 0.99) * 1000
			out.gc_ms_total = sum(gc_time, n) * 1000
			out.gc_step_ms_most = (gcl[n] or 0) * 1000
			out.gc_steps = steps - gc_steps0
			out.gc_cycles = cycles - gc_cycles0
			out.heap_peak_bytes = most_heap - own
		end
		for k, v in measure.loaded() do out["load_" .. k] = v end
		if extra then for k, v in extra do out[k] = v end end
		-- A driver's own numbers, such as what each player was sent (stage 3's).
		if _measure.extra then for k, v in _measure.extra() do out[k] = v end end
		local parts = {}
		for k, v in out do
			local text = if type(v) == "string" then string.format("%q", v) else tostring(v)
			table.insert(parts, string.format("%q: %s", k, text))
		end
		table.sort(parts)
		print("MEASURE {" .. table.concat(parts, ", ") .. "}")
	end
end
