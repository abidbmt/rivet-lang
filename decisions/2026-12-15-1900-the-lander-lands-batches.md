2026-12-15  The lander lands up to ten pull requests at a time, checked together once
  before:  # one pull request a run: main merged in, the compiler's files written again,
           # sh tools/check.sh, merge; 6 to 7 minutes each on a runner, after waiting
           # for the pull request's own checks; 20 waiting took over two hours
           python3 tools/land.py --run
  after:   # up to ten merged into main one after the other, the compiler's files
           # written again once, sh tools/check.sh once, then each lands in order;
           # on a failure the first half is tried, down to one, which goes back
           python3 tools/land.py --run
  why:     the queue meant to end the waiting became the wait: 20 pull requests behind
           one check each, the owner seeing threads stall. check.sh costs the same for
           one pull request or ten, so a batch of ten lands in the time one did. Each
           pull request lands as main with it and those before it in the batch merged
           in (the tree goes on its branch first when GitHub's own merge would differ),
           so the last leaves main exactly the tree check.sh passed on; main holds the
           trees in between for the seconds the batch takes to land. Its own checks
           are no longer waited for, only a failure already seen sends it back: check.sh
           runs on the batch, and main's own runs follow every landing ("corrections
           are cheap, and waiting is expensive", OpenAI, "Harness engineering",
           2026-02-11). One sent back keeps its place in line when put back. A pull
           request whose runner died under it goes alone, so it takes no one with it.
  undo:    easy: `land.py --run` called run() again in place of run_batches()
