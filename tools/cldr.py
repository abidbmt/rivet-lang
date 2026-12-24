#!/usr/bin/env python3
"""Writes what Rivet knows of each language Roblox translates into, from CLDR.

    python3 tools/cldr.py

Reads CLDR 48.0.0 (github.com/unicode-org/cldr-json, the tag below) and writes:

    framework/language.rivet     `Language`, `Plural`, and each language's plural rules, number
                                 signs, grouping, list words and short ordinals, for rivet.text
    compiler/src/text/cldr.rs    each language's name and code, the plural categories a whole
                                 count takes in it, and whether CLDR gives it a short ordinal,
                                 for the checks of a `text` block

The languages are Roblox's (creator-docs 922ac3d7, production/localization/language-codes.md),
one case each: English for en-us and en-gb, Spanish for es-es and es-mx. Counts are whole, so a
plural rule is CLDR's with i = n and v, w, f, t, c and e all 0. Digits are 0 to 9 in every
language, as CLDR's `latn` numbers write them.
"""

import json
import os
import re
import sys
import unicodedata
import urllib.request

TAG = "48.0.0"
BASE = f"https://raw.githubusercontent.com/unicode-org/cldr-json/{TAG}/cldr-json"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Each language: its case, CLDR's locale, and the subtags of Roblox's locale ids that read it.
LANGUAGES = [
    ("Albanian", "sq", ["sq"]),
    ("Arabic", "ar", ["ar"]),
    ("Bengali", "bn", ["bn"]),
    ("Bokmal", "nb", ["nb", "no"]),
    ("Bosnian", "bs", ["bs"]),
    ("Bulgarian", "bg", ["bg"]),
    ("Burmese", "my", ["my"]),
    ("ChineseSimplified", "zh", ["zh-cn", "zh-hans", "zh-sg", "zh"]),
    ("ChineseTraditional", "zh-Hant", ["zh-tw", "zh-hant", "zh-hk", "zh-mo"]),
    ("Croatian", "hr", ["hr"]),
    ("Czech", "cs", ["cs"]),
    ("Danish", "da", ["da"]),
    ("Dutch", "nl", ["nl"]),
    ("English", "en", ["en"]),
    ("Estonian", "et", ["et"]),
    ("Filipino", "fil", ["fil", "tl"]),
    ("Finnish", "fi", ["fi"]),
    ("French", "fr", ["fr"]),
    ("Georgian", "ka", ["ka"]),
    ("German", "de", ["de"]),
    ("Greek", "el", ["el"]),
    ("Hindi", "hi", ["hi"]),
    ("Hungarian", "hu", ["hu"]),
    ("Indonesian", "id", ["id"]),
    ("Italian", "it", ["it"]),
    ("Japanese", "ja", ["ja"]),
    ("Kazakh", "kk", ["kk"]),
    ("Khmer", "km", ["km"]),
    ("Korean", "ko", ["ko"]),
    ("Latvian", "lv", ["lv"]),
    ("Lithuanian", "lt", ["lt"]),
    ("Malay", "ms", ["ms"]),
    ("Polish", "pl", ["pl"]),
    ("Portuguese", "pt", ["pt"]),
    ("Romanian", "ro", ["ro"]),
    ("Russian", "ru", ["ru"]),
    ("Serbian", "sr", ["sr"]),
    ("Sinhala", "si", ["si"]),
    ("Slovak", "sk", ["sk"]),
    ("Slovenian", "sl", ["sl"]),
    ("Spanish", "es", ["es"]),
    ("Swedish", "sv", ["sv"]),
    ("Thai", "th", ["th"]),
    ("Turkish", "tr", ["tr"]),
    ("Ukrainian", "uk", ["uk"]),
    ("Vietnamese", "vi", ["vi"]),
]

CATEGORIES = ["zero", "one", "two", "few", "many", "other"]


def fetch(path):
    with urllib.request.urlopen(f"{BASE}/{path}") as r:
        return json.load(r)


def fetch_or_none(path):
    try:
        return fetch(path)
    except Exception:
        return None


# ---- Plural rules, for whole counts ----

def plural_base(locale):
    return locale.split("-")[0] if locale != "zh-Hant" else "zh"


