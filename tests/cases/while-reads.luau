--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from while-reads.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

@native local function Walk_next(self: {any})
	if self.row == 0 then
		local self_shelves: {any} = self.shelves
		local self_shelves_len: number = #self_shelves

		while self.row == 0 do
			local self_at: number = self.at + 1
			self.at = self_at

			if self_at > self_shelves_len then
				return nil
			end

			local self_rows: {any} = (self_shelves[self_at] or rivet_past_end(self_shelves, self_at)).items
			self.rows = self_rows
			self.row = #self_rows
		end
	end

	local self_row: number = self.row - 1
	self.row = self_row
	return self.rows[self_row + 1] or rivet_past_end(self.rows, self_row + 1)
end

local walk: {any} = {shelves = {{items = {1, 2}}, {items = {}}, {items = {3}}}, at = 0, row = 0, rows = {}}

while true do
	local n: number? = Walk_next(walk)

	if n ~= nil then
		print(n)
	else
		break
	end
end

local ROUNDS: {any} = {5, 7, 11, 13}
local sum: number = 0

for t = 1, 4 do
	sum = sum + ROUNDS[t] * t
end

for t = 2, 3 do
	sum = sum + ROUNDS[t + 1]
end

print(sum)
return nil
