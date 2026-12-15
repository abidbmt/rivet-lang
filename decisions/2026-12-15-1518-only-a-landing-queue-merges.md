2026-12-15  Only a landing queue merges: one pull request at a time, checked merged with main
  before:  sh tools/check.sh
           gh api -X PUT repos/abidbmt/rivet-lang/pulls/214/merge -f merge_method=squash
           # main moved meanwhile: a .luau conflicts, and check.sh again;
           # or nothing conflicts, and main takes a merge no check saw
  after:   python3 tools/land.py 214
           # the lander merges main in, writes the compiler's files again,
           # runs sh tools/check.sh, and merges, or comments why not
  why:     threads chased main. 50 merges a day, nearly each one changing a game's .luau or
           site/pages.json, so a pull request conflicted again before its check.sh ended, and
           one merged on a check of an older main turned main red from 14:35 to 14:48 UTC today
           (PR 213 changed what the compiler writes, 215 and 205 merged on top). What the big
           labs do, from their own posts: Anthropic moved its monorepo off git to its own Scion
           for size (a 100 GB history, 25 million CI checkouts a day; "Redesigning source
           control at Anthropic", 2026-10-13), and at 30,000 merges a day it has no merge queue
           and tests after merging, because a queue's global lock can't keep up, and Claude
           fixes the conflicts. OpenAI keeps blocking merge gates few because waiting costs
           more than a fix ("Harness engineering", 2026-02-11). What both take off the agents
           is the machine's work, and this queue does that too: a conflict in a file the
           compiler writes is settled by writing it again from the merged code. At 50 merges a
           day one queue keeps up (check.sh took 268 s here on four cores), and it keeps main
           green for the 20 threads that each merge it in, which testing after merging would
           not. GitHub's own merge queue needs an organization, and takes only pull requests
           that merge cleanly, so it would settle none of these.
           The queue runs on GitHub's runners, free while the repository is public; a thread
           lands from its own container with --here when it can't.
  undo:    easy: delete .github/workflows/land.yml and tools/land.py, and put CLAUDE.md's pull
           request section back