def relation(text):
    """`n % 10 = 2..4` as (operand, modulus, negated, [(low, high)])."""
    m = re.fullmatch(r"\s*([niwvftce])\s*(?:%\s*(\d+))?\s*(!=|=)\s*([\d.,]+)\s*", text)
    if not m:
        raise ValueError(f"can't read {text!r}")
    op, mod, eq, ranges = m.groups()
    rs = []
    for part in ranges.split(","):
        if ".." in part:
            lo, hi = part.split("..")
            rs.append((int(lo), int(hi)))
        else:
            rs.append((int(part), int(part)))
    return (op, int(mod) if mod else None, eq == "!=", rs)


def parse_rule(rule):
    """A rule as a list of `or`s, each a list of `and`ed relations."""
    rule = rule.split("@")[0].strip()
    if not rule:
        return None
    return [[relation(r) for r in part.split(" and ")] for part in rule.split(" or ")]


def known(rel):
    """A relation's value for every whole count, when its operand is always 0; else None."""
    op, mod, negated, ranges = rel
    if op in "nI" or op == "i":
        return None
    hit = any(lo <= 0 <= hi for lo, hi in ranges)
    return hit != negated


def simplify(rule):
    """The rule with what's known for whole counts taken out: None for never, [] for always."""
    ors = []
    for ands in rule:
        kept = []
        never = False
        for rel in ands:
            k = known(rel)
            if k is None:
                kept.append(rel)
            elif not k:
                never = True
                break
        if never:
            continue
        if not kept:
            return []
        ors.append(kept)
    return ors if ors else None


def holds(rule, n):
    if rule == []:
        return True
    if rule is None:
        return False
    for ands in rule:
        ok = True
        for op, mod, negated, ranges in ands:
            v = n % mod if mod else n
            hit = any(lo <= v <= hi for lo, hi in ranges)
            if hit == negated:
                ok = False
                break
        if ok:
            return True
    return False


def rivet_relation(rel, alone):
    """A relation as a Rivet test; `alone` when nothing is joined to it, so it needs no parentheses."""
    op, mod, negated, ranges = rel
    v = f"i % {mod}" if mod else "i"
    tests = []
    for lo, hi in ranges:
        if lo == hi:
            tests.append((f"{v} == {lo}", f"{v} != {lo}"))
        else:
            tests.append((f"{v} >= {lo} and {v} <= {hi}", None))
    if negated:
        if len(tests) == 1 and tests[0][1]:
            return tests[0][1]
        if all(t[1] for t in tests):
            return " and ".join(t[1] for t in tests)
        inner = " or ".join(t[0] for t in tests)
        return f"not ({inner})"
    if len(tests) == 1:
        return tests[0][0]
    inner = " or ".join(t[0] for t in tests)
    return inner if alone else f"({inner})"


def rivet_rule(rule):
    parts = []
    for ands in rule:
        alone = len(rule) == 1 and len(ands) == 1
        rs = [rivet_relation(r, alone) for r in ands]
        parts.append(" and ".join(rs))
    return " or ".join(parts)


def rules_of(table, locale):
    raw = table.get(plural_base(locale), {"pluralRule-count-other": ""})
    out = {}
    for key, rule in raw.items():
        cat = key.rsplit("-", 1)[1]
        if cat == "other":
            continue
        r = parse_rule(rule)
        if r is None:
            continue
        r = simplify(r)
        if r is None:
            continue
        out[cat] = r
    return out


def reachable(rules):
    """The categories whole counts reach, in CLDR's order, `other` last."""
    seen = set()
    probes = list(range(0, 12_000)) + [100_000, 10**6, 1_000_001, 2 * 10**6, 10**7, 10**9]
    for n in probes:
        seen.add(category(rules, n))
    return [c for c in CATEGORIES if c in seen]


def category(rules, n):
    for c in CATEGORIES[:-1]:
        if c in rules and holds(rules[c], n):
            return c
    return "other"


