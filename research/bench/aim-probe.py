#!/usr/bin/env python3
"""An `Aim`'s client code, asked on a real Roblox server.

    python3 research/bench/aim-probe.py > research/bench/aim-probe.out

Writes /tmp/aim-probe.luau: Rivet's INPUT_AIM, as compiler/src/runtime.rs holds
it, with a probe after it, and runs it as a Luau execution task in the test
place (tools/roblox-run.py). A server has no player and no screen, so the probe
asks what a server can answer: the names and enums the code uses, a tap's press
through a Scriptable InputBinding reaching the game with the point the tap
aimed at, the middle of the screen's ray, and a ray at the sky.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
runtime = open(os.path.join(ROOT, "compiler/src/runtime.rs")).read()
start = runtime.index('pub const INPUT_AIM: &str = r#"') + len('pub const INPUT_AIM: &str = r#"')
aim = runtime[start : runtime.index('"#;', start)]

HEAD = r'''local said = {}
local function say(...)
	local parts = table.pack(...)
	for k = 1, parts.n do
		parts[k] = tostring(parts[k])
	end
	table.insert(said, table.concat(parts, " "))
end
local function rivet_touch_button() end
'''

PROBE = r'''

local UIS = game:GetService("UserInputService")
say("PreferredInput", UIS.PreferredInput)
say("Enum.PreferredInput", Enum.PreferredInput.KeyboardAndMouse, Enum.PreferredInput.Gamepad, Enum.PreferredInput.Touch)
say("GetMouseLocation", pcall(function() return UIS:GetMouseLocation() end))
local camera = workspace.CurrentCamera
say("camera", camera, camera and camera.ViewportSize, camera and camera.CFrame.Position)
camera.CFrame = CFrame.lookAt(Vector3.new(0, 20, 40), Vector3.new(0, 0, 0))

local wall = Instance.new("Part")
wall.Name = "Probe wall"
wall.Anchored = true
wall.Size = Vector3.new(40, 40, 2)
wall.Position = Vector3.new(0, 0, 0)
wall.Parent = workspace

local context = Instance.new("InputContext")
context.Name = "Probe"
local action = Instance.new("InputAction")
action.Name = "throw"
action.Type = Enum.InputActionType.Bool
action.Parent = context
local key = Instance.new("InputBinding")
key.KeyCode = Enum.KeyCode.MouseLeftButton
key.Parent = action
context.Parent = game:GetService("ReplicatedStorage")

local ok, out = pcall(rivet_aims, context, { throw = action }, { { "throw", nil } })
say("rivet_aims", ok, ok and "" or out)
local got = {}
if ok then
	out.throw:Connect(function(where)
		table.insert(got, where)
	end)
end
say("tap binding", action:FindFirstChild("Tap"), action:FindFirstChild("Tap") and action.Tap.Type)

-- A tap, as the TouchTapInWorld handler makes it: through the middle of the
-- screen, which faces the wall.
local size = camera.ViewportSize
local ray = camera:ScreenPointToRay(size.X / 2, size.Y / 2)
say("ray", ray.Origin, ray.Direction)
rivet_aim_taps[action] = { rivet_aim_through(ray), os.clock() }
local fired = { pcall(function()
	action.Tap:Fire(true)
	action.Tap:Fire(false)
end) }
say("Fire", fired[1], fired[2])
task.wait(0.5)
say("pressed", #got)
for _, w in got do
	say("aim", w.at, w.part and w.part.Name)
end

-- Through the middle of the screen, as a gamepad aims.
local now = rivet_aim_now()
say("now", now.at, now.part and now.part.Name)

-- At the sky: the ray's end, 1,000 studs out, and no part.
camera.CFrame = CFrame.lookAt(Vector3.new(0, 20, 40), Vector3.new(0, 1000, 40))
local sky = rivet_aim_through(camera:ViewportPointToRay(size.X / 2, size.Y / 2))
say("sky", sky.at, sky.part, (sky.at - camera.CFrame.Position).Magnitude)

task.wait(0.2)
say("dot", rivet_aim_dotted)
wall:Destroy()
context:Destroy()
print(table.concat(said, "\n"))
return table.concat(said, "\n")
'''

path = "/tmp/aim-probe.luau"
with open(path, "w") as f:
    f.write(HEAD + aim + PROBE)
sys.exit(subprocess.run([sys.executable, os.path.join(ROOT, "tools/roblox-run.py"), path]).returncode)
