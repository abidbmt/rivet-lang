-- BufferUtil 0.3.2 (Sleitnick/RbxUtil, modules/buffer-util, MIT): a writer that grows as values go
-- in and a reader that keeps its place, each value written by hand in order, a Vector3 as its data
-- type. It checks nothing a client sends but the reads past its end, so the checks Rivet makes are
-- added here by hand. It keys a table by Roblox's types as it loads, so it runs on Roblox only.
--!roblox-only
--!mount BufferUtil=Sleitnick_RbxUtil/modules/buffer-util
local BufferUtil = require(Packages.BufferUtil)

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local writer = BufferUtil.writer(2 + #world * 16)
	writer:WriteUInt16(#world)
	for _, e in world do
		writer:WriteUInt16(e.id)
		writer:WriteDataType(e.position)
		writer:WriteUInt8(e.health)
		writer:WriteUInt8(e.state)
	end
	writer:Shrink()
	show:FireClient(player, writer:GetBuffer())
end

show.OnClientEvent:Connect(function(b: buffer)
	local reader = BufferUtil.reader(b)
	for _ = 1, reader:ReadUInt16() do
		seen += reader:ReadUInt16()
		local p = reader:ReadDataType(Vector3)
		seen += reader:ReadUInt8()
		spot += math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		if reader:ReadUInt8() == ATTACKING then
			attacking += 1
		end
	end
end)

local function packed(spell: number, at: Vector3): buffer
	local writer = BufferUtil.writer(13)
	writer:WriteUInt8(spell)
	writer:WriteDataType(at)
	writer:Shrink()
	return writer:GetBuffer()
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

local CAST_LENGTH = buffer.len(packed(0, Vector3.new(0, 0, 0)))
cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= CAST_LENGTH then
		return
	end
	local reader = BufferUtil.reader(b)
	local spell = reader:ReadUInt8()
	local at = reader:ReadDataType(Vector3)
	if spell > 2 or (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("bufferutil", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(3, Vector3.new(1, 2, 3)) },
	{ packed(0, Vector3.new(NAN, 0, 0)) },
	{ packed(1, Vector3.new(INF, 0, 0)) },
}, send, send_casts)
