--!strict
-- By hand, typed: the state a union of strings, so a misspelt one is a type error; where each
-- state may go is still nothing the checker knows.
type Watch = "Patrol" | "Listen" | "Chase" | "Search"
type Guard = { state: Watch }

local guard: Guard = { state = "Patrol" }
guard.state = "Lisen" -- a misspelt state
guard.state = "Chase"
guard.state = "Listen" -- a move the guard may not make
return guard
