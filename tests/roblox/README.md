# Checks on real Roblox

Checks on real Roblox that need players or two servers. `python3 tests/roblox/run.py <check>` runs one, and with none names them all.

- `run.py <check> --server-authority` runs it on a saved version with Server Authority on.
- `sync.py` runs Rivet's Studio plugin on a real server with what `rivet dev` sends, and `live.py` a playtest it restarts with a new build, then a number changed without a restart, and the panel.
- `data.py` reads back with `rivet data` the save game 5 wrote, and changes it.
- `oops/` is the game that stops on purpose for `rivet errors`, and `stops/` one whose remote stops twice with different calls, for the Error Report.
- `ids/` is a game with one asset id Roblox doesn't have and one of the wrong kind: `rivet test tests/roblox/ids --roblox` fails with both.
- `next/` is a check one switch of the coming Roblox fails, for `rivet test --roblox --next`.
