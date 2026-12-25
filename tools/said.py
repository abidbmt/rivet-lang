#!/usr/bin/env python3
"""The owner's words, each with where it is kept, so none is forgotten.

    python3 tools/said.py unheard <ids>     # which of these messages it hasn't, by the ends of their ids
    python3 tools/said.py take <files>      # pages of threads and the chat, the list of their points, answers on a page
    python3 tools/said.py add <thread> <time> <id> < words    # one message, from a page too short to be saved
    python3 tools/said.py open              # what has no place yet, and what else the pages show
    python3 tools/said.py mark <id> <place> # a row, a page, "answered" or "no point"
    python3 tools/said.py threads < lines   # the threads that are new or changed: id|open|title, or id|resolved|title

`take` reads what `read_thread` and `read_project_chat` gave (limit 100: such
a page is saved to a file by itself, a shorter one is not), the list of the
owner's points, and what `db_list` saved of a page they answer on. It keeps
every message of the owner's, every choice on a card and every note.

`open` looks for each sentence in the list of their points and, six words in a
row, in the pages that quote them (their feedback on a game, briefs, results,
notes), and prints those that stand nowhere. Each is judged once: it gets a row
or a line on a page, or a mark that it needs none. It also names a place that is gone, a card without
an answer, a page that is missing between two reads, and a build that a thread
handed over and the owner's page doesn't name.

`threads` keeps every thread it knew, since `stale.py` tells by them what a
page still calls running.

The words stay in the project's folder, overhaul/said/. They never go into the
repository, which is public.
"""

import glob
import html
import json
import os
import re
import sys

FOLDER = os.environ.get("RIVET_FOLDER", "/mnt/project-files/rivet/overhaul")
STORE = f"{FOLDER}/said/said.json"
# A sentence shorter than this says no point of its own: "Okay thanks".
WORDS = 4


def plain(text):
    return re.sub(r"[^a-z0-9]+", " ", text.lower().replace("’", "").replace("'", "")).strip()


def saved(path):
    """What a tool gave: the text of its saved result."""
    with open(path, encoding="utf-8") as file:
        text = file.read()
    try:
        parts = json.loads(text)
        return "".join(p.get("text", "") for p in parts) if isinstance(parts, list) else text
    except ValueError:
        return text


def page(text):
    """The messages of a thread's page or the chat's, or nothing."""
    start = text.find('{"', text.find("ends it:") + 1)
    if start < 0 or '"messages"' not in text:
        return None
    got = json.JSONDecoder().raw_decode(text[start:])[0]
    return got if "messages" in got else None


def rows(text):
    """The quotes in the first column of the owner's points."""
    quotes = []
    for row in re.findall(r"<row [^>]*>(.*?)</row>", text, re.S):
        cell = re.search(r"<cell [^>]*>(.*?)</cell>", row, re.S)
        words = html.unescape(re.sub(r"<[^>]+>", "", cell[1])) if cell else ""
        for quote in re.findall(r"“([^”]+)”", words):
            quotes += [q for q in map(plain, re.split(r"…|\.\.\.|\[[^\]]*\]", quote)) if len(q) > 5]
    return quotes


def own_words(body):
    """What the owner wrote, without the lines they answer and the names of files they sent."""
    body = re.sub(r"<untrusted-uploads.*", "", body, flags=re.S)
    return "\n".join(l for l in body.split("\n") if not l.startswith((">", "<!--", '@"'))).strip()


def sentences(words):
    parts = re.split(r"(?<=[.!?])\s+|\n+", words)
    return [p.strip() for p in parts if len(plain(p).split()) >= WORDS]


def notes(text):
    """What the owner wrote on a page with fields to answer in: (id, when, words) of each note."""
    for line in filter(None, text.split("\n")):
        of = json.loads(line)
        for field in ("note", "re"):
            if words := of["data"].get(field):
                yield f"{of['id']}:{field}", of["updatedAt"][:19] + "Z", words


