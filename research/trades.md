# A trade between two saves: every library in the collection for pain 65

Read on 2026-12-15, beside what Rivet has: `Garden.trade(a, b, |x, y| { ... })` ([language.md](../language.md), [decision](../decisions/2026-12-15-0543-a-trade-changes-two-saves-together.md)). Pain 65: "A trade changes two saves that can't be written together" ([plan.md](../plan.md), rank 44 in [pains/ranking.md](pains/ranking.md), 9th in games). The census sorted no project under it: it came from bug fixes alone ([pains/new-pains.md](pains/new-pains.md)). So every data store library the census sorted under pains 21 to 23 ([saving.md](saving.md)) was read again for it, with every trade in the collection's code.

The answer first:

- **Roblox writes one key at a time.** Its guide says "Keep data that must change atomically in the same key" ([best-practices.md](https://github.com/Roblox/creator-docs/blob/922ac3d/content/en-us/cloud-services/data-stores/best-practices.md), creator-docs 922ac3d, 2026-12-15). Each player's save is a key of its own, so a trade is two writes, and a server that stops between them keeps half.
- **Eight libraries decide a trade in one place, and each kept it whole wherever the server stopped:** Lyra, silo, skilift, Mailroom, KeepBlox, Ledger, dataforge and Scribe. The sword for 100 coins was in both saves or in neither, at all 93 stops. Two of them show what the stopped server left, for a while, to a server that loads the players at once: skilift the old data or half until its next save (within 30 s), Ledger half until it finishes the stopped trade (within 120 s), while the seller's other changes wait (its docs).
- **Without one, a trade is two saves, and all 19 other ways left half of it at a stop.** The seller's save lands first, so the sword is gone and the coins are doubled. It lasts until the buyer's save: 30 s here, the time between the two players leaving. In a game it lasts up to the library's autosave, 30 s to 5 minutes ([saving.md](saving.md)); with DataStore2, as Zombie Strike uses it, and keyForm, whose autosave never runs, until the buyer leaves.
- **Rivet's `Hoard.trade` is whole at all 9 stops since PR 219.** Before it, this bench found that a bool field that became `false` or was `false` was never written down as changed, so a stop after the seller's save lost the sword (2 of 9 stops). PR 219 fixed it the same day.
- **What it costs.** Before the answer, the eight write 3 to 7 times (Lyra 4, Ledger 3, dataforge 3, silo 7) and take 0.2 to 0.9 s on the stand-in; Rivet writes 4 times in 0.3 s; two saves by hand write twice.
- **The collection:** 857 lines that name a trade in 4 of the 25 games, and not one call of a library's trade there. Zombie Strike sets both inventories through DataStore2, one after the other; Vesteria and Astral Hatchery change both in memory, and each save is written on its own. None of the 37 sampled bug fixes is a half trade saved: they are trade screens, flags that keep an inventory still during a trade, and 9 of the libraries' own transaction bugs.
- **Found on the way:** skilift's docs register a transaction's action with the arguments the wrong way round, which leaves it unregistered; quicksave gives every new player the one default table, so the first new player's changes show in the next.
- **Rivet takes no new ask.** The one this bench found, a bool field put back after a stopped trade, is PR 219. A trade with a player on another server, or offline (Ledger's, silo's), waits for pain 52.

How it was measured. The counts come from [scripts/trades.py](scripts/trades.py), run over the collection's clones (output in `research/out/trades.tsv`); it reads code that is not a test, a fixture, a type file or a package folder, with comments taken out. The bug fixes are the 37 that [pains/fixes.py](pains/fixes.py) sampled for pain 65 ([pains/out/fix-samples.json](pains/out/fix-samples.json)), each read. The libraries ran in [bench/trades.luau](bench/trades.luau), built by [bench/trades.sh](bench/trades.sh) ([bench/trades.out](bench/trades.out)), with Luau 0.750 on the stand-in data store ([bench/stand-in-data.luau](bench/stand-in-data.luau)), off Roblox only, since a run must not write the owner's data stores. Ana has a sword and no coins; Ben has 100 coins. The game trades the sword for the coins, Ana leaves 30 s later and Ben 30 s after her. Then the same run is stopped after its first write, its second, and so on to its last: every request after that never answers, as when a server stops. A new server, 31 minutes later so every library's lock has lapsed, loads both players and reads them at once and every 30 s for 35 minutes. Rivet's version is [bench/trades.rivet](bench/trades.rivet), built at -O1 as a game is. Seconds are the stand-in's, where each request takes 0.1 s: they count requests made one after another, not Roblox's speed.

## What the collection does

| What | Lines | Projects | In the 25 games | Most |
|---|---|---|---|---|
| A line that names a trade (`trade`, `trading`, `TradeHandler`, `tradeState`) | 1,301 | 18 | 857 in 4 | Vesteria 298, Imperium 288, Zombie Strike 232, Ledger 132 |
| Files with such a line | 176 | 18 | 58 in 4 | Ledger 72, Zombie Strike 19, Imperium 19, Vesteria 16 |
| Of those, files that also write a save | 18 | 6 | 11 in 3 | Zombie Strike 8, KeepBlox 5, Vesteria 2 |
| Of those, files that keep a player still during a trade (`processing = true`, a `"Trading"` folder) | 17 | 5 | 13 in 2 | Zombie Strike 8, Imperium 5 |
| Calls of a library's trade across saves (`txAsync`, `runTransaction`, `Ledger.Tx`, `Exchange.Attempt`) | 20 | 8 | 0 | Lyra 6, rbxts-lyra 6, silo 2, Scribe 2 |
| Changes sent to a save loaded elsewhere (ProfileService's global updates, ProfileStore's messages, geode's mail) | 399 | 11 | 126 in 2 | ProfileService 90, Imperium 63, Traitor 63 |

The 126 in games are two copies of ProfileService, in Imperium and Traitor; neither game sends a change through it. Imperium's trades are a board game's, inside a round, and never saved.

Zombie Strike's trade takes both inventories, swaps the items, and sets each through DataStore2 ([TradeHandler.server.lua](https://github.com/Kampfkarren/zombie-strike/blob/9a3497e49a02a15cc2875f96e85469308792ed9a/src/hub/ServerScriptService/TradeHandler.server.lua#L283-L284), MPL-2.0):

```lua
ourStore:Set(ourInventory)
theirStore:Set(theirInventory)
```

DataStore2 writes a save when its player leaves or the server closes, so the two halves are written whenever each player goes. Vesteria changes both players' data in memory, and refuses a trade only while a save is failing ([manager_player.lua](https://github.com/berezaa/vesteria/blob/d99de18cff82fc326fc6778571709a1ead3407d8/src/ServerScriptService/contents/manager_player.lua#L3368-L3374), Apache-2.0):

```lua
local function int__tradeItemsBetweenPlayers(playerFrom, inventoryTransferData_intermediateCollection_playerFrom, gold_playerFrom, playerTo, inventoryTransferData_intermediateCollection_playerTo, gold_playerTo)
	local playerFromData 	= playerDataContainer[playerFrom]
	local playerToData 		= playerDataContainer[playerTo]

	if playerFrom:FindFirstChild("DataSaveFailed") or playerTo:FindFirstChild("DataSaveFailed") then
		return false, "player is experiencing a DataStore outage"
	end
```

Astral Hatchery does the same with a `markDirty` for each player; it has no license, so it is only counted.

The 37 sampled fixes:

- **Keeping an inventory still during a trade (2), Zombie Strike's.** A `processing` flag so an equipment change no longer cancels a trade being written ([32a97dd](https://github.com/Kampfkarren/zombie-strike/commit/32a97dd7231cf13c8735c501bf7f9bcb803e3186)), and a `"Trading"` folder on both players, replacing a `-- TODO: Don't let inventory be modified in any way while trading` ([7201daf](https://github.com/Kampfkarren/zombie-strike/commit/7201daf2eb72e172a4f6f35724f64675ff743bd8)).
- **The libraries' own transactions (9).** Mailroom: "fix transactions duplicating actions" ([b3c2513](https://github.com/Matthew1177/Mailroom/commit/b3c2513960537d8e36c067c0ad98cb1cb7a08bd8)), the transaction when the first patch fails ([7bc6ec8](https://github.com/Matthew1177/Mailroom/commit/7bc6ec807bab3794aff3ede199843f014e93adf7)), and four more. skilift: "fix transactions running multiple times" ([73f17ab](https://github.com/alicesaidhi/skilift/commit/73f17abcce98fe23dfe076f039db0136e05c1d65)), "fix transactions not properly failing" ([e196398](https://github.com/alicesaidhi/skilift/commit/e19639807eb59d89c1a9f7e78f701c157dffb755)) and "fix transactions" ([8324cdd](https://github.com/alicesaidhi/skilift/commit/8324cdddf95501e88b736f649a3162351eb50a04)).
- **Trade screens and offers (22).** Imperium's 17 (timeouts, offers that don't update, validation after a draft), Zombie Strike's other 4 (an accept button, a missing item) and skilift's example, whose offers didn't reach the other player.
- **Not trades (4).** An MCP server's issues, a test runner's files written atomically, Scribe's gift recipients, an XState type.

## What Roblox says

- **One key is atomic; two are not.** Storing a player's data "in a single table lets you update multiple values atomically" ([player-data-purchasing.md](https://github.com/Roblox/creator-docs/blob/922ac3d/content/en-us/cloud-services/data-stores/player-data-purchasing.md), line 22). Writes to several keys "aren't atomic across keys" ([best-practices.md](https://github.com/Roblox/creator-docs/blob/922ac3d/content/en-us/cloud-services/data-stores/best-practices.md), line 69).
- **Trades are where duplication is found.** The same page, on a player loaded by two servers at once, calls it "a common source of item duplication exploits" in games with trading (line 157), and answers with a session lock. A lock keeps one save whole; it does not join two.
- **MemoryStore is named for trading across servers.** Its page lists "cross-server trading and auctioning" as a use of a sorted map ([memory-stores/index.md](https://github.com/Roblox/creator-docs/blob/922ac3d/content/en-us/cloud-services/memory-stores/index.md), line 13): the offers, not the saves.

## The libraries

| Library | A game writes | Both players on this server | Where the trade is decided |
|---|---|---|---|
| [Lyra](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/PlayerStore.luau) | `store:txAsync({ ana, ben }, function(state) ... return true end)` | yes, both loaded | a marker, `false` while pending and removed once committed; each save holds its data from before and the trade's patch, and a reader applies the patch only once the marker is gone ([Transactions.luau](https://github.com/paradoxum-games/lyra/blob/e8927a9daa7c1be24bbafc600e8ed0bf0befe3e5/src/Transactions.luau)) |
| [silo](https://github.com/ablacksock/silo/blob/6d7f94f405799ed0fe178ebb55c12dde9328da22/src/backends/roblox/datastore/journal.luau) | `record:tx({ a, b }, function(x, y) return x, y end)` | no: any keys of one store | a journal with a receipt, the keys leased for 60 s |
| [skilift](https://github.com/alicesaidhi/skilift/blob/d8068c68b6be4b3c6302e12dfc59cfea5a8004c7/src/transaction.luau) | `skilift.transaction(function() ... end)`, with each action registered by name | yes, both sessions | the key `_$SKILIFT_TRANSACTION`/id, set to `"finished"`; each save lists the transactions pending on it, applied at a save once the key is read ([checktransaction.luau](https://github.com/alicesaidhi/skilift/blob/d8068c68b6be4b3c6302e12dfc59cfea5a8004c7/src/checktransaction.luau)) |
| [Mailroom](https://github.com/Matthew1177/Mailroom/blob/a6475344f471d7a19708807973f5c3a29f975a29/src/Mailroom.luau) | `mailroom:runTransaction({ [ana] = { sell }, [ben] = { buy } })` | yes, and the trade is locked inside this server | a transaction record in a data store of its own, failed after 10 s |
| [KeepBlox](https://github.com/XopoIII/KeepBlox/blob/82309e9c1fe6eaa38a95dda2e49dfc8ebfd35dc0/docs/src/content/docs/guides/trades.mdx) | `store:trade(keyA, keyB, function(a, b) ... end)` | yes, both open | a trade record in `<store>__trades`, open then done; each profile's journal points to it |
| [Ledger](https://github.com/XoifaiI/Ledger/blob/133e33bf416aeab0708684cac9140494afb33e41/skills/ledger-roblox/references/docs-bundle.md) | `Ledger.Tx({ store:Leg(ana, sell), store:Leg(ben, buy) })` | no: any keys, players offline too | one key of the trade, which lists the others; the rest finished by the next server to touch them |
| [dataforge](https://github.com/PepeElToro41/dataforge/blob/c3f13f70ba712e3e639e7d271d75cfbb56bd97a4/docs/api/transactions.md) | `dataforge.transaction({ a, b }, function(ctx) ... end)` | yes, both locked | a marker, `"committed"` or `"aborted"`, in a global data store; each save holds a `pending` |
| [Scribe](https://github.com/ericplane/Scribe/blob/e9c81f2383fa7bdfa6dbb1b2c0a747f87f5c5e26/docgen/guides/exchange.md) | `Data.Exchange.Attempt(ana, basketA, ben, basketB)` | yes, both online | escrow: what each gives is held outside the inventory until Scribe settles it |
| [Transaction](https://github.com/Tesmi-Develop/transaction/tree/51ca890223ec8eef5dfbcbb36ce62381bd6f4905) (@rbxts/transact 1.0.4) | entities with `Transact` and `Rollback`, run in order | yes | nowhere saved: a failure rolls back the entities already run, in memory |
| ProfileStore, ProfileService, ProfileStore2, Lapis two ways, DocumentService two ways, keyForm, Suphi's DataStore, geode, DataStore2, quicksave, rbx-persist | both players' data changed, each saved on its own | — | nowhere |
| DataStore (Praxis), EliteDataStoreService, spaceship, HeatUp (into MemoryStore, copied to the data store every 7 to 10 s), two `UpdateAsync`s by hand | both saved in the trade, one after the other | — | nowhere |

rbxts-lyra's `Transactions.luau` is Lyra's, line for line, so it was read and not run again. geode and the ProfileStore family send a change to a save loaded elsewhere (mail, messages, global updates): a gift, one save at a time.

## What each did when the server stopped

Each row is one library through the same trade. "Stops" is every write of the run, the trade's and the two leaves'. "Whole" and "neither" count the stops where the new server ends with the trade in both saves, or in neither; "half" where it ends with one. "At load" is what the new server read before 30 s had passed, when it differs.

| Library | Writes before the answer | Requests | Seconds | Stops | Whole | Neither | Half | Half saved for | At load |
|---|---|---|---|---|---|---|---|---|---|
| Lyra | 4 | 4 | 0.3 | 7 | 4 | 3 | 0 | | |
| silo | 7 | 9 | 0.9 | 7 | 4 | 3 | 0 | | |
| skilift | 3 | 3 | 0.2 | 5 | 3 | 2 | 0 | | 2 stops read as before the trade, one of them half, until skilift's next save |
| Mailroom | 3 | 3 | 0.2 | 3 | 1 | 2 | 0 | | |
| KeepBlox | 6 | 6 | 0.6 | 52 | 49 | 3 | 0 | | |
| Ledger | 3 | 5 | 0.5 | 3 | 2 | 1 | 0 | | 1 stop read half ("sword copied, coins lost") until Ledger finished it, within 120 s |
| dataforge | 3 | 3 | 0.3 | 9 | 7 | 2 | 0 | | |
| Scribe | 5 | 5 | 0.5 | 7 | 5 | 2 | 0 | | |
| **Rivet: `Hoard.trade`** | 4 | 5 | 0.3 | 9 | 6 | 3 | 0 | | |
| Transaction (Tesmi) | 2 | 2 | 0.2 | 2 | 1 | 0 | 1 | 0.1 s | |
| two `UpdateAsync`s by hand | 2 | 2 | 0.2 | 2 | 1 | 0 | 1 | 0.1 s | |
| DataStore (Praxis) | 2 | 2 | 0.2 | 4 | 3 | 0 | 1 | 0.1 s | |
| EliteDataStoreService | 2 | 2 | 0.2 | 4 | 3 | 0 | 1 | 0.1 s | |
| spaceship | 2 | 2 | 0.2 | 2 | 1 | 0 | 1 | 0.1 s | |
| HeatUp | 4 | 12 | 1.2 | 48 | 45 | 1 | 2 | 0.4 s | |
| rbx-persist | 0 | 0 | 0 | 4 | 3 | 0 | 1 ("sword copied, coins lost") | 5.5 s | |
| Suphi's DataStore | 0 | 0 | 0 | 8 | 7 | 0 | 1 | 0.0 s: both autosaves at 24.8 s | |
| geode | 0 | 0 | 0 | 5 | 3 | 0 | 2 | 24.6 s | |
| ProfileStore, ProfileStore2, Lapis, Lapis (sasial-dev), DocumentService, DocumentService (christopher-buss), keyForm, quicksave | 0 | 0 | 0 | 2 | 1 | 0 | 1 | 30 s, Ana's leave to Ben's | |
| ProfileService | 0 | 0 | 0 | 4 | 2 | 0 | 2 | 30 s | |
| DataStore2 (osyrisrblx) | 0 | 0 | 0 | 4 | 1 | 1 | 2 | 30 s | |

Every half but one is "sword lost, coins copied": Ana's save, the seller's, landed first. rbx-persist wrote Ben's first. Every library's game saw the trade whole as soon as it answered. Ledger's does only when each session is flushed before the trade and refreshed after, as its trading page writes it; without that, the sessions still showed the old data 30 s on.

A library with no trade answers at once, with nothing written, and saves later; one that saves in the trade writes twice. The eight that decide a trade write one to five times more before answering: a marker or record, then each save, and some a second time to clean up. A trade comes once a minute at most per player, so this is not the cost that matters.

## Rivet

The bench's game ([bench/trades.rivet](bench/trades.rivet)):

```rivet
saved struct Hoard {
    sword: bool = false
    coins: int = 0
}

pub fn trade(seller: Player, buyer: Player, price: int) -> bool {
    await Hoard.trade(seller, buyer, |from, to| {
        if not from.sword or to.coins < price {
            return
        }

        from.sword = false
        to.sword = true
        from.coins += price
        to.coins -= price
    })
}
```

Before PR 219, stopped after its second write, `RivetTrades` held the trade as `"pending"`, and Ana's save was:

```json
{"sword": false, "coins": 100, "rivet_trade": {"id": "…", "before": {"coins": 0}, "cleared": []}}
```

`before` had her coins and not her sword. A new server put back what `before` held, so Ana ended with no sword and no coins: the sword was lost. Stopped after the third write, Ben's save was put back the same way, and he kept the sword and got his 100 coins back.

The cause was in the runtime ([compiler/src/runtime.rs](../compiler/src/runtime.rs), `encoded` and `changes`): `false` marked a field no save can hold, and a field whose old or new value was `false` was skipped as one, so a bool's own `false` was taken for that mark. `tests/cases/trades` traded ints and an optional string, so it never met it. PR 219 marks such a field with a value of its own and moves a sword in `tests/cases/trades` too. Run again on main after it, the bench ends in neither after writes 1 to 3 and in both from write 4 on.

## What Rivet took

**A bool field put back after a stopped trade, PR 219.** The runtime marks a field it can't hold with a value of its own, and `tests/cases/trades` moves a bool, checked by each `crash(after_writes: n)` case. The game's code doesn't change:

```rivet
await Hoard.trade(seller, buyer, |from, to| {
    from.sword = false
    to.sword = true
})
```

Before, a stop after the seller's save lost the sword. After, the sword is in one save, Ana's or Ben's, at every stop.

## What waits, and what stays out

- **A trade with a player who is on another server, or offline.** Ledger trades any keys, and silo any keys of one store, so a market listing can sell while the seller is away. Rivet's trade takes two players on this server. That is servers sharing state, pain 52.
- **Showing a trade at load before it is settled.** skilift's and Ledger's players can see what a stopped trade left for up to 30 s and 120 s. Rivet's loader settles a pending trade before the save is used, marking it "undone", so what a player sees at load is what stays: the bench's "at load" column is empty for it.
- **Escrow** (Scribe) holds what each gives outside the inventory while it settles. Rivet's trade runs its function once neither save is in another trade, and the function can't wait, so nothing else changes the two saves while it runs.

## Reliability

Read from each repository's history on 2026-12-15 by [scripts/reliability.py](scripts/reliability.py). The libraries with no trade are in [saving.md](saving.md#reliability).

| Library | Lines | Tests | License | Last commit | Commits, last year | Authors | Bug fixes | CI runs tests | Notice | npm a month |
|---|---|---|---|---|---|---|---|---|---|---|
| [Lyra](https://github.com/paradoxum-games/lyra) | 1,506 | 0 | MIT | 2026-03-25 | 5 | 8 | 0 of 541 | no | | |
| [rbxts-lyra](https://github.com/6ixfalls/rbxts-lyra) | 3,817 | 5,694 | MIT | 2026-05-11 | 9 | 10 | 108 of 563 | no | not maintained | 894 |
| [silo](https://github.com/ablacksock/silo) | 3,289 | 1,097 | MIT | 2026-11-30 | 33 | 2 | 1 of 33 | yes | | |
| [skilift](https://github.com/alicesaidhi/skilift) | 2,944 | 1,087 | MIT | 2026-03-02 | 3 | 5 | 21 of 118 | yes | no longer maintained | |
| [Mailroom](https://github.com/Matthew1177/Mailroom) | 828 | 0 | MPL-2.0 | 2024-12-17 | 0 | 1 | 10 of 36 | none | | |
| [KeepBlox](https://github.com/XopoIII/KeepBlox) | 8,497 | 21,899 | MIT | 2026-12-14 | 209 | 3 | 6 of 143 | yes | | |
| [Ledger](https://github.com/XoifaiI/Ledger) | 41,351 | 112 | MIT | 2026-11-10 | 155 | 1 | 14 of 150 | none | | |
| [dataforge](https://github.com/PepeElToro41/dataforge) | 2,968 | 4,853 | MIT | 2026-10-25 | 20 | 3 | 4 of 19 | no | | |
| [Scribe](https://github.com/ericplane/Scribe) | 34,424 | 82,322 | MIT | 2026-12-05 | 116 | 6 | 9 of 91 | yes | | |
| [Transaction](https://github.com/Tesmi-Develop/transaction) | 154 | 1,790 | MIT | 2024-06-17 | 0 | 2 | 0 of 8 | none | | 97 |

Ledger checks its trade in TLA+ ([spec/protocols/transaction/](https://github.com/XoifaiI/Ledger/tree/133e33bf416aeab0708684cac9140494afb33e41/spec/protocols/transaction), 10 files); those specs were not run here. silo's README says it "was built with substantial AI assistance".

Two findings outside trades, each at the commit read:

- **skilift's docs register an action the wrong way round.** [transactions.md](https://github.com/alicesaidhi/skilift/blob/d8068c68b6be4b3c6302e12dfc59cfea5a8004c7/docs/resources/advanced-concepts/transactions.md) writes `store:transaction(give_money, "give_money")`; the code takes the name first, `store:transaction(name, action)` ([actions.luau](https://github.com/alicesaidhi/skilift/blob/d8068c68b6be4b3c6302e12dfc59cfea5a8004c7/src/actions.luau#L31)). Written as the docs say, the trade fails with skilift's "Unregistered function … cannot be used inside a transaction".
- **quicksave hands every new document the one default table.** `DocumentData:read` uses the collection's `defaultData` as it is, and `Document:set` changes it in place ([DocumentData.lua](https://github.com/OverHash/Roblox-TS-Libraries/blob/8a3ce46001a2f7e1b0390749b5bdd15f509a9d57/quicksave/src/Quicksave/DocumentData.lua#L34)), so two new players share one table. The bench gives each its own copy first.

## So

A trade is two keys, and Roblox writes one at a time. Eight libraries in the collection put the decision in one place and every stop of our bench left the trade whole with them; everything else, by hand included, leaves half for as long as the two saves are apart, which in a game can be minutes. No game in the collection uses those eight: each writes the two saves on its own, and its fixes are about the trade screen. Rivet's `Garden.trade` is that design, a pending mark and each save with what it changed, and since PR 219 it is whole at every stop, bool fields too.
