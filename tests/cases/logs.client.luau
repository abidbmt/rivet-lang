-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_buy = rivet_remotes:WaitForChild("buy")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.buy(a1, a2)
		local at = 0
		at = str(at, a1)

		if at + 16 > room then
			grow(at + 16)
		end

		at = int(at, a2)
		return taken(at)
	end
end

do
	remote_buy:FireServer(rivet_pack.buy("sword", 5))
	remote_buy:FireServer(rivet_pack.buy("shield", 7))
end
