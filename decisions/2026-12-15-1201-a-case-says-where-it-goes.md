2026-12-15  A case says where it goes, `Patrol -> Listen | Chase`, and every move is checked
  before:  enum Watch {
               Patrol
               Listen
               Chase
           }

           guard.watch = .Listen   -- from Chase too: nothing says it can't
  after:   enum Watch {
               Patrol -> Listen | Chase
               Listen -> Chase | Patrol
               Chase -> Patrol
           }

           match guard.watch {
               Chase => guard.watch = .Listen
               -- error[goes]: `guard.watch` can't go from Chase to Listen: Chase goes to Patrol
               ...
           }

           fn listen(guard: Guard) {
               guard.watch = .Listen   -- checked as it runs: a stop names the line, from Chase
           }
  why:     pain 60. Every state machine library in the collection was read (prooheckcp's
           RobloxStateMachine and denispionicul's port, Bytebit's roblox-FiniteStateMachine, zyrakia's
           fsm, R-unic's and shrjrd's hierarchical ones, rbxts-xstate, btrees5 and BehaviorTree,
           ModularAI). Those that check a move at all check it as the game runs, in a table or a
           `CanChangeState` function, and three drop a wrong move without a word; none can say before. Anvil's enum already
           knows every set of its type, so the moves are written on the cases, where a reader looks, and a
           set is checked where Anvil knows the case: a `match` arm, after a set, an `if` with `==`, a
           block tied `until` the place. There a right move costs nothing; elsewhere it is one table read.
           A place nothing is known of may hold any case, so a move every case makes is right and one no
           case makes is an error. Enter and leave hooks, which every library has, are left out: what
           starts with a state is written beside the move, in the arm, and what belongs to it is tied
           `until` it (the next entry). A map's entries are not checked; nothing in the games keeps a
           state there. Input presses and a player's coming in now count as running between steps, as
           remotes do, so a set to an Instance's property no longer forgets the case.
  undo:    hard: the cases of each state machine lose their `->`, compiler/src/goes.rs, the `go` and
           `went` lines in check.rs, runtime.rs's `anvil_go`
