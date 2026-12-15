2026-12-15  Roblox's ids are kinds built into Rivet, and an id takes no plain int
  before:  let VIP = 931408

           MarketplaceService.PromptProductPurchase(player, VIP)    -- a pass's id, and no word
           TeleportService.TeleportAsync(game.GameId, [player])      -- a universe's, and no word
  after:   let VIP: GamePassId = 931408

           MarketplaceService.PromptProductPurchase(player, VIP)
           -- error[kinds]: expected ProductId, and this is GamePassId: one would pass for the other
           --   help: GamePassId and ProductId are Roblox's ids of two kinds of thing, and one never
           --         stands for the other
           TeleportService.TeleportAsync(game.GameId, [player])     -- error[kinds]: ... UniverseId
           MarketplaceService.PromptGamePassPurchase(player, VIP)   -- checks
  why:     A product's id given for a pass's, or a universe's for a place's, is an int either way,
           and Roblox's prompt then never opens or the teleport fails with no word in the code.
           `PlaceId`, `UniverseId`, `UserId`, `ProductId`, `GamePassId`, `BadgeId`, `GroupId` and
           `AssetId` are types of their own built in (types.rs, BUILT_IN_KINDS), made of ints, and
           tools/roblox-api.py types every member of the 0.751 API by the name Roblox gives it
           (`placeId`, `templatePlaceID`, `receiverUserId`, `userIds`), with `game.GameId` a
           `UniverseId` by its docs and `GetProductInfoAsync`'s id left plain, since `infoType` says
           which it is. Badge, group and asset ids are in because the large games use them
           (Miner's Haven: 55 `AwardBadge`, 9 `IsInGroup`, 21 `PlayerOwnsAsset`); a bundle's is not,
           as nothing uses one. An id takes no plain int, as `Coins` takes none: the bug is an id
           kept in a name and handed to the wrong call, and only then does the call ask what it
           is; the fix is the kind where it is written, `let VIP: GamePassId = 931408`. A plain
           number does fit Rivet's own angles (`Radians`, the angles thread), since Luau's math is
           radians already; one table holds both, with a column for it. A game's own kind may be
           made of an id, `type Vip: GamePassId`. Where Roblox takes a `User`, `player.User` or
           `User.fromId(id)`, as before; Roblox 0.751 takes a number there too (asked of a
           server), but a `UserId` fitting a `User` would be a rule for Roblox's calls alone.
           Every example, port and starter builds to the same Luau byte for byte; the lobby
           starter's two ids gain `: PlaceId`, and simple-game's port marks the id it parses from
           a board's key `as UserId`. `rivet convert` writes `x as PlaceId` where a plain number
           meets an id. tests/cases/roblox-ids and roblox-ids-errors.
  undo:    easy: the rows in types.rs and ID_WORDS in tools/roblox-api.py, then api.txt again
