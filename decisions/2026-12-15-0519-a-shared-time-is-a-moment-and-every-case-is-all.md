2026-12-15  The games' shared times are Moments, every case is `all()`, and a case shows as its name
  before:  pub struct Round {                                   -- fireflies, timber, beacons, keep: a count sent each second
               stage: Stage = .Catching
               seconds: int = 90
           }

           await count_down(ROUND, |left| { round.seconds = left })

           Catching => "{clock(round.seconds)} left"            -- each game's own `fn clock`

           pub fn ores() -> [Ore] {
               [.Stone, .Copper, .Iron, .Silver, .Gold, .Crystal]
           }

           fn name(self) -> string {
               match self {
                   Stone => "Stone"
                   ...
               }
           }

           tell(player, "+1 {rock.ore.name()}")
  after:   pub struct Round {
               stage: Stage = .Catching
               ends: Moment = Moment.now()
           }

           round.ends = Moment.now() + ROUND
           await task.wait(ROUND)

           Catching => "{clock_to(round.ends)} left"            -- rivet.time

           pub enum Ore {
               ...

               fn all() -> [Ore] {
                   [.Stone, .Copper, .Iron, .Silver, .Gold, .Crystal]
               }
           }

           tell(player, "+1 {rock.ore}")
  why:     the owner, 2026-12-15: the games aren't ideal Rivet. The third pass, on the forms that came since:
           game 22's `Moment` and `rivet.time`, and step 20's methods on enums. Fireflies, timber, beacons, keep,
           cinder, lobby and regatta sent a count of seconds every second (regatta by a client remote); now each
           syncs when a stage ends and every screen counts down by itself. Cinder's pauses end one another through a
           `Lifetime`, not a counter each timer checks; lobby's status string is a `Stage` enum. The three `fn clock`s
           are gone. Nine lists of every case are `all()` inside their enum; eleven methods that spelled each case's
           name again are gone, since `"{ore}"` shows it. Left as they are: gavel's lot clock, the auctioneer's
           count that Old Marrow bids on each tick, and wave-defense's sign, which is the server's own.
  undo:    easy: each game's diff