def plural_fn(name, doc, table):
    groups = {}
    order = []
    for case, locale, _ in LANGUAGES:
        rules = rules_of(table, locale)
        key = json.dumps({c: rules[c] for c in CATEGORIES if c in rules})
        if key not in groups:
            groups[key] = (rules, [])
            order.append(key)
        groups[key][1].append(case)
    biggest = max(order, key=lambda k: len(groups[k][1]))
    arms = [k for k in order if k != biggest] + [biggest]
    lines = doc + [f"pub fn {name}(n: int, language: Language = .English) -> Plural {{"]
    lines.append("    let i = math.abs(n)")
    lines.append("")
    lines.append("    match language {")
    for key in arms:
        rules, cases = groups[key]
        pat = "_" if key == biggest else " | ".join(cases)
        cats = [c for c in CATEGORIES[:-1] if c in rules]
        if not cats:
            lines.append(f"        {pat} => .Other")
            continue
        lines.append(f"        {pat} => {{")
        for j, c in enumerate(cats):
            cond = rivet_rule(rules[c]) if rules[c] else "true"
            word = "if" if j == 0 else "} else if"
            lines.append(f"            {word} {cond} {{")
            lines.append(f"                .{c.capitalize()}")
        lines.append("            } else {")
        lines.append("                .Other")
        lines.append("            }")
        lines.append("        }")
    lines.append("    }")
    lines.append("}")
    return lines


# ---- Numbers ----

def numbers_of(locale):
    d = fetch(f"cldr-numbers-full/main/{locale}/numbers.json")
    n = d["main"][locale]["numbers"]
    sym = n["symbols-numberSystem-latn"]
    pattern = n["decimalFormats-numberSystem-latn"]["standard"].split(";")[0]
    whole = pattern.split(".")[0]
    groups = whole.split(",")
    primary = len(groups[-1]) if len(groups) > 1 else 0
    secondary = len(groups[-2]) if len(groups) > 2 else primary
    return {
        "decimal": sym["decimal"],
        "group": sym["group"],
        "minimum": int(n.get("minimumGroupingDigits", "1")),
        "primary": primary,
        "secondary": secondary,
    }


def lists_of(locale):
    # English lists as en-GB does, "Ana, Bo and Cy", as rivet.text always has; en (US) puts a
    # comma before "and".
    locale = "en-GB" if locale == "en" else locale
    d = fetch(f"cldr-misc-full/main/{locale}/listPatterns.json")
    p = d["main"][locale]["listPatterns"]["listPattern-type-standard"]
    return p


def rivet_string(s):
    """A Rivet expression for `s`: a string, or a join with utf8.char for spaces that don't show."""
    parts = []
    buf = ""
    for ch in s:
        if ch != " " and unicodedata.category(ch) in ("Zs", "Cf", "Zl", "Zp"):
            if buf:
                parts.append('"' + buf + '"')
                buf = ""
            parts.append(f"utf8.char({ord(ch)})")
        elif ch in '"\\{}':
            buf += "\\" + ch
        else:
            buf += ch
    if buf or not parts:
        parts.append('"' + buf + '"')
    return " + ".join(parts) if len(parts) > 1 else parts[0]


def by_value(name, doc, ret, values, default_of=None):
    """`fn name(language) -> ret`, one arm per value, the most common last as `_`."""
    groups = {}
    order = []
    for (case, _, _), v in zip(LANGUAGES, values):
        if v not in groups:
            groups[v] = []
            order.append(v)
        groups[v].append(case)
    biggest = max(order, key=lambda v: len(groups[v]))
    lines = doc + [f"pub fn {name}(language: Language) -> {ret} {{", "    match language {"]
    for v in [v for v in order if v != biggest] + [biggest]:
        pat = "_" if v == biggest else " | ".join(groups[v])
        lines.append(f"        {pat} => {v}")
    lines += ["    }", "}"]
    return lines


# ---- Ordinals ----

