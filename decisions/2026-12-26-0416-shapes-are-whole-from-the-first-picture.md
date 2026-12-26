2026-12-26  Shapes are whole from the first picture: a place turns Roblox's coarse copies off
  before:  Workspace.MeshStreamingAndImprovedLods = Enabled     -- as the template has it: coarse first, Precise ignored
  after:   Workspace.MeshStreamingAndImprovedLods = Disabled    -- written by `rivet place` into every place
  why:     Rivet asks for Precise on every mesh, and Enabled ignores it: a man near the camera had a helmet of six triangles.
           On the farm Disabled took 5 MB more for shapes and no longer frames (the owner's PC, one run each).
           What it costs: a template's own choice is overwritten, and Roblox plans to take the switch away.
  undo:    easy: one function, `whole_shapes` in compiler/src/project.rs
