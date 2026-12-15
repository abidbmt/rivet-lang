2026-12-15  `rivet convert` writes an Instance built by hand as one tree
  before:  let title = TextLabel(
               Text: "UPGRADE SHOP",
               TextScaled: true,
           )

           -- ADDED: Padding for the title
           let title_padding = UIPadding(Parent: title)
           title_padding.PaddingTop = UDim(0, 20)
           title_padding.PaddingBottom = UDim(0, 4)

           title.Parent = shop_frame
  after:   TextLabel(
               Text: "UPGRADE SHOP",
               TextScaled: true,
               Parent: shop_frame,
           ) {
               -- ADDED: Padding for the title
               UIPadding(PaddingTop: UDim(0, 20), PaddingBottom: UDim(0, 4))
           }
  why:     docs/style.md says a game builds the world as a tree, and since PR 175 `tree_by_hand` warns on the
           Luau way, so a converted game shouldn't start with the warnings its own converter caused: Simple Roblox
           Game's shop had four, and a fifth (`UICorner(Parent: shop_frame).CornerRadius = r`, a child set once)
           the warning didn't see, which it now does. `rivet convert` reads `local x = Instance.new("C")`, its
           properties, its children (made with `Instance.new("D", x)`, or made alone and put in with
           `y.Parent = x`, each a tree again), then `x.Parent = p`, and writes `C(..., Parent: p) { ... }`. A
           child's properties set after it is put in go in its own call, since nothing sees an Instance that
           isn't in the game yet; a property of `x` set after a child stays a line in the block, in its place
           (`model.PrimaryPart = root`); a name is kept, `let head = Part(...)`, only when the code reads it
           after. Any other line between, or a parent that reads the tree's own names, leaves it line for line,
           and the warning names it. Rivet puts the tree in its parent after its children, as the Luau did, so
           the order is the same: a small game of trees prints the same as its Luau, its `ChildAdded` seeing
           each model whole, on the stand-in (`compiler/tests/convert.rs`) and on Roblox 0.751.0.7511587
           through Open Cloud, 2026-12-15.
  undo:    easy: write.rs's `instance_tree` gone, and the Luau converts line for line as before
