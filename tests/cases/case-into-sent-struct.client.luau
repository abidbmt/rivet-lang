-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_hand = rivet_remotes:WaitForChild("hand")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_unpack.hand(b, x)
		local len, at = buffer.len(b), 0
		local a1

		do
			local c2 = buffer.readu8(b, at)
			at += 1
			local v1

			if c2 == 0 then
				v1 = {"Idle"}
			elseif c2 == 1 then
				local v3
				v3, at = readint(b, at, len)
				v1 = {"Busy", v3}
			else
				v1 = {"Done"}
			end

			a1 = {phase = v1}
		end

		return a1
	end
end

local function hand(_job: {any})
end

remote_hand.OnClientEvent:Connect(rivet_thread("remote `hand`", function(...)
	hand(rivet_unpack.hand(...))
end, true))
