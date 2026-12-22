2026-12-15  A large world kept of a place loads on the stand-in in a moment, with its tags and attributes
  before:  -- Miner's Haven: 230 kept files, 55,724 instances, place/ServerStorage/ItemTable.rbxmx among them

           test("the item table is there") {
               expect(ServerStorage.FindFirstChild("ItemTable") != nil)
           }

           -- rivet test: 20.7 s for three such tests, each skipped:
           -- "the stand-in server has no BrickColor `361`, at ./kept.luau:110539"
  after:   -- the same test

           test("the item table is there") {
               expect(ServerStorage.FindFirstChild("ItemTable") != nil)
           }

           -- rivet test: 2.7 s for the three, each passing; with --roblox, 3 of 3 on Roblox 0.751
  why:     PR 241 made each instance of the kept world with a line of Luau per property:
           45 MB of Luau for Miner's Haven, 4.9 s a test to compile and 2 more to run. The world is
           now written once a run as bytes (standin::kept_luau): each different property and value
           once (63,322 of the 890,606 the instances hold), each instance a list of their numbers,
           read by S.kept in server.luau, which makes each instance without events, since nothing
           listens yet. 17 MB, 0.09 s to load and 0.29 s to make, in each test's own Luau. A test
           keeps its own server, so each makes its own copy; one Luau for every test would share
           one world between them. A value the stand-in can't make, a BrickColor it doesn't know
           or a PhysicalProperties, is kept as read and is a gap when a test reads it, rather than
           stopping every test before it starts. Tags were made; attributes, from the
           AttributesSerialize blob (rbx-dom's docs/attributes.md), are now too, so a tag struct
           hears what was tagged in Studio (tests/cases/kept-bank). On Roblox a kept file can't
           replace StarterPlayer's two script folders, which won't leave (asked of a task on 0.751:
           tests/standin/probe.roblox), so it fills them, and the stand-in holds them as Roblox does.
  undo:    easy: standin::kept_luau and KeptWriter, S.kept, tests::PUT_KEPT
