# 10. Instances

From here on the samples are game code: they make things in the world, so they run in Studio or with `rivet test`, not with `rivet run`.

## Making an Instance

A class's name makes one, with its properties named:

```rivet
let coin = Part(
    Name: "Coin",
    Shape: .Cylinder,
    Size: Vector3(1, 4, 4),
    Color: Color3.fromRGB(255, 200, 40),
    Material: .Neon,
    Anchored: true,
    Position: Vector3(0, 3, 0),
    Parent: workspace,
)
```

```luau,beside
local coin = Instance.new("Part")
coin.Name = "Coin"
coin.Shape = Enum.PartType.Cylinder
coin.Size = Vector3.new(1, 4, 4)
coin.Color = Color3.fromRGB(255, 200, 40)
coin.Material = Enum.Material.Neon
coin.Anchored = true
coin.Position = Vector3.new(0, 3, 0)
coin.Parent = workspace -- last, by hand, so nobody sees it half made
```

Properties are set in the order written, with `Parent` always last, so the part is whole before anyone sees it. Each name and value is checked against Roblox's API: a property the class doesn't have, a value of the wrong type, or an enum item with a typo is a compile error.

```rivet,fails
let coin = Part(
    Name: "Coin",
    Material: .Neom,
    Parent: workspace,
)
```

```text
main.rivet:3:16: error[no-member]: `Enum.Material` has no `Neom`
  3 |     Material: .Neom,
    |                ^^^^
   help: did you mean `Neon`?
```

