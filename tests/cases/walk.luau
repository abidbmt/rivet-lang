-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local function Count_next(self: {any})
	local self_at: number = self.at

	if self_at >= self.to then
		return nil
	end

	local self_at_: number = self_at + 1
	self.at = self_at_
	return self_at_
end

local function Pairs_next(self: {any})
	local self_at__: number = self.at + 1
	self.at = self_at__
	local self_items: {any} = self.items

	if self_at__ > #self_items then
		return nil
	end

	return self_at__, self_items[self_at__] or rivet_past_end(self_items, self_at__)
end

local walk_: {any} = {to = 5, at = 0}

while true do
	local n: number? = Count_next(walk_)

	if n ~= nil then
		if n == 2 then
			continue
		end

		if n == 4 then
			break
		end

		print(n)
	else
		break
	end
end

local walk: {any} = {items = {"a", "b", "c"}, at = 0}

while true do
	local i: number?, s: string? = Pairs_next(walk)

	if i ~= nil then
		print(`{i} {s}`)
	else
		break
	end
end

while true do
	local i: number?, s: string? = Pairs_next(walk)

	if i ~= nil then
		print(`again {i} {s}`)
	else
		break
	end
end
