2026-12-15  `rivet test --verbose` shows what each test printed and weighs the bytes the server sent each player
  before:  $ rivet test examples/salient
           ok    a full server of 200 fights over every point
  after:   $ rivet test examples/salient --verbose
           ok    a full server of 200 fights over every point
                 it printed:
                 sent: 2639 bytes a second to each of 200 players, most 3404, in 34.4 calls a second, over 13.3 s
                 sent most: tracers 1675, show_team 360, show_trucks 164, synced_points 120, show_squads 117
  why:     plan step 22 measures a large game's full server: the bytes each player gets (limit 3). The
           test harness already keeps every call each remote sent; at the end of a test with players
           that lasted a second or more it weighs them by RemotePacketSizeCounter's model, as
           bench/wire does (9 bytes a call, each value by its kind), and names what it can't weigh,
           such as an Instance. The same lines run on the stand-in and with --roblox. --verbose
           already meant "say more" there, so it takes this rather than a new switch. Salient's first
           draft sent 11,730 bytes a second to each player; the count showed squads sent on every
           join and parked trucks twenty times a second, and it is 2,639 now.
  undo:    easy: RIVET_WEIGH in runtime.rs's PLAY, tests::WEIGH, and the docs' lines
