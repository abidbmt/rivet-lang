2026-12-15  A server remote can give back several values, `-> (bool, string)`, as a Luau RemoteFunction does
  before:  struct Bought {
               ok: bool
               message: string
           }

           server remote fn process_purchase(player: Player, item_id: string) -> Bought {
               Bought(ok: false, message: "Item not found!")
           }

           let bought = await process_purchase("Speed")
  after:   server remote fn process_purchase(player: Player, item_id: string) -> (bool, string) {
               (false, "Item not found!")
           }

           let (ok, message) = await process_purchase("Speed")
  why:     the brief "What `rivet convert` still keeps as Luau": Simple Roblox Game's shop answers with two values
           (`return false, "Item not found!"`), the way a RemoteFunction's callback does, and a tuple is already
           how Rivet writes a function's several values. The server sends them as one list in the answer,
           `rivet_answer(player, n, true, {ok, message})`, and the client takes them out with
           `table.unpack(answer, 1, 2)`. A value that may be `nil` is refused, with the help to give back a struct,
           since Roblox's copy of a list cuts it short at a `nil`, the rule an enum case's values in an answer
           already follow (check.rs `cut_reply`). Checked on real Roblox: `python3 tests/roblox/run.py answers`,
           "several values come back as a tuple".
  undo:    easy: check.rs `remote_signature`'s `answer_parts`, luau.rs's `Ty::Tuple` answers and asks
