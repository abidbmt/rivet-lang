# Game 11: Quarry

An open quarry in the afternoon sun. Strike rocks for ore, sell it at a cart, buy better picks, and pay together to open the gates to deeper zones. Rocks, gates and carts are tagged parts whose attributes are typed fields.

## beside: A tagged part's attributes, typed
rivet: quarry.rivet "pub fn paint(rock: Rock)"

`tag struct Rock: BasePart` names the tag and its attributes: `rock.ore` reads an `Ore`, `rock.hits` an `int`, and a part tagged by hand in Studio with an attribute missing or of the wrong type gets the default. By hand, each attribute is a string name and a value of any type.

```luau
local ORES = { Stone = true, Copper = true, Iron = true, Silver = true, Gold = true, Crystal = true }

local function paint(rock: BasePart)
	local ore = rock:GetAttribute("ore")

	if type(ore) ~= "string" or not ORES[ore] then
		ore = "Stone"
	end

	local hits = rock:GetAttribute("hits")

	if type(hits) ~= "number" then
		hits = 3
	end

	rock.Color = oreColor(ore)
	rock.Material = if ore == "Crystal" then Enum.Material.Neon elseif ore == "Stone" then Enum.Material.Slate else Enum.Material.Pebble
	rock.Transparency = if hits > 0 then 0 else 0.8
	rock.CanCollide = hits > 0
end
```

## beside: A rock that grows back, unless it is gone
rivet: quarry.rivet "pub fn regrow(rock: Rock)"

`until rock` cancels the timer if the rock is destroyed first. By hand, the timer runs on and writes to a part that is gone.

```luau
local function regrow(rock: BasePart)
	paint(rock)

	task.delay(REGROW, function()
		if rock.Parent == nil or not rock:HasTag("Rock") then
			return
		end

		local zone = rock:GetAttribute("zone")
		local ore = grow(if type(zone) == "number" then zone else 1, math.random())
		rock:SetAttribute("ore", ore)
		rock:SetAttribute("hits", toughness(ore))
		paint(rock)
	end)
end
```

## slip: A typo in an attribute
quarry.rivet: `    rock.Transparency = if rock.hits > 0 { 0 } else { 0.8 }` → `    rock.Transparency = if rock.hit > 0 { 0 } else { 0.8 }`

In Luau, `GetAttribute("hit")` is `nil`, and `nil > 0` stops every rock's painting.

## slip: An ore written as a string
quarry.rivet: `Rock.add(part, ore: ore, hits: ore.toughness(), zone: zone, behind: behind)` → `Rock.add(part, ore: "Iorn", hits: ore.toughness(), zone: zone, behind: behind)`

In Luau, the attribute holds "Iorn", and the rock is painted and priced as something no one checks.

## slip: A gate that may not be there
quarry.rivet: `    let gate = rock.behind ?? return nil` → `    let gate = rock.behind`

In Luau, a rock in the open quarry has no gate, and `gate.paid` stops the strike.
