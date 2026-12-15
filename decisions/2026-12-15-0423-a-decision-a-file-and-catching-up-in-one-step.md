2026-12-15  A decision a file, and catching up to main in one step
  before:  decisions.md, every entry appended at its end
           -- a thread whose main moved: git merge origin/main, fix decisions.md
           -- by hand, RIVET_ACCEPT=1 cargo test, cargo test (3.5 min), push, CI (5.5 min)
  after:   decisions/2026-12-15-0423-a-decision-a-file-and-catching-up-in-one-step.md
           -- merge when the checks are green and GitHub says it merges cleanly;
           -- only on a conflict: python3 tools/catch-up.py, push once
  why:     of 163 merges of main into a branch from PR 60 to 136, 147 conflicted, 144 of them in decisions.md and 79 in nothing else; with a file per decision, the CLAUDE.md lists that grew a word a game gone, and the files the compiler writes written again instead of merged, 104 of the 147 need no person. The checks now test the branch merged with main, so green means green as it lands, and a merge needs no catch-up only because main moved. The grammar test, 200 of CI's 300 s on one core, runs on every core (45 s on four), and CI splits it over three jobs: the checks take under two minutes, from five and a half. Weighed: GitHub's merge queue (only for organizations' repositories, not this one), `merge=union` in .gitattributes (GitHub's merge ignores it), expected files left out of the repository (they are what a reviewer reads, and CI would have nothing to compare).
  undo:    easy: decisions/ can be joined back into decisions.md, and the workflow is one file
