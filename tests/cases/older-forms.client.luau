-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local UserInputService = game:GetService("UserInputService")
do
	local function _1()
		UserInputService.InputBegan:Connect(rivet_thread("`on` at older-forms.rivet:134", function(input)
			print(input.KeyCode == Enum.KeyCode.E)
		end, true))

		local mouse = (Players.LocalPlayer or error("`Players.LocalPlayer` is nil")):GetMouse()

		if mouse == nil then
			return
		end

		mouse.Button1Down:Connect(rivet_thread("`on` at older-forms.rivet:140", function()
			print(mouse.Hit.Position.X)
		end, true))

		UserInputService.InputChanged:Connect(rivet_thread("`on` at older-forms.rivet:144", function(input)
			print(input.Delta.X)
		end, true))
	end

	_1()
end