A part falls unless you say `Anchored: true`. What else Roblox lets go wrong without a word is in [What Roblox doesn't tell you](../guides/traps.md).

`.Neon` is short for `Enum.Material.Neon` wherever the type is known, as with Rivet's own enums. `Vector3(0, 3, 0)` is `Vector3.new`; every data type is made the same way.

## Children in a block

An Instance's children go in a block after it, and the whole tree goes into its parent at once, after its children:

```rivet
Model(Name: "Tree", Parent: workspace) {
    Part(
        Name: "Trunk",
        Size: Vector3(2, 10, 2),
        Position: Vector3(20, 5, 0),
        Anchored: true,
    )

    Part(
        Name: "Leaves",
        Shape: .Ball,
        Size: Vector3(8, 8, 8),
        Position: Vector3(20, 12, 0),
        Color: Color3.fromRGB(60, 150, 70),
        Anchored: true,
    )
}
```

```luau,beside
local tree = Instance.new("Model")
tree.Name = "Tree"

local trunk = Instance.new("Part")
trunk.Name = "Trunk"
trunk.Size = Vector3.new(2, 10, 2)
trunk.Position = Vector3.new(20, 5, 0)
trunk.Anchored = true
trunk.Parent = tree

local leaves = Instance.new("Part")
leaves.Name = "Leaves"
leaves.Shape = Enum.PartType.Ball
leaves.Size = Vector3.new(8, 8, 8)
leaves.Position = Vector3.new(20, 12, 0)
leaves.Color = Color3.fromRGB(60, 150, 70)
leaves.Anchored = true
leaves.Parent = tree

tree.Parent = workspace
```

A `let` in the block names a child, and the name is seen after the block too, so the parts a game keeps are named where they are made. A line in the block can set the Instance's own properties before it goes in:

```rivet
let door = Model(Name: "Door", Parent: workspace) {
    let panel = Part(
        Name: "Panel",
        Size: Vector3(4, 7, 0.5),
        Position: Vector3(0, 3.5, 10),
        Anchored: true,
    )

    door.PrimaryPart = panel
}

panel.Transparency = 0.5
```

```luau,beside
local door = Instance.new("Model")
door.Name = "Door"

local panel = Instance.new("Part")
panel.Name = "Panel"
panel.Size = Vector3.new(4, 7, 0.5)
panel.Position = Vector3.new(0, 3.5, 10)
panel.Anchored = true
panel.Parent = door

door.PrimaryPart = panel
door.Parent = workspace

panel.Transparency = 0.5
```

A function that gives an Instance can be called in the block too. [Screens](../guides/screens.md) are built this way.

## Properties, methods and services

Read and set properties with `.`. Methods are called with `.` too, never `:`, so there is no call that forgets `self`:

```rivet
coin.Position += Vector3(0, 2, 0)
coin.Transparency = 0.2

for child in workspace.GetChildren() {
    print(child.Name)
}
```

```luau,beside
coin.Position += Vector3.new(0, 2, 0)
coin.Transparency = 0.2

for _, child in workspace:GetChildren() do
	print(child.Name)
end
```

Services are names: `Players`, `RunService`, `ReplicatedStorage`, and the rest. Rivet fetches each once, at the top of the Luau it writes. `workspace` is the Workspace.

A method with several forms in Roblox's docs takes the one its values fit: `BrickColor.new("Really red")`, or `Random.new(7).NextNumber()`.

## What may be nil

A Roblox property or method that gives an Instance may give `nil`, unless Roblox's docs say it never does. So `FindFirstChild` gives `Instance?`, and you handle the `nil` as in [chapter 7](07-nil.md):

```rivet
fn paint_tree(color: Color3) {
    let tree = workspace.FindFirstChild("Tree") as? Model ?? return
    let leaves = tree.FindFirstChild("Leaves") as? BasePart ?? return
    leaves.Color = color
}
```

```luau,beside
local function paintTree(color: Color3)
	local tree = workspace:FindFirstChild("Tree")
	local leaves = tree and tree:FindFirstChild("Leaves")

	if leaves == nil or not leaves:IsA("BasePart") then
		return
	end

	leaves.Color = color
end
```

`x.Clone()` gives the same class as `x`, as an optional:

```rivet
if let spare = coin.Clone() {
    spare.Position = Vector3(5, 3, 0)
    spare.Parent = workspace
}
```

```luau,beside
local spare = coin:Clone()
spare.Position = Vector3.new(5, 3, 0)
spare.Parent = workspace
```

## Roblox's own children are typed

`player.Character` is a `Character?`: what Roblox puts in every character, a `Humanoid`, a `HumanoidRootPart` and a `Head?`. So no `FindFirstChild` is needed to reach them:

```rivet
fn speed_of(player: Player) -> number {
    player.Character?.Humanoid.WalkSpeed ?? 16
}

fn heal(player: Player, amount: number) {
    let humanoid = player.Character?.Humanoid ?? return
    humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
}
```

```luau,beside
local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function speedOf(player: Player): number
	local humanoid = humanoidOf(player)
	return if humanoid then humanoid.WalkSpeed else 16
end

local function heal(player: Player, amount: number)
	local humanoid = humanoidOf(player)

	if humanoid == nil then
		return
	end

	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
end
```

`player.Character` is `nil` while the player has no character, and also when one of those parts is missing, so code that has a `Character` has all of it.

## Types for your own models

`type` names what a model of yours holds, child by child:

```rivet
type Chest = Model {
    Lid: BasePart {
        Hinge: HingeConstraint
    }

    Open: Animation

    Glow: PointLight?
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    chest.Lid.Hinge.TargetAngle = 90

    if let glow = chest.Glow {
        glow.Enabled = true
    }
}
```

```luau,beside
workspace.ChildAdded:Connect(function(chest)
	if not chest:IsA("Model") then
		return
	end

	local lid = chest:FindFirstChild("Lid")
	local hinge = lid and lid:FindFirstChild("Hinge")
	local open = chest:FindFirstChild("Open")

	if not (lid and lid:IsA("BasePart") and hinge and hinge:IsA("HingeConstraint")) then
		return
	end

	if not (open and open:IsA("Animation")) then
		return
	end

	hinge.TargetAngle = 90
	local glow = chest:FindFirstChild("Glow")

	if glow and glow:IsA("PointLight") then
		glow.Enabled = true
	end
end)
```

`child as? Chest` checks the class and every child not marked `?`, down the tree, once. After it, `chest.Lid.Hinge` is there, with its type, and a misspelt child is a compile error. A child marked `?` reads `nil` when it is missing, so it is set inside an `if let`.

Where a model without its children is a mistake rather than one to skip, `(child as? Chest)!` stops at its line and names what it missed, down the tree: ``main.rivet:12: `child as? Chest` is nil: `Chest.Lid.Hinge` is a Motor6D, not a HingeConstraint (Workspace.Chest.Lid.Hinge)``, or ``... `Chest.Open` is missing from Workspace.Chest``.

```rivet,fails
type Chest = Model {
    Lid: BasePart
}

on workspace.ChildAdded |child| {
    let chest = child as? Chest ?? return
    chest.Lit.Transparency = 1
}
```

```text
main.rivet:7:11: error[no-member]: `Chest` has no child `Lit`, and Model has no `Lit`
  7 |     chest.Lit.Transparency = 1
    |           ^^^
   help: did you mean `Lid`?
```

`on workspace.ChildAdded |child|` runs its block for each new child of the Workspace. The [next chapter](11-events.md) is about events.

Next: [events and waiting](11-events.md).
