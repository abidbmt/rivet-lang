2026-12-15  tools/check.sh runs the grammar test on the programs a change touched
  before:  sh tools/check.sh   # the grammar test reads every program and every
                               # program one token away: 100 of check.sh's 210 s
  after:   sh tools/check.sh   # unless the grammar or the parser changed, it reads
                               # the .rivet files and language.md the change touched
  why:     check.sh is what the lander runs on each batch, and the queue's speed is
           its speed. A program no change touched reads as it did on main, where
           the whole test ran. CI (tests.yml, on each pull request and on main
           after each landing) still reads every program.
  undo:    easy: take the RIVET_GRAMMAR_ONLY lines out of tools/check.sh
  also:    when half of a failed batch passes and lands, the rest still fails on the main
           it left, so the lander halves the rest instead of starting over with a fresh
           batch; the last one left goes back without a check of its own. The first day
           of batches lost three rounds to one pull request this way.
  also:    the lander writes every expected file with eight tests under RIVET_ACCEPT=1,
           which runs every other check those tests hold, then ran them again in
           check.sh; now it tells check.sh (RIVET_WRITTEN), which runs the rest. With
           five large games landed, check.sh had grown to 12 minutes a batch, and the
           writing to 4. check.sh says how long each step took.