class Kept:
    """Where the owner's sentences stand: a row of their points, or a page that quotes them word for word."""

    PAGES = ("said/*.md", "plan.md", "notes.md", "briefs/*.md", "trials/*/owner-*.md", "trials/*/result.md")
    # Nobody reads it whole, so what stands there alone is as good as forgotten.
    UNREAD = "briefs/common-in-full.md"
    RUN = 6

    def __init__(self, quotes):
        self.quotes, self.pages = quotes, {}
        for path in sorted(p for part in self.PAGES for p in glob.glob(f"{FOLDER}/{part}") if not p.endswith(self.UNREAD)):
            with open(path, encoding="utf-8", errors="replace") as file:
                self.pages[os.path.relpath(path, FOLDER)] = f" {plain(file.read())} "

    def place(self, sentence):
        if any(q in plain(sentence) or plain(sentence) in q for q in self.quotes):
            return "row"
        words = plain(sentence).split()
        runs = [f" {' '.join(words[i:i + self.RUN])} " for i in range(max(1, len(words) - self.RUN + 1))]
        return next((p for p, text in self.pages.items() if any(r in text for r in runs)), None)


class Store:
    def __init__(self):
        # Of each thread: until when it was read, and the newest build it handed over.
        self.said, self.read, self.builds, self.cards, self.quotes = {}, {}, {}, {}, []
        if os.path.exists(STORE):
            with open(STORE, encoding="utf-8") as file:
                self.__dict__.update(json.load(file))

    def keep(self):
        os.makedirs(os.path.dirname(STORE), exist_ok=True)
        with open(STORE + ".new", "w", encoding="utf-8") as file:
            json.dump(self.__dict__, file, ensure_ascii=False, indent=1, sort_keys=True)
        os.replace(STORE + ".new", STORE)

    def hear(self, id, at, where, words):
        if words and id not in self.said:
            self.said[id] = {"at": at, "in": where, "words": words, "kept": "", "answered": False}
            return 1
        return 0

    def take(self, got, where):
        messages, new = got["messages"], 0
        replies = [m["created_at"] for m in messages if m["author"] != "user" and not m["body"].startswith('{"')]
        for m in messages:
            if m["author"] == "user":
                new += self.hear(m["id"], m["created_at"], where, own_words(m["body"]))
                if m["id"] in self.said and any(at > m["created_at"] for at in replies):
                    self.said[m["id"]]["answered"] = True
            elif m["body"].startswith('{"'):
                said = json.loads(m["body"])
                if said.get("tool") == "ask_decision":
                    card = said["decision"]
                    self.cards.setdefault(m["id"], {}).update(
                        at=m["created_at"], question=card["question"], options=[o["label"] for o in card["options"]], **{"in": where})
                elif said.get("tool") in ("decide", "close_decision"):
                    card = self.cards.setdefault(said.get("decision_id") or said.get("message_id"), {})
                    card["chose"] = said.get("option_index", -1)
                    if said.get("chosen_by"):
                        new += self.hear(m["id"], m["created_at"], where, f"(on a card) {said['decision_id']} #{said['option_index']}")
        for m in messages:
            # The thread's first message collects every file of its thread, under its own old time.
            if m["author"] != "user" and m["id"] != where:
                names = [os.path.basename(o.get("ref") or "") for o in m.get("attached_outputs", [])]
                names += re.findall(r"[\w-]+\.rbxl", "" if m["body"].startswith('{"') else m["body"])
                for name in names:
                    if name.endswith(".rbxl") and [m["created_at"], name] > self.builds.get(where, []):
                        self.builds[where] = [m["created_at"], name]
        return new


def take(store, paths):
    pages = {}
    for path in paths:
        text = saved(path)
        got = page(text)
        if got and got["messages"]:
            pages.setdefault(got.get("thread_id") or "chat", []).append(got)
        elif "<row " in text:
            store.quotes = rows(text)
            print(f"The list of their points: {len(store.quotes)} quotes")
        elif '"updatedAt"' in text:
            new = sum(store.hear(id, at, "their answers on a page", words) for id, at, words in notes(text))
            print(f"Answers on a page: {new} are new")
        else:
            print(f"{path}: no messages, no points and no answers")
    for where, many in pages.items():
        new = sum(store.take(got, where) for got in many)
        times = [m["created_at"] for got in many for m in got["messages"]]
        oldest = min(many, key=lambda got: min(m["created_at"] for m in got["messages"]))
        until = store.read.get(where)
        store.read[where] = max(max(times), until or "")
        # The pages of one thread are taken together, from the newest back to where the last run ended.
        missing = f"; read on with cursor {oldest['cursor']}" if oldest.get("has_more") and until and min(times) > until else ""
        print(f"{where}: {new} of the owner's are new{missing}")
    for m in store.said.values():
        # A choice says its card's words once the card is known.
        if m["words"].startswith("(on a card) ") and (card := store.cards.get(m["words"].split()[3], {})).get("question"):
            m["words"] = f"(on a card) {card['question'].rstrip('?')}: {card['options'][card['chose']]}"


