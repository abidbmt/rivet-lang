-- Pain 13: every library in the collection that packs values into a buffer, on the same two jobs,
-- the values game 7 (examples/keep) sends over its remotes:
--   round: RoundView { stage: Stage (6 cases), wave, heart, left, seconds: int }, four times a second.
--   board: [Line { rank: int, name: string, kills: int, coins: int }], 8 lines, at a round's end.
-- Each library packs both into a buffer and back, from its own code. An int is an Anvil int, any whole
-- number to 2^53, so each library holds it in the smallest form it has that keeps every such int: a
-- signed variable-length int where it has one, else an f64. A string is any UTF-8.
-- "by hand, widths picked" is a careful hand-written packer that knows these values' ranges (u8 for
-- the wave, u16 for the heart): the floor no packer that keeps every int can reach. "by hand,
-- every int kept" is the same with a signed varint for each int: what a compiler can write.
-- Each candidate is checked first: what it unpacks must equal what it packed, or it is left out.
-- Built and run by research/bench/run.sh packing; bytes are printed before the times.

local STAGES = { "Waiting", "Starting", "Fighting", "Resting", "Won", "Lost" }
local STAGE_INDEX = {}
for i, s in STAGES do
	STAGE_INDEX[s] = i - 1
end

local round = { stage = "Fighting", wave = 3, heart = 350, left = 12, seconds = 0 }
local names = { "Ava", "Bo", "Cy", "Wren", "Dmitri", "Kaimana", "Liesl", "Oluwaseun" }
local board = {}
for i, name in names do
	board[i] = { rank = i, name = name, kills = 15 - 2 * i, coins = 150 - 10 * i }
end
board[8].kills, board[8].coins = 0, 0

