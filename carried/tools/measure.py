"""Measures what a stage's game costs when it runs, beyond the speed of its step: memory, how even its
frames are, the garbage collector, its size, what it sends, and what the compiler takes to build it.
What each number is, how it is read and which need Roblox Studio is in tools/measure/README.md.

    python3 tools/measure.py                     # every stage: about ten minutes on 4 cores
    python3 tools/measure.py 2-wave-round        # the stages whose folder has this in its name
    python3 tools/measure.py --quick             # 120 frames of the crowd, 25 seconds: a check that it runs
    python3 tools/measure.py --json out.json     # also every number of every run, as JSON

It builds the compiler and the measuring host first (tools/measure/build.sh, which builds Luau from
tools/luau-version when it is not there). For each stage it compiles the game with the compiler as it
is, then runs, interpreted at -O2 and natively (`--codegen -O2`, as `luau` runs them):

- the round: the stage's own play (tests/<stage>/play.luau), checked against its expected.out, each
  heartbeat a frame;
- the crowd: 50,000 enemies kept on the field at 60 steps a second for 10,000 frames, nearly three
  minutes of game, set up and topped up by the game's own functions (tools/measure/stages/<stage>.luau).
  10,000 frames give the worst 0.1% ten frames to rest on (the owner's pick, 2026-12-07).

Each is run once with nothing but the clock and the heap read, for the times, and once with the
collector's and the allocator's callbacks on (`--gc`), for the collector and what each frame makes,
since the callbacks slow the frames they count; the crowd's counted run is its first 600 frames, which
is where its numbers settle and keeps the run short. The round's timed run is repeated (--runs, default
3) and each number is the middle run's, with the spread of the middle frame time beside it; the crowd's
is run once (--crowd-runs), its 10,000 frames being the sample.

This only measures and decides nothing. The compiler's own time and memory are watched and are never a
reason to hold the language back (the owner, 2026-12-07).
"""
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path
from statistics import median

root = Path(__file__).resolve().parent.parent
here = root / "tools" / "measure"

# A stage: its folder in sketch/stages, its game, its stand-in, its round and what the round prints.
STAGES = [
    ("1-wave-step", "sketch/stages/1-wave-step/step.rivet", "tests/stage1/roblox.luau", "tests/stage1/play.luau",
     "tests/stage1/expected.out"),
    ("2-wave-round", "sketch/stages/2-wave-round/round.rivet", "tests/stage2/roblox.luau", "tests/stage2/play.luau",
     "tests/stage2/expected.out"),
    # A stage whose game has a client's half too names it last: its round runs the server and each player's
    # client as its test plays them, and its crowd the server alone, its Luau at the file's top.
    ("3-arena-round", "sketch/stages/3-arena-round/arena.rivet", "tests/stage3/roblox.luau", "tests/stage3/play.luau",
     "tests/stage3/expected.out", "sketch/stages/3-arena-round/client.rivet"),
]
LEVELS = [("interpreted -O2", []), ("native", ["--native"])]

args = sys.argv[1:]
quick = "--quick" in args
runs = 1 if quick else 3
crowd_runs = 1
frames = 120 if quick else 10_000
COUNTED_FRAMES = 600
enemies = 50_000
json_out = None
only = []
i = 0
while i < len(args):
    a = args[i]
    if a == "--runs":
        runs = int(args[i + 1]); i += 1
    elif a == "--crowd-runs":
        crowd_runs = int(args[i + 1]); i += 1
    elif a == "--frames":
        frames = int(args[i + 1]); i += 1
    elif a == "--enemies":
        enemies = int(args[i + 1]); i += 1
    elif a == "--json":
        json_out = Path(args[i + 1]); i += 1
    elif a != "--quick":
        only.append(a)
    i += 1


def run(cmd, **kw):
    """Runs a command; gives back its output, its wall time in seconds and its peak memory in bytes
    (None where the system can't tell, as on Windows)."""
    t = time.perf_counter()
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, **kw)
    if hasattr(os, "wait4"):
        out = p.stdout.read()
        err = p.stderr.read()
        _, status, usage = os.wait4(p.pid, 0)
        took = time.perf_counter() - t
        p.returncode = os.waitstatus_to_exitcode(status)
        rss = usage.ru_maxrss * (1 if sys.platform == "darwin" else 1024)
    else:
        out, err = p.communicate()
        took = time.perf_counter() - t
        rss = None
    if p.returncode != 0:
        sys.exit(f"{' '.join(map(str, cmd))} failed:\n{err.decode()}{out.decode()[-2000:]}")
    return out.decode(), took, rss


print("Building the compiler and the measuring host…", file=sys.stderr)
run(["cargo", "build", "--release", "-q"], cwd=root / "compiler")
rivet = root / "compiler" / "target" / "release" / ("rivet.exe" if os.name == "nt" else "rivet")
host = run(["sh", str(here / "build.sh")])[0].strip()
version = (root / "tools" / "luau-version").read_text().split()[0]
tmp = Path(os.environ.get("TMPDIR", "/tmp")) / "rivet-measure"
tmp.mkdir(exist_ok=True)


