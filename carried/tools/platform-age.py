#!/usr/bin/env python3
"""Print today's date, how old the platform log is, and whether the tests run on the newest Luau
and the compiler is built with the newest stable Rust.

Run at session start (see .claude/settings.json). It only informs: it never
fails the session, and it says so loudly when it cannot read the log.
"""
import datetime
import os
import re
import sys

STALE_AFTER_DAYS = 7


def main() -> int:
    root = os.environ.get("CLAUDE_PROJECT_DIR") or os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))
    )
    path = os.path.join(root, "platform", "log.md")
    today = datetime.datetime.now(datetime.timezone.utc).date()
    print(f"Today is {today.isoformat()} (UTC).")
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
    except OSError as err:
        print(f"PLATFORM LOG UNREADABLE: {path}: {err}. "
              "Treat every Luau and Roblox fact as unchecked.")
        return 0
    head = re.match(r"---\n(.*?)\n---", text, re.S)
    fields = dict(re.findall(r"^(\w+):\s*\"?([^\"\n]*)\"?\s*$", head.group(1), re.M)) if head else {}
    try:
        checked = datetime.date.fromisoformat(fields["checked"])
    except (KeyError, ValueError):
        print("PLATFORM LOG HAS NO VALID 'checked' DATE. "
              "Treat every Luau and Roblox fact as unchecked.")
        return 0
    age = (today - checked).days
    print(f"Platform log: Luau {fields.get('luau', '?')}, Roblox {fields.get('roblox', '?')}, "
          f"last checked {checked.isoformat()} ({age} days ago).")
    if age > STALE_AFTER_DAYS:
        print(f"THE PLATFORM LOG IS STALE. Luau and Roblox ship every week, so about "
              f"{age // 7} releases of each may be missing. Run the watch in "
              "docs/platform-watch.md before relying on any Luau or Roblox fact.")
    else:
        print("Take Luau and Roblox facts from platform/log.md or the live source, not from memory.")
    tests_on(root, fields.get("luau", ""))
    built_with(root, fields.get("rust", ""))
    return 0


def version(text):
    """A release such as "0.748" or "1.100.0" as a tuple that orders as the releases do, or None."""
    return tuple(int(p) for p in text.split(".")) if re.fullmatch(r"\d+(\.\d+)*", text) else None


def tests_on(root, newest):
    """Says which Luau the tests run on (tools/luau-version), and loudly when the log knows a newer one."""
    try:
        with open(os.path.join(root, "tools", "luau-version"), encoding="utf-8") as f:
            pinned = f.read().strip()
    except OSError as err:
        print(f"TOOLS/LUAU-VERSION UNREADABLE: {err}. Which Luau the tests run on is not known.")
        return
    if version(pinned) and version(newest) and version(pinned) < version(newest):
        print(f"THE TESTS RUN ON LUAU {pinned}, BUT {newest} IS OUT. Move them as docs/platform-watch.md "
              "says, \"Keeping the tests on the newest Luau\"; it is a small change of its own and blocks nothing.")
    else:
        print(f"The tests run on Luau {pinned} (tools/luau-version); `sh tools/build-luau.sh` builds it.")


def built_with(root, newest):
    """Says which Rust builds the compiler (rust-toolchain.toml), and loudly when the log knows a newer stable one."""
    try:
        with open(os.path.join(root, "rust-toolchain.toml"), encoding="utf-8") as f:
            found = re.search(r'^channel\s*=\s*"([^"]*)"', f.read(), re.M)
    except OSError as err:
        print(f"RUST-TOOLCHAIN.TOML UNREADABLE: {err}. Which Rust builds the compiler is not known.")
        return
    pinned = found.group(1) if found else ""
    if version(pinned) and version(newest) and version(pinned) < version(newest):
        print(f"THE COMPILER IS BUILT WITH RUST {pinned}, BUT {newest} IS OUT. Move it as docs/platform-watch.md "
              "says, \"Keeping the compiler on the newest Rust\"; it is a small change of its own and blocks nothing.")
    else:
        print(f"The compiler is built with Rust {pinned or '?'} (rust-toolchain.toml); rustup fetches it when it is missing.")


if __name__ == "__main__":
    sys.exit(main())
