2026-12-15  `Fighter.mine`: a client reads its own player struct, as it reads its saved struct
  before:  player struct Fighter {
               ready: [Ability: number] = [:]
           }

           fighter.ready[ability] = os.clock() + ability.cooldown()
           cooled(player, ability, ability.cooldown())

           client let ready_at: [Ability: number] = [:]

           client remote fn cooled(ability: Ability, seconds: number) {
               ready_at[ability] = os.clock() + seconds
           }
  after:   player struct Fighter {
               ready: [Ability: Moment] = [:]
           }

           fighter.ready[ability] = Moment.now() + ability.cooldown()

           client fn waiting(ability: Ability) -> string {
               let ready = Fighter.mine.ready[ability] ?? return "{ability} ready"
               ...
           }
  why:     pain 40, the half `synced var` left: state that is one player's own while they are here
           (arena's cooldowns; beacons' side, pick, ready and charges; clocktower's wind; keep's nova;
           cove's beep) was a client `var` and a `client remote fn` the server called by hand after each
           change, and again for a joiner. The server already knows every change to a player struct, as
           it knows a saved struct's, so `.mine` is the same form with the same rules: read-only on the
           client, never `nil`, followed by screens, sent once the code that changed it is done and only
           where it differs, and whole when the player joins. One difference: only the fields client code
           reads are sent, since a player struct may hold what no client can (an Instance, a `Lifetime`)
           and what no screen shows; a field a client reads must hold what a saved field can, or it is an
           error at the read. A `synced` mark on each field was the other way: more to write, and the
           compiler already sees which fields the client reads, so a missing mark could only be an error
           that said to write it.
  undo:    easy: check.rs `mine_fields`; luau.rs `per_player` and `mine`; runtime.rs MIRROR
