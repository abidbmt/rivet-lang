2026-12-15  An `input struct` sends what the server hears, and no more
  before:  on Net.swing.Pressed |player| {     -- examples/fireflies/round.rivet, the same after
               ...
           }

           -- each client, a swing: 2 calls, 50 bytes
           remote_input_Net:FireServer(1, true)
           remote_input_Net:FireServer(1, false)
  after:   on Net.swing.Pressed |player| {
               ...
           }

           -- each client, a swing: 1 call, 14 bytes
           remote_input_Net_swing:FireServer()

           -- a test may read only what the game reads
           expect(Net.of(cy).swing)
           round.rivet:151:12: error: the game never reads `Net.of(player).swing`, so no client sends its state
  why:     the library comparison (PR 132, research/input.md): every one of the 13 input libraries sends one call of 14 bytes a swing, and Rivet's client sent the press and the release, 50 bytes, to a server that listens for presses alone. The checker now works out, for each action, what the game's server reads of it, its tests aside: only `Pressed`, only `Released`, or its state (`Net.of(player).x`, `StateChanged`, or both events), and each client sends that: a press with nothing in it, a release with nothing in it, or each change with its state. An action the server never names sends nothing. Each heard action has its own RemoteEvent, `input Net.swing`, as each `remote fn` has, rather than one per struct with the action's number in each call: a press is 14 bytes, the same as every library, where `FireServer(1)` on a shared remote would be 23, a state 16 where it was 25, and the server no longer checks a number it was sent. The 60-a-second cap stays per player over the struct's actions. Tests aside, because a test should check what ships: a test that reads a state or hears an event the game doesn't would check what no client sends, so it is an error that says what the game hears (game 19's held-trigger test read `Net.of(cy).swing`; it checks the catch alone now). Measured with research/bench/input.luau, nothing, by hand on Roblox's input actions and Rivet run by input.sh's steps with main's compiler and this one (research/bench/input-sends.out): one swing sends 1 call of 14 bytes, where it sent 2 of 50. On Roblox a swing costs 11.2 µs, against 17.1 before and 9.4 to 10.0 by hand in the same runs, the bench's floor 2.7, each the median of 10 runs on the faster servers; off Roblox 11.8 against 16.1, by hand 8.1. Where the 1.8 µs left over by hand go is not measured apart here. Fireflies' tests pass off Roblox and with `--roblox`, and its check on real Roblox and Timber's pass.
  undo:    easy: check.rs `heard`; typed.rs `Hears`; luau.rs `inputs`, `input_remotes`; runtime.rs INPUT_HEARD, INPUT_CLIENT, `rivet_play.input`
