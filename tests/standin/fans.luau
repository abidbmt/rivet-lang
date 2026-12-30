-- Where Roblox drops all of one round of deferred work that grows: how many ran in each. `counts` says how many each
-- round holds, one for all after it.
local function grown(counts: { number })
	local e: any = Instance.new("BindableEvent")
	local ran = {}
	e.Event:Connect(function(d)
		local k = (ran[d] or 0) + 1
		ran[d] = k
		local now, on = counts[d], counts[d + 1]
		if on ~= nil then
			for _ = 1, on * k // now - on * (k - 1) // now do e:Fire(d + 1) end
		end
	end)
	for _ = 1, counts[1] do e:Fire(1) end
	task.wait(0.2)
	return table.concat(ran, " ")
end
local function by(first: number, times: number, rounds: number): { number }
	local out = { first }
	for n = 2, rounds do out[n] = math.floor(first * times ^ (n - 1)) end
	return out
end
for _, first in { 3, 12, 13, 50, 99, 100, 101, 200, 400, 800, 1000 } do
	ask(`doubled from {first}`, function() return grown(by(first, 2, if first < 10 then 12 elseif first < 60 then 8 else 6)) end)
end
for _, times in { 1.5, 1.6, 1.7, 1.8, 1.9, 1.95, 2.5, 3, 4 } do
	ask(`{times} times from 25`, function() return grown(by(25, times, math.floor(math.log(4000 / 25) / math.log(times)) + 1)) end)
	ask(`{times} times from 100`, function() return grown(by(100, times, math.floor(math.log(4000 / 100) / math.log(times)) + 1)) end)
end
for n, counts in {
	{ 1, 1, 128, 256, 512, 1024, 2048 },
	{ 1, 1, 1, 1, 128, 256, 512, 1024, 2048 },
	{ 1, 256, 512, 1024, 2048 },
	{ 1, 1, 256, 512, 1024, 2048 },
	{ 100, 100, 100, 200, 400, 800, 1600 },
	{ 100, 100, 200, 400, 800, 1600 },
	{ 100, 200, 200, 400, 800, 1600 },
	{ 100, 200, 400, 400, 800, 1600 },
	{ 24, 48, 97, 194, 388, 776, 1552 },
	{ 24, 49, 98, 196, 392, 784, 1568 },
	{ 24, 49, 99, 198, 396, 792, 1584 },
	{ 25, 50, 100, 200, 400, 799, 1600 },
	{ 25, 50, 100, 200, 400, 750, 1500 },
	{ 25, 50, 100, 200, 400, 600, 1200, 2400 },
	{ 25, 50, 100, 200, 300, 600, 1200, 2400 },
	{ 25, 50, 100, 150, 300, 600, 1200, 2400 },
	{ 25, 50, 75, 150, 300, 600, 1200, 2400 },
	{ 25, 50, 100, 200, 400, 401, 802, 1604 },
	{ 25, 50, 100, 200, 300, 800, 1600 },
	{ 25, 50, 100, 101, 400, 800, 1600 },
	{ 10, 10, 100, 200, 400, 800, 1600 },
	{ 200, 100, 200, 400, 800, 1600 },
	{ 1000, 100, 200, 400, 800, 1600 },
	{ 1, 2, 4, 100, 200, 400, 800, 1600 },
	{ 1, 2, 99, 198, 396, 792, 1584 },
} do
	ask(`grown {n}: {table.concat(counts, " ")}`, function() return grown(counts) end)
end
