2026-12-26  A file that a game may use and nobody may hand on lies outside the repository, and a place gets it as it is built
  before:  pub let REELS: [string: Reel] = ["cut": Reel(...)]    -- a bought recording, for anybody to read
  after:   pub let REELS: [string: Reel] = [:]                   -- the real one lies over it in a place
  why:     The best recordings of people are free or cheap in games, and may not be given away; this repository is public.
           Every copy that tools/copied.py makes takes private/<game>/ of the project's folder, and a place names its version.
           What it costs: GitHub tests the game without them, so whoever changes such a file runs the tests both ways.
  undo:    easy: one function, `lay_over` in tools/copied.py
