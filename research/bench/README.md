# Speed checks for the library reads

Each benchmark times every library in the collection that does one job, on the same work, beside the same work done by hand. The libraries run from their own code, at the commit or version the census read (research/census.md): nothing in them is changed.

```sh
sh research/pains/clone.sh               # the collection, in /tmp/rc/repos (once)
sh research/bench/fetch-npm.sh           # the npm packages the benchmarks mount, at npm.lock's versions
eval "$(sh tools/build-luau.sh)"         # Luau 0.750
sh research/bench/run.sh cleanup         # off Roblox: interpreted and native
ROBLOX=1 sh research/bench/run.sh cleanup > research/bench/cleanup.out   # and on real Roblox
python3 research/bench/table.py cleanup  # the saved run as tables
```

| File | What it is |
|---|---|
| `x.luau` | a benchmark: the work, and one entry per library |
| `x.out` | its last run, off Roblox and on Roblox |
| `mounts.txt` | which libraries each benchmark mounts, and where they sit in the clones |
| `bundle.py` | puts the libraries and a benchmark into one Luau file, laid out as Rojo would |
| `stand-in.luau` | Roblox's API off Roblox, as much as these benchmarks need; on Roblox it steps aside |
| `run.sh`, `table.py`, `fetch-npm.sh`, `npm.lock` | running, printing, fetching |

How a run works. `bundle.py` makes each module a function given its own `script` and `require`, so a library's `require(script.Parent.X)`, `require("./x")` and roblox-ts's `TS.import` find their modules inside the one file. The roblox-ts packages run with roblox-ts's own RuntimeLib (the `roblox-ts` package, 3.0.0), as in a game. `__bench(title, n, rounds, candidates)` runs the candidates in turns, `rounds` times, and prints each one's median time per operation. On Roblox the same file runs as a Luau execution task on the test place (tools/roblox-run.py): nothing is saved, and a frame passes, untimed, between runs, so deferred work and Roblox's re-entrancy limit don't carry from one run to the next.

What the numbers mean. Only the Roblox column says what a game pays: there, Instances, connections and the task scheduler are Roblox's own. Off Roblox they are the stand-in's, cheap but not the same, so those two columns show what the library's own code costs and nothing about Roblox's part. Runs on Roblox differ by up to a tenth from one to the next.

Checks before timing. A library that does not do the job is not timed: `cleanup.luau` first runs each bag once and fails it if a part is left or a handler still runs when the event fires. The stand-in's objects answer `type()` with `userdata`, as Roblox's do, since some libraries tell a list from one object that way.

One trap, found on 2026-12-14: on Roblox, connecting to the `Event` of a `BindableEvent` that nothing holds any more is two and a half times cheaper than to a live one (262 µs against 704 µs for 1,000 connections by hand), since the Instance is gone. The benchmarks keep every Instance they connect to.
