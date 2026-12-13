# Part of research/real-code (2026-12-13). From npm-collect.py's output, writes npm-repos.txt: one GitHub repository per
# line, each repository the newest version of an npm package names, once, leaving out those already counted in
# repos.txt (scanned.md) or discord-repos.txt (scanned-discord.md). Packages that name no GitHub repository are
# counted from their tarball instead (npm-tarballs.py).
# Run as: python3 npm-repos.py <npm.json>
import json, os, re, sys
here = os.path.dirname(os.path.abspath(__file__))

def github(url):
    if not url: return None
    m = re.search(r'github\.com[/:]([\w.-]+)/([\w.-]+?)(?:\.git)?(?:[/#?].*)?$', url.strip())
    if m: return f'{m.group(1)}/{m.group(2)}'
    m = re.match(r'^(?:github:)?([\w.-]+)/([\w.-]+)$', url.strip())  # npm's "owner/name" shorthand
    return f'{m.group(1)}/{m.group(2)}' if m else None

# Three packages the plan names, roblox-ts's and Flamework's own, whose npm entry names no repository in any version;
# their repositories were found by hand and checked with git ls-remote on 2026-12-13.
KNOWN = {'@flamework/components': 'rbxts-flamework/components', '@flamework/networking': 'rbxts-flamework/networking',
         '@rbxts/compiler-types': 'roblox-ts/compiler-types'}

def repo_of(o):
    return KNOWN.get(o['name']) or github(o.get('repo')) or github(o.get('homepage'))

if __name__ == '__main__':
    pk = json.load(open(sys.argv[1]))['packages']
    counted = set()
    for f in ('repos.txt', 'discord-repos.txt'):
        counted |= {l.strip().lower() for l in open(os.path.join(here, f)) if l.strip()}
    repos = {}
    for o in pk:
        r = repo_of(o) if not o.get('unpublished') else None
        if r: repos.setdefault(r.lower(), r)
    new = sorted((v for k, v in repos.items() if k not in counted), key=str.lower)
    open(os.path.join(here, 'npm-repos.txt'), 'w').write('\n'.join(new) + '\n')
    print(f'{len(pk)} packages, {sum(1 for o in pk if repo_of(o))} name a GitHub repository, {len(repos)} repositories, '
          f'{len(repos) - len(new)} already counted, {len(new)} to clone')
