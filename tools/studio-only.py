#!/usr/bin/env python3
"""What only Roblox Studio has: whether compiler/roblox/studio-only.txt is still right.

    python3 tools/studio-only.py          # asks Roblox about each beta of the list; fails when one may be out
    python3 tools/studio-only.py --new    # and names each beta feature Studio has on now that the list lacks

Rivet warns of whatever the list names, so a line that stays after Roblox gave the thing to players is a wrong warning.
Two signs say that a beta is over: its post is retitled "[Full Release]" or edited, and Roblox switches its flag off for
Studio, as it did with FFlagUIParticlesBetaFeature. Either is only a sign: read the post, then take the lines out, or
move the day it was last read.
"""
import datetime, json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIST = os.path.join(ROOT, "compiler/roblox/studio-only.txt")
FLAGS = "https://clientsettingscdn.roblox.com/v2/settings/application/PCStudioApp"


def fetch(url):
    """The JSON at `url`, or None when it can't be read."""
    got = subprocess.run(["curl", "-sSfL", "--retry", "2", "--max-time", "60", url], capture_output=True, text=True)
    try:
        return json.loads(got.stdout) if got.returncode == 0 else None
    except json.JSONDecodeError:
        return None


def betas():
    """Each beta of the list: its name, post, the day it was read, and its flag."""
    with open(LIST, encoding="utf-8") as f:
        return [line[5:].strip().split(" | ") for line in f if line.startswith("beta ")]


def main():
    answer = fetch(FLAGS)
    if answer is None:
        sys.exit(f"could not read Roblox's flags for Studio, {FLAGS}")
    flags = answer["applicationSettings"]
    wrong = 0

    for name, post, read, flag in betas():
        topic = fetch(f"https://devforum.roblox.com/t/{post}.json")
        signs = []
        if topic is None:
            signs.append("its post could not be read")
        else:
            edited = topic["post_stream"]["posts"][0]["updated_at"][:10]
            if "[Studio Beta]" not in topic["title"]:
                signs.append(f'its post is now "{topic["title"]}"')
            if edited > read:
                signs.append(f"its post was edited on {edited}, after it was read")
        if flags.get(f"FFlag{flag}") != "True":
            signs.append(f"FFlag{flag} is {flags.get(f'FFlag{flag}', 'gone')} for Studio")
        wrong += bool(signs)
        print(f"{name}: {'; '.join(signs) or 'still a beta'} (https://devforum.roblox.com/t/{post})")

    if "--new" in sys.argv[1:]:
        known = {f"FFlag{b[3]}" for b in betas()}
        on = [k for k, v in flags.items() if re.fullmatch(r"FFlag\w+BetaFeature\d*", k) and v == "True"]
        print("\nOther beta features on in Studio:", ", ".join(sorted(k[5:] for k in on if k not in known)))

    if wrong:
        print(f"\nRead each post named above, then correct {os.path.relpath(LIST, ROOT)}: a full release takes its "
              f"lines out, and anything else moves the day it was read to {datetime.date.today()}.")
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
