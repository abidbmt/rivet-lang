--!nocheck
-- What is written down for the window (`compiler/stand/src/told.rs`), beside the same worked out in Luau: places as C writes
-- them, and the bones of made-up figures, some with two bones of one name. `cases.rs` runs it on the test server.
local told = rivet_native.told
local dice = Random.new(7)
local wrong = 0

local function place(far: number): CFrame
	local at = vector.create(dice:NextNumber(-far, far), dice:NextNumber(-far, far), dice:NextNumber(-far, far))
	return CFrame.new(at) * CFrame.fromEulerAnglesXYZ(dice:NextNumber(-4, 4), dice:NextNumber(-4, 4), dice:NextNumber(-4, 4))
end
local function slowly(at: CFrame, places: number, ways: number): string
	local out = {}
	for k, v in { at.Position, at.RightVector, at.UpVector } do
		local form = `%.{if k == 1 then places else ways}f`
		table.insert(out, string.format(`{form} {form} {form}`, v.X, v.Y, v.Z))
	end
	return table.concat(out, " ")
end

for n = 1, 2000 do
	local at = if n == 1 then CFrame.identity else place(10 ^ dice:NextInteger(-3, 5))
	wrong += if told.placed(at, 3, 4) == slowly(at, 3, 4) and told.placed(at, 4, 8) == slowly(at, 4, 8) then 0 else 1
end

for _ = 1, 200 do
	local base = place(3000)
	local bones, ups, stand, last = {}, {}, {}, {}
	for n = 1, dice:NextInteger(0, 25) do
		local name = `Bone{dice:NextInteger(1, 40)}`
		local own = if dice:NextNumber() < 0.1 then nil else place(2)
		local move = if dice:NextNumber() < 0.1 then nil else place(0.1)
		local up = if n == 1 then 0 else dice:NextInteger(0, n - 1)
		bones[n], ups[n] = { Name = name, CFrame = own, Transform = move }, up
		local on = stand[up] or { at = base, rest = base }
		stand[n] = { at = on.at * (own or CFrame.identity) * (move or CFrame.identity), rest = on.rest * (own or CFrame.identity) }
		if last[name] ~= nil then
			ups[last[name]] = -ups[last[name]] - 1
		end
		last[name] = n
	end
	local out = {}
	for n, bone in bones do
		if last[bone.Name] == n then
			table.insert(out, `{bone.Name} {slowly(stand[n].at * stand[n].rest:Inverse(), 4, 8)}`)
		end
	end
	wrong += if told.posed(base, bones, ups) == table.concat(out, ",") then 0 else 1
end
print(`{wrong} wrong`)
