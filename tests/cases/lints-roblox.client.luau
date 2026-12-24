-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_tell = rivet_remotes:WaitForChild("tell")
local remote_shout = rivet_remotes:WaitForChild("shout")
local remote_launch = rivet_remotes:WaitForChild("launch")
local remote_land = rivet_remotes:WaitForChild("land")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.launch(a1)
		local at = 0
		at = int(at, a1)
		return taken(at)
	end
end

local note = Instance.new("TextLabel")
note.Text = ""

local function tell(text: string)
	note.Text = text
end

remote_tell.OnClientEvent:Connect(rivet_thread("remote `tell`", tell, true))

local function shout(text: string)
	note.Text = text
end

remote_shout.OnClientEvent:Connect(rivet_thread("remote `shout`", shout, true))

do
	remote_launch:FireServer(rivet_pack.launch(5))
end