def measured(cmd):
    out, took, rss = run(cmd)
    lines = out.splitlines()
    found = [json.loads(line[len("MEASURE "):]) for line in lines if line.startswith("MEASURE ")]
    if len(found) != 1:
        sys.exit(f"{' '.join(cmd)} printed no MEASURE line:\n{out[-2000:]}")
    found[0]["process_peak_bytes"] = rss
    return found[0], [line for line in lines if not line.startswith("MEASURE ")]


def middle_run(results):
    """The run whose middle frame time is the middle one, with the spread of that time."""
    ordered = sorted(results, key=lambda r: r["frame_ms_middle"])
    pick = dict(ordered[len(ordered) // 2])
    pick["frame_ms_middle_spread"] = (ordered[0]["frame_ms_middle"], ordered[-1]["frame_ms_middle"])
    return pick


report = {"luau": version, "date": time.strftime("%Y-%m-%d"), "runs": runs, "crowd_runs": crowd_runs,
          "crowd_frames": frames, "counted_frames": min(frames, COUNTED_FRAMES), "stages": {}}
for name, source, stand_in, play, expected, *client in STAGES:
    if only and not any(o in name for o in only):
        continue
    print(f"Measuring {name}…", file=sys.stderr)
    stage = {"source": source}
    # The compiler: `rivet build` on the game, five times; watched only.
    builds = [run([str(rivet), "build", str(root / source)]) for _ in range(5)]
    luau = builds[0][0]
    stage["compiler"] = {
        "build_ms": median(b[1] for b in builds) * 1000,
        "build_ms_spread": (min(b[1] for b in builds) * 1000, max(b[1] for b in builds) * 1000),
        "peak_bytes": max((b[2] for b in builds if b[2] is not None), default=None),
    }
    game = tmp / f"{name}.luau"
    game.write_text(luau)
    stage["size"] = {"luau_bytes": len(luau.encode()), "luau_lines": luau.count("\n")}
    for level, flags in LEVELS:
        loaded = json.loads(run([host, *flags, "--load-only", str(game)])[0])
        stage["size"][level] = loaded

    round_game = crowd_game = luau
    if client:
        # As tools/test.py plays stage 3: the server's Luau as `server_main` and the client's as `client_main`.
        client_luau = run([str(rivet), "build", str(root / client[0])])[0]
        round_game = (f"local function server_main(game)\n{luau}end\n"
                      f"local function client_main(game)\n{client_luau}end\n")
        crowd_game = f"local game = serverGame\n{luau}"

    def parts(most, game_text):
        # `_measure_max`: the most frames the run can have, so frames.luau keeps lists no longer than that.
        return [(root / stand_in).read_text(), game_text, f"local _measure_max = {most}",
                (here / "frames.luau").read_text(), (here / "stages" / f"{name}.luau").read_text()]
    round_file = tmp / f"{name}-round.luau"
    round_file.write_text("\n".join(parts(4001, round_game) + ["_stage.round()", (root / play).read_text(),
                                                                '_measure.finish("round")\n']))
    crowd_file = tmp / f"{name}-crowd.luau"
    crowd_file.write_text("\n".join(parts(frames + 1, crowd_game) + [(here / "crowd.luau").read_text()]))
    want = (root / expected).read_text().splitlines()
    counted_frames = min(frames, COUNTED_FRAMES)
    for scenario, file, extra, counted_extra, times in [
            ("round", round_file, [], [], runs),
            ("crowd", crowd_file, ["-a", str(enemies), str(frames)], ["-a", str(enemies), str(counted_frames)],
             crowd_runs)]:
        for level, flags in LEVELS:
            timed = []
            for _ in range(times):
                numbers, printed = measured([host, *flags, str(file), *extra])
                if scenario == "round" and printed != want:
                    sys.exit(f"{name}: the round printed other than {expected} at {level}; nothing it measured holds")
                timed.append(numbers)
            counted, _ = measured([host, *flags, "--gc", str(file), *counted_extra])
            stage[f"{scenario}, {level}"] = {"timed": middle_run(timed), "counted": counted,
                                             "all_timed": timed}
    report["stages"][name] = stage


def kb(n):
    return "n/a" if n is None else f"{n / 1024:,.1f} KB" if n < 1024 * 1024 else f"{n / 1048576:,.2f} MB"


def ms(x):
    return f"{x:.3f} ms" if x < 10 else f"{x:.1f} ms"


print(f"Luau {version}, {report['date']}, {os.cpu_count()} cores. The round: the middle of {runs} timed run(s). The crowd:\n"
      f"{enemies:,} enemies, {crowd_runs} timed run(s) of {frames:,} frames. The collector and what each frame makes\n"
      f"come from one counted run, the crowd's of its first {min(frames, COUNTED_FRAMES):,} frames.")
if frames < 10_000:
    print(f"The worst 0.1% is a tenth of 1% of the frames: {frames} frames hold fewer than ten such, so it rests on "
          f"few;\nthe default, 10,000, gives it ten. The rounds are the stages' own plays, under 200 frames.")
for name, stage in report["stages"].items():
    print(f"\n== {name} ({stage['source']})")
    c = stage["compiler"]
    print(f"  Compiler (watched only)      rivet build {ms(c['build_ms'])} (5 runs, {ms(c['build_ms_spread'][0])} "
          f"to {ms(c['build_ms_spread'][1])}), peak memory {kb(c['peak_bytes'])}")
    s = stage["size"]
    i, n = s["interpreted -O2"], s["native"]
    print(f"  Size                         Luau {kb(s['luau_bytes'])} in {s['luau_lines']:,} lines; bytecode "
          f"{kb(i['bytecode_bytes'])} at -O2; native code {kb(n['native_code_bytes'])} and "
          f"{kb(n['native_data_bytes'])} of data, {n['functions_native']} functions")
    print(f"  Load                         compile {ms(i['compile_s'] * 1000)}, load {ms(i['load_s'] * 1000)}, "
          f"native code {ms(n['native_s'] * 1000)}; heap after loading {kb(i['loaded_heap_bytes'])}")
    rows = [
        ("frames", lambda t, g: f"{t['frames']:,}"),
        ("enemies at start / end", lambda t, g: f"{t['enemies_at_start']:,} / {t['enemies_at_end']:,}"
            if "enemies_at_start" in t else "-"),
        ("frame time, middle", lambda t, g: f"{ms(t['frame_ms_middle'])} ({ms(t['frame_ms_middle_spread'][0])}"
            f" to {ms(t['frame_ms_middle_spread'][1])})"),
        ("frame time, worst 1%", lambda t, g: ms(t["frame_ms_worst1"])),
        ("frame time, worst 0.1%", lambda t, g: ms(t["frame_ms_worst01"]) + (
            "" if t["frames_in_worst01"] >= 10 else
            " (the slowest frame)" if t["frames"] < 1000 else f" ({t['frames_in_worst01']} frames)")),
        ("frame time, slowest", lambda t, g: ms(t["frame_ms_most"])),
        ("collector per frame, middle", lambda t, g: ms(g["gc_ms_frame_middle"]) if g["gc_steps"] else "it never ran"),
        ("collector per frame, worst 1%", lambda t, g: ms(g["gc_ms_frame_worst1"]) if g["gc_steps"] else "-"),
        ("collector's longest step", lambda t, g: ms(g["gc_step_ms_most"]) if g["gc_steps"] else "-"),
        ("collector steps / cycles", lambda t, g: f"{g['gc_steps']:,} / {g['gc_cycles']:,}"),
        ("made per frame, middle", lambda t, g: f"{kb(g['made_bytes_frame_middle'])}, "
            f"{g['objects_frame_middle']:,.0f} objects"),
        ("made per frame, worst 1%", lambda t, g: f"{kb(g['made_bytes_frame_worst1'])}, "
            f"{g['objects_frame_worst1']:,.0f} objects"),
        ("live heap at start", lambda t, g: kb(t["live_start_bytes"])),
        ("live heap at end", lambda t, g: kb(t["live_end_bytes"])),
        ("growth over the run", lambda t, g: f"{(t['live_end_bytes'] - t['live_start_bytes']) / 1024:+,.1f} KB"),
        ("heap peak (collector's count)", lambda t, g: kb(g["heap_peak_bytes"])),
        ("held from the system, peak", lambda t, g: kb(t["held_peak_bytes"])),
        ("process peak memory", lambda t, g: kb(t["process_peak_bytes"])),
        ("sent to clients", lambda t, g: f"{t['sent_calls']:,} calls, {kb(t['sent_bytes'])}"),
        ("sent in one frame, most", lambda t, g: kb(t["sent_bytes_frame_most"])),
        ("received from clients", lambda t, g: f"{t['received_calls']:,} calls, {kb(t['received_bytes'])}"),
        # Counted for each player by a driver that does so (stage 3's); "-" for the others.
        ("sent to a player, most/least", lambda t, g: f"{kb(t['sent_bytes_player_most'])} / "
            f"{kb(t['sent_bytes_player_least'])}, {t['sent_players']} players" if "sent_players" in t else "-"),
        ("sent to a player, frame most", lambda t, g: kb(t["sent_bytes_player_frame_most"])
            if "sent_players" in t else "-"),
    ]
    for scenario in ("round", "crowd"):
        print(f"  {scenario.capitalize():<32}{'interpreted -O2':<36}native")
        for label, cell in rows:
            cells = []
            for level, _ in LEVELS:
                r = stage[f"{scenario}, {level}"]
                cells.append(cell(r["timed"], r["counted"]))
            print(f"    {label:<30}{cells[0]:<36}{cells[1]}")

if json_out:
    json_out.write_text(json.dumps(report, indent=1, default=str) + "\n")
    print(f"\nEvery number of every run: {json_out}", file=sys.stderr)
