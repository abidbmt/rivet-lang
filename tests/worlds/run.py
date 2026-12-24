"""Runs the storms: servers that crash, a store that fails, and who counts what was lost or doubled.

    python3 tests/worlds/run.py storms 1000       # that many storms
    python3 tests/worlds/run.py plug 3            # that many evenings, the plug pulled at each step of each
    python3 tests/worlds/run.py edges             # a full store, an older game, a square that is full
    python3 tests/worlds/run.py week              # seven evenings, and whether anything only grows

`--library <a worlds.rivet>` takes another library, and `--from 17` starts there. It builds `judge/` with
`framework/worlds.rivet` as a file of its own, so the compiler needs no new build.
"""
import argparse, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
LUAU = os.environ.get('RIVET_LUAU') or str(Path.home() / f".cache/rivet-luau/{(REPO / 'tools/luau-version').read_text().strip()}/build/luau")
NAMES = 'game, workspace, Instance, task, os, DateTime, Enum, Vector3, typeof, math, print, warn'


def rivet():
    built = [REPO / f'compiler/target/{kind}/rivet' for kind in ('release', 'debug')]
    return str(max((b for b in built if b.exists()), key=lambda b: b.stat().st_mtime))


def built(library, folder, game):
    """A game with the library as files of its own, as Luau."""
    folder.mkdir(exist_ok=True)
    (folder / 'main.rivet').write_text(game.replace('use rivet.worlds.', 'use worlds.'))
    (folder / 'worlds.rivet').write_text(library.replace('use rivet.stored.', 'use stored.'))
    (folder / 'stored.rivet').write_text((REPO / 'framework/stored.rivet').read_text())
    done = subprocess.run([rivet(), 'build', str(folder)], capture_output=True, text=True)
    if done.returncode != 0:
        raise SystemExit(done.stdout + done.stderr)
    return (folder / 'build/luau/main.luau').read_text()


def program(library, folder):
    games = [('program', 'judge'), ('older', 'older')]
    parts = [f"local function {name}({NAMES})\n{built(library, folder / game, (HERE / game / 'main.rivet').read_text())}\nend\n" for name, game in games]
    return ''.join(parts) + (HERE / 'storm.luau').read_text()


def run(path, mode, first, last):
    ran = subprocess.run([LUAU, '-O2', str(path), '-a', mode, str(first), str(last)], capture_output=True, text=True, timeout=3000)
    return ran.stdout + ran.stderr


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument('mode', choices=['storms', 'plug', 'edges', 'week'])
    ask.add_argument('count', type=int, nargs='?', default=1)
    ask.add_argument('--from', type=int, default=1, dest='first')
    ask.add_argument('--library', default=str(REPO / 'framework/worlds.rivet'))
    given = ask.parse_args()
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        path = folder / 'storm.luau'
        path.write_text(program(Path(given.library).read_text(), folder))
        parts = min(os.cpu_count() or 1, given.count)
        each = [(given.first + i * given.count // parts, given.first + (i + 1) * given.count // parts - 1) for i in range(parts)]
        with ThreadPoolExecutor(parts) as pool:
            for said in pool.map(lambda e: run(path, given.mode, *e), each):
                print(said, end='')


if __name__ == '__main__':
    main()
