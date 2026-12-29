"""Runs the judge's wars: four servers, a cloud where a tenth of everything goes wrong, and who counts.

    python3 tests/sector/run.py [wars] [--library <a sector.rivet>]    # 100 wars unless given

It builds `judge/` with `framework/sector.rivet` as a file of its own, so the compiler needs no new build.
"""
import argparse, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
LUAU = os.environ.get('RIVET_LUAU') or str(Path.home() / f".cache/rivet-luau/{(REPO / 'tools/luau-version').read_text().strip()}/build/luau")
NAMES = 'game, workspace, task, Instance, typeof, Vector3, math, os, print, warn'


def rivet():
    if os.environ.get('RIVET'):
        return os.environ['RIVET']
    built = [REPO / f'compiler/target/{kind}/rivet' for kind in ('release', 'debug')]
    return str(max((b for b in built if b.exists()), key=lambda b: b.stat().st_mtime))


def program(library, folder, game='judge', more='', stored=None):
    """The judge's game and the cloud, as one Luau file without its first and last war."""
    library = library or (REPO / 'framework/sector.rivet').read_text()
    main = (HERE / game / 'main.rivet').read_text().replace('use rivet.sector.', 'use sector.')
    (folder / 'main.rivet').write_text(main + more)
    (folder / 'sector.rivet').write_text(library.replace('use rivet.stored.', 'use stored.'))
    (folder / 'stored.rivet').write_text(stored or (REPO / 'framework/stored.rivet').read_text())
    built = subprocess.run([rivet(), 'build', str(folder)], capture_output=True, text=True)
    if built.returncode != 0:
        raise SystemExit(built.stdout + built.stderr)
    luau = (folder / 'build/luau/main.luau').read_text()
    return f'local function rivet_game({NAMES}): any\n{luau}\nend\n' + (HERE / 'cloud.luau').read_text()


def wars(text, folder, first, last, name='part'):
    path = folder / f'{name}-{first}.luau'
    path.write_text(f'local FROM, TO = {first}, {last}\nlocal SECONDS, FAULTS = nil, nil\n' + text)
    ran = subprocess.run([LUAU, '-O2', str(path)], capture_output=True, text=True, timeout=1500)
    return ran.stdout + ran.stderr


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument('wars', type=int, nargs='?', default=100)
    ask.add_argument('--library', default=str(REPO / 'framework/sector.rivet'))
    given = ask.parse_args()
    with tempfile.TemporaryDirectory() as folder:
        folder = Path(folder)
        text = program(Path(given.library).read_text(), folder)
        parts = min(os.cpu_count() or 1, given.wars)
        each = [(1 + i * given.wars // parts, (i + 1) * given.wars // parts) for i in range(parts)]
        with ThreadPoolExecutor(parts) as pool:
            for said in pool.map(lambda e: wars(text, folder, *e), each):
                print(said, end='')


if __name__ == '__main__':
    main()
