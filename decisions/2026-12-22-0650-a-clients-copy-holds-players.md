2026-12-22  A player struct's client copy holds a `Player`, sent as their user id
  before:  pub player struct Partying {
               members: [Player] = []
               names: [string] = []
               ids: [int] = []
           }

           partying.members = party.members.copy()
           partying.names = party.members.map(|one| one.Name)
           partying.ids = party.members.map(|one| one.UserId)

           for (i, name) in Partying.mine.names.enumerate() {
               member_row(name, Partying.mine.ids[i], Partying.mine.ids[1])
           }

           kick(Players.playing().find(|one| one.UserId == id) ?? return)
  after:   pub player struct Partying {
               members: [Player] = []
           }

           partying.members = party.members.copy()

           for member in Partying.mine.members {
               member_row(member, Partying.mine.members[1])
           }

           kick(member)
  why:     `Partying.mine.members` was error[player], so Vesteria's party and trade kept a name and a
           user id beside each `Player` for the screen, and found the player again by id to kick one.
           Every client has every player, so `.mine` now holds a `Player`, `Player?`, `[Player]`,
           `Set[Player]`, `[Player: V]` and structs of these; any other Instance stays an error, since
           a client may not have it. A player goes as their user id and the client finds them with
           `GetPlayerByUserId`, rather than as the Instance itself: Roblox turns an Instance key into a
           string and a player gone by the time a send arrives into `nil`, a hole a list can't hold
           (create.roblox.com/docs/scripting/events/remote, 2026-12-22). By id, one who has left drops
           out of a list, set or map's keys, and an optional keeps what it held, as for any value that
           doesn't fit. The codec's player lines are only in a game whose client copies hold one.
           tests/roblox/run.py party, 19 of 19 on Roblox; tests/cases/players-mine-party on Roblox
           0.751.0.7511598.
  undo:    easy: check.rs `unkept`, luau.rs `shape` and `mirrors_player`, runtime.rs CODEC's
           `--rivet:player` lines