def show(store):
    kept, waiting = Kept(store.quotes), []
    for id, m in store.said.items():
        if not m["kept"]:
            # A question needs an answer, everything else a place.
            places = [(s, "answered" if m["answered"] and s.endswith("?") else kept.place(s))
                      for s in sentences(m["words"]) or [m["words"]]]
            left = [s for s, place in places if not place]
            if not left:
                m["kept"] = ", ".join(sorted({place for _, place in places}))
            else:
                waiting.append((m["at"], id, m, left, len(left) < len(places)))
    print(f"{len(store.said)} messages, {len(waiting)} without a place:")
    for at, id, m, left, rest in sorted(waiting):
        print(f"\n{id if ':' in id else id[-6:]}  {at[:16]}  {m['in'] if ' ' in m['in'] else m['in'][-22:]}{'  the rest is kept' if rest else ''}\n  " + "\n  ".join(left))
    print()
    for id, m in store.said.items():
        for place in m["kept"].split(", "):
            if place.endswith(".md") and not os.path.exists(os.path.join(FOLDER, place)):
                print(f"{id[-6:]} is kept in {place}, which is gone")
    for id, card in store.cards.items():
        if "chose" not in card:
            print(f"No answer since {card['at'][:16]}, in {card['in'][-22:]}: {card['question']}")
    with open(f"{FOLDER}/trials/whole/play.md", encoding="utf-8") as own:
        told = own.read()
    with open(f"{os.path.dirname(FOLDER)}/games/places.json", encoding="utf-8") as file:
        theirs = {game: of["owner"]["built"].replace(" ", "T") for game, of in json.load(file).items()}
    for where, (at, build, *shown) in store.builds.items():
        # A later build of the same game is the owner's already.
        if build not in told and not shown and not at < theirs.get(re.split(r"[-.]", build)[0], ""):
            print(f"{build}, handed over {at[:16]} in {where[-22:]}: play.md doesn't name it")
            store.builds[where] = [at, build, True]


def threads(text):
    """Write down what is new of the threads: each by the end of its id, open or resolved, and its title."""
    path = f"{FOLDER}/said/threads.tsv"
    with open(path, encoding="utf-8") as file:
        known = dict(line.rstrip("\n").split("\t", 1) for line in file if line.strip())
    for line in filter(None, map(str.strip, text.split("\n"))):
        id, state, title = (part.strip() for part in line.split("|", 2))
        if state not in ("open", "resolved"):
            sys.exit(f"open or resolved, not {state}: {line}")
        id = next((tail for tail in known if id.endswith(tail) or tail.endswith(id)), id)
        if known.get(id) != f"{state}\t{title}":
            print(f"{title}: {state}" + ("" if id in known else ", new"))
            known[id] = f"{state}\t{title}"
    with open(path + ".new", "w", encoding="utf-8") as file:
        file.writelines(f"{id}\t{rest}\n" for id, rest in known.items())
    os.replace(path + ".new", path)


def main():
    store, asked = Store(), sys.argv[1:]
    if asked[:1] == ["take"] and asked[1:]:
        take(store, [p for a in asked[1:] for p in (sorted(glob.glob(a)) or [a])])
    elif asked[:1] == ["add"] and len(asked) == 4:
        store.hear(asked[3], asked[2], asked[1], own_words(sys.stdin.read()))
    elif asked[:1] == ["mark"] and len(asked) == 3:
        ids = [id for id in store.said if id.endswith(asked[1])]
        if len(ids) != 1:
            sys.exit(f"{len(ids)} messages end in {asked[1]}")
        store.said[ids[0]]["kept"] = asked[2]
    elif asked[:1] == ["unheard"] and asked[1:]:
        print("\n".join(a for a in asked[1:] if not any(id.endswith(a) for id in store.said)) or "It has them all")
    elif asked == ["open"]:
        show(store)
    elif asked == ["threads"]:
        return threads(sys.stdin.read())
    else:
        sys.exit(__doc__)
    store.keep()


if __name__ == "__main__":
    main()
