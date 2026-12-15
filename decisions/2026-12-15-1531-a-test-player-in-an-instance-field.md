2026-12-15  A test player kept in a tag struct's field reads back as that player; the stand-in server keeps Instances in attributes as InstanceHandles
  before:  test("a ship keeps its owner") {
               let ana = await join("Ana", at: Vector3(0, 5, 0))
               let ship = make_ship(ana)                 -- Ship.add(m, owner: p)
               expect(ship.owner == ana)
           }
           -- stand-in: "table is not a supported attribute type"
  after:   -- passes, off Roblox and on it:
           --   Luau: rivet_tag(m, "Ship", "owner", rivet_play.real(p))
           --         ...v = v:Get(); v = rivet_play.player_of(v)
  why:     found by Tailwind, whose `Craft` keeps its pilot. No change to how Rivet looks. In tests
           that reach Roblox a test player is a table standing in for a Player, with a Folder that
           Roblox gets in its place (`to_roblox`). A tag field and its `add` now give that Folder too,
           and the field's reader turns it back into the player. The stand-in had no
           `InstanceHandle`: `GetAttribute` gave nothing back for an Instance. It now keeps one handle
           for each Instance, whose `Get()` and `Wait()` give the Instance, even once destroyed, as
           platform/roblox.md says the server does. tests/standin/probe.luau asks five new questions,
           and probe.roblox holds Roblox's answers (0.751, 2026-12-15): `typeof` is "InstanceHandle",
           the same handle each read, `Get()` after `Destroy()` still the Instance.
  undo:    easy: luau.rs `attr_value` and `attr_reader`, runtime.rs `rivet_play.player_of`, standin/server.luau `handle_of`
