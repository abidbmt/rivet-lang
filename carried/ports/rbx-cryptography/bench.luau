-- The bench, after a form's `sha256`: two cases, each the middle of 15 rounds, with the last digest as the
-- state every form must end in. bulk: one 64 KB message, 8 times a round (1,024 blocks each). short: 4,000
-- messages of 40 bytes, one block each, as a game hashes a key or a save's check.

local function hex(b: buffer): string
	local parts = table.create(buffer.len(b))
	for i = 0, buffer.len(b) - 1 do
		parts[i + 1] = string.format("%02x", buffer.readu8(b, i))
	end
	return table.concat(parts)
end

local big = buffer.create(65536)
for i = 0, 65535 do
	buffer.writeu8(big, i, (i * 7 + 3) % 256)
end
local shorts = {}
for k = 1, 4000 do
	shorts[k] = buffer.fromstring(string.format("player_%d:coins:%020d", k, k * 7919))
end

local function round(case: string): (number, buffer)
	local last
	local started = os.clock()
	if case == "bulk" then
		for _ = 1, 8 do
			last = sha256(big)
		end
	else
		for k = 1, 4000 do
			last = sha256(shorts[k])
		end
	end
	return (os.clock() - started) * 1000, last
end

for _, case in { "bulk", "short" } do
	local times, last = {}, nil
	round(case)
	for r = 1, 15 do
		times[r], last = round(case)
	end
	table.sort(times)
	print(`{case} {string.format("%.3f", times[8])} ms {hex(last)}`)
end
