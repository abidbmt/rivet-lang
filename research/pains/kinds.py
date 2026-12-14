# Sorts each cloned repository into one kind: game, library, framework or tool.
#
#   game       a game, a game's template, or a whole game feature laid out as a place (ServerScriptService, StarterPlayer)
#   framework  what a game is built inside: services and controllers, an ECS, a scheduler, a lifecycle
#   tool       runs outside the game: a compiler, sync tool, linter, Studio plugin, CLI, language server, a runtime
#   library    a package a game requires for one job (the rest)
#
# The rules read the repository's name, the start of its README, its manifests and project files, and its main
# language (from code.py's counts). Where they are wrong, kinds-hand.tsv says the kind by hand, with a reason.
# Run as: python3 kinds.py /tmp/rc/repos out/code.json   (writes kinds.tsv)
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pains import SKIP_DIRS

here = os.path.dirname(os.path.abspath(__file__))
TOOL_WORDS = re.compile(r'\b(plugins?|compiler|transpiler|transformer|cli|command[- ]line|lsp|language server|linter|lint|formatter|'
                        r'sync(ing)? tool|vs ?code|extension|bundler|minifier|obfuscat\w*|decompil\w*|disassembl\w*|interpreter|'
                        r'runtime|emulator|parser|lexer|syntax highlight\w*|package manager|toolchain|rojo|devtools?|debugger|'
                        r'profiler|benchmark(ing)? tool|test runner|type ?checker|discord bot|website|docs site|generator)\b', re.I)
FRAME_WORDS = re.compile(r'\b(framework|ecs|entity[- ]component|services? and controllers|dependency injection|game ?framework|'
                         r'scheduler|lifecycle|archetype)\b', re.I)
GAME_WORDS = re.compile(r'\b(game|games|obby|simulator|tycoon|rpg|mmorpg|shooter|fps|tower defen[cs]e|roguelike|minigames?|'
                        r'battle ?royale|horror|racing|template|boilerplate|starter kit|place file|playable|my game|our game)\b', re.I)
PLACE_SERVICES = re.compile(r'"(ServerScriptService|StarterPlayer|StarterGui|ReplicatedFirst|StarterPack|Workspace|Lighting)"')
PLUGIN_CODE = re.compile(r'\bplugin:(CreateToolbar|CreateDockWidgetPluginGui|CreatePluginAction|GetMouse|SetSetting|GetSetting)\b|PluginToolbar')


def readme(p):
    for f in sorted(os.listdir(p)):
        if f.lower().startswith('readme'):
            try: t = open(os.path.join(p, f), errors='replace').read(6000)
            except OSError: return ''
            t = re.sub(r'<[^>]+>|!\[[^\]]*\]\([^)]*\)|\[!\[.*?\]\(.*?\)\]\(.*?\)|```.*?```', ' ', t, flags=re.S)
            t = re.sub(r'\[([^\]]*)\]\([^)]*\)', r'\1', t)
            t = re.sub(r'[#*_>`|=-]+', ' ', t)
            return ' '.join(t.split())[:400]
    return ''


def features(p):
    f = dict(manifest=None, place=False, plugin=False)
    for name in ('wally.toml', 'pesde.toml'):
        fp = os.path.join(p, name)
        if os.path.exists(fp):
            m = re.search(r'^\s*name\s*=\s*"([^"]+)"', open(fp, errors='replace').read(), re.M)
            if m: f['manifest'] = name.split('.')[0] + ':' + m.group(1)
    pj = os.path.join(p, 'package.json')
    if not f['manifest'] and os.path.exists(pj):
        m = re.search(r'"name"\s*:\s*"([^"]+)"', open(pj, errors='replace').read())
        if m: f['manifest'] = 'npm:' + m.group(1)
    for dp, dn, fn in os.walk(p):
        dn[:] = [x for x in dn if x not in SKIP_DIRS]
        for x in fn:
            fp = os.path.join(dp, x)
            if x.endswith('project.json'):
                t = open(fp, errors='replace').read()
                if len(PLACE_SERVICES.findall(t)) >= 2 and 'test' not in x.lower() and 'dev' not in x.lower(): f['place'] = True
            elif x.endswith(('.lua', '.luau')) and not f['plugin']:
                try:
                    if PLUGIN_CODE.search(open(fp, errors='replace').read()): f['plugin'] = True
                except OSError: pass
    return f


def rule(name, text, f, c):
    luau, ts = c.get('luau', 0), c.get('ts', 0)
    other = sum(v for k, v in c.get('other', {}).items() if k != '.ts' or not c.get('rbxts'))
    if c.get('rbxts'): ts = max(ts, 1)
    words = name.replace('-', ' ').replace('_', ' ') + ' ' + text
    if other > 2 * (luau + ts) and other > 200: return 'tool', 'mostly another language'
    if f['plugin'] and re.search(r'plugin', words, re.I): return 'tool', 'a Studio plugin'
    if f['place'] and not f['manifest']: return 'game', 'a place project and no package'
    if FRAME_WORDS.search(words): return 'framework', 'says framework, ECS or scheduler'
    if GAME_WORDS.search(name) or (GAME_WORDS.search(text[:200]) and f['place']): return 'game', 'says game'
    if TOOL_WORDS.search(name) or TOOL_WORDS.search(text[:160]): return 'tool', 'says tool'
    return 'library', 'the rest'


def main(root, code_path):
    code = json.load(open(code_path))
    hand = {}
    hp = os.path.join(here, 'kinds-hand.tsv')
    if os.path.exists(hp):
        for l in open(hp):
            if l.strip() and not l.startswith('#'):
                r, k, why = (l.rstrip('\n').split('\t') + ['', ''])[:3]
                hand[r.lower()] = (k, why)
    rows = []
    for d in sorted(os.listdir(root)):
        p = os.path.join(root, d)
        if not os.path.isdir(os.path.join(p, '.git')) or d not in code: continue
        c = code[d]; text = readme(p); f = features(p)
        k, why = rule(d.split('_', 1)[-1], text, f, c)
        if d.lower() in hand: k, why = hand[d.lower()][0], 'by hand: ' + hand[d.lower()][1]
        lang = 'roblox-ts' if c.get('rbxts') and c.get('ts', 0) > c.get('luau', 0) else 'luau'
        rows.append((d, k, lang, c.get('luau', 0), c.get('ts', 0), why, f['manifest'] or '', int(f['place']), int(f['plugin']), text[:160]))
    with open(os.path.join(here, 'kinds.tsv'), 'w') as o:
        o.write('repository\tkind\tlanguage\tluau_lines\tts_lines\twhy\tmanifest\tplace\tplugin\treadme\n')
        for r in rows: o.write('\t'.join(str(x).replace('\t', ' ') for x in r) + '\n')
    from collections import Counter
    print(Counter((r[1], r[2]) for r in rows))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
