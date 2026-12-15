2026-12-15  `print` and `warn` of a string with values are structured lines on Roblox; each handler names its memory; `rivet logs`
  before:  warn("could not buy {item}: {coins} coins, needs {price}")
           -- Luau: warn(`could not buy {item}: {coins} coins, needs {price}`)
           -- a new Error Report entry for each set of values; the values only as text
  after:   warn("could not buy {item}: {coins} coins, needs {price}")
           -- Luau: rivet_logs:Warn("could not buy {item}: {coins} coins, needs {price}", { item = item, coins = coins, price = price })

           $ rivet logs my-game
           warning  41  could not buy {item}: {coins} coins, needs {price}
                        shop.rivet:2, on the server, last at 2026-12-15T10:42:07Z
                        item = "sword", coins = 5, price = 9
  why:     pain 55, research/live.md. No change to how Rivet looks. On Roblox (a module that uses
           it, or a client) a `print` or `warn` of a string with values calls LogService's `Output` or
           `Warn` with the string as its template, each value's text as written as its key
           (`{player.Name}`, `{coins - price}`), and a brace of the string's own doubled. A string or a
           number goes in as it is, anything else as the text Rivet shows. Asked of a real server
           (Luau execution task, 2026-12-15): any text is a key, `{{` and `}}` are a brace, a lone `}`
           stays, numbers come out as `tostring` writes them, `Output` is MessageOutput. Off Roblox
           the stand-in and `rivet_logs`'s own fill write the same text, so no `.out` changed. A key
           written twice is one value when it reads the same and does nothing; else the second is
           numbered. A key with a brace in it, or more than 32 values, stays plain text. Each run of
           `rivet_thread` sets the memory category to the name the MicroProfiler and the slow warning
           use, and resets it after: a real server gave the category back inside the handler. `rivet
           logs` reads the logs `rivet errors` reads, leaves the stops to it, groups by
           `messageTemplate` (by text when there is none), counts Roblox's skipped repeats in, shows the
           rate-limited count for the version, and finds each template's Rivet line in the Luau the
           version was built with, which `rivet publish` now keeps beside its line maps.
           `rivet_quote` and `rivet_rich` keep their tables in a block, so the new top-level local
           leaves language.md's whole program under Luau's 200.
           Roblox's server logs keep warnings and errors: version 7 of the check place (2026-12-14)
           printed `10` between its two stops, and its log holds the stops alone, as Creator Hub says
           client logs do. So `print` is `Output`, as it shows in Studio, and `rivet logs` is for warnings.
           Checked: `tests/roblox/run.py logs` (11 checks on a real server), `tests/cloud.rs`, and
           `rivet logs` on that version's real log: "0 lines on 1 server, 1 play session, and 2 stops".
  undo:    easy: luau.rs `log_line`, runtime.rs LOGS and THREADS, publish.rs `logs`
