-- Plays Welcome To Hell's activation on the stand-in (roblox.luau): the local player touches, triggers, clicks
-- and presses keys on each part of the tower, a brick touches what the player touches, another player triggers
-- and clicks too, a part is switched on after the game starts, and a part is destroyed while it is pressed.
-- Each press switches its part off for two seconds, as the kit's Button does. The same play drives the original
-- and the port.

local say, instances, tower = world.say, world.instances, world.tower

local function at(t, what)
	world.advance_to(t)
	say(string.format("[%g] %s", t, what))
end
local function child(p, name)
	for _, k in instances[p].children do
		if instances[k].Name == name then return k end
	end
	return nil
end
local function touch(p, by)
	say(string.format("  (%s touches %s)", instances[by].Name, instances[p].Name))
	if instances[p].Touched == nil then say("  (a model: no Touched)") return end
	instances[p].Touched:Fire(by)
end
local function trigger(prompt, player)
	if prompt == nil then say("  (no prompt)") return end
	say(string.format("  (%s triggers %s)", instances[player].Name, prompt:GetFullName()))
	if instances[prompt].Enabled then instances[prompt].Triggered:Fire(player) end
end
local function click(p, player)
	local detector = child(p, "ActivationClickDetector")
	if detector == nil or instances[detector].ClassName ~= "ClickDetector" then say("  (no detector)") return end
	say(string.format("  (%s clicks %s, reach %s)", instances[player].Name, detector:GetFullName(),
		tostring(instances[detector].MaxActivationDistance)))
	instances[detector].MouseClick:Fire(player)
end
local function key(code, processed)
	say(string.format("  (key %s, processed %s)", tostring(code), tostring(processed)))
	world.UserInputService.InputBegan:Fire(world.input(code), processed)
end

say(string.format("[0] the game has started, %d connections held", world.live()))
at(1, "touches")
touch(tower.TouchPad, world.brick)
touch(tower.TouchPad, world.leg)
touch(tower.TouchPlain, world.leg)
touch(tower.TouchModel, world.leg)
at(1.5, "prompts")
local prompt = child(tower.PromptPad, "ActivationProximityPrompt")
say(string.format("  prompt reach %s", tostring(prompt and instances[prompt].MaxActivationDistance)))
trigger(prompt, world.otherPlayer)
trigger(prompt, world.localPlayer)
trigger(prompt, world.localPlayer)
trigger(tower.PromptSelf, world.localPlayer)
at(2, "clicks and keys")
click(tower.ClickTroll, world.otherPlayer)
click(tower.ClickTroll, world.localPlayer)
click(tower.ClickKept, world.localPlayer)
click(tower.Off, world.localPlayer)
click(tower.Yes, world.localPlayer)
key(Enum.KeyCode.E, true)
key(Enum.KeyCode.E, false)
key(Enum.KeyCode.Q, false)
at(2.5, "Off is switched on")
tower.Off:SetAttribute("Activatable", true)
click(tower.Off, world.localPlayer)
at(5, "every press is over")
touch(tower.TouchPad, world.leg)
prompt = child(tower.PromptPad, "ActivationProximityPrompt")
trigger(prompt, world.localPlayer)
say(string.format("  %d connections held", world.live()))
at(6, "PromptPad is destroyed while pressed")
tower.PromptPad:Destroy()
say(string.format("  %d connections held", world.live()))
at(9, "the end")
say(string.format("  %d connections held", world.live()))
for _, name in { "TouchPad", "PromptPad", "ClickTroll", "ClickKept", "Off" } do
	local f = instances[tower[name]]
	say(string.format("  %s: Activatable %s, ButtonPressed %s", name, tostring(f.attributes.Activatable),
		tostring(f.attributes.ButtonPressed)))
end
