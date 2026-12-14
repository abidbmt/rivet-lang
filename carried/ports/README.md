# Ports of real code

Each folder is one piece of someone else's real Luau ported to Rivet, as [../../research/real-code/](../../research/real-code/README.md), "How a port runs", says: the original unchanged in `original/` with its license, a `drive.luau` that drives it, the port's Rivet, and a README with what came out and where Rivet hurt, each item sorted into [the queue](../../sketch/queue.md).

`tools/test.py` runs every folder here at every level: each `.rivet` file as a level case (its `.out` at each of Luau's and Rivet's levels, or its `.err`); and `drive.luau`, run from its folder at each of Luau's levels, must print the `.out` its `drive.txt` names. Any other `.out` of the folder prints only lines the original prints, unless a later line of `drive.txt`, `apart: <case>.out`, names it: then its README says each line where it differs and why.

| Port | From | Piece |
|---|---|---|
| [jecs/](jecs/README.md) | Ukendio/jecs, MIT | The archetype table and query walk |
| [decimal/](decimal/README.md) | omarcoaraujo/decimal, MIT | The whole of it: exact money in whole cents |
| [wth-activation/](wth-activation/README.md) | welcomestohell/wth-poc, zlib | The Luau Blink wrote for its networking, read as a bar; its activation moved to [ports/wth-activation](../../ports/wth-activation/README.md) |
