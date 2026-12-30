--!optimize 2
--!nolint
-- The ground that `Terrain` is written with, cell by cell, and the box that says where. A game may lay it here as on
-- Roblox, with Roblox's own words for what it takes and refuses (`tests/standin/ground.luau`, asked of 0.751 on
-- 2026-12-29). Rays and balls meet it as they do there, from 4,695 of both that Roblox was asked for
-- (`platform/roblox.md`, "The ground"): of the kinds that Roblox roughens by itself, of water, and of what was laid with
-- a ball or a wedge, a cast that comes near is a gap.
return function(S)
	local I = S.inside
	local rec, gap, fail = I.rec, I.gap, I.fail
	I.own_sources[debug.info(1, "s")] = true
	local Enum, CFrame = S.Enum, S.CFrame
	local CELL = 4

	local Region3, meta
	Region3, meta = I.record_type("Region3", { "CFrame", "Size" }, function(...)
		local from, to = ...
		for place = 1, math.min(select("#", ...), 2) do
			local v = (select(place, ...))
			if type(v) ~= "vector" then
				fail(`invalid argument #{place} to 'new' (Vector3 expected, got {S.typeof(v)})`)
			end
		end
		from, to = from or vector.zero, to or vector.zero
		return { CFrame = CFrame.new((from + to) / 2), Size = to - from }
	end)
	meta.__tostring = function(r)
		return `{r.CFrame}; {I.types.text(r.Size)}`
	end
	meta.__index = function(_, k)
		if k == "ExpandToGrid" then
			return function(...)
				I.types.given_cast({ "Region3", "float" }, ...)
				local r = ...
				local by = I.types.take("float", select(2, ...), 2)
				if by <= 0 then
					fail("Resolution has to be a positive number")
				end
				local low, high = r.CFrame.Position - r.Size / 2, r.CFrame.Position + r.Size / 2
				return Region3.new(vector.floor(low / by) * by, vector.ceil(high / by) * by)
			end
		end
		I.types.no_member("Region3", k)
	end

	-- What each slot is of from the start.
	local FIRST = string.split("Air Water Grass Slate Concrete Brick Sand WoodPlanks Rock Glacier Snow Sandstone Mud Basalt "
		.. "Ground CrackedLava Asphalt Cobblestone Ice LeafyGrass Salt Limestone Pavement", " ")
	local OF_GROUND = {}
	for _, name in FIRST do
		OF_GROUND[name] = true
	end
	local function slot_there(slot: number)
		if slot < 0 or slot > 63 then
			fail("slotIndex is out of range")
		end
	end

	local terrain = {}
	I.class_methods.Terrain = terrain
	-- What was laid on a ground, in the order it was: boxes of whole cells, `low` the first of them and `n` how many each
	-- way. `full` and `kind` say how much of a cell is ground, in 256ths, and which slot it is of, in tables [x][y][z] or
	-- as one number for all. Without `full` what lies there isn't known. `near` finds them by where they are.
	type Laid = { low: vector, n: vector, full: any, kind: any, wet: boolean? }
	local PATCH = 32
	local function laid(i)
		local r = rec[i]
		if r.laid == nil then
			r.laid, r.near, r.slots, r.emptied, r.colors, r.changed, r.low, r.high = {}, {}, {}, {}, {}, 0, math.huge, -math.huge
		end
		return r
	end
	local function patch(x: number, z: number): number
		return (x // PATCH + 0x100000) * 0x400000 + z // PATCH + 0x100000
	end
	local function keep(i, one: Laid)
		local r = laid(i)
		table.insert(r.laid, one)
		r.changed += 1
		local low, high = one.low, one.low + one.n - vector.one
		if high.x < low.x or high.y < low.y or high.z < low.z then
			return
		end
		for x = low.x // PATCH, high.x // PATCH do
			for z = low.z // PATCH, high.z // PATCH do
				local key = patch(x * PATCH, z * PATCH)
				local there = r.near[key]
				if there == nil then
					there = {}
					r.near[key] = there
				end
				table.insert(there, one)
			end
		end
	end
	-- Grows the height that ground lies at.
	local function reaches(i, low: number, high: number)
		local r = laid(i)
		r.low, r.high = math.min(r.low, low), math.max(r.high, high)
	end
	-- Something may stand between two places, how much of it isn't known.
	local function lay(i, low: vector, high: vector, material)
		local first, last = vector.floor(low / CELL) - vector.one, vector.floor(high / CELL) + vector.one
		if material == Enum.Material.Air and rec[i].laid == nil then
			return
		end
		keep(i, { low = first, n = last - first + vector.one, wet = material == Enum.Material.Water })
		reaches(i, first.y, last.y)
	end
	local function turned(cf, half: vector): (vector, vector)
		local out = vector.zero
		for _, way in { cf.RightVector * half.x, cf.UpVector * half.y, cf.LookVector * half.z } do
			out += vector.abs(way)
		end
		return cf.Position - out, cf.Position + out
	end

	function terrain.Clear(i)
		local r = laid(i)
		r.laid, r.near, r.low, r.high = {}, {}, math.huge, -math.huge
		r.changed += 1
	end
	function terrain.CountCells(i): number
		if #laid(i).laid > 0 then
			gap("can't say how many cells of ground are laid (`Terrain:CountCells`)")
		end
		return 0
	end
	local function has_room(...: number)
		for _, side in { ... } do
			if side <= 0 then
				fail("Extents cannot be empty")
			end
		end
	end
	function terrain.FillBlock(i, cf, size: vector, material)
		has_room(size.x, size.y, size.z)
		local low, high = turned(cf, size / 2)
		lay(i, low, high, material)
	end
	terrain.FillWedge = terrain.FillBlock
	function terrain.FillBall(i, at: vector, radius: number, material)
		has_room(radius)
		lay(i, at - vector.one * radius, at + vector.one * radius, material)
	end
	function terrain.FillCylinder(i, cf, height: number, radius: number, material)
		has_room(height, radius)
		local low, high = turned(cf, vector.create(radius, height / 2, radius))
		lay(i, low, high, material)
	end

	-- Where a region begins, how many cells it has each way, and whether it lies on the cells.
	local function cells(region, resolution: number): (vector, { number }, boolean)
		if type(resolution) ~= "number" then
			fail("Argument 2 missing or nil")
		elseif resolution ~= CELL then
			fail("Resolution has to be 4")
		end
		local size, low = region.Size, region.CFrame.Position - region.Size / 2
		if size.x < 0 or size.y < 0 or size.z < 0 then
			fail("Region is too large")
		end
		local whole = vector.floor(low / CELL) == low / CELL and vector.floor(size / CELL) == size / CELL
		if not whole then
			S.warn("Region has to be aligned to the grid (use Region3:ExpandToGrid with authoring resolution)")
		end
		return low, { size.x // CELL, size.y // CELL, size.z // CELL }, whole
	end
	local SLOT = {}
	for place, name in FIRST do
		SLOT[Enum.Material[name]] = place - 1
	end
	function terrain.FillRegion(i, region, resolution: number, material)
		local low, n, whole = cells(region, resolution)
		if not whole or material == Enum.Material.Water then
			lay(i, low, low + region.Size, material)
			return
		end
		local first, slot = low / CELL, SLOT[material] or 0
		keep(i, { low = first, n = vector.create(n[1], n[2], n[3]), full = if slot == 0 then 0 else 256, kind = slot })
		if slot ~= 0 then
			reaches(i, first.y, first.y + n[2] - 1)
		end
	end
	function terrain.ReplaceMaterial(i, region, resolution: number)
		local low = cells(region, resolution)
		if rec[i].laid ~= nil and #rec[i].laid > 0 then
			lay(i, low, low + region.Size, nil)
		end
	end
	-- Lays cells one by one, and keeps which layers hold anything at all. `much(x, y, z)` says how full a cell is, in 256ths,
	-- and of which slot it is.
	local function lay_cells(i, low: vector, n: { number }, whole: boolean, much: (number, number, number) -> (number, number))
		if not whole then
			lay(i, low, low + vector.create(n[1], n[2], n[3]) * CELL, nil)
			return
		end
		local lowest, highest = math.huge, -math.huge
		local full, kind = table.create(n[1]), table.create(n[1])
		for x = 1, n[1] do
			local fulls, kinds = table.create(n[2]), table.create(n[2])
			for y = 1, n[2] do
				local a, b = table.create(n[3], 0), table.create(n[3], 0)
				for z = 1, n[3] do
					local f, k = much(x, y, z)
					if f > 0 and k > 0 then
						a[z], b[z] = f, k
						lowest, highest = math.min(lowest, y), math.max(highest, y)
					end
				end
				fulls[y], kinds[y] = a, b
			end
			full[x], kind[x] = fulls, kinds
		end
		local first = low / CELL
		keep(i, { low = first, n = vector.create(n[1], n[2], n[3]), full = full, kind = kind })
		if highest >= lowest then
			reaches(i, first.y + lowest - 1, first.y + highest - 1)
		end
	end
	function terrain.WriteVoxels(i, region, resolution: number, materials, occupancy)
		local low, n, whole = cells(region, resolution)
		for _, one in { { "materials", materials, "Enum.Material" }, { "occupancy", occupancy, "number" } } do
			local name, list, of = one[1], one[2], one[3]
			if type(list) ~= "table" or #list ~= n[1] then
				fail(`Bad argument {name} to 'WriteVoxels' ({n[1]}x{n[2]}x{n[3]} array expected)`)
			end
			for x, column in list do
				if type(column) ~= "table" or #column ~= n[2] then
					fail(`Bad argument {name}[{x}] to 'WriteVoxels' ({n[2]}x{n[3]} array expected)`)
				end
				for y, row in column do
					if type(row) ~= "table" or #row ~= n[3] then
						fail(`Bad argument {name}[{x}][{y}] to 'WriteVoxels' ({n[3]}-element array expected)`)
					end
					for z, v in row do
						if of == "number" and type(v) ~= "number" or of ~= "number" and S.typeof(v) ~= "EnumItem" then
							fail(`Bad argument {name}[{x}][{y}][{z}] to 'WriteVoxels' ({of} expected, got {S.typeof(v)})`)
						end
					end
				end
			end
		end
		-- The least there is counts as a 256th.
		lay_cells(i, low, n, whole, function(x, y, z)
			local full = occupancy[x][y][z]
			return if full > 0 then math.clamp(math.round(full * 256), 1, 256) else 0, SLOT[materials[x][y][z]] or 0
		end)
	end
	local CHANNELS = { SolidMaterial = true, SolidMaterialIndex = true, SolidOccupancy = true, LiquidOccupancy = true }
	function terrain.WriteVoxelChannels(i, region, resolution: number, channels)
		local low, n, whole = cells(region, resolution)
		if type(channels) ~= "table" then
			fail("Argument 3 must be a dictionary in channel ids")
		end
		for name in channels do
			if not CHANNELS[name] then
				fail(`Unknown channel id '{name}'`)
			end
		end
		if next(channels) == nil then
			fail("No valid channel data provided")
		elseif channels.SolidMaterial ~= nil and channels.SolidMaterialIndex ~= nil then
			fail("Cannot specify both SolidMaterial and SolidMaterialIndex in the same write")
		end
		local slots = laid(i).slots
		-- Roblox says one more than it means.
		local function long(list, dimension: string, much: number, where: string)
			if type(list) ~= "table" or #list ~= much then
				fail(`Array of size {much + 1} expected for {dimension} dimension{where}`)
			end
		end
		for name, list in channels do
			long(list, "X", n[1], "")
			for x, column in list do
				long(column, "Y", n[2], ` at x={x}`)
				for y, row in column do
					long(row, "Z", n[3], ` at x={x}, y={y}`)
					for _, much in if name == "SolidOccupancy" or name == "LiquidOccupancy" then row else {} do
						if type(much) ~= "number" then
							fail(`invalid argument #-1 (number expected, got {S.typeof(much)})`)
						end
					end
					if name == "SolidMaterialIndex" then
						for _, slot in row do
							if slot < 0 or slot > 63 then
								fail("Out-of-bounds slot index can not be written")
							elseif slot >= #FIRST and slots[slot] == nil then
								fail("Empty slot can not be written")
							end
						end
					end
				end
			end
		end
		local kinds, index, full, wet = channels.SolidMaterial, channels.SolidMaterialIndex, channels.SolidOccupancy, channels.LiquidOccupancy
		-- Half of what a cell is, the other half stays as it was.
		if full == nil or kinds == nil and index == nil then
			lay(i, low, low + region.Size, nil)
			return
		end
		-- This way a cell holds 255ths, cut off.
		lay_cells(i, low, n, whole, function(x, y, z)
			local much = math.floor(math.clamp(full[x][y][z], 0, 1) * 255)
			return if much == 255 then 256 else much, if index ~= nil then index[x][y][z] else SLOT[kinds[x][y][z]] or 0
		end)
		for x = 1, if wet ~= nil then n[1] else 0 do
			for y = 1, n[2] do
				for z = 1, n[3] do
					if wet[x][y][z] > 0 then
						lay(i, low, low + region.Size, Enum.Material.Water)
						return
					end
				end
			end
		end
	end

	function terrain.SetMaterialSlot(i, slot: number, material, variant: string, color)
		slot_there(slot)
		if slot < 2 then
			fail("Air and water slots cannot be set")
		elseif material == Enum.Material.Air or material == Enum.Material.Water then
			fail("Custom air and water slots cannot be set")
		elseif not OF_GROUND[material.Name] then
			fail("baseMaterial is not a terrain material")
		elseif variant ~= "" then
			local found = false
			local all = rec[i].side.services.MaterialService
			for _, k in if all ~= nil then rec[all].kids else {} do
				local r = rec[k]
				found = found or r.class.name == "MaterialVariant" and r.props.Name == variant and I.get(k, r, "BaseMaterial") == material
			end
			-- A game's own variants are in its place file, which this server doesn't have, so only a file of questions is
			-- told that one isn't there.
			if not found and S.asking then
				fail(`MaterialVariant '{variant}' not found for the specified base material`)
			end
			-- Roblox takes this without a word. platform/roblox.md has the tries.
			for other, has in if S.asking then {} else laid(i).slots do
				if other ~= slot and has[2] == variant then
					fail(`Slots {other} and {slot} of the ground both show "{variant}". Roblox takes it without a word, and at most starts both are gravel. Give each a MaterialVariant of its own, a copy of the same`)
				end
			end
		end
		laid(i).slots[slot] = { material, variant, color }
		laid(i).changed += 1
	end
	function terrain.ResetMaterialSlot(i, slot: number)
		slot_there(slot)
		if slot < 2 then
			fail("Air and water slots cannot be reset")
		end
		-- It gives nothing from then on, also one that has a material in a new place.
		laid(i).slots[slot] = nil
		laid(i).emptied[slot] = true
		laid(i).changed += 1
	end
	function terrain.GetMaterialSlot(i, slot: number)
		slot_there(slot)
		local own = laid(i).slots[slot]
		if own ~= nil then
			return own[1], own[2], own[3]
		elseif slot >= #FIRST or laid(i).emptied[slot] then
			return
		end
		return Enum.Material[FIRST[slot + 1]], "", if slot < 2 then S.Color3.new(0, 0, 0) else terrain.GetMaterialColor(i, Enum.Material[FIRST[slot + 1]])
	end
	-- The colours of a new place.
	local COLORS = {}
	for name, color in string.gmatch("Grass=6f7e3e WoodPlanks=ac946c Basalt=4b4a4a Slate=585956 CrackedLava=ff1843 Concrete=989898 "
		.. "Limestone=fff3c0 Pavement=8f9087 Brick=8a6149 Cobblestone=868676 Rock=636466 Sandstone=947c5f LeafyGrass=6a8640 "
		.. "Sand=cfcba7 Snow=ebfdff Mud=797062 Ground=8c8268 Asphalt=505454 Salt=fffffe Ice=ccd2df Glacier=dde4e5", "(%w+)=(%x+)") do
		COLORS[name] = S.Color3.fromHex(color)
	end
	local function colored(material)
		if not OF_GROUND[material.Name] then
			fail("Invalid terrain material")
		elseif COLORS[material.Name] == nil then
			fail("Unsupported terrain material")
		end
	end
	function terrain.GetMaterialColor(i, material)
		colored(material)
		return laid(i).colors[material] or COLORS[material.Name]
	end
	function terrain.SetMaterialColor(i, material, color)
		colored(material)
		-- As Roblox makes a byte of it: down, over 1 is full, and one too large for a machine's number is none.
		local function byte(n: number): number
			local whole = math.floor(n * 256)
			return if n ~= n or math.abs(whole) >= 2147483648 then 0 elseif whole >= 256 then 1 else whole % 256 / 255
		end
		laid(i).colors[material] = S.Color3.new(byte(color.R), byte(color.G), byte(color.B))
	end

	-- How the ground lies between its cells. Between eight cells, some full and some empty, there is one corner of the
	-- surface: the middle of where it crosses from each full one to the empty ones beside it, as far on the way as the full
	-- one is full. Where a full cell lies beside an empty one, the four corners around both make a face of two triangles.
	-- It is met from outside only.
	-- A corner is of one kind, found as in a tournament: the cells in this order meet in pairs, two of a kind add up, of
	-- two others the fuller one goes on, and of two as full the lower slot.
	local ROUND = { 0, 4, 6, 2, 1, 5, 7, 3 }
	-- These lie in steps, as many studs high, or whole cells.
	local STEPS = { Concrete = 2, Pavement = 1, Brick = 0, WoodPlanks = 0 }
	-- These Roblox roughens by itself, and how isn't known.
	local ROUGH = { Slate = true, Rock = true, Basalt = true, CrackedLava = true, Ice = true, Cobblestone = true }
	type Face = { p: vector, q: vector, r: vector, n: vector, corners: { Corner } }
	type Corner = {
		at: vector, slot: number, rough: boolean, cells: { boolean }, material: any,
		-- What lies around it, once a cast came by, and how high that goes.
		faces: { Face }?, unknown: boolean?, low: number?, high: number?,
	}

	-- From each of eight cells to the next ones of them.
	local EDGES = {}
	for id = 0, 7 do
		for bit, way in { [4] = vector.create(1, 0, 0), [2] = vector.create(0, 1, 0), [1] = vector.create(0, 0, 1) } do
			if id // bit % 2 == 0 then
				table.insert(EDGES, { from = id, to = id + bit, at = vector.create(id // 4, id // 2 % 2, id % 2), way = way })
			end
		end
	end
	-- How full a cell is and of which slot, or nil if nobody can say.
	local function cell(grounds, x: number, y: number, z: number, dry: boolean): (number?, number)
		local water = false
		for _, r in grounds do
			local there = r.near[patch(x, z)]
			for k = if there ~= nil then #there else 0, 1, -1 do
				local one: Laid = there[k]
				local dx, dy, dz = x - one.low.x, y - one.low.y, z - one.low.z
				if dx < 0 or dy < 0 or dz < 0 or dx >= one.n.x or dy >= one.n.y or dz >= one.n.z then
					continue
				elseif one.full == nil then
					if one.wet and dry then
						water = true
						continue
					end
					return nil, 0
				end
				local full = if type(one.full) == "number" then one.full else one.full[dx + 1][dy + 1][dz + 1]
				if full == 0 then
					return 0, 0
				elseif water then
					return nil, 0
				end
				return full, if type(one.kind) == "number" then one.kind else one.kind[dx + 1][dy + 1][dz + 1]
			end
		end
		return 0, 0
	end
	-- Used again for each corner: a valley asks for a million.
	local fulls: { [number]: number }, kinds: { [number]: number } = {}, {}
	-- The corner between eight cells, of which (x, y, z) is the first: false if there is none, nil if nobody can say.
	local function corner(grounds, seen, x: number, y: number, z: number, dry: boolean): Corner | false | nil
		local key = ((x + 0x8000) * 0x10000 + y + 0x8000) * 0x10000 + z + 0x8000
		local known = seen[key]
		if known ~= nil then
			return if known == "?" then nil else known
		end
		local some, first, mixed = 0, nil, false
		for id = 0, 7 do
			local full, kind = cell(grounds, x + id // 4, y + id // 2 % 2, z + id % 2, dry)
			if full == nil or kind == 1 then
				seen[key] = "?"
				return nil
			end
			fulls[id], kinds[id] = full, kind
			if full > 0 then
				some += 1
				first = first or kind
				mixed = mixed or kind ~= first
			end
		end
		if some == 0 or some == 8 then
			seen[key] = false
			return false
		end
		local sum, n = vector.zero, 0
		for _, edge in EDGES do
			local a, b = fulls[edge.from], fulls[edge.to]
			if (a > 0) ~= (b > 0) then
				sum += edge.at + edge.way * (if a > 0 then a / 256 else 1 - b / 256)
				n += 1
			end
		end
		local left = {}
		for _, id in if mixed then ROUND else {} do
			if fulls[id] > 0 then
				table.insert(left, { kinds[id], fulls[id] })
			end
		end
		while #left > 1 do
			local on = {}
			for k = 1, #left, 2 do
				local a, b = left[k], left[k + 1]
				if b == nil then
					table.insert(on, a)
				elseif a[1] == b[1] then
					table.insert(on, { a[1], a[2] + b[2] })
				else
					table.insert(on, if a[2] > b[2] or a[2] == b[2] and a[1] < b[1] then a else b)
				end
			end
			left = on
		end
		local slot, material = if mixed then left[1][1] else first, nil
		for _, r in grounds do
			material = material or r.slots[slot] and r.slots[slot][1]
		end
		material = material or Enum.Material[FIRST[slot + 1] or "Grass"]
		local step = STEPS[material.Name]
		local middle = vector.create(x + 1, y + 1, z + 1) * CELL
		local off = (sum / n - vector.one / 2) * CELL
		if step == 0 then
			off = vector.zero
		elseif step ~= nil then
			-- Just between two steps it is the one farther out.
			off = vector.create(math.round(off.x / step), math.round(off.y / step), math.round(off.z / step)) * step
		end
		local cells = {}
		for id = 0, 7 do
			cells[id] = fulls[id] > 0
		end
		local found = { at = middle + off, slot = slot, rough = ROUGH[material.Name] == true, cells = cells, material = material }
		seen[key] = found
		return found
	end

	-- The triangles around a corner. The four around a face have the same ones.
	local BESIDE = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }
	local function find_faces(grounds, seen, sides, own: Corner, x: number, y: number, z: number, dry: boolean)
		local faces: { Face } = {}
		local low, high = own.at.y, own.at.y
		for id = 0, 7 do
			for axis = 0, 2 do
				local bit = if axis == 0 then 4 elseif axis == 1 then 2 else 1
				if id // bit % 2 == 1 or own.cells[id] == own.cells[id + bit] then
					continue
				end
				-- The lower of both cells.
				local cx, cy, cz = x + id // 4, y + id // 2 % 2, z + id % 2
				local key = (((cx + 0x8000) * 0x8000 + cy + 0x4000) * 0x10000 + cz + 0x8000) * 4 + axis
				local side = sides[key]
				if side == nil then
					side = { unknown = false } :: any
					sides[key] = side
					local four = {}
					for k, by in BESIDE do
						local u, w = by[1] - 1, by[2] - 1
						local one = if axis == 0
							then corner(grounds, seen, cx, cy + u, cz + w, dry)
							elseif axis == 1 then corner(grounds, seen, cx + u, cy, cz + w, dry)
							else corner(grounds, seen, cx + u, cy + w, cz, dry)
						if not one or one.rough then
							side.unknown = true
							break
						end
						four[k] = one
					end
					if not side.unknown then
						local out = if own.cells[id] == (axis ~= 1) then 1 else -1
						local a, b, c, d = four[1], four[2], four[3], four[4]
						-- It is folded between the second and the fourth, unless their kinds stand against it.
						local other = b.slot ~= d.slot or a.slot ~= b.slot and c.slot ~= b.slot
						for _, three in if other then { { a, b, c }, { a, c, d } } else { { a, b, d }, { b, c, d } } do
							local p, q, r = three[1].at, three[2].at, three[3].at
							local n = vector.cross(q - p, r - p) * out
							local long = vector.magnitude(n)
							if long > 1e-9 then
								table.insert(side, { p = p, q = q, r = r, n = n / long, corners = three })
							end
						end
					end
				end
				own.unknown = own.unknown or side.unknown
				for _, face in side do
					if type(face) == "table" then
						table.insert(faces, face)
						low, high = math.min(low, face.p.y, face.q.y, face.r.y), math.max(high, face.p.y, face.q.y, face.r.y)
					end
				end
			end
		end
		own.faces, own.low, own.high = faces, low, high
	end

	-- What a cast is held against: a triangle and the way out of it. Gives how far along the cast's way, in studs, the
	-- way out and where they touch.
	type Meets = (vector, vector, vector, vector) -> (number?, vector, vector)
	-- The faces around one corner that the cast could meet between two heights: the nearest it meets.
	local function meet_faces(grounds, seen, sides, x: number, y: number, z: number, dry: boolean, low: number, high: number, done, meets: Meets, best)
		local own = corner(grounds, seen, x, y, z, dry)
		if own == nil then
			return true
		elseif own == false then
			return false
		elseif own.faces == nil then
			find_faces(grounds, seen, sides, own, x, y, z, dry)
		end
		if own.unknown then
			return true
		elseif own.high < low or own.low > high then
			return false
		end
		for _, face in own.faces do
			if done[face] then
				continue
			end
			done[face] = true
			local t, way, at = meets(face.p, face.q, face.r, face.n)
			if t ~= nil and (best.t == nil or t < best.t) then
				local near, of = math.huge, nil
				for _, one in face.corners do
					local far = vector.magnitude(one.at - at)
					if far < near then
						near, of = far, one.material
					end
				end
				best.t, best.n, best.at, best.material = t, way, at, of
			end
		end
		return false
	end

	-- The whole surface of a ground, for whoever draws it: where its corners are and the slot of each, three of them for
	-- each triangle, one after the other, and what each slot is.
	-- The evening's has 1.6 million corners. All of them at once took 6 GB, so it goes from west to east and lets go of
	-- what lies more than a few cells behind.
	local BEHIND = 8
	function S.ground_shape(i): ({ vector }, { number }, { number }, { [number]: any }, boolean)
		local r = rec[i]
		local at: { vector }, slots: { number }, threes: { number }, whole = {}, {}, {}, true
		if r.laid == nil then
			return at, slots, threes, {}, whole
		end
		local only = { r }
		-- What was found, by key, and before that what was found up to `BEHIND` steps ago.
		local function kept(before)
			setmetatable(before, nil)
			return setmetatable({}, { __index = before }) :: any
		end
		local seen, sides, done, of, count, cleared = {}, {}, {}, {}, 0, 0
		local older: { [number]: any } = {}
		local west, east = math.huge, -math.huge
		-- A valley has a corner at one in ten of the places between its cells. So first two rows of cells, at x and behind it,
		-- each cell one byte: 0 is empty, 1 full, 2 nobody can say.
		local rows: { { behind: buffer? } } = {}
		for n, one in r.laid do
			rows[n] = {}
			if one.full == nil then
				whole = false
			else
				west, east = math.min(west, one.low.x - 1), math.max(east, one.low.x + one.n.x - 1)
			end
		end
		local function row(one: Laid, x: number): buffer
			local out = buffer.create((one.n.y + 2) * (one.n.z + 2))
			local k = 0
			for z = one.low.z - 1, one.low.z + one.n.z do
				for y = one.low.y - 1, one.low.y + one.n.y do
					local full, kind = cell(only, x, y, z, true)
					buffer.writeu8(out, k, if full == nil or kind == 1 then 2 elseif full > 0 then 1 else 0)
					k += 1
				end
			end
			return out
		end
		for x = west, east do
			if (x - west) % BEHIND == 0 then
				-- A corner knows its faces, and they their corners: whoever keeps one of them keeps them all.
				for _, own in older do
					if type(own) == "table" then
						own.faces = nil
					end
				end
				older = seen
				seen, sides, done, of = kept(seen), kept(sides), kept(done), kept(of)
				-- Luau clears up in small steps, and nowhere near as fast as this fills.
				if count > cleared + 200000 then
					cleared = count
					collectgarbage("collect")
				end
			end
			for n, one in r.laid do
				local two = rows[n]
				if one.full == nil or x < one.low.x - 1 or x >= one.low.x + one.n.x then
					two.behind = nil
					continue
				end
				local here: buffer, behind = two.behind or row(one, x), row(one, x + 1)
				two.behind = behind
				local tall, deep = one.n.y + 2, one.n.z + 2
				for z = 0, deep - 2 do
					for y = 0, tall - 2 do
						local k = z * tall + y
						-- Each reads a cell and the one above it.
						local a, b, c, d = buffer.readu16(here, k), buffer.readu16(here, k + tall), buffer.readu16(behind, k), buffer.readu16(behind, k + tall)
						if a == b and a == c and a == d and (a == 0 or a == 0x0101) then
							continue
						end
						local cy, cz = one.low.y - 1 + y, one.low.z - 1 + z
						local own = corner(only, seen, x, cy, cz, true)
						if not own then
							whole = whole and own == false
							continue
						end
						if own.faces == nil then
							find_faces(only, seen, sides, own, x, cy, cz, true)
						end
						for _, face in own.faces do
							if done[face] then
								continue
							end
							done[face] = true
							-- Turned so that it is seen from outside.
							local turned = vector.dot(vector.cross(face.q - face.p, face.r - face.p), face.n) < 0
							for _, v in if turned then { 1, 3, 2 } else { 1, 2, 3 } do
								local c = face.corners[v]
								if of[c] == nil then
									count += 1
									at[count], slots[count] = c.at, c.slot
									of[c] = count
								end
								table.insert(threes, of[c])
							end
						end
					end
				end
			end
		end
		return at, slots, threes, r.slots, whole
	end

	local function within(p: vector, q: vector, r: vector, at: vector): boolean
		local a, b, c = q - p, r - p, at - p
		local aa, ab, bb, ca, cb = vector.dot(a, a), vector.dot(a, b), vector.dot(b, b), vector.dot(c, a), vector.dot(c, b)
		local all = aa * bb - ab * ab
		local v, w = (bb * ca - ab * cb) / all, (aa * cb - ab * ca) / all
		return v >= -1e-5 and w >= -1e-5 and v + w <= 1 + 1e-5
	end
	local function ray_at(from: vector, u: vector): Meets
		return function(p, q, r, n)
			local closes = vector.dot(u, n)
			if closes >= 0 then
				return nil, n, p
			end
			local t = vector.dot(p - from, n) / closes
			local at = from + u * t
			if t < 0 or not within(p, q, r, at) then
				return nil, n, p
			end
			return t, n, at
		end
	end
	local function ball_at(from: vector, u: vector, radius: number): Meets
		return function(p, q, r, n)
			local closes = vector.dot(u, n)
			local over = vector.dot(from - p, n)
			if closes >= 0 or over < 0 then
				return nil, n, p
			end
			local t = (over - radius) / -closes
			local best, way, at = nil, n, p
			if t >= 0 and within(p, q, r, from + u * t - n * radius) then
				return t, n, from + u * t - n * radius
			end
			for _, side in { { p, q }, { q, r }, { r, p } } do
				local a, e, m = side[1], side[2] - side[1], from - side[1]
				-- The end of the side.
				local b, c = vector.dot(m, u), vector.dot(m, m) - radius * radius
				local root = b * b - c
				if c > 0 and b < 0 and root >= 0 then
					local s = -b - math.sqrt(root)
					if best == nil or s < best then
						best, way, at = s, (m + u * s) / radius, a
					end
				end
				-- The side itself.
				local ee, eu, em = vector.dot(e, e), vector.dot(e, u), vector.dot(e, m)
				local x, y, z = ee - eu * eu, ee * b - em * eu, ee * c - em * em
				root = y * y - x * z
				if x > 1e-9 and y < 0 and z > 0 and root >= 0 then
					local s = (-y - math.sqrt(root)) / x
					local along = (em + s * eu) / ee
					if along > 0 and along < 1 and (best == nil or s < best) then
						at = a + e * along
						best, way = s, (from + u * s - at) / radius
					end
				end
			end
			return best, way, at
		end
	end
	-- Only whether they meet, for a box: where, nobody knows here.
	local function box_at(from: vector, u: vector, long: number, axes: { vector }, half: vector): Meets
		return function(p, q, r, n)
			if vector.dot(u, n) >= 0 then
				return nil, n, p
			end
			local ways = { n, axes[1], axes[2], axes[3] }
			for _, side in { q - p, r - q, p - r } do
				for _, axis in axes do
					local cross = vector.cross(side, axis)
					if vector.magnitude(cross) > 1e-5 then
						table.insert(ways, vector.normalize(cross))
					end
				end
			end
			local enter, leave = 0, long
			for _, way in ways do
				local own = half.x * math.abs(vector.dot(axes[1], way)) + half.y * math.abs(vector.dot(axes[2], way)) + half.z * math.abs(vector.dot(axes[3], way))
				local a, b, c = vector.dot(p - from, way), vector.dot(q - from, way), vector.dot(r - from, way)
				local low, high, goes = math.min(a, b, c) - own, math.max(a, b, c) + own, vector.dot(u, way)
				if math.abs(goes) < 1e-9 then
					if low > 0 or high < 0 then
						return nil, n, p
					end
				else
					enter, leave = math.max(enter, math.min(low / goes, high / goes)), math.min(leave, math.max(low / goes, high / goes))
				end
			end
			return if enter <= leave then enter else nil, n, p
		end
	end

	-- Where a cast first meets the ground, before `sooner` of its way: how far along, the way out, the place and what the
	-- ground is of there. `grounds` are the asker's own `Terrain` and, for a player, the server's under it. `box` is a
	-- box's three ways and half its size, `radius` the reach of the cast to the sides.
	function S.meets_ground(grounds, from: vector, way: vector, radius: number, sooner: number, dry: boolean, box): (number?, vector, vector, any)
		local there, low, high, changed = {}, math.huge, -math.huge, 0
		for _, i in grounds do
			local r = rec[i]
			if r.laid ~= nil and #r.laid > 0 then
				table.insert(there, r)
				low, high, changed = math.min(low, r.low), math.max(high, r.high), changed + r.changed
			end
		end
		local long = vector.magnitude(way)
		if there[1] == nil or low > high or long == 0 then
			return nil, vector.zero, vector.zero, nil
		end
		local u = way / long
		-- Only as far as ground can lie, by its height.
		local first, last = 0, long * math.min(sooner, 1)
		local bottom, top = (low - 0.5) * CELL - radius, (high + 1.5) * CELL + radius
		if math.abs(u.y) < 1e-9 then
			if from.y < bottom or from.y > top then
				return nil, vector.zero, vector.zero, nil
			end
		else
			local a, b = (bottom - from.y) / u.y, (top - from.y) / u.y
			first, last = math.max(first, math.min(a, b)), math.min(last, math.max(a, b))
		end
		if first > last then
			return nil, vector.zero, vector.zero, nil
		end
		local top_one = there[1]
		if top_one.seen == nil or top_one.seen.changed ~= changed or top_one.seen.of ~= #there then
			top_one.seen = { changed = changed, of = #there, [true] = { {}, {} }, [false] = { {}, {} } }
		end
		local seen, sides, done, best = top_one.seen[dry][1], top_one.seen[dry][2], {}, {} :: any
		local wide, unknown = radius + 0.01, false
		-- In steps of a cell, each from its own start, so that far away nothing gets rough.
		local at = first
		while at <= last and not unknown do
			local start, ends = from + u * at, math.min(at + CELL, last)
			local stop = from + u * ends
			local a = vector.floor((vector.min(start, stop) - vector.one * (wide + CELL / 2)) / CELL)
			local b = vector.floor((vector.max(start, stop) + vector.one * (wide - CELL / 2)) / CELL)
			local meets = if box ~= nil then box_at(start, u, last - at, box[1], box[2]) elseif radius > 0 then ball_at(start, u, radius) else ray_at(start, u)
			local near = {} :: any
			local lowest, highest = math.min(start.y, stop.y) - wide, math.max(start.y, stop.y) + wide
			for x = a.x, b.x do
				for z = a.z, b.z do
					for y = math.max(a.y, low - 1), math.min(b.y, high) do
						unknown = meet_faces(there, seen, sides, x, y, z, dry, lowest, highest, done, meets, near) or unknown
					end
				end
			end
			if near.t ~= nil and (best.t == nil or at + near.t < best.t) then
				best = near
				best.t += at
			end
			if best.t ~= nil and best.t <= ends then
				break
			end
			at += CELL
		end
		if S.random_fires ~= nil and (unknown or box ~= nil) then
			return nil, vector.zero, vector.zero, nil
		elseif unknown then
			gap("can't say where a cast meets this ground: it is of a kind that Roblox roughens by itself, of water, or was laid with a ball, a wedge or beside the cells")
		elseif best.t == nil or best.t > long * math.min(sooner, 1) then
			return nil, vector.zero, vector.zero, nil
		elseif box ~= nil then
			gap("can't say where a `Blockcast` meets the ground")
		end
		return best.t / long, best.n, best.at, best.material
	end
	S.Region3 = Region3
end
