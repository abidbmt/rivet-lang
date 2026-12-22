2026-12-15  The grammar test reads a file over 400 lines in pieces of whole parts
  before:  # every program and every list one token away from it, whole:
           # 4 lists a token, each as long as the file
           programs.sort_by_key(|p| std::cmp::Reverse(p.text.len()));
  after:   # a file over 400 lines is cut before a part that starts a line after a
           # blank one, into pieces of at most about 400 lines, each read alone
           programs = programs.into_iter().flat_map(pieces).collect();
           programs.sort_by_key(|p| std::cmp::Reverse(p.text.len()));
  why:     the lists one token away grow with the square of a file's length.
           Miner's Haven's odd_upgraders.rivet, 2,853 lines, ran shard 1 for 45
           minutes until the runner died out of memory; locally the kernel killed it.
           Large games hold long files of one kind of item, and splitting game code to
           please a test shapes the game around it. A change of one token inside a
           part is read the same in the piece as in the file, since a piece is whole
           parts; with pieces shard 1 takes 52 seconds on 4 cores.
  undo:    easy: drop the `pieces` line
