# Every player's side in a test

Mistakes only a player's side shows, a program each, with what `rivet test` says of it in `x.out`, on a perfect network and at a ping of 150 ms with 2% lost. `right/x.rivet` does the same job without the mistake, and passes on both. `cargo test --test players` runs them, and `compiler/tests/players.rs` names each mistake. `stops.rivet` has no mistake: it counts what `--pause` does to a line. Nor has `endless.rivet`: its loop never ends, and the test server stops it, as Roblox does.
