# Large game: Foundry

A dead foundry at night, in VR. Up to eight players hold the floor against waves of scrap automatons, with a sword, an axe, a mace, a pistol and a rifle taken from the rack. Grip to take a weapon, let go at the hip to holster it, drop a magazine and push a fresh one in by hand, pull the slide, swing hard, block a blow with a blade, and knock a gunner's bolt back at it. Without a headset it is the same game: the right hand is where the player aims, E grabs and puts away, and a click fires.

## beside: Heads and hands
rivet: body.rivet "pub input struct Body"

Each hand is a field of the input struct, with how far it may be from the head. The server reads `Body.of(player).right`: checked, pulled back to its reach, and sent before each press, so a trigger fires from where the hand was. Without a headset Rivet puts the hands where the player aims. By hand, each game sends its own CFrames, and the server takes what comes:

```luau
-- client
RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera
	local head = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local right = VRService:GetUserCFrame(Enum.UserCFrame.RightHand)
	local scale = camera.HeadScale
	Hands:FireServer(
		camera.CFrame * (head.Rotation + head.Position * scale),
		camera.CFrame * (right.Rotation + right.Position * scale)
	)
end)

-- server
local poses = {}
Hands.OnServerEvent:Connect(function(player, head, right)
	if typeof(head) ~= "CFrame" or typeof(right) ~= "CFrame" then
		return
	end
	poses[player] = { head = head, right = right }
end)
```

## beside: A blow hurts by its speed
rivet: rules.rivet "pub fn blow"

How hard a blow lands is how fast the edge moved, worked out on the server from where the hand was each step, so a slow touch does nothing and a stab does more.

```luau
local SLOW_SWING = 9

local function blow(kind, speed, stab)
	local per, most = SWING[kind][1], SWING[kind][2]
	if speed < SLOW_SWING then
		return 0
	end
	local done = (speed - SLOW_SWING) * per * (if stab then 1.5 else 1)
	return math.min(done, most)
end
```

## slip: A head with no reach
body.rivet: `    @reach(3)` → `    @limit(per_second: 30)`

In Luau the server takes any head a client sends, across the map. Rivet asks how far it may be.

## slip: A hand read on the server as a client reads it
body.rivet: `    let from = Body.of(player).head.Position` → `    let from = Body.head.GetState().Position`

`GetState` is a client's own head; the server has every player's, by `Body.of(player)`.
