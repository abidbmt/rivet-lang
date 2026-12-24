2026-12-15  Studio keeps its saves apart from players', and says once when it has no access
  before:  -- in Studio, a playtest with API access loads and locks a live player's save:
           s = DataStoreService:GetDataStore(saved.name)

           -- without access, in the Output, one line for each saved struct of each player:
           Garden for Ana did not load, so it starts fresh and is not saved: 403: …
           Purse for Ana did not load, so it starts fresh and is not saved: 403: …
  after:   -- the same game code; Rivet's Luau opens each store by where it runs:
           local studio = game:GetService("RunService"):IsStudio()
           local function open(name: string): DataStore
               if studio then
                   return DataStoreService:GetDataStore(name, "studio")
               end
               return DataStoreService:GetDataStore(name)
           end

           -- without access, once:
           Studio has no access to data stores (File, Experience Settings, Security), so this playtest's saves go when it ends

           $ rivet data my-game 126266032320624 Garden 9101 --studio
           player 9101 has no saved Garden in Studio: the game gives them a fresh one when they join
  why:     research/studio-and-live.md, ask 2 (pain 56). With access, Studio reaches the same stores as live
           servers, and Roblox's own docs say not to turn it on for a live game for that reason
           (creator-docs `cloud-services/data-stores/index.md` at 922ac3d). Of the 28 save libraries, 9 swap in
           memory in Studio, which runs code a live server never runs; only geode, and the game price-point by
           hand, keep the real stores under a scope of their own. Rivet does that: every saved struct and the
           trades store open under the scope "studio" in Studio, and the code is otherwise the one live servers
           run, locks and retries included. Without access the
           same code runs over a store in memory, so a playtest can still leave, join again and trade. The brief named "Game Settings"; Roblox's page today says File,
           Experience Settings, Security, so the line says that. A place never published says once too. Saves made
           in Studio before this are not loaded after it. `rivet data --studio` reads and changes that scope;
           tests/roblox/data.py checks it on real Roblox beside the live one.
  undo:    easy: `open` and `not_loaded` in `rivet_saved_start`, `studio` in data.rs
