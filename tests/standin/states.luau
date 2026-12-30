-- `Humanoid.StateEnabledChanged` tells each time that a state is set, and `None` can't be.
local S = Enum.HumanoidStateType
local h = Instance.new("Humanoid")
local got = {}
h.StateEnabledChanged:Connect(function(s, on) table.insert(got, s.Name .. "=" .. tostring(on)) end)
local function say(what)
	task.wait() task.wait()
	print(what, table.concat(got, " "))
	table.clear(got)
end
h:SetStateEnabled(S.Jumping, true) say("on while on")
h:SetStateEnabled(S.Jumping, false) say("off")
h:SetStateEnabled(S.Jumping, false) say("off again")
h:SetStateEnabled(S.Jumping, true) say("on")
h:SetStateEnabled(S.None, false) say("none off")
print(h:GetStateEnabled(S.None))
h.Parent = workspace
h:SetStateEnabled(S.Dead, false) say("in the world")
h:SetStateEnabled(S.Physics, false) h:SetStateEnabled(S.Physics, true) say("twice")
print(h:GetStateEnabled(S.Physics), h:Clone():GetStateEnabled(S.Dead))