local function same(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

-- A signed varint, zigzag then 7 bits a byte, as Protocol Buffers' sint64: what "every int kept" uses.
local function varint_len(n)
	local z = if n >= 0 then n * 2 else -n * 2 - 1
	local len = 1
	while z >= 128 do
		z //= 128
		len += 1
	end
	return len
end
local function write_varint(b, at, n)
	local z = if n >= 0 then n * 2 else -n * 2 - 1
	while z >= 128 do
		buffer.writeu8(b, at, z % 128 + 128)
		z //= 128
		at += 1
	end
	buffer.writeu8(b, at, z)
	return at + 1
end
local function read_varint(b, at)
	local z, scale = 0, 1
	while true do
		local byte = buffer.readu8(b, at)
		at += 1
		z += (byte % 128) * scale
		if byte < 128 then
			break
		end
		scale *= 128
	end
	local n = if z % 2 == 0 then z // 2 else -(z + 1) // 2
	return n, at
end

-- ONLY names the libraries to run, by commas; a bundle for Roblox, which takes no arguments, bakes
-- it in as __only, with only the modules those libraries load (research/bench/packing.sh).
local ONLY = ...
ONLY = if ONLY == "" then nil else ONLY or __only
local function want(name)
	return not ONLY or table.find(string.split(ONLY, ","), name) ~= nil
end

-- Each candidate: { name, pack_round, unpack_round, pack_board, unpack_board }.
local candidates = {}
local function add(name, pr, ur, pb, ub)
	table.insert(candidates, { name, pr, ur, pb, ub })
end

add("by hand, widths picked", function(r)
	local b = buffer.create(6)
	buffer.writeu8(b, 0, STAGE_INDEX[r.stage])
	buffer.writeu8(b, 1, r.wave)
	buffer.writeu16(b, 2, r.heart)
	buffer.writeu8(b, 4, r.left)
	buffer.writeu8(b, 5, r.seconds)
	return b
end, function(b)
	return {
		stage = STAGES[buffer.readu8(b, 0) + 1],
		wave = buffer.readu8(b, 1),
		heart = buffer.readu16(b, 2),
		left = buffer.readu8(b, 4),
		seconds = buffer.readu8(b, 5),
	}
end, function(lines)
	local size = 1
	for _, l in lines do
		size += 5 + #l.name
	end
	local b = buffer.create(size)
	buffer.writeu8(b, 0, #lines)
	local at = 1
	for _, l in lines do
		buffer.writeu8(b, at, l.rank)
		buffer.writeu8(b, at + 1, #l.name)
		buffer.writestring(b, at + 2, l.name)
		at += 2 + #l.name
		buffer.writeu8(b, at, l.kills)
		buffer.writeu16(b, at + 1, l.coins)
		at += 3
	end
	return b
end, function(b)
	local n = buffer.readu8(b, 0)
	local lines = table.create(n)
	local at = 1
	for i = 1, n do
		local len = buffer.readu8(b, at + 1)
		lines[i] = {
			rank = buffer.readu8(b, at),
			name = buffer.readstring(b, at + 2, len),
			kills = buffer.readu8(b, at + 2 + len),
			coins = buffer.readu16(b, at + 3 + len),
		}
		at += 5 + len
	end
	return lines
end)

add("by hand, every int kept", function(r)
	local b = buffer.create(1 + varint_len(r.wave) + varint_len(r.heart) + varint_len(r.left) + varint_len(r.seconds))
	buffer.writeu8(b, 0, STAGE_INDEX[r.stage])
	local at = write_varint(b, 1, r.wave)
	at = write_varint(b, at, r.heart)
	at = write_varint(b, at, r.left)
	write_varint(b, at, r.seconds)
	return b
end, function(b)
	local wave, heart, left, seconds, at
	wave, at = read_varint(b, 1)
	heart, at = read_varint(b, at)
	left, at = read_varint(b, at)
	seconds = read_varint(b, at)
	return { stage = STAGES[buffer.readu8(b, 0) + 1], wave = wave, heart = heart, left = left, seconds = seconds }
end, function(lines)
	local size = varint_len(#lines)
	for _, l in lines do
		size += varint_len(l.rank) + varint_len(#l.name) + #l.name + varint_len(l.kills) + varint_len(l.coins)
	end
	local b = buffer.create(size)
	local at = write_varint(b, 0, #lines)
	for _, l in lines do
		at = write_varint(b, at, l.rank)
		at = write_varint(b, at, #l.name)
		buffer.writestring(b, at, l.name)
		at = write_varint(b, at + #l.name, l.kills)
		at = write_varint(b, at, l.coins)
	end
	return b
end, function(b)
	local n, at = read_varint(b, 0)
	local lines = table.create(n)
	for i = 1, n do
		local rank, len, kills, coins
		rank, at = read_varint(b, at)
		len, at = read_varint(b, at)
		local name = buffer.readstring(b, at, len)
		kills, at = read_varint(b, at + len)
		coins, at = read_varint(b, at)
		lines[i] = { rank = rank, name = name, kills = kills, coins = coins }
	end
	return lines
end)

-- Squash (Data-Oriented-House): serdes values over a cursor that writes from the end; vlq ints.
if want("Squash") then
	local Squash = require(Packages.Squash)
	local cursor = Squash.cursor
	local int = Squash.vlq()
	local function sint()
		return {
			ser = function(c, n)
				int.ser(c, if n >= 0 then n * 2 else -n * 2 - 1)
			end,
			des = function(c)
				local z = int.des(c)
				return if z % 2 == 0 then z // 2 else -(z + 1) // 2
			end,
		}
	end
	local i = sint()
	local stage = Squash.literal(table.unpack(STAGES))
	local RoundS = Squash.record({ stage = stage, wave = i, heart = i, left = i, seconds = i })
	local BoardS = Squash.array(Squash.record({ rank = i, name = Squash.string(), kills = i, coins = i }))
	add("Squash", function(r)
		local c = cursor()
		RoundS.ser(c, r)
		return Squash.tobuffer(c)
	end, function(b)
		return RoundS.des(Squash.frombuffer(b))
	end, function(l)
		local c = cursor()
		BoardS.ser(c, l)
		return Squash.tobuffer(c)
	end, function(b)
		return BoardS.des(Squash.frombuffer(b))
	end)
end


-- zucchini (Mark-Marks): Squash's serdes, vendored, with types for each schema.
if want("zucchini") then
	local z = require(Packages.zucchini)
	local int = z.vlq
	local i = {
		ser = function(c, n)
			int.ser(c, if n >= 0 then n * 2 else -n * 2 - 1)
		end,
		des = function(c)
			local v = int.des(c)
			return if v % 2 == 0 then v // 2 else -(v + 1) // 2
		end,
	}
	-- zucchini.literal holds one value, so the stage goes as its index, a u8.
	local RoundS = z.record({ stage = z.uint8, wave = i, heart = i, left = i, seconds = i })
	local BoardS = z.array({ z.record({ rank = i, name = z.string(), kills = i, coins = i }) })
	local function packer(serdes)
		return function(v)
			local c = z.cursor()
			serdes.ser(c, v)
			local b = buffer.create(c.Pos)
			buffer.copy(b, 0, c.Buf, 0, c.Pos)
			return b
		end, function(b)
			return serdes.des(z.cursor_from_buffer(b))
		end
	end
	local pr, ur = packer(RoundS)
	local pb, ub = packer(BoardS)
	add("zucchini", function(r)
		return pr({ stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds })
	end, function(b)
		local r = ur(b)
		r.stage = STAGES[r.stage + 1]
		return r
	end, pb, ub)
end

-- Pack (isoopod): schemas of datatypes; no variable-length int, so an int is an f64.
if want("Pack") then
	local Pack = require(Packages.Pack)
	local stage = Pack.Union(
		Pack.Literal("Waiting"),
		Pack.Literal("Starting"),
		Pack.Literal("Fighting"),
		Pack.Literal("Resting"),
		Pack.Literal("Won"),
		Pack.Literal("Lost")
	)
	local i = Pack.Float64
	local RoundS = Pack:Define(Pack.Dictionary({ stage = stage, wave = i, heart = i, left = i, seconds = i }))
	local BoardS = Pack:Define(Pack.Array(Pack.Dictionary({ rank = i, name = Pack.String16, kills = i, coins = i })))
	add("Pack", function(r)
		return (RoundS:Write(r))
	end, function(b)
		return RoundS:Read(b)
	end, function(l)
		return (BoardS:Write(l))
	end, function(b)
		return BoardS:Read(b)
	end)
end

-- Sera (MadStudioRoblox): one flat schema of fixed types, no lists: the board is pushed line by
-- line after a count. No variable-length int: an int is an f64; the stage its index, a u8.
if want("Sera") then
	local Sera = require(Packages.Sera)
	local RoundS = Sera.Schema({ stage = Sera.Uint8, wave = Sera.Float64, heart = Sera.Float64, left = Sera.Float64, seconds = Sera.Float64 })
	local LineS = Sera.Schema({ rank = Sera.Float64, name = Sera.String16, kills = Sera.Float64, coins = Sera.Float64 })
	local scratch = buffer.create(4096)
	add("Sera", function(r)
		return (Sera.Serialize(RoundS, { stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds }))
	end, function(b)
		local r = Sera.Deserialize(RoundS, b)
		r.stage = STAGES[r.stage + 1]
		return r
	end, function(l)
		buffer.writeu8(scratch, 0, #l)
		local at = 1
		for _, line in l do
			at = Sera.Push(LineS, line, scratch, at)
		end
		local b = buffer.create(at)
		buffer.copy(b, 0, scratch, 0, at)
		return b
	end, function(b)
		local n = buffer.readu8(b, 0)
		local lines = table.create(n)
		local at = 1
		for k = 1, n do
			lines[k], at = Sera.Deserialize(LineS, b, at)
		end
		return lines
	end)
end

-- Pancakes (DarkGamerRoblox): schemas of fields, with an "adaptive" number for ints.
if want("Pancakes") then
	local Pancakes = require(Packages.Pancakes)
	local F = Pancakes.Field
	local RoundS = { F.U8("stage"), F.AdaptiveNumber("wave"), F.AdaptiveNumber("heart"), F.AdaptiveNumber("left"), F.AdaptiveNumber("seconds") }
	local LineS = { F.AdaptiveNumber("rank"), F.String("name"), F.AdaptiveNumber("kills"), F.AdaptiveNumber("coins") }
	add("Pancakes", function(r)
		return Pancakes.SerializeSchema({ stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds }, RoundS)
	end, function(b)
		local r = Pancakes.DeserializeSchema(b, RoundS)
		r.stage = STAGES[r.stage + 1]
		return r
	end, function(l)
		return Pancakes.SerializeSchemaArray(l, LineS)
	end, function(b)
		return Pancakes.DeserializeSchemaArray(b, LineS)
	end)
end

-- msgpack-luau (cipharius): MessagePack, no schema: keys travel with every value. It packs to a
-- string, which a remote carries as well as a buffer.
if want("msgpack-luau") then
	local msgpack = require(Packages.msgpack)
	add("msgpack-luau", msgpack.encode, msgpack.decode, msgpack.encode, msgpack.decode)
end

-- Scrivener (unityjaeger): codecs over a shared write cursor; signed vlq ints.
if want("Scrivener") then
	local sc = require(Packages.Scrivener)
	local i = sc.svlq
	local RoundS = sc.struct({ stage = sc.literal(STAGES), wave = i, heart = i, left = i, seconds = i })
	local BoardS = sc.array(sc.struct({ rank = i, name = sc.string, kills = i, coins = i }))
	local function packer(codec)
		return function(v)
			local w = sc.write_cursor()
			codec.write(w, v)
			return sc.finalize(w)
		end, function(b)
			return codec.read(sc.read_cursor(b))
		end
	end
	local pr, ur = packer(RoundS)
	local pb, ub = packer(BoardS)
	add("Scrivener", pr, ur, pb, ub)
end

-- VoidSentryUltimate (Elentium): schema nodes; Int is a signed variable-length int.
if want("VoidSentryUltimate") then
	local VSU = require(Packages.VoidSentryUltimate)
	local T = VSU.Types
	local i = T.Int
	local RoundS = T.Struct({ stage = T.U8, wave = i, heart = i, left = i, seconds = i })
	local BoardS = T.Array(T.Struct({ rank = i, name = T.String, kills = i, coins = i }))
	add("VoidSentryUltimate", function(r)
		return VSU.Serialize(RoundS, { stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds })
	end, function(b)
		local r = VSU.Deserialize(RoundS, b)
		r.stage = STAGES[r.stage + 1]
		return r
	end, function(l)
		return VSU.Serialize(BoardS, l)
	end, function(b)
		return (VSU.Deserialize(BoardS, b))
	end)
end

-- ByteWorks (unityjaeger, archived for Scrivener): types with a size, then ser into a buffer.
if want("ByteWorks") then
	local BW = require(Packages.ByteWorks)
	local i = BW.svlq
	local RoundS = BW.struct({ stage = BW.literal(table.unpack(STAGES)), wave = i, heart = i, left = i, seconds = i })
	local BoardS = BW.array(BW.struct({ rank = i, name = BW.string, kills = i, coins = i }))
	add("ByteWorks", function(r)
		return BW.createAndSerialize(RoundS, r)
	end, function(b)
		return BW.resultExcludingCursor(RoundS, b, 0)
	end, function(l)
		return BW.createAndSerialize(BoardS, l)
	end, function(b)
		return BW.resultExcludingCursor(BoardS, b, 0)
	end)
end

-- VoidSentry2 (Elentium): static schemas; no int past 48 bits, so an int is an f64.
if want("VoidSentry2") then
	local VS2 = require(Packages.VoidSentry2)
	local T, static = VS2.types, VS2.static
	local i = T.float64
	local RoundS = T.struct({ stage = T.uint8, wave = i, heart = i, left = i, seconds = i })
	local BoardS = T.array(T.struct({ rank = i, name = T.string, kills = i, coins = i }))
	add("VoidSentry2", function(r)
		return static.serialize(RoundS, { stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds })
	end, function(b)
		local r = static.deserialize(RoundS, b)
		r.stage = STAGES[r.stage + 1]
		return r
	end, function(l)
		return static.serialize(BoardS, l)
	end, function(b)
		return static.deserialize(BoardS, b)
	end)
end

-- VoidSentry (Elentium, discontinued for VoidSentry2): a static serializer over a tuple of types.
if want("VoidSentry") then
	local VS = require(Packages.VoidSentry)
	local T = VS.Types
	local i = T.Float64
	local RoundS = VS.Static.new(nil, T.Struct({ stage = T.UInt8, wave = i, heart = i, left = i, seconds = i }))
	local BoardS = VS.Static.new(nil, T.Array(T.Struct({ rank = i, name = T.String, kills = i, coins = i })))
	add("VoidSentry", function(r)
		return RoundS:serialize(nil, { stage = STAGE_INDEX[r.stage], wave = r.wave, heart = r.heart, left = r.left, seconds = r.seconds })
	end, function(b)
		local r = RoundS:deserialize(nil, b)
		r.stage = STAGES[r.stage + 1]
		return r
	end, function(l)
		return BoardS:serialize(nil, l)
	end, function(b)
		return (BoardS:deserialize(nil, b))
	end)
end

-- flamework-binary-serializer (Fireboltofdeath), from npm with roblox-ts's RuntimeLib: Flamework
-- writes its metadata from a TypeScript type; here it is written out as Flamework would. Its
-- numbers are f64 unless a type says otherwise.
if want("flamework-binary-serializer") then
	local TS = require(Packages.rbxts_include.RuntimeLib)
	local fbs = TS.import(Packages, Packages.node_modules["@rbxts"]["flamework-binary-serializer"].out)
	local i = { "f64" }
	local RoundS = fbs.createBinarySerializer({ "object_raw", {
		{ "stage", { "literal", STAGES, 0 } }, { "wave", i }, { "heart", i }, { "left", i }, { "seconds", i },
	} })
	local BoardS = fbs.createBinarySerializer({ "array", { "object_raw", {
		{ "rank", i }, { "name", { "string" } }, { "kills", i }, { "coins", i },
	} } })
	add("flamework-binary-serializer", function(r)
		return RoundS.serialize(r).buffer
	end, function(b)
		return RoundS.deserialize(b)
	end, function(l)
		return BoardS.serialize(l).buffer
	end, function(b)
		return BoardS.deserialize(b)
	end)
end

-- BufferUtil (Sleitnick's RbxUtil): a writer and a reader to call field by field, by hand; no
-- variable-length int, so an int is an f64.
if want("BufferUtil") then
	local BU = require(Packages.BufferUtil)
	add("BufferUtil", function(r)
		local w = BU.writer(40)
		w:WriteUInt8(STAGE_INDEX[r.stage])
		w:WriteFloat64(r.wave)
		w:WriteFloat64(r.heart)
		w:WriteFloat64(r.left)
		w:WriteFloat64(r.seconds)
		w:Shrink()
		return w:GetBuffer()
	end, function(b)
		local rd = BU.reader(b)
		return { stage = STAGES[rd:ReadUInt8() + 1], wave = rd:ReadFloat64(), heart = rd:ReadFloat64(), left = rd:ReadFloat64(), seconds = rd:ReadFloat64() }
	end, function(l)
		local w = BU.writer(256)
		w:WriteUInt8(#l)
		for _, line in l do
			w:WriteFloat64(line.rank)
			w:WriteString(line.name)
			w:WriteFloat64(line.kills)
			w:WriteFloat64(line.coins)
		end
		w:Shrink()
		return w:GetBuffer()
	end, function(b)
		local rd = BU.reader(b)
		local n = rd:ReadUInt8()
		local lines = table.create(n)
		for k = 1, n do
			lines[k] = { rank = rd:ReadFloat64(), name = rd:ReadString(), kills = rd:ReadFloat64(), coins = rd:ReadFloat64() }
		end
		return lines
	end)
end

-- Check, then bytes, then time.
local ok = {}
for _, c in candidates do
	local passed, why = pcall(function()
		local r = c[3](c[2](round))
		local l = c[5](c[4](board))
		return same(r, round) and same(l, board)
	end)
	ok[c] = passed and why
	if not ok[c] then
		print(`check | {c[1]} | does not give back what it packed: {if passed then "values differ" else why}`)
	end
end
for _, c in candidates do
	if ok[c] then
		local r, l = c[2](round), c[4](board)
		local rb = if type(r) == "string" then #r else buffer.len(r)
		local lb = if type(l) == "string" then #l else buffer.len(l)
		print(`bytes | {c[1]} | round {rb} | board {lb}`)
	end
end
local list = {}
for _, c in candidates do
	if ok[c] then
		local pack, unpack = c[2], c[3]
		table.insert(list, { c[1], function(n)
			for _ = 1, n do
				unpack(pack(round))
			end
		end })
	end
end
__bench("packing, the round packed and unpacked", 20000, 9, list)
list = {}
for _, c in candidates do
	if ok[c] then
		local pack, unpack = c[4], c[5]
		table.insert(list, { c[1], function(n)
			for _ = 1, n do
				unpack(pack(board))
			end
		end })
	end
end
__bench("packing, the board of 8 packed and unpacked", 5000, 9, list)
