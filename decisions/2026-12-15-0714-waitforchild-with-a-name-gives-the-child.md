2026-12-15  `WaitForChild(name)` gives the child, never `nil`; with a time out it may give `nil`
  before:  let humanoid = await character.WaitForChild("Humanoid", math.huge) as? Humanoid
  after:   let humanoid = await character.WaitForChild("Humanoid") as? Humanoid

           let coins = await leaderstats.WaitForChild("Coins", 10)
           if let coins = coins { ... }
  why:     the brief "What `anvil convert` still keeps as Luau": the API dump types one `WaitForChild` with an optional
           `timeOut` and an optional result, so a call with the name alone gave `Instance?`, and `anvil convert`
           wrote `math.huge` to say it never ends. Roblox's docs (creator-docs f1ece7cb) say: "If the child does not
           exist, it will yield the current thread until it does. If the `timeOut` parameter is specified, this
           method will time out after the specified number of seconds and return `nil`". So
           tools/roblox-api.py lists two forms, `WaitForChild(childName: string) -> Instance` and
           `WaitForChild(childName: string, timeOut: number) -> Instance?`, and a call takes the one its values
           fit, as `BrickColor.new` does. The warning that `await x as? T` is Anvil's form for it stays.
  undo:    easy: tools/roblox-api.py OVERRIDES, then `python3 tools/roblox-api.py`
