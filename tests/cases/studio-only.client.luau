-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local input_Keys, input_Keys_actions = rivet_input("Keys", {
	{ "open", "Bool", { { KeyCode = Enum.KeyCode.E }, { KeyCode = Enum.KeyCode.ButtonX } }, "Open" },
})

do
	local function _1()
		local me = Players.LocalPlayer

		if me == nil then
			return
		end

		local gui = rivet_wait_kids(me, "PlayerGui", "PlayerGui", "studio-only.rivet:9")

		if gui == nil then
			return
		end

		local screengui = Instance.new("ScreenGui")

		do
			local frame = Instance.new("Frame")
			frame.BackgroundTransparency = 0.5

			do
				do
					local _2 = Instance.new("UIBlur")
					_2.Transparency = 0.2
					_2.Parent = frame
				end
			end

			frame.Parent = screengui

			do
				local _3 = Instance.new("InputActionLabel")
				_3.InputAction = input_Keys_actions.open
				_3.Parent = screengui
			end
		end

		screengui.Parent = gui
		local camera = workspace.CurrentCamera or error("`workspace.CurrentCamera` is nil")
		camera.ProjectionType = Enum.ProjectionType.Orthographic
		print("flat")
		camera.ProjectionType = Enum.ProjectionType.Perspective
	end

	_1()
end
