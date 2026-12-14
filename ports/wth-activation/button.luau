-- The game's side, not the original's: a button pressed as the kit's Button script presses one
-- (kit/scripts/Core/Gameplay/Button/init.luau, pressButton, with its sound, tween and glow left out), for every
-- part tagged "Button". The port writes the same at the end of activation.rivet.

local CollectionService = game:GetService("CollectionService")
local Trove = trove.Trove

local DURATION = 2

local function pressButton(trove, button)
	if button:GetAttribute("ButtonPressed") == true then
		return
	end

	activation.Activatable:set(button, false)
	button:SetAttribute("ButtonPressed", true)
	print(`  pressed {button.Name}`)

	local deactivateTrove = trove:extend()
	deactivateTrove:add(function()
		button:SetAttribute("ButtonPressed", false)
		activation.Activatable:set(button, true)
	end)

	task.delay(DURATION, function()
		deactivateTrove:clean()
	end)
end

for _, button in CollectionService:GetTagged("Button") do
	local instanceTrove = Trove.new()
	instanceTrove:connect(button.Destroying, function()
		instanceTrove:clean()
	end)
	activation.onActivated(instanceTrove, button, pressButton)
end
