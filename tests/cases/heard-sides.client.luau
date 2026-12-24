-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	rivet_set(true), -- what Roblox changes
}

local rivet_kids_Character = {"Model", "Humanoid", "Humanoid", "HumanoidRootPart", "BasePart"}
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_say = rivet_remotes:WaitForChild("say")

local function is_hurt(humanoid)
	return rivet_see(humanoid, "Health").Health < 50
end

local function looks_hurt(player)
	local body = rivet_as_kids(rivet_see(player, "Character").Character, rivet_kids_Character, false)

	if body == nil then
		return false
	end

	return is_hurt(rivet_child_sure(body, "Humanoid"))
end

do
	local function _1()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "heard-sides.rivet:19")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")

		do
			do
				local _2 = Instance.new("TextLabel")

				local function _3()
					_2.Text = `{looks_hurt(me)}`
				end

				rivet_follow(_2, _3, rivet_shows[1])
				_2.Parent = screengui
			end
		end

		screengui.Parent = gui
		remote_say:FireServer()
	end

	_1()
end
