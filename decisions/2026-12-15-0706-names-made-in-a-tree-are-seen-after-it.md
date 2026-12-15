2026-12-15  A name made in an Instance's block is seen after the tree, so a model the game keeps parts of is one tree
  before:  fn spawn_dummy(home: Vector3) {
               let model = Model(Name: "Dummy")
               let root = Part(Name: "HumanoidRootPart", Anchored: true, Parent: model)
               let humanoid = Humanoid(MaxHealth: 60, Health: 60, Parent: model)
               model.PrimaryPart = root
               model.Parent = workspace
               dummies.push(Dummy(model: model, humanoid: humanoid, root: root))
           }
  after:   fn spawn_dummy(home: Vector3) {
               let model = Model(Name: "Dummy", Parent: workspace) {
                   let root = Part(Name: "HumanoidRootPart", Anchored: true)
                   let humanoid = Humanoid(MaxHealth: 60, Health: 60)
                   model.PrimaryPart = root
               }

               dummies.push(Dummy(model: model, humanoid: humanoid, root: root))
           }
  why:     docs/style.md says the tree is how a game builds the world, but a `let` in the block ended with it, so
           arena's dummy, regatta's boat and gavel's curio were built by hand and put in last. The block runs
           once, where it is written, top to bottom, so it isn't a scope of its own: a name made in it, or in a
           child's block, is seen after the tree, as one made on the tree's line would be (`for`, `if` and
           `match` inside keep theirs, since they are made again). `model.PrimaryPart = root` already went in
           the block, before the tree goes in; no new form for it, so nothing is taken from labels
           (`outer: for`), which a `PrimaryPart: root` line would clash with. Weighed against `PrimaryPart:
           root` in the model's own parentheses, which reads a name before it is made, and a typed `type Dummy
           = Model { ... }` read back by name, which looks the part up on every read in a step that runs every
           frame. A tree that names nothing writes the same Luau as before; one that does loses its `do ... end`.
           A new warning, `tree_by_hand`, names the old way: an Instance made with no `Parent`, its children put
           in it one by one, then it put in its parent. Gavel's curio was the same by hand with a function's
           Part, so its look is a `Look` struct per curio and the lot is one `Part(...)`: a Ball keeps the size
           it is given (2.4, 3.2, 2.4 read back on Roblox 0.751, 2026-12-15), so `look.size.Y` is the height
           `shown.Size.Y` was.
  undo:    easy: check.rs `with_children` puts the block back in a scope of its own; the three games keep working
