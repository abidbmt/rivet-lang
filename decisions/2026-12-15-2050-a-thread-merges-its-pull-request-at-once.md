2026-12-15  A thread merges its pull request at once; the full checks run on main after
  before:  python3 tools/land.py 214
           # into the queue: up to ten merged with main and checked together with
           # sh tools/check.sh, one batch at a time; 30 to 60 minutes to merged
  after:   python3 tools/land.py 214
           # now: main merged in, the compiler's files written again, merged;
           # then main's own checks on the merge, and fix forward if they fail
  why:     the owner wants pull requests merged as fast as possible. The queue
           made every pull request wait for the batch before it and its own, and a
           batch's check grew to 16 minutes as large games landed. Writing the
           compiler's files again already builds every program and runs it at every
           level, so a pull request that breaks a game can't merge; what's left
           (lint, the editors, each game's own tests) runs on main after the merge,
           and the pull request's own checks ran before it. Both labs do the same:
           Anthropic tests after merging at 30,000 merges a day ("Redesigning
           source control at Anthropic", 2026-10-13), OpenAI keeps merge gates few,
           "corrections are cheap, and waiting is expensive" ("Harness
           engineering", 2026-02-11). The cost is a red main now and then, fixed
           forward by the thread whose merge broke it, which land.py tells.
  undo:    easy: `land.py <number>` calls enqueue() again, and land.yml's batches
           run sh tools/check.sh before merging
  also:    (2026-12-22) catch-up.py skips writing the compiler's files again when
           one side of the merge changed nothing they come from (a study, a
           decision, a tool): the other side's stand as merged, so such a merge
           takes 2 seconds, not 4 minutes. It also writes them on the Luau the
           merged tree names, built if it isn't yet: the daily watch's move to
           Luau 0.751 failed in the lander, which had built 0.750 before merging.
