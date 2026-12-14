# Lists the files most like their kind of project, for trying Rivet's syntax on real code (research/real-code.md):
# for each kind, the mean form profile of its projects (counts per 1,000 lines, as report.py makes them), and the
# licensed files of 80 to 250 lines whose own profile is closest to it by cosine, one file per project.
#
# Run as: python3 pick.py out/forms.json out/files.json [how many per kind, 12]
import csv, json, math, os, sys

here = os.path.dirname(os.path.abspath(__file__))
KINDS = ['game', 'library', 'framework', 'tool']
SKIP = ('name.', 'table.items')          # names and list items say more about size than about form


def profile(forms, lines):
    return {k: v * 1000 / lines for k, v in forms.items() if not k.startswith(SKIP)}


def cosine(a, b):
    dot = sum(v * b.get(k, 0) for k, v in a.items())
    na = math.sqrt(sum(v * v for v in a.values())); nb = math.sqrt(sum(v * v for v in b.values()))
    return dot / (na * nb) if na and nb else 0


def main(forms_path, files_path, n=12):
    forms = json.load(open(forms_path)); files = json.load(open(files_path))
    kinds = {r['repository']: r for r in csv.DictReader(open(os.path.join(here, '..', 'pains', 'kinds.tsv')), delimiter='\t')}
    for kind in KINDS:
        repos = [d for d, a in forms.items() if kinds[d]['language'] == 'luau' and kinds[d]['kind'] == kind
                 and a['lines'] >= 300]
        mean = {}
        for d in repos:
            for k, v in profile(forms[d]['forms'], forms[d]['lines']).items():
                mean[k] = mean.get(k, 0) + v / len(repos)
        scored = sorted(((cosine(profile(f['forms'], f['lines']), mean), f) for f in files
                         if f['repo'] in repos and 80 <= f['lines'] <= 250), key=lambda t: -t[0])
        print(f'## {kind}s')
        seen = set()
        for score, f in scored:
            if f['repo'] in seen: continue
            seen.add(f['repo'])
            print(f"{score:.3f}  {f['lines']:4}  {forms[f['repo']]['license']:12}  {f['repo']}/{f['path']}")
            if len(seen) >= n: break
        print()


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 12)
