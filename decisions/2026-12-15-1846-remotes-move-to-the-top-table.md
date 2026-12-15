2026-12-15  A game past Luau's 200 top-level locals moves its least-called remotes into `rivet_top`
  before:  local remote_pick_up = Instance.new("RemoteEvent")      -- every remote a local, always
           local remote_pick_up_limit = rivet_limit(10)
           -- Vesteria's slice 6, 47 remotes: items.rivet:1:1: error[limits]: more than
           -- 200 values are alive here at once, and a Luau function keeps 200
  after:   rivet_top.remote_pick_up = Instance.new("RemoteEvent")  -- only past the limit
           rivet_top.remote_pick_up_limit = rivet_limit(10)
           if not rivet_top.remote_pick_up_limit(player) then
  why:     Past 180 top-level locals the writer already moved the `let`s and functions read
           least into `rivet_top`, but never a remote: each is a local on both sides, with its
           limit, `_sure` and `_latest` beside it, and the runtime's own locals take 120 more. A
           large game passes 200 with no way out, as Vesteria did at 47 remotes. Now a remote is
           a candidate after every other name, by how often the code names it, and only to bring
           the top under 190; moving one frees every local made for it. A game that fits keeps
           its remotes; Salient, at the edge, moves two it sends rarely (`hurt_you`,
           `switch_side`), each a table read per send.
  undo:    easy: Spill::choose in compiler/src/luau.rs
