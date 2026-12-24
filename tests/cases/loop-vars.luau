-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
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

task.spawn(rivet_thread("`spawn` at loop-vars.rivet:16", function()
	add_up({1.5, 2.5, 1 / 0, 4.5})
end, true))

task.spawn(rivet_thread("`spawn` at loop-vars.rivet:20", function()
	rivet_logs:Output("after a stop part way: total {total}, count {count}, biggest {biggest}", { total = total, count = count, biggest = biggest })
	add_up({10.25})
	rivet_logs:Output("then: total {total}, count {count}, biggest {biggest}", { total = total, count = count, biggest = biggest })
end, true))