def ordinal_of(locale, table):
    """How CLDR's `%digits-ordinal` writes a whole number in this language, as (prefix,
    {category: suffix}), or None where it gives none, or none this can read."""
    d = fetch_or_none(f"cldr-rbnf/rbnf/{locale}.json")
    if d is None:
        return None
    sets = {}

    def walk(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if isinstance(k, str) and k.startswith("%") and isinstance(v, list):
                    sets[k] = v
                walk(v)

    walk(d)
    name = "%digits-ordinal"
    for _ in range(4):
        rules = sets.get(name)
        if rules is None:
            return None
        plain = [r for r in rules if r[0] not in ("-x", "x.x")]
        if any(r[0] != "0" for r in plain) or len(plain) != 1:
            return None
        text = plain[0][1].rstrip(";")
        m = re.fullmatch(r"=(%[\w-]+)=", text)
        if m:
            name = m.group(1)
            continue
        m = re.fullmatch(r"(.*?)=#,##(?:,##)?0=(.*)", text)
        if not m:
            return None
        prefix, after = m.groups()
        if "%%" in after or "=" in after or "%%" in prefix:
            return None
        sel = re.fullmatch(r"(.*?)\$\(ordinal,(.*)\)\$(.*)", after)
        if sel:
            before, choices, rest = sel.groups()
            suffixes = {c: before + t + rest for c, t in re.findall(r"(\w+)\{([^}]*)\}", choices)}
        else:
            suffixes = {"other": after}
        return (prefix, suffixes)
    return None


def main():
    plurals = fetch("cldr-core/supplemental/plurals.json")["supplemental"]["plurals-type-cardinal"]
    ordinals = fetch("cldr-core/supplemental/ordinals.json")["supplemental"]["plurals-type-ordinal"]
    numbers = [numbers_of(locale) for _, locale, _ in LANGUAGES]
    lists = [lists_of(locale) for _, locale, _ in LANGUAGES]
    ords = [ordinal_of(locale, ordinals) for _, locale, _ in LANGUAGES]

    out = [
        "-- Roblox's 46 languages, and how each writes numbers, plurals, lists and ordinals, for rivet.text. Written by",
        f"-- tools/cldr.py from CLDR {TAG} (github.com/unicode-org/cldr-json): change that, not this.",
        "--",
        "--     use rivet.language.{language_of_locale}",
        "--",
        "--     print(language_of_locale(\"es-mx\"))      -- Spanish",
        "",
        "-- The languages Roblox translates a game into, one case each (creator-docs 922ac3d7,",
        "-- production/localization/language-codes.md).",
        "pub enum Language {",
    ]
    out += [f"    {case}" for case, _, _ in LANGUAGES]
    out += ["}", ""]
    out += [
        "-- Which form of a word a count takes, by CLDR's plural rules: `One` for `1 egg`, `Other` for",
        "-- `2 eggs`. A language has `Other` and some of the rest.",
        "pub enum Plural {",
        "    Zero",
        "    One",
        "    Two",
        "    Few",
        "    Many",
        "    Other",
        "}",
        "",
    ]
    # Roblox's locale id to a language.
    out += [
        "-- The language of a Roblox locale id, such as `es-mx` or `zh-tw`; nil for one Roblox doesn't",
        "-- translate into.",
        "pub fn language_of_locale(locale: string) -> Language? {",
        "    let id = string.lower(locale)",
        "",
    ]
    long = [(case, sub) for case, _, subs in LANGUAGES for sub in subs if "-" in sub]
    for case, sub in long:
        out += [f'    if id == "{sub}" or string.sub(id, 1, {len(sub) + 1}) == "{sub}-" {{', f"        return .{case}", "    }", ""]
    out += ['    let head = string.match(id, "^%a+") ?? ""', "", "    match head {"]
    for case, _, subs in LANGUAGES:
        short = [s for s in subs if "-" not in s]
        if short:
            out.append(f"        {' | '.join(json.dumps(s) for s in short)} => .{case}")
    out += ["        _ => nil", "    }", "}", ""]

    out += plural_fn(
        "plural_of",
        ["-- The category a whole count takes in a language: `plural_of(2, .Polish)` is `.Few`."],
        plurals,
    )
    out.append("")
    out += plural_fn(
        "ordinal_plural_of",
        ["-- The category a place takes in a language, for its ordinal: 2 is `.Two` in English, for `2nd`."],
        ordinals,
    )
    out.append("")
    out += by_value(
        "decimal_sign",
        ["-- What a language writes between a number's whole part and the rest."],
        "string",
        [rivet_string(n["decimal"]) for n in numbers],
    )
    out.append("")
    out += by_value(
        "group_sign",
        ["-- What a language writes between groups of digits."],
        "string",
        [rivet_string(n["group"]) for n in numbers],
    )
    out.append("")
    out += by_value(
        "grouping",
        [
            "-- How a language groups a whole number's digits: the group nearest the point, those before",
            "-- it, and how many digits a number needs before it is grouped at all.",
        ],
        "(int, int, int)",
        [f"({n['primary']}, {n['secondary']}, {n['minimum'] + n['primary']})" for n in numbers],
    )
    out.append("")
    out += by_value(
        "list_two",
        ["-- What a language writes between the two names of a list of two."],
        "string",
        [rivet_string(l["2"].replace("{0}", "").replace("{1}", "")) for l in lists],
    )
    out.append("")
    out += by_value(
        "list_more",
        ["-- What a language writes between names of a longer list, all but the last two."],
        "string",
        [rivet_string(l["middle"].replace("{0}", "").replace("{1}", "")) for l in lists],
    )
    out.append("")
    out += by_value(
        "list_last",
        ["-- What a language writes between the last two names of a longer list."],
        "string",
        [rivet_string(l["end"].replace("{0}", "").replace("{1}", "")) for l in lists],
    )
    out.append("")
    # Ordinals: a prefix, and a suffix by the place's category.
    out += [
        "-- What a language writes before and after a place for its short ordinal, as CLDR's",
        "-- `%digits-ordinal` writes it (the masculine form, where it has forms), by the place's",
        "-- category; nil where CLDR gives no short ordinal.",
        "pub fn ordinal_parts(place: Plural, language: Language) -> (string, string)? {",
        "    match language {",
    ]
    groups = {}
    order = []
    for (case, _, _), o in zip(LANGUAGES, ords):
        key = json.dumps(o, ensure_ascii=False)
        if key not in groups:
            groups[key] = (o, [])
            order.append(key)
        groups[key][1].append(case)
    none_key = json.dumps(None)
    for key in [k for k in order if k != none_key] + ([none_key] if none_key in groups else []):
        o, cases = groups[key]
        pat = "_" if key == none_key else " | ".join(cases)
        if o is None:
            out.append(f"        {pat} => nil")
            continue
        prefix, suffixes = o
        if list(suffixes) == ["other"]:
            out.append(f"        {pat} => ({rivet_string(prefix)}, {rivet_string(suffixes['other'])})")
            continue
        out.append(f"        {pat} => {{")
        out.append("            let after = match place {")
        for c in CATEGORIES[:-1]:
            if c in suffixes:
                out.append(f"                {c.capitalize()} => {rivet_string(suffixes[c])}")
        out.append(f"                _ => {rivet_string(suffixes['other'])}")
        out.append("            }")
        out.append("")
        out.append(f"            ({rivet_string(prefix)}, after)")
        out.append("        }")
    if none_key not in groups:
        out.append("        _ => nil")
    out += ["    }", "}"]
    with open(os.path.join(ROOT, "framework", "language.rivet"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")

    # The compiler's table.
    rs = [
        f"//! Written by tools/cldr.py from CLDR {TAG}: change that, not this.",
        "",
        "/// A language a `text` block can be in: its case of `Language`, CLDR's code",
        "/// for it, the plural categories a whole count takes in it, and whether CLDR",
        "/// gives it a short ordinal.",
        "pub struct Lang {",
        "    pub name: &'static str,",
        "    pub code: &'static str,",
        "    pub plurals: &'static [&'static str],",
        "    pub ordinal: bool,",
        "}",
        "",
        "pub const LANGUAGES: &[Lang] = &[",
    ]
    for (case, locale, _), o in zip(LANGUAGES, ords):
        cats = reachable(rules_of(plurals, locale))
        names = ", ".join(f'"{c.capitalize()}"' for c in cats)
        rs.append(f'    Lang {{ name: "{case}", code: "{locale}", plurals: &[{names}], ordinal: {"true" if o else "false"} }},')
    rs.append("];")
    os.makedirs(os.path.join(ROOT, "compiler", "src", "text"), exist_ok=True)
    with open(os.path.join(ROOT, "compiler", "src", "text", "cldr.rs"), "w", encoding="utf-8") as f:
        f.write("\n".join(rs) + "\n")
    print(f"{len(LANGUAGES)} languages from CLDR {TAG}")
    for (case, locale, _), o in zip(LANGUAGES, ords):
        print(case, reachable(rules_of(plurals, locale)), "ordinal" if o else "-")


if __name__ == "__main__":
    sys.exit(main())
