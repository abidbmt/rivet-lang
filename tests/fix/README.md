# Old forms fixed

`game/`, a game in every old form that has a fix and every warning whose fix is sure, and `fixed/`, what `rivet fix` writes from it, which checks; `game.out`, what it prints. A change of form adds its old form to `game/`.

`habits/`, what a person types by habit from Luau, Python, Rust and TypeScript, a function for each; `habits.err`, what `rivet check` says of it; `habits-fixed/` and `habits.out`, as above. A habit that `rivet fix` can't be sure of is in `tests/cases/habits-help.rivet`.
