2026-12-15  A name one of a case's values has, written alone in its pattern, stands at that value's place
  before:  enum Step {
               Move(from: Vector3, to: Vector3)
               Rest
           }

           fn length(step: Step) -> number {
               match step {
                   Move(to, from) => (to - from).Magnitude     -- checks; `to` holds the start
                   Rest => 0
               }
           }
  after:   fn length(step: Step) -> number {
               match step {
                   Move(from, to) => (to - from).Magnitude
                   Rest => 0
               }
           }

           -- `Move(to, from)` is an error:
           main.rivet:8:14: error[values]: `to` stands where `Move` holds `from`: values without names are taken in order, so `to` would be its `from`
              help: write them in order, `Move(from, to)`, or take one by its name, `to: to`
  why:     plan.md's second condensing pass, question 2: one form that means two things. Since PR 169 a
           struct's pattern takes each field by its name, `let Shot(to, from) = shot` reading `shot.to` into
           `to`, while a case's pattern took its values in order, so `Move(to, from)` swapped them with no
           word and only a wrong result showed it. A case's values go by place, since they may have no
           names (`Wait(number)`) and a case is made in order (`.Move(a, b)`), as the decision for struct
           patterns kept. So the two readings now never disagree: a name a case's value has, written alone,
           is that value, at its place, in both; a name no value has, `Hitting(target, t)`, takes the value
           there. No game, port, test or doc wrote one out of place, so nothing else changes. Reported once
           a pattern.
  undo:    easy: the `PatKind::Name` arm in check.rs `pattern`, and its line in codes.rs
