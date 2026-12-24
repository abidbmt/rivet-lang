-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_show_score = rivet_remotes:WaitForChild("show_score")
local remote_show_score_sure = rivet_remotes:WaitForChild("show_score!")
local remote_show_names = rivet_remotes:WaitForChild("show_names")
local remote_show_names_sure = rivet_remotes:WaitForChild("show_names!")
local remote_burst = rivet_remotes:WaitForChild("burst")
local remote_names = rivet_remotes:WaitForChild("names")

local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_unpack.show_score(b, x)
		local len, at = buffer.len(b), 2
		local a1

		do
			local v1
			v1, at = readint(b, at, len)
			local v2
			v2, at = readint(b, at, len)
			a1 = {wave = v1, left = v2}
		end

		return a1
	end

	@native function rivet_unpack.show_names(b, x)
		local len, at = buffer.len(b), 2
		local n1
		n1, at = readuint(b, at, len)
		local a1 = table.create(n1)

		for i2 = 1, n1 do
			local n4
			n4, at = readuint(b, at, len)
			local v3 = buffer.readstring(b, at, n4)
			at += n4
			a1[i2] = v3
		end

		return a1
	end

	function rivet_pack.burst(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end

	function rivet_pack.names(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end
end

@native local function show_score(score: {any})
	rivet_logs:Output("{Players.LocalPlayer!.Name} sees wave {score.wave}", { ["Players.LocalPlayer!.Name"] = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Name, ["score.wave"] = score.wave })
end

local remote_show_score_heard = rivet_thread("remote `show_score`", rivet_newest(function(...)
	show_score(rivet_unpack.show_score(...))
end), true)

remote_show_score.OnClientEvent:Connect(remote_show_score_heard)
remote_show_score_sure.OnClientEvent:Connect(remote_show_score_heard)

@native local function show_names(names_: {any})
	rivet_logs:Output("{Players.LocalPlayer!.Name} sees {names.len()} names", { ["Players.LocalPlayer!.Name"] = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")).Name, ["names.len()"] = #names_ })
end

local remote_show_names_heard = rivet_thread("remote `show_names`", rivet_newest(function(...)
	show_names(rivet_unpack.show_names(...))
end), true)

remote_show_names.OnClientEvent:Connect(remote_show_names_heard)
remote_show_names_sure.OnClientEvent:Connect(remote_show_names_heard)

do
	remote_burst:FireServer(rivet_pack.burst(3))
end
