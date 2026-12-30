--!nocheck
-- The server's half of `still.client.luau`: stops the game where it is, and lets it go on. What Roblox itself moves is held
-- fast meanwhile. In the real app nobody reads the output, so what was written down there goes to a store under `KEEP`, one
-- moment after the other (`tools/still.py app`).
local ask = Instance.new("RemoteEvent")
ask.Name = "StillStops"
ask.Parent = game:GetService("ReplicatedStorage")
local held = {}
local said, moment = {}, 0
local function keep()
	moment += 1
	local text, name = table.concat(said), `{KEEP} {moment}`
	said = {}
	-- A store takes four million letters, and a moment is one million at most.
	local ok, why = pcall(function()
		game:GetService("DataStoreService"):GetDataStore("stopped in the app"):SetAsync(name, text)
	end)
	if not ok then
		warn(`{name}: {why}`)
	end
end
-- The template's ground, which a game's own place takes away too (`places.py`): the racer's sea lies at the same height.
local ground = workspace:FindFirstChild("Baseplate")
if ground then
	ground:Destroy()
end
ask.OnServerEvent:Connect(function(_, now)
	if type(now) == "string" then
		table.insert(said, now)
		if now == "" then
			keep()
		end
		return
	end
	workspace:SetAttribute("Stopped", now)
	for _, one in held do
		one.Anchored = false
	end
	held = {}
	for _, one in if now then workspace:GetDescendants() else {} do
		if one:IsA("BasePart") and not one.Anchored then
			one.Anchored = true
			table.insert(held, one)
		end
	end
end)
