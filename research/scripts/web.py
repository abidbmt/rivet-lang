#!/usr/bin/env python3
"""How the collection's code calls web services through HttpService (pain 53, research/web.md).

    python3 research/scripts/web.py /tmp/rc/repos research/pains/kinds.tsv > research/out/web.tsv
    python3 research/scripts/web.py /tmp/rc/repos research/pains/kinds.tsv --lines "a key in code" > research/out/web-keys.txt
    python3 research/scripts/web.py /tmp/rc/repos research/pains/kinds.tsv --hosts > research/out/web-hosts.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, with comments taken out (block comments too), it counts lines:

    a request           `RequestAsync(`, or `GetAsync(` or `PostAsync(` called on a name the file
                        binds to HttpService (`local Http = game:GetService("HttpService")`,
                        TypeScript's `HttpService.`), so a data store's GetAsync is not one
    to this computer    a line of a file with a request that names `localhost` or `127.0.0.1`:
                        a Studio plugin talking to a program on the same computer
    a secret            `GetSecret(`, Roblox's secrets store
    a key in code       a string written out, 20 characters or more with no space, given to a
                        name or a field called a key, a token, a secret, a password or a webhook
                        (`API_KEY = "..."`), or a Discord webhook's address written out
    a key in a header   `Authorization`, `x-api-key`, `apikey` or `Bearer` set in a file with a
                        request: a key put into the request by hand
    a key made text     `"Bearer " ..`, `` `Bearer {`` or `Bearer ${` in a file with a request: text
                        made from a key, which Roblox's Secret refuses (`..`) or turns into
                        `Secret(name)` (`{}`)
    an answer decoded   `JSONDecode(` in a file with a request
    an answer cast      the same with `::` or ` as ` on its line: a type written for an answer,
                        not checked
    a status read       `.StatusCode`, `.Success` or `.StatusMessage` read in a file with a
                        request
    a retry             `retry`, `retries`, `attempt`, `tries` or `backoff` in a file with a
                        request
    a budget            `429`, `Retry-After`, `exceeded limit`, `rate limit`, `per minute`,
                        `throttle` or `500` beside `minute` in a file with a request
    a web library       a require or an import of one, outside the library and its copies:
                        HttpPromise, red-blox's Fetch, ratplier's http, requestly, http-queue,
                        @rbxts/fetch, simpoll, a webhook library, openai.luau, PlayFab, Supabase,
                        Firestore or Firebase, Trello, LogSnag, ClanLabs, Clanware's Justice,
                        GameAnalytics, Metrik, jwt, neturl

A row a project, then totals and the number of projects with each, then the same for the
projects research/pains/kinds.tsv calls games. With `--lines NAME`, each line one count found,
with its project and path, instead, any string of 20 characters or more cut to its first 4 so no
key is copied; with `--hosts`, each host a file with a request names in a written-out address,
with the projects and files that name it.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
KINDS_FILE = sys.argv[2] if len(sys.argv) > 2 and not sys.argv[2].startswith("--") else None
LINES = sys.argv[sys.argv.index("--lines") + 1] if "--lines" in sys.argv else None
HOSTS = "--hosts" in sys.argv
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|\.lune|\.lpm|target|dist|out|vendor|"
    r"extern)$", re.I)
SKIP_INSTALLED = re.compile(r"^(_Index|Packages|DevPackages|ServerPackages|roblox_packages|lune_packages)$")
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT_LUAU = re.compile(r"--.*$")
COMMENT_TS = re.compile(r"(?<!:)//.*$")
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

BIND = re.compile(r"\b(?:local\s+)?(\w+)\s*(?::\s*\w+\s*)?=\s*(?:game:GetService\(\s*[\"']HttpService[\"']\s*\)|"
                  r"game\.HttpService\b|game:FindService\(\s*[\"']HttpService[\"']\s*\)|"
                  r"(?:Services|services)\.HttpService\b)")
TS_IMPORT = re.compile(r"\bHttpService\b[^\n]*\bfrom\s*[\"']@rbxts/services[\"']|\bimport\s*\{[^}]*\bHttpService\b")
REQUEST_ANY = re.compile(r"\bRequestAsync\s*\(|\bRequestAsync\s*,")
LOCAL_HOST = re.compile(r"\blocalhost\b|127\.0\.0\.1")
SECRET = re.compile(r"\bGetSecret\s*\(")
KEY_NAME = r"(?:api_?key|apikey|token|secret|password|webhook(?:_?url)?|auth(?:orization)?_?key|access_?key|private_?key)"
KEY_IN_CODE = re.compile(r"\b\w*" + KEY_NAME + r"\w*\s*[:=]\s*[\"'`]([A-Za-z0-9_.-]{20,})[\"'`]", re.I)
WEBHOOK = re.compile(r"https?://(?:\w+\.)?discord(?:app)?\.com/api/webhooks/\d+/[\w-]{20,}")
KEY_HEADER = re.compile(r"[\"'\[]\s*(?:Authorization|x-api-key|apikey|api-key)\s*[\"'\]]|\bAuthorization\s*[=:]|\bBearer\b", re.I)
KEY_TEXT = re.compile(r"[\"']Bearer\s+[\"']\s*\.\.|`Bearer\s+\{|`Bearer\s+\$\{|[\"']Bearer\s+[\"']\s*\+")
DECODE = re.compile(r"\bJSONDecode\s*\(")
CAST = re.compile(r"::|\bas\s+[A-Z{\w]")
STATUS = re.compile(r"\.(StatusCode|Success|StatusMessage)\b")
RETRY = re.compile(r"\b\w*(retry|retries|attempt|tries|backoff)\w*\b", re.I)
BUDGET = re.compile(r"\b429\b|Retry-After|exceeded limit|rate[ _-]?limit|per[ _-]?minute|\bthrottl|\b500\b[^\n]*minute", re.I)
# A web library, by the name a require or an import gives it, and the projects that are it or a
# copy of it: a library's requires of its own files are not a use.
LIBRARY_HOMES = [
    (r"\bHttpPromise\b", {"Quenty_NevermoreEngine"}),
    (r"\bFetch\b|red-blox/fetch", {"red-blox_Util", "AcurrzDev_rbxts-redblox-ts"}),
    (r"ratplier/http", {"ratplier_http"}),
    (r"\brequestly\b", {"femphilic_requestly"}),
    (r"http-queue|\bHttpQueue\b", {"ddavness_roblox-http-queue"}),
    (r"@rbxts/fetch", {"phasenull_rbxts-fetch"}),
    (r"\bsimpoll\b", {"VirtualButFake_simpoll"}),
    (r"\bWebhook\b|discord-webhook|SimpleDiscord", {"dgxo_Webhook", "synergence_discord-webhook",
                                                      "vision-core-dev_Vision.Roblox.SimpleDiscord"}),
    (r"\bopenai\b", {"Naymmmm_openai.luau"}),
    (r"PlayFab", {"grilme99_RobloxPlayFabSDK"}),
    (r"[Ss]upabase", {"Waffle0823_Roblox-Supabase"}),
    (r"[Ff]irestore|[Ff]irebase", {"evilbocchi_rbxts-rofirestore"}),
    (r"[Tt]rello", {"ddavness_RBXTS-trello"}),
    (r"[Ll]og[Ss]nag", {"ClubiNew_rbxts-logsnag"}),
    (r"clan-labs|ClanLabs", {"Asmeili_rbxts-clan-labs"}),
    (r"justice-sdk", {"Clanware-Innovations_justice-lua-sdk"}),
    (r"GameAnalytics|gameanalytics", {"GameAnalytics_GA-SDK-ROBLOX", "tacheometry_rbxts-gameanalytics",
                                      "frrazer_GA-SDK-ROBLOX-TS"}),
    (r"@metrik|metrik-tech", {"metrik-tech_sdk"}),
    (r"@rbxts/jwt|jwt-luau", {"metrik-tech_jwt-luau"}),
    (r"neturl|NetUrl", {"tacheometry_rbxts-neturl"}),
]
# The module a line requires or imports: what is inside `require(...)`, or the `from "..."` string.
REQUIRED = re.compile(r"\brequire\s*\(([^\n]*)\)|\bfrom\s*[\"']([^\"']+)[\"']|\bimport\s*[\"']([^\"']+)[\"']")


def web_library(name, line):
    for m in REQUIRED.finditer(line):
        module = next(g for g in m.groups() if g is not None)
        for pattern, homes in LIBRARY_HOMES:
            if name not in homes and re.search(pattern, module):
                return True
    return False


URL = re.compile(r"https?://([A-Za-z0-9.-]+\.[A-Za-z]{2,}|localhost|127\.0\.0\.1)")
LONG_STRING = re.compile(r"([\"'`])([^\"'`\s]{4})[^\"'`\s]{16,}([\"'`])")
ORDER = ["a request", "to this computer", "a secret", "a key in code", "a key in a header", "a key made text",
         "an answer decoded", "an answer cast", "a status read", "a retry", "a budget", "a web library"]


def projects(root):
    for name in sorted(os.listdir(root)):
        if name in ENGINES:
            continue
        path = os.path.join(root, name)
        if name == "npm":
            for pkg in sorted(os.listdir(path)):
                if os.path.isdir(os.path.join(path, pkg)):
                    yield f"npm/{pkg}", os.path.join(path, pkg)
        elif os.path.isdir(path):
            yield name, path


def files(path, npm=False):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_INSTALLED.match(d) and (not SKIP_DIR.match(d) or (npm and d == "out"))]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def requests_in(lines, ts):
    """The numbers of the lines that send a request."""
    names = {"HttpService"}
    for line in lines:
        m = BIND.search(line)
        if m:
            names.add(m.group(1))
    call = re.compile(r"\b(?:" + "|".join(sorted(re.escape(n) for n in names)) + r")\s*[:.]\s*(?:GetAsync|PostAsync)\s*\(")
    found = set()
    for number, line in enumerate(lines, 1):
        if REQUEST_ANY.search(line) or call.search(line):
            found.add(number)
    return found


def key_in_code(line):
    """A key written out: letters and digits both, and not a NAME_IN_CAPITALS."""
    for m in KEY_IN_CODE.finditer(line):
        value = m.group(1)
        if re.search(r"\d", value) and re.search(r"[A-Za-z]", value) and not re.fullmatch(r"[A-Z0-9_]+", value):
            return True
    return bool(WEBHOOK.search(line))


def masked(line):
    return LONG_STRING.sub(lambda m: f"{m.group(1)}{m.group(2)}…{m.group(3)}", line.strip())[:200]


def main():
    kind_of = {}
    if KINDS_FILE:
        for line in open(KINDS_FILE, encoding="utf-8").read().split("\n")[1:]:
            cells = line.split("\t")
            if len(cells) > 1:
                kind_of[cells[0]] = cells[1]
    if not LINES and not HOSTS:
        print("project\tkind\t" + "\t".join(ORDER))
    totals, having = collections.Counter(), collections.Counter()
    game_totals, game_having = collections.Counter(), collections.Counter()
    games = sum(1 for k in kind_of.values() if k == "game")
    hosts = collections.defaultdict(set)
    host_files = collections.Counter()
    for name, path in projects(REPOS):
        count = collections.Counter()
        for f in files(path, name.startswith("npm/")):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000:
                continue
            ts = f.endswith((".ts", ".tsx"))
            text = BLOCK_TS.sub("", text) if ts else BLOCK_LUAU.sub("", text)
            lines = [(COMMENT_TS if ts else COMMENT_LUAU).sub("", line) for line in text.split("\n")]
            sends = requests_in(lines, ts)
            if ts and sends and not TS_IMPORT.search(text) and "HttpService" not in text:
                sends = set()
            web = bool(sends)
            if HOSTS and web:
                for line in lines:
                    for host in URL.findall(line):
                        hosts[host.lower()].add(name)
                        host_files[host.lower()] += 1
            for number, line in enumerate(lines, 1):
                if not line.strip():
                    continue
                hits = {
                    "a request": number in sends,
                    "to this computer": web and bool(LOCAL_HOST.search(line)),
                    "a secret": bool(SECRET.search(line)),
                    "a key in code": key_in_code(line),
                    "a key in a header": web and bool(KEY_HEADER.search(line)),
                    "a key made text": web and bool(KEY_TEXT.search(line)),
                    "an answer decoded": web and bool(DECODE.search(line)),
                    "an answer cast": web and bool(DECODE.search(line)) and bool(CAST.search(line.split("JSONDecode", 1)[1])),
                    "a status read": web and bool(STATUS.search(line)),
                    "a retry": web and bool(RETRY.search(line)),
                    "a budget": web and bool(BUDGET.search(line)),
                    "a web library": web_library(name, line),
                }
                for k in ORDER:
                    if hits[k]:
                        count[k] += 1
                        if LINES == k:
                            print(f"{name}\t{os.path.relpath(f, path)}:{number}\t{masked(line)}")
        if LINES or HOSTS or not count["a request"] and not count["a secret"] and not count["a key in code"]:
            continue
        print("\t".join([name, kind_of.get(name, "")] + [str(count[k]) for k in ORDER]))
        for k in ORDER:
            totals[k] += count[k]
            having[k] += bool(count[k])
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                game_having[k] += bool(count[k])
    if HOSTS:
        print("host\tprojects\tfiles\twhich")
        for host, names in sorted(hosts.items(), key=lambda kv: (-len(kv[1]), kv[0])):
            print(f"{host}\t{len(names)}\t{host_files[host]}\t{', '.join(sorted(names))}")
        return
    if LINES:
        return
    print()
    for k in ORDER:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in ORDER:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
