-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Way_North = table.freeze({"North"})

@native local function Field_wall(self: {any}, at: vector)
	local self_walls: {any} = self.walls
	table.insert(self_walls, {at = at, wide = 4})
	local _1 = at.X // 8
	if _1 * 0 ~= 0 then rivet_whole("math.floor") end
	local room: number = _1
	local self_rooms: {any} = self.rooms
	local there: {any} = self_rooms[room] or {}
	table.insert(there, #self_walls)
	self_rooms[room] = there
end

@native local function valley()
	@native local function _2(wall: {any})
		return wall.wide * 3
	end

	local field: {any} = {worth = _2, walls = {}, rooms = {}, names = {}}

	for x = 1, 6 do
		Field_wall(field, Vector3.new(x * 4, 0, math.noise(x / 3) * 9))
	end

	field.names["north"] = true

	do
		local _3 = field.walls
		local _4 = 0

		for _5 = 1, #_3 do
			local wall = _3[_5]

			if wall.at.X ~= 8 then
				_4 += 1
				_3[_4] = wall
			end
		end

		for _5 = #_3, _4 + 1, -1 do
			_3[_5] = nil
		end
	end

	return field
end

@native local function worth_all(field: {any}, worth)
	local sum: number = 0

	for _, wall: {any} in field.walls do
		sum = sum + worth(wall)
	end

	return sum
end

@native local function ways(many: number)
	local out: {any} = {}

	for n = 1, many do
		table.insert(out, if n % 2 == 0 then {"Back", n} else Way_North)
	end

	return out
end

local field: {any} = valley()
local total: number = worth_all(field, field.worth)
local doors: {any} = ways(4)
local kinds: {any} = {["oak"] = 2, ["ash"] = 5}
local _6 = {1, 2, 3}
local _7 = table.create(#_6)

for _8, n: number in _6 do
	_7[_8] = n * n
end

local squares: {any} = _7

do
	rivet_logs:Output("client: {field.walls.len()} walls worth {total}, {doors.len()} doors", { ["field.walls.len()"] = #field.walls, total = total, ["doors.len()"] = #doors })
	rivet_logs:Output("{kinds[\"ash\"] ?? 0} {squares[3]} {field.rooms.len()} {field.names.has(\"north\")}", { ["kinds[\"ash\"] ?? 0"] = kinds["ash"] or 0, ["squares[3]"] = squares[3] or rivet_past_end(squares, 3), ["field.rooms.len()"] = rivet_map_len(field.rooms), ["field.names.has(\"north\")"] = tostring(field.names["north"] ~= nil) })
end
