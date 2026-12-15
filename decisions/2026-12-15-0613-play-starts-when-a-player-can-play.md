2026-12-15  Play starts when a player can play: `on Players.entered`, `Players.playing`
  before:  on Players.PlayerAdded |player| {
               board.push(Row(name: player.Name, started: if climbing() { Moment.now() } else { nil }))
           }

           while Players.GetPlayers().len() < count {
               await task.wait(1)
           }
  after:   on Players.entered |player| {
               board.push(Row(name: player.Name, started: if climbing() { Moment.now() } else { nil }))
           }

           while Players.playing.len() < count {
               await task.wait(1)
           }
  why:     pre-roll ads (2026-12-14, platform/roblox.md) keep some mobile players behind a video ad after
           `PlayerAdded`, `Player.Presence` `Loading`, their character maybe in the world; from 2027-02-15
           more games get them. `entered` mirrors a part's `entered |player, stay|`: once a join, when
           `Presence` is `Connected`, first for those in already, `stay` ending as they leave. `playing` is
           who can play, the list a round counts. Every game now counts and starts play with them, and
           `wait_for_players`, `players_near` and a part's `entered` count only players who can play.
           `Players.GetPlayers()` warns (`loading_players`), with `Players.playing` as its quick fix: a
           list of everyone joining is rarely what game code means. `PlayerAdded` stays for what a player
           needs before playing, a tool or saved data, since a first character can come before `Connected`
           (cove's detector). Both sides read them: the API dump (0.751) marks `Presence` readable by
           games and doesn't mark it NotReplicated. A test joins a loading player with
           `join("Cy", loading: 8)`; every test player now turns `Connected` after `PlayerAdded`, as on Roblox.
  undo:    medium: check.rs `game_member`, runtime.rs `playing`, the games' `Players.playing` back to
           `GetPlayers()`
