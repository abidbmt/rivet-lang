# Large game: Vesteria

Vesteria, the RPG, ported from its released code (Apache-2.0), slice by slice. In the first slice a hero fights Shrooms and Chickens south of Mushtown, levels up, raises their stats, picks up loot, wears it and keeps it. In the second they run on their stamina, cast Regeneration and Ground Slam, and trade at Mushtown's shop. In the third they form parties and trade with each other. In the fourth they chop, mine, craft and fish. In the fifth they read scrolls on their gear. In the sixth they break the day's chests, name their gear and shout to every server. Every rule is the original's: levels, stats, a blow's damage, the monsters' minds, rewards and loot.

## beside: A monster's mind
rivet: foes.rivet "pub enum Mood"

Each state says where it may go, and a move it doesn't name is an error. The original names its states by string, in a table of tables, and orders them with a number that only allows or delays a move; a typo in a state's name makes a monster stand still:

```luau
return {
	default = "idling",
	states = {
		["sleeping"] = {
			transitionLevel = 1;
			step = function(monster, canSwitchState)
				if monster.closestEntity then
					return "idling"
				end
			end;
		};
		["idling"] = {
			lockTimeForLowerTransition = 3;
			transitionLevel = 2;
			step = function(monster, canSwitchState)
				if monster.targetEntity then
					return "following"
				end
			end;
		};
		["micro-sleeping"] = {
			transitionLevel = 8;
			lockTimeForLowerTransition = 0.2;
			step = function(monster, canSwitchState)
				return "attack-ready"
			end;
		};
	};
}
```

## beside: What a hero keeps
rivet: hero.rivet "pub saved struct Hero"

One struct, saved with a session lock, so two servers never hold the same hero. The original keeps a table of defaults and writes versions of each save with no lock, which let players copy items for six years:

```luau
local function getDefaultPlayerData()
	return {
		gold = 10;
		level = 1;
		exp = 0;
		inventory = {};
		equipment = {};
		statistics = {str = 0; int = 0; dex = 0; vit = 0; pointsUnassigned = 0};
	}
end

local function saveVersion(player, data)
	local version = os.time()
	dataStore:SetAsync(player.UserId .. "/" .. version, data)
	orderedStore:SetAsync(player.UserId, version)
end
```

## beside: A trade between two heroes
rivet: trade.rivet "fn finish"

Both saves change together, or neither does, wherever the server stops. The original changes both players' data in memory and writes each save on its own later, so a server that stops between the two writes copies items or loses them:

```luau
-- remove items from playerFrom
revokePlayerItemsByInventoryTransferDataCollection(playerFrom, inventoryTransferData_intermediateCollection_playerFrom)

-- remove items from playerTo
revokePlayerItemsByInventoryTransferDataCollection(playerTo, inventoryTransferData_intermediateCollection_playerTo)

-- grant items to playerFrom
grantPlayerItemsByInventoryTranferData_intermediateCollection(playerFrom, inventoryTransferData_intermediateCollection_playerTo)

-- grant items to playerTo
grantPlayerItemsByInventoryTranferData_intermediateCollection(playerTo, inventoryTransferData_intermediateCollection_playerFrom)

local source = "player:trade"

playerFromData.nonSerializeData.incrementPlayerData("gold", -gold_playerFrom, source)
playerFromData.nonSerializeData.incrementPlayerData("gold", gold_playerTo * 0.7, source)

playerToData.nonSerializeData.incrementPlayerData("gold", -gold_playerTo, source)
playerToData.nonSerializeData.incrementPlayerData("gold", gold_playerFrom * 0.7, source)
```

## slip: A potion that doesn't exist
foes.rivet: `Drop(item: .RedPotion, chance: 1 / 12)` → `Drop(item: .RedPoton, chance: 1 / 12)`

The original names a drop by its file's name, `{itemName = "health potion"}`, and finds the file as the monster dies: a misspelt name drops nothing, with no error.

## slip: Gold with a fraction
loot.rivet: `        hero.gold += gold` → `        hero.gold += loot.count * greed`

In Luau a purse holds whatever number it is given: greed of 1.25 leaves 16.25 gold in a save.

## slip: A scroll that failed
scrolls.rivet: `        piece.failed += 1` → `        piece.scrolls.push(-1)`

The original marks a failed scroll by adding `{id = scroll.id, state = -1}` to the piece's list, and every reader of the list must know a state below 0 means nothing took. Its stats add nothing for one only because `enchantments[-1]` happens to be `nil`.
