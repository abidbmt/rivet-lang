-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_remotes = game:GetService("ReplicatedStorage"):WaitForChild("RivetRemotes")
local remote_cast = rivet_remotes:WaitForChild("cast")
local remote_report = rivet_remotes:WaitForChild("report")
local remote_free = rivet_remotes:WaitForChild("free")
local remote_rename = rivet_remotes:WaitForChild("rename")
local remote_input_Hands_wave = rivet_remotes:WaitForChild("input Hands.wave")
local rivet_pack, rivet_unpack = {}, {}

do
	function rivet_pack.cast(a1, a2)
		local out, at = buffer.create(13), 0
		buffer.writeu8(out, at, a1)
		buffer.writef32(out, at + 1, a2.X)
		buffer.writef32(out, at + 5, a2.Y)
		buffer.writef32(out, at + 9, a2.Z)
		return out
	end
end

local input_Hands, input_Hands_actions = rivet_input("Hands", {
	{ "wave", "Bool", { { KeyCode = Enum.KeyCode.H }, { KeyCode = Enum.KeyCode.ButtonY } }, "Wave", "presses", remote_input_Hands_wave },
})

do
	local _1 = buffer.create(13)
	buffer.writeu8(_1, 0, 1)
	buffer.writef32(_1, 1, 1)
	buffer.writef32(_1, 5, 2)
	buffer.writef32(_1, 9, 3)
	remote_cast:FireServer(_1)
	remote_report:FireServer("hello")
	remote_free:FireServer()
	remote_rename:FireServer("Ana", "Onward", nil)
end
