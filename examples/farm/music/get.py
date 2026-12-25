"""Fetches the recorded notes the farm's music is played with: VSCO 2 Community Edition, CC0.
python3 get.py <folder>"""

import json
import os
import re
import sys
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

FROM = "https://raw.githubusercontent.com/sgossner/VSCO-2-CE/SFZ/"


def fetch(name):
    if not os.path.exists(name):
        with urllib.request.urlopen(FROM + urllib.parse.quote(name), timeout=60) as answer:
            data = answer.read()
        os.makedirs(os.path.dirname(name) or ".", exist_ok=True)
        with open(name, "wb") as file:
            file.write(data)


def notes_of(instrument):
    """Each recorded note of an instrument: its file, and for which keys and how hard a touch it is."""
    fetch(instrument + ".sfz")
    text = re.sub(r"//.*", "", open(instrument + ".sfz", encoding="latin1").read())
    base = re.search(r"default_path=([^\r\n]*)", text)
    notes = []
    for region in text.split("<region>")[1:]:
        note = dict(re.findall(r"(\w+)=([^\r\n=]+?)(?=\s+\w+=|\s*[\r\n]|$)", region))
        note["path"] = ((base[1].strip() if base else "") + note["sample"].strip()).replace("\\", "/")
        notes.append(note)
    return notes


if __name__ == "__main__":
    source = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "farm.py")).read()
    os.makedirs(sys.argv[1], exist_ok=True)
    os.chdir(sys.argv[1])
    every = sorted(set(re.findall(r'"(UprightPiano|Timpani|\w+(?:Sus|SusVib|Trem|Vib))"', source)))
    index = {name: notes_of(name) for name in every}
    with ThreadPoolExecutor(12) as threads:
        list(threads.map(fetch, {note["path"] for notes in index.values() for note in notes}))
    with open("idx.json", "w") as file:
        json.dump(index, file, indent=1)
    print(len(index), "instruments")
