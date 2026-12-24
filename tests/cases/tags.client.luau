-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_shows = {
	rivet_set(), -- Rock.hits
	rivet_set(), -- every Rock
}

rivet_watch_tag("Rock", "BasePart", "hits", rivet_shows[1])
rivet_watch_tag("Rock", "BasePart", nil, rivet_shows[2])

local function rivet_Rock_hits(i: Instance): any
	local v = i:GetAttribute("hits")
	if v == nil then v = i:GetAttribute("hp") end

	if type(v) == "number" and v // 1 == v and v * 0 == 0 then
		return v
	end

	return 3
end

local function rivet_await_Rock_vein(i: Instance): any
	local v = i:GetAttribute("vein")

	if typeof(v) == "InstanceHandle" then
		v = v:Wait()

		if v ~= nil and v.Parent ~= nil and v:IsA("BasePart") and v:HasTag("Rock") then
			return v
		end
	end

	return nil
end

local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_hit = rivet_remotes:WaitForChild("hit")

@native local function count()
	local n: number = 0

	for _, _ in rivet_tagged("Rock", "BasePart") do
		n += 1
	end

	return n
end

do
	local function _1()
		local me = Players.LocalPlayer or error("`Players.LocalPlayer` is nil")
		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "tags.rivet:94")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")
		screengui.Name = "Rocks"

		do
			do
				local _2 = Instance.new("TextLabel")

				local function _3()
					_2.Text = `{count()} rocks`
				end

				rivet_follow(_2, _3, rivet_shows[2])
				_2.Parent = screengui
			end
		end

		screengui.Parent = gui

		rivet_tag_signal("Rock", "BasePart", true):Connect(rivet_thread("`on` at tags.rivet:100", function(rock)
			local billboardgui = Instance.new("BillboardGui")
			billboardgui.Size = UDim2.new(0, 100, 0, 30)

			do
				do
					local _4 = Instance.new("TextLabel")

					local function _5()
						_4.Text = `{rivet_Rock_hits(rock)} left`
					end

					rivet_follow(_4, _5, rivet_shows[1])
					_4.Size = UDim2.new(1, 0, 1, 0)
					_4.Parent = billboardgui
				end
			end

			billboardgui.Parent = rock
			remote_hit:FireServer(rock)
			local vein = rivet_await_Rock_vein(rock)

			if vein == nil then
				return
			end

			rivet_logs:Output("{rock.Name} runs on to {vein.Name}", { ["rock.Name"] = rock.Name, ["vein.Name"] = vein.Name })
		end))
	end

	_1()
end
