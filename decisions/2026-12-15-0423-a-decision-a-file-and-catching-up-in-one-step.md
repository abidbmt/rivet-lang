2026-12-15  A decision a file, and catching up to main in one step
  before:  decisions.md, every entry appended at its end
           -- a thread whose main moved: git merge origin/main, fix decisions.md
           -- by hand, ANVIL_ACCEPT=1 cargo test, cargo test (3.5 min), push, CI (5.5 min)
  after:   decisions/2026-12-15-0423-a-decision-a-file-and-catching-up-in-one-step.md
           -- merge as soon as the checks pass and GitHub says it merges cleanly;
           -- on a conflict: sh tools/check.sh (catch-up.py first), push once
  why:     of 163 merges of main into a branch from PR 60 to 136, 147 conflicted, 144 of them in decisions.md and 79 in nothing else; with a file per decision, the CLAUDE.md lists that grew a word a game gone, and the files the compiler writes written again instead of merged, 104 of the 147 need no person. The check runs on the branch merged with main, so a pass holds as it lands, and a merge needs no catch-up only because main moved. The grammar test, 200 s on one core, runs on every core: 45 s on four. Weighed: GitHub's merge queue (only for organizations' repositories, not this one), `merge=union` in .gitattributes (GitHub's merge ignores it), expected files left out of the repository (they are what a reviewer reads, and the tests would have nothing to compare).
  undo:    easy: decisions/ can be joined back into decisions.md
