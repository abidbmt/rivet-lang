"""Random Rivet programs that check, end, and print what they do.

`make(rng, off)` gives one as a tree (tree.py). Every program has the same
types, names and small functions (`COMMON`), then functions of its own, called
at the end, whose lines read and change all of it. The names in `off` leave
kinds of code out, so a run can go past a bug it keeps finding.
"""

from pathlib import Path

from tree import Node, block, cases, from_text

COMMON = """
enum K: Scored {
    Low
    Mid
    High
    fn score(self) -> int {
        match self {
            Low => 1
            Mid => 5
            High => 9
        }
    }
}
enum E {
    A
    B(n: int)
    C(xs: [int], n: int)
    fn size(self) -> int {
        match self {
            A => 0
            B(n) => n
            C(xs, n) => xs.len() + n
        }
    }
}
value struct V: Scored {
    x: int
    y: int
    fn +(self, other: V) -> V {
        V(x: self.x + other.x, y: self.y - other.y)
    }
    fn flip(self) -> V {
        V(x: self.y, y: self.x)
    }
    fn score(self) -> int {
        self.x * 2 + self.y
    }
}
var truth = true
var never_so = false
var g0 = 3
let gl: [int] = [5, 1, 4]
let gm: [int: int] = [2: 7]
struct P: Scored {
    a: int = 0
    b: int = 0
    xs: [int] = [1, 2]
    k: K = .Low
    e: E = .A
    v: V = V(x: 0, y: 0)
    o: int? = nil
    mate: Box[int]? = nil
    fn score(self) -> int {
        self.a * 2 + self.b
    }
    fn poke(self, n: int) -> int {
        self.a = (self.a + n) % 97
        gl.push(n % 5)
        self.b
    }
    fn turn(self) {
        let a = self.a
        self.a = self.b
        self.b = a
        self.k = if self.k == .Low { .High } else { .Low }
        self.e = .B(a)
    }
    fn with(self, n: int) -> P {
        self.b = n % 97
        self
    }
}
trait Scored {
    fn score(self) -> int
    fn twice(self) -> int {
        self.score() * 2
    }
}
struct Box[T] {
    item: T
    count: int = 0
    fn swap(self, item: T) -> T {
        let old = self.item
        self.item = item
        self.count += 1
        old
    }
}
entity struct Spark {
    at: int
    n: int = 1
    lit: bool = false
    mark: int? = nil
    k: K = .Mid
}
enum Goal {
    Idle
    Hunt(foe: int, since: int)
    Rest(ends: int)
}
struct Foe {
    x: int
    hp: int = 5
    goal: Goal = .Idle
}
let foes: [Foe] = []
let ups: [int] = [4]
let downs: [int] = [7]
enum Door {
    Shut -> Open | Locked
    Open(by: int) -> Shut
    Locked(key: int) -> Shut
}
struct House {
    door: Door = .Shut
    rooms: int = 1
}
let hall = House()
struct Kit {
    way: Way = Way()
    p: P = P(a: 3)
    gold: Box[int] = Box(item: 8)
}
struct Way {
    at: V = V(x: 1, y: 2)
    n: int = 6
    legs: [int] = [3]
}
let kit = Kit()
let tiles: [V: int] = [:]
let seen: Set[int] = Set([3])
let gp = P(a: 1, b: 2)
let team: [P] = [gp, P(a: 5, b: 6, xs: [])]
let gb: Box[int] = Box(item: 1)
var hook: fn() -> int = || 0
fn unhook() {
    hook = || 1
    truth = not truth
    never_so = not never_so
}
fn same[T](x: T) -> T {
    x
}
fn any_int(x: any) -> int {
    x
}
fn any_maybe(x: any) -> int? {
    x
}
fn any_bool(x: any) -> bool {
    x
}
fn any_text(x: any) -> string {
    x
}
fn any_list(x: any) -> [int] {
    x
}
fn any_p(x: any) -> P {
    x
}
fn any_two(x: any) -> (int, int) {
    x
}
fn two_as_any(n: int) -> any {
    both(n)
}
fn pick[T](first: T, second: T, yes: bool) -> T {
    if yes { first } else { second }
}
fn best[T: Scored](items: [T], low: T) -> int {
    var top = low.score()
    for item in items {
        top = math.max(top, item.score() + item.twice())
    }
    top
}
fn at(xs: [int], i: int) -> int {
    if xs.len() == 0 { return -1 }
    xs[(i % xs.len()) + 1]
}
fn total(xs: [int]) -> int {
    var sum = 0
    for x in xs {
        sum += x
    }
    sum % 1009
}
fn three(a: int, b: int, c: int) -> int {
    a * 100 + b * 10 + c
}
fn bump(n: int) -> int {
    g0 = (g0 + n) % 1009
    g0
}
fn grow(xs: [int], n: int) -> int {
    if xs.len() < 30 { xs.push(n) }
    n
}
fn shrink(xs: [int]) -> int {
    xs.pop() ?? -3
}
fn mark(p: P, n: int) -> P {
    p.a = n % 97
    p
}
fn maybe(n: int) -> int? {
    g0 += 1
    if n % 3 == 0 { return nil }
    n
}
fn yes(n: int) -> bool {
    g0 = (g0 * 2 + n) % 101
    n % 2 == 0
}
fn apply(n: int, f: fn(int) -> int) -> int {
    f(n) + f(n + 1)
}
fn both(n: int) -> (int, int) {
    g0 += 1
    (n, g0)
}
fn slow(n: int) -> int {
    let before = g0
    await task.wait(n % 3 + 1)
    g0 += 1
    before + n
}
fn spark(n: int) -> Spark {
    if Spark.len() > 60 {
        for one in Spark {
            Spark.remove(one)
        }
    }
    Spark.add(at: n)
}
fn douse(s: Spark) -> int {
    Spark.remove(s)
    Spark.len()
}
fn check(n: int) -> Result[int, string] {
    if n % 4 == 0 { return Err("bad {n}") }
    Ok(n)
}
fn check_two(a: int, b: int) -> Result[int, string] {
    let first = try check(a)
    g0 = (g0 + 1) % 1009
    Ok(first - try check(b + g0))
}
fn add_foe(x: int) -> int {
    if foes.len() < 30 {
        foes.push(Foe(x: x, goal: .Rest(ends: x)))
    }
    foes.len()
}
fn rise(a: int, b: int) -> int {
    if ups.len() < 30 {
        ups.push(a)
        downs.push(b)
    }
    ups.len()
}
fn sum_all(first: int, rest: int...) -> int {
    var sum = first
    for x in rest {
        sum = sum * 2 % 1009 + x
    }
    sum
}
fn spread(n: int, by: int = 3, times: int = 2) -> int {
    n * by - times
}
struct Countdown: Iterator {
    left: int
    fn next(self) -> int? {
        if self.left <= 0 { return nil }
        self.left -= 1
        self.left + 1
    }
}
type Coins: int
fn worth(c: Coins) -> int {
    c * 2 // 3
}
let grid: [[int]] = [[1, 2], [3]]
let calls: [fn(int) -> int] = [|n| n + 1]
let kept: [int: P] = [1: gp]
fn seat(n: int) -> (int, string)? {
    g0 = (g0 + 1) % 1009
    if n % 3 == 0 { return nil }
    (n, "row {n}")
}
fn twice(turn: block(int)) {
    await turn(1)
    await turn(2)
}
event fn bell(n: int)
fn half(n: number) -> number {
    n / 2
}
fn member(n: int) -> P {
    team[(n % team.len()) + 1]
}
var chief = P(a: 3, b: 4)
fn crown(n: int) -> int {
    chief = if n % 2 == 0 { P(a: n % 97, b: 1) } else { member(n) }
    chief.a
}
fn swaps(text: string, xs: [int]) -> int {
    let (_, n) = string.gsub(text, "%d", |digit: string| {
        if xs.len() < 30 { xs.push(int.parse(digit) ?? 0) }
        "x"
    })
    n
}
struct Bag[T] {
    all: [T] = []
    fn put(self, thing: T) -> int {
        if self.all.len() < 30 { self.all.push(thing) }
        self.all.len()
    }
    fn take(self) -> T? {
        self.all.pop()
    }
}
let bag: Bag[int] = Bag(all: [2, 3])
let bytes = buffer.create(64)
var share = 0.5
fn add_to[T](xs: [T], thing: T) {
    if xs.len() < 30 { xs.push(thing) }
}
fn put_first[T](xs: [T], thing: T) {
    if xs.len() < 30 { table.insert(xs, 1, thing) }
}
fn last_of[T](xs: [T]) -> T? {
    xs.pop()
}
fn turn_over[T](xs: [T]) {
    for i in 1..xs.len() // 2 {
        let thing = xs[i]
        xs[i] = xs[xs.len() - i + 1]
        xs[xs.len() - i + 1] = thing
    }
}
fn store[T](found: [int: T], at: int, thing: T) {
    found[at] = thing
}
fn wire(n: int) -> int {
    n % 16 * 4
}
"""

# What a program that runs on the stand-in server has besides.
WORLD = """
tag struct Lamp: Part {
    power: int = 1
    lit: bool = false
    mark: int? = nil
    note: string = "n"
}
struct Lot {
    bid: int = 0
    by: [int] = []
    goal: Goal = .Idle
    @sent(nearest: 1 / 8)
    weight: number = 0
    @sent(never)
    secret: int = 7
}
struct Sold {
    bid: int = 0
    by: [int] = []
}
saved struct Bank {
    coins: int = 10
    items: [int] = [1]
    best: int? = nil
    lots: [Sold] = []
    seen: Set[int] = Set([])
}
player struct Stats {
    hits: int = 0
    runs: [int] = []
}
event fn rang(n: int)
synced var total_bid = 0
synced var lot = Lot()
client remote fn say(text: string) {
    print(text)
}
client {
    print("{total_bid} {lot.bid} {Stats.mine.hits}")
}
fn lamp(n: int) -> Lamp {
    Lamp.add(Part(Name: "L", Parent: workspace), power: n)
}
fn dim(l: Lamp) -> int {
    l.power -= 1
    l.power
}
fn unlamp(l: Lamp) -> int {
    let had = l.power
    Lamp.remove(l)
    had
}
fn pay(p: Player, n: int) -> int {
    let bank = Bank.of(p) ?? return 0
    bank.coins += n
    bank.coins
}
fn hit(p: Player) -> int {
    let stats = Stats.of(p) ?? return 0
    stats.hits += 1
    stats.runs.push(g0)
    stats.hits
}
fn in_text(n: int) -> string {
    if n == 0 { "0" } else { "{n}" }
}
fn lot_text() -> string {
    "{in_text(total_bid)} {in_text(lot.bid)} {lot.by.map(|n| in_text(n)).join(" ")} {lot.goal is .Idle} {math.round(lot.weight * 8)}"
}
fn all_text(p: Player) -> string {
    let stats = Stats.of(p) ?? return ""
    "{lot_text()} {in_text(stats.hits)} {stats.runs.map(|n| in_text(n)).join(" ")}"
}
let saw: [string: string] = [:]
@limit(text: 5000)
server remote fn sees(player: Player, text: string) {
    saw[player.Name] = text
}
client remote fn look() {
    let stats = Stats.mine
    let told = if lot.secret == 7 { "" } else { " and the secret" }
    sees("{lot_text()} {in_text(stats.hits)} {stats.runs.map(|n| in_text(n)).join(" ")}{told}")
}
fn compare(p: Player) {
    let first_sent = all_text(p)
    await task.wait(1)
    look(p)
    await task.wait(1)
    let last_sent = all_text(p)
    let shows = saw[p.Name] ?? return
    if first_sent == last_sent and shows != last_sent {
        print("WRONG: {p.Name} has {shows}, not {last_sent}")
    }
}
server remote fn ask(player: Player, n: int, xs: [int]) {
    total_bid += n % 50
    hear(player, n, xs, gp.e, Foe(x: n, goal: .Rest(ends: 4)))
}
fn deal(a: Player, b: Player, n: int) -> bool {
    await Bank.trade(a, b, |x, y| {
        if n % 3 == 0 {
            return
        }
        x.coins -= n
        y.coins += n
        y.items.push(n)
    })
}
"""

END = """
for f in foes {
    print("{f.x} {f.hp} {f.goal}")
}
"""

LITERALS = {
    "int": "0",
    "bool": "false",
    "string": '""',
    "int?": "nil",
    "[int]": "[]",
    "K": "K.Low",
    "E": "E.A",
    "V": "V(x: 0, y: 0)",
    "P": "gp",
}


def lit(type, text=None):
    return Node("lit", [text or LITERALS[type]], type)


def name(text, type):
    return Node("var", [text], type)


class Scope:
    """What the lines being written can use."""

    def __init__(self, names, result=None, loop=False, waits=False, depth=1, defer=False, ends=False):
        self.names = dict(names)
        self.result = result
        self.loop = loop
        self.waits = waits
        self.depth = depth
        self.defer = defer
        self.ends = ends  # whether a Lifetime can end these lines where they wait

    def inner(self, **change):
        keep = dict(result=self.result, loop=self.loop, waits=self.waits, depth=self.depth + 1, defer=self.defer, ends=self.ends)
        return Scope(self.names, **{**keep, **change})

    def value(self):
        """The same names for a function value, which can't wait."""
        return self.inner(result=None, loop=False, waits=False)

    def of(self, type, mutable=False):
        return [n for n, (t, m) in self.names.items() if t == type and (m or not mutable)]


GLOBALS = {
    "g0": ("int", True),
    "gl": ("[int]", False),
    "gm": ("[int: int]", False),
    "gp": ("P", False),
    "gb": ("Box[int]", False),
}
WORLD_GLOBALS = {"total_bid": ("int", True)}
ALWAYS = {"leaf", "literal"}  # what every program can fall back on


class Maker:
    table = "gm"  # the map there always is
    lists = ("gl", "gp.xs", "kit.way.legs", "bag.all")  # and the lists

    def __init__(self, rng, off=(), world=False):
        self.rng = rng
        self.world = world
        self.globals = {**GLOBALS, **(WORLD_GLOBALS if world else {})}
        self.off = set(off)
        self.count = 0
        self.fns = []
        self.heat = "heat" if "entity-field-n" in self.off else "n"
        self.head = 0 if "call-in-loop-head" in self.off else 1  # how deep a loop's first line goes
        self.made = {}
        self.weights = {}
        if world:  # a stop ends the test, so most programs have none
            self.weights = {n: rng.choice([0, 0, 0, 0.5]) for n in ("index", "grown-at", "team", "set-grown", "divide", "sure", "stop", "index-name", "divide-name")}
        self.again = rng.choice([0, 0.1, 0.3, 0.6])

    def fresh(self, letter):
        self.count += 1
        return f"{letter}{self.count}"

    def pick(self, options):
        """One of `(name, weight, make)`, by weight, but those named in `off`.

        Each program has some kinds of code more than others and some not at all, so two kinds
        that rarely meet do meet somewhere.
        """
        left = [o for o in options if self.takes(o[0])]
        for name, _, _ in left:
            if name not in self.weights:
                self.weights[name] = 1 if name in ALWAYS else self.rng.choice([0, 0, 0.5, 1, 1, 2, 6, 20])
        weights = [o[1] * self.weights[o[0]] for o in left]
        if not any(weights):
            weights = [o[1] for o in left]
        return self.rng.choices(left, weights)[0][2]()

    def takes(self, kind):
        return kind not in self.off

    # Expressions

    def call(self, type, *parts, **info):
        return Node("call", parts, type, **info)

    def lazy(self, type, *parts):
        return Node("lazy", parts, type)

    def value(self, type, s, d=2):
        make = {
            "int": self.int,
            "bool": self.bool,
            "string": self.string,
            "int?": self.maybe,
            "[int]": self.list,
            "K": self.plain,
            "E": self.case,
            "V": self.pair,
            "P": self.struct,
            "Spark": self.spark,
            "Lamp": self.lamp,
            "Player": self.player,
            "Bank": self.bank,
        }
        old = [n for n in self.made.get(type, ()) if self.fits(n, s)]
        if old and d > 0 and "again" not in self.off and self.rng.random() < self.again:
            return self.rng.choice(old).copy(anew=True)
        new = make[type](s, d)
        if new.kind == "call" and all(n.kind in ("call", "var", "lit") for n in new.walk()):
            self.made[type] = self.made.get(type, [])[-7:] + [new]
        return new

    def fits(self, node, s):
        """Whether a value already written can be written again here."""
        for n in node.walk():
            if n.info.get("waits") and not s.waits:
                return False
            # A name a test found there is of another type outside it.
            if n.kind == "var" and s.names.get(n.parts[0], (None,))[0] != n.type:
                return False
            if n.info.get("closure") and n.info["closure"] not in s.names:
                return False
        return True

    def number(self, low=-3, high=9):
        n = self.rng.randint(low, high)
        return lit("int", str(n) if n >= 0 else f"({n})")

    def leaf(self, type, s, other):
        names = s.of(type)
        return name(self.rng.choice(names), type) if names else other()

    def ask(self, type, s, d):
        """`if` as a value, its branches worked out only when taken."""
        parts = ["(if ", self.bool(s, d - 1), " { ", self.value(type, s, d - 1), " } else { ", self.value(type, s, d - 1), " })"]
        return self.lazy(type, *parts)

    def steps(self, type, s, d):
        """`if` as a value with lines in its first branch."""
        inner = s.inner(loop=False, result=None)
        lines = self.lines(inner, 2) + [Node("tail", [self.value(type, inner, d - 1)])]
        return self.lazy(type, "(if ", self.bool(s, d - 1), " ", block(lines), " else { ", self.value(type, s, d - 1), " })")

    def match(self, type, s, d):
        r = self.rng
        if r.random() < 0.5:
            n, xs, m = self.fresh("n"), self.fresh("xs"), self.fresh("n")
            one = s.inner(loop=False)
            one.names[n] = ("int", False)
            two = s.inner(loop=False)
            two.names[xs] = ("[int]", False)
            two.names[m] = ("int", False)
            value = self.case(s, d - 1)
            parts = ["(match ", value, " { A => ", self.value(type, s, d - 1)]
            if r.random() < 0.4 and self.guards(value):
                k = self.fresh("n")
                three = s.inner(loop=False)
                three.names[k] = ("int", False)
                parts += [f", B({k}) if ", self.bool(three, d - 1), " => ", self.value(type, three, d - 1)]
            parts += [f", B({n}) => ", self.value(type, one, d - 1), f", C({xs}, {m}) => ", self.value(type, two, d - 1), " })"]
        else:
            parts = ["(match ", self.plain(s, d - 1), " { Low => ", self.value(type, s, d - 1)]
            parts += [", Mid | High => ", self.value(type, s, d - 1), " })"]
        return Node("match", parts, type)

    def guards(self, value):
        """Whether an arm of a `match` on this value may have an `if`."""
        return "guard-on-field" not in self.off or not value.text().endswith(".e")

    def lamb(self, s, params, type, d, info=None):
        """`|n| ...`, given to a call, one value or lines that may `return` theirs early."""
        inner = s.value()
        names = [(self.fresh("z"), t) for t in params]
        for n, t in names:
            inner.names[n] = (t, False)
        head = "|" + ", ".join(n for n, _ in names) + "| "
        if s.depth < 4 and "lines-in-lambda" not in self.off and self.rng.random() < 0.2:
            inner.result = type
            early = Node("raw", ["if ", self.bool(inner, 1), " ", block([Node("return", ["return ", self.value(type, inner, d)])])])
            lines = self.lines(inner, self.rng.randint(0, 2))
            lines.insert(self.rng.randint(0, len(lines)), early)
            lines.append(Node("tail", [self.value(type, inner, d)]))
            return Node("lambda", [head, block(lines)], None, params=names, result=type)
        return Node("lambda", [head, self.value(type, inner, d)], None, params=names, result=type)

    def int(self, s, d):
        if d <= 0:
            return self.leaf("int", s, self.number) if self.rng.random() < 0.7 else self.number()
        v = lambda t, less=1: self.value(t, s, d - less)
        c = lambda *parts, **info: self.call("int", *parts, **info)
        n = self.rng.randint
        out = [
            ("leaf", 8, lambda: self.leaf("int", s, self.number)),
            ("literal", 2, self.number),
            ("arithmetic", 8, lambda: c("(", v("int"), self.rng.choice([" + ", " - ", " * "]), v("int"), ")", pure=True)),
            ("rest", 2, lambda: c("(", v("int"), self.rng.choice([" % ", " // "]), str(n(2, 7)), ")", pure=True)),
            ("minus", 1, lambda: c("(-", v("int"), ")", pure=True)),
            ("max", 1, lambda: c("math.max(", self.whole(s, d), ", ", self.whole(s, d), ")", pure=True)),
            ("field", 6, lambda: c(self.base(s, d - 1), self.rng.choice([".a", ".b"]), pure=True)),
            ("deep-field", 2, lambda: c(self.base(s, d - 1), self.rng.choice([".v.x", ".v.y"]), pure=True)),
            ("value-field", 2, lambda: c(v("V"), self.rng.choice([".x", ".y"]), pure=True)),
            ("len", 4, lambda: c(v("[int]"), ".len()", pure=True)),
            ("at", 4, lambda: c("at(", v("[int]"), ", ", v("int"), ")")),
            ("index", 1, lambda: c(v("[int]"), "[", self.place(v("int")), "]")),
            ("index-name", 2, lambda: self.at_name(s)),
            ("divide-name", 2, lambda: self.by_name(s, d)),
            ("divide", 1, lambda: c("(", v("int"), self.rng.choice([" // ", " % "]), v("int"), ")")),
            ("sure", 1, lambda: c(v("int?"), "!")),
            ("stop", 1, lambda: self.lazy("int", "(", v("int?"), ' ?? error("nothing"))')),
            ("total", 2, lambda: c("total(", v("[int]"), ")", pure=True)),
            ("three", 5, lambda: c("three(", v("int"), ", ", v("int"), ", ", v("int"), ")", pure=True)),
            ("three-same", 4, lambda: self.same_twice(s, d)),
            ("bump", 4, lambda: c("bump(", v("int"), ")")),
            ("grow", 3, lambda: c("grow(", v("[int]"), ", ", v("int"), ")")),
            ("shrink", 2, lambda: c("shrink(", v("[int]"), ")")),
            ("poke", 3, lambda: c(v("P"), ".poke(", v("int"), ")")),
            ("score", 3, lambda: c(v(self.rng.choice("PVK")), self.rng.choice([".score()", ".twice()"]), pure=True)),
            ("size", 2, lambda: c(v("E"), ".size()", pure=True)),
            ("best", 2, lambda: self.best(s, d)),
            ("or-else", 4, lambda: self.lazy("int", "(", v("int?"), " ?? ", v("int"), ")")),
            ("map-read", 3, lambda: self.lazy("int", "(", self.map(s), "[", v("int"), "] ?? ", v("int"), ")")),
            ("map-len", 1, lambda: c(self.map(s), ".len()", pure=True)),
            ("result", 1, lambda: self.lazy("int", "(check(", v("int"), ") ?? ", v("int"), ")")),
            ("box", 2, lambda: c("gb.swap(", v("int"), ")")),
            ("box-read", 2, lambda: c(self.rng.choice(["gb.item", "gb.count"]))),
            ("apply", 2, lambda: c("apply(", v("int"), ", ", self.fn_value(s, d), ")")),
            ("same", 1, lambda: c("same(", v("int"), ")")),
            ("pick", 1, lambda: c("pick(", v("int"), ", ", v("int"), ", ", v("bool"), ")")),
            ("spark-field", 4, lambda: c(v("Spark"), self.rng.choice([".at", f".{self.heat}"]))),
            ("spark-mark", 1, lambda: self.lazy("int", "(", v("Spark"), ".mark ?? ", v("int"), ")")),
            ("spark-len", 2, lambda: c("Spark.len()")),
            ("douse", 1, lambda: c("douse(", v("Spark"), ")")),
            ("hook", 1, lambda: c("hook()")),
            ("tried", 2, lambda: self.lazy("int", "(check_two(", v("int"), ", ", v("int"), ") ?? ", v("int"), ")")),
            ("add-foe", 2, lambda: c("add_foe(", v("int"), ")")),
            ("foes-len", 1, lambda: c("foes.len()")),
            ("rise", 2, lambda: c("rise(", v("int"), ", ", v("int"), ")")),
            ("grown", 3, lambda: c(self.rng.choice(["ups[", "downs["]), self.rng.choice(["(g0 % ups.len()) + 1", "1", "ups.len()", "downs.len()"]), "]")),
            ("grown-at", 1, lambda: c(self.rng.choice(["ups[", "downs["]), self.place(v("int")), "]")),
            ("tile", 2, lambda: self.lazy("int", "(tiles[", v("V"), "] ?? ", v("int"), ")")),
            ("mate", 2, lambda: self.lazy("int", "(", self.base(s, d - 1), self.rng.choice([".mate?.item", ".mate?.count", ".mate?.swap(5)"]), " ?? ", v("int"), ")")),
            ("rooms", 1, lambda: c("hall.rooms")),
            ("kit", 1, lambda: c(self.rng.choice(["kit.way.n", "kit.p.b", "kit.gold.item", "kit.way.legs.len()", "Kit().way.n", "Kit().p.a"]))),
            ("chief", 2, lambda: c("chief", self.rng.choice([".a", ".b", ".xs.len()", ".poke(2)", ".v.x"]))),
            ("crown", 2, lambda: c("crown(", v("int"), ")")),
            ("swaps", 1, lambda: c("swaps(", v("string"), ", ", v("[int]"), ")")),
            ("put", 2, lambda: c("bag.put(", v("int"), ")")),
            ("take-out", 2, lambda: self.lazy("int", "(", self.call("int?", "bag.take()"), " ?? ", v("int"), ")")),
            ("last-of", 3, lambda: self.lazy("int", "(", self.call("int?", "last_of(", self.owned(s), ")"), " ?? ", v("int"), ")")),
            ("table-remove", 3, lambda: self.lazy("int", "(", self.call("int?", "table.remove(", self.owned(s), ")"), " ?? ", v("int"), ")")),
            ("pop-owned", 3, lambda: self.lazy("int", "(", self.call("int?", self.owned(s), ".pop()"), " ?? ", v("int"), ")")),
            ("owned-len", 3, lambda: c(self.owned(s), ".len()", pure=True)),
            ("read-byte", 1, lambda: c("buffer.readi32(bytes, wire(", v("int"), "))")),
            ("many", 2, lambda: c("sum_all(", v("int"), ", ", v("int"), ", ", v("int"), ")")),
            ("many-list", 2, lambda: c("sum_all(", v("int"), ", ", v("[int]"), "...)")),
            ("defaults", 2, lambda: c("spread(", v("int"), ")")),
            ("named-values", 2, lambda: c("spread(", v("int"), ", by: ", v("int"), ", times: ", v("int"), ")")),
            ("own-type", 2, lambda: c("worth(", v("int"), " as Coins)")),
            ("grid", 2, lambda: c("at(grid[", self.rng.choice(["1", "2", "grid.len()"]), "], ", v("int"), ")")),
            ("called", 2, lambda: c("calls[", self.rng.choice(["1", "calls.len()"]), "](", v("int"), ")")),
            ("kept", 2, lambda: self.lazy("int", "(kept[", v("int"), self.rng.choice(["]?.a ?? ", "]?.score() ?? ", "]?.xs.len() ?? ", "]?.poke(3) ?? "]), v("int"), ")")),
            ("rounded", 2, lambda: c(self.rng.choice(["math.floor(", "math.round(", "math.ceil("]), self.whole(s, d), self.rng.choice([" / 3)", " * 0.4)", " / 2)"]), pure=True)),
            ("clamped", 1, lambda: c("math.clamp(", self.whole(s, d), ", 1, ", self.number(2, 9), ")", pure=True)),
            ("string-len", 1, lambda: c("string.len(", v("string"), ")")),
            ("parsed", 1, lambda: self.lazy("int", "(int.parse(", v("string"), ") ?? ", v("int"), ")")),
            ("match-int", 2, lambda: self.match_int(s, d)),
            ("if-let-value", 2, lambda: self.if_let_value(s, d)),
            ("if-case-value", 2, lambda: self.if_case_value(s, d)),
            ("count", 1, lambda: c(v("[int]"), ".count(", self.lamb(s, ["int"], "bool", d - 1), ")")),
            ("if", 3, lambda: self.ask("int", s, d)),
            ("match", 3, lambda: self.match("int", s, d)),
        ]
        if d > 1 and s.depth < 4:
            out.append(("steps", 1, lambda: self.steps("int", s, d)))
        if closures := s.of("fn(int) -> int"):
            out.append(("closure", 6, lambda: self.call_closure(closures, s, d)))
        if self.fns:
            out.append(("own-fn", 5, lambda: self.own(s, d)))
        if self.world:
            out += [
                ("lamp-field", 5, lambda: c(v("Lamp"), ".power")),
                ("lamp-mark", 1, lambda: self.lazy("int", "(", v("Lamp"), ".mark ?? ", v("int"), ")")),
                ("dim", 2, lambda: c(self.rng.choice(["dim(", "unlamp("]), v("Lamp"), ")")),
                ("bank-field", 4, lambda: c(v("Bank"), ".coins")),
                ("bank-lots", 1, lambda: c(v("Bank"), ".lots.len()")),
                ("pay", 3, lambda: c("pay(", v("Player"), ", ", v("int"), ")")),
                ("hit", 2, lambda: c("hit(", v("Player"), ")")),
                ("lot-field", 2, lambda: c("lot.bid")),
                ("stats-field", 2, lambda: c("Stats.of(", v("Player"), ")!.hits")),
            ]
        if s.waits:
            out.append(("await", 4, lambda: c("(await slow(", v("int"), "))", waits=True)))
        return self.pick(out)

    def at_name(self, s):
        """A list's place by a name, which the compiler may know the list has."""
        i = self.leaf("int", s, self.number)
        near = self.rng.choice(["", "", "", " + 1", " - 1"]) if i.kind == "var" else ""
        return self.call("int", self.list(s, 0), "[", self.place(i), near + "]")

    def place(self, at):
        """A list's place. One written out below 1 is an error, so it is worked out instead."""
        if at.kind == "lit" and int(at.parts[0].strip("()")) < 1:
            return self.call("int", "(", at, " + 0)", pure=True)
        return at

    def by_name(self, s, d):
        """A division by a name, which the compiler may know is never 0."""
        return self.call("int", "(", self.int(s, d - 1), self.rng.choice([" // ", " % "]), self.leaf("int", s, lambda: self.number(1, 4)), ")")

    def tested(self, s):
        """Lines after a test of a list's length, a place or a number, whose names a line inside may change."""
        r = self.rng
        xs, i = self.list(s, 0), self.leaf("int", s, self.number)
        inner = s.inner()
        n = i.text()
        kind = r.choice(["loop", "place", "length", "zero"])
        read = self.call("int", xs.copy(anew=True), f"[{n}]")
        if kind == "loop":
            n = self.fresh("i")
            inner = s.inner(loop=True)
            inner.names[n] = ("int", False)
            head = [f"for {n} in 1..", xs, ".len() "]
            read = self.call("int", xs.copy(anew=True), f"[{n}]")
        elif kind == "place":
            head = [f"if {n} > 0 and {n} <= ", xs, ".len() "]
        elif kind == "length":
            head = ["if ", xs, f".len() > {r.choice([0, 1, 2])} "]
            read = self.call("int", xs.copy(anew=True), "[", xs.copy(anew=True), ".len()]")
        else:
            head = [f"if {n} != 0 "]
            read = self.call("int", f"(100 // {n})")
        body = self.lines(inner, r.randint(0, 2))
        show = Node("print", ['print("tested {', read, '}")'])
        if kind in ("loop", "place") and r.random() < 0.5:
            change = [Node("set", [xs.copy(anew=True), f"[{n}] += ", self.small(inner)])]
        else:
            change = self.lines(inner, 1)
        body += r.choice([[show], [show, *change], [*change, show]])
        return [Node("raw", [*head, block(body)])]

    def whole(self, s, d):
        """An int given to one of `math`'s functions."""
        value = self.int(s, d - 1)
        if "learned-in-math" in self.off and value.text().startswith(("same(", "pick(")):
            return self.number()
        return value

    def match_int(self, s, d):
        a, b = self.rng.sample(range(-2, 6), 2)
        parts = ["(match ", self.int(s, d - 1), f" {{ {a} => ", self.int(s, d - 1), f", {b} | 7 => ", self.int(s, d - 1)]
        if self.rng.random() < 0.5:
            parts += [", _ if ", self.bool(s, d - 1), " => ", self.int(s, d - 1)]
        return Node("match", parts + [", _ => ", self.int(s, d - 1), " })"], "int")

    def if_let_value(self, s, d):
        n = self.fresh("q")
        inner = s.inner(loop=False)
        inner.names[n] = ("int", False)
        parts = [f"(if let {n} = ", self.maybe(s, d - 1), " { ", self.int(inner, d - 1), " } else { ", self.int(s, d - 1), " })"]
        return Node("match", parts, "int")

    def takes_case(self, s):
        """A case written to take what it holds, and the names it gives."""
        n = self.fresh("n")
        if self.rng.random() < 0.6:
            return f"B({n})", {n: ("int", False)}
        xs = self.fresh("xs")
        return f"C({xs}, {n})", {xs: ("[int]", False), n: ("int", False)}

    def if_case_value(self, s, d):
        case, names = self.takes_case(s)
        inner = s.inner(loop=False)
        inner.names.update(names)
        parts = [f"(if let {case} = ", self.case(s, d - 1), " { ", self.int(inner, d - 1), " } else { ", self.int(s, d - 1), " })"]
        return Node("match", parts, "int")

    def maybes(self, s):
        """The names a test can find there: they never change, and may be nil."""
        return [n for n, (t, m) in s.names.items() if t in ("int?", "P?") and not m]

    def found(self, s, n, **change):
        """What the lines see where a test found `n` there."""
        inner = s.inner(**change)
        inner.names[n] = (s.names[n][0].removesuffix("?"), False)
        return inner

    def found_both(self, s, d):
        """`n != nil and ...`, whose right side reads `n` as it is."""
        n = self.rng.choice(self.maybes(s))
        test, join = self.rng.choice([(f"{n} != nil", " and "), (f"{n} == nil", " or "), (f"not ({n} == nil)", " and ")])
        return self.lazy("bool", "(", Node("raw", [test]), join, self.bool(self.found(s, n), d - 1), ")")

    def same_twice(self, s, d):
        """One value given twice, beside one that may change what it reads."""
        one = self.value("int", s, d - 1)
        again = one.copy(anew=True)
        if any(n.kind == "lambda" or n.kind == "block" for n in one.walk()):
            again = self.number()
        parts = [one, again, self.value("int", s, d - 1)]
        self.rng.shuffle(parts)
        return self.call("int", "three(", parts[0], ", ", parts[1], ", ", parts[2], ")")

    def call_closure(self, closures, s, d):
        f = self.rng.choice(closures)
        return self.call("int", f"{f}(", self.value("int", s, d - 1), ")", closure=f)

    def own(self, s, d):
        f = self.rng.choice(self.fns)
        parts = [f.info["name"] + "("]
        for i, (_, type) in enumerate(f.info["params"]):
            parts += [", " if i else "", self.value(type, s, d - 1)]
        return self.call(f.info["result"], *parts, ")", calls=f.info["name"])

    def fn_value(self, s, d):
        names = s.of("fn(int) -> int")
        if names and self.rng.random() < 0.4:
            f = self.rng.choice(names)
            return Node("lit", [f], closure=f)
        return self.lamb(s, ["int"], "int", d - 1)

    def best(self, s, d):
        type = self.rng.choice("PVK")
        v = lambda: self.value(type, s, d - 1)
        return self.call("int", "best([", v(), ", ", v(), "], ", v(), ")")

    def map(self, s):
        return name(self.rng.choice(s.of("[int: int]")), "[int: int]")

    def bool(self, s, d):
        r = self.rng
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("bool", *parts)
        if d <= 0:
            return c("(", self.int(s, 0), r.choice([" < ", " > ", " == ", " != "]), self.int(s, 0), ")")
        return self.pick([
            ("compare", 8, lambda: c("(", v("int"), r.choice([" < ", " > ", " == ", " != ", " <= ", " >= "]), v("int"), ")")),
            ("yes", 3, lambda: c("yes(", v("int"), ")")),
            ("and-or", 3, lambda: self.lazy("bool", "(", v("bool"), r.choice([" and ", " or "]), v("bool"), ")")),
            ("not", 1, lambda: c("(not ", v("bool"), ")")),
            ("contains", 2, lambda: c(v("[int]"), ".contains(", v("int"), ")")),
            ("any", 2, lambda: c(v("[int]"), r.choice([".any(", ".all("]), self.lamb(s, ["int"], "bool", d - 1), ")")),
            ("case-asked", 3, lambda: c("(", v("E"), r.choice([" is ", " is not "]), r.choice([".A", ".B", ".C"]), ")")),
            ("case-whole", 1, lambda: c("(", self.case(s, 0), r.choice([" == ", " != "]), ".B(", v("int"), "))")),
            ("is-case", 2, lambda: c("(", v("K"), r.choice([" == ", " != "]), r.choice(["K.Low", "K.High"]), ")")),
            ("is-value", 2, lambda: c("(", v("V"), " == ", v("V"), ")")),
            ("is-nil", 3, lambda: c("(", v("int?"), r.choice([" == ", " != "]), "nil)")),
            ("empty", 1, lambda: c("(", v("[int]"), ".len() == 0)")),
            ("seen", 2, lambda: c("seen.has(", v("int"), ")")),
            ("door-is", 1, lambda: c("(hall.door is .Shut)")),
            ("spark-has", 2, lambda: c("Spark.has(", v("Spark"), ")")),
            ("spark-lit", 1, lambda: c(v("Spark"), ".lit")),
            ("if", 1, lambda: self.ask("bool", s, d)),
        ] + ([("found-both", 5, lambda: self.found_both(s, d))] if self.maybes(s) else []))

    def string(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("string", *parts)
        if d <= 0:
            return self.leaf("string", s, lambda: lit("string", '"s"'))
        return self.pick([
            ("leaf", 2, lambda: self.leaf("string", s, lambda: lit("string", '"s"'))),
            ("shown", 4, lambda: c('"{', v(self.rng.choice(["int", "K", "V", "[int]", "E"])), '}"')),
            ("shown-two", 3, lambda: c('"{', v("int"), "}/{", v("int"), '}"')),
            ("join", 2, lambda: c("(", v("string"), " + ", v("string"), ")")),
            ("if", 1, lambda: self.ask("string", s, d)),
        ])

    def maybe(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("int?", *parts)
        if d <= 0:
            return self.leaf("int?", s, lambda: c(self.table, "[", self.number(), "]"))
        return self.pick([
            ("leaf", 3, lambda: self.leaf("int?", s, lambda: c(self.table, "[", self.number(), "]"))),
            ("maybe", 3, lambda: c("maybe(", v("int"), ")")),
            ("map-get", 3, lambda: c(self.map(s), "[", v("int"), "]")),
            ("find", 2, lambda: c(v("[int]"), ".find(", self.lamb(s, ["int"], "bool", d - 1), ")")),
            ("pop", 2, lambda: c(v("[int]"), ".pop()")),
            ("end", 1, lambda: c(v("[int]"), self.rng.choice([".first()", ".last()"]))),
            ("least", 2, lambda: c(v("[int]"), ".least(", self.lamb(s, ["int"], self.rng.choice(["int", "int?"]), d - 1), ")")),
            ("field-maybe", 2, lambda: c(self.base(s, d - 1), ".o")),
        ])

    def list(self, s, d):
        r = self.rng
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("[int]", *parts)
        if d <= 0:
            return self.leaf("[int]", s, lambda: name("gl", "[int]"))

        def written():
            parts = ["["]
            for i in range(r.randint(1, 3)):
                parts += [", " if i else "", v("int")]
            return c(*parts, "]")

        return self.pick([
            ("leaf", 8, lambda: self.list(s, 0)),
            ("field-list", 4, lambda: c(self.base(s, d - 1), ".xs")),
            ("written", 3, written),
            ("filter", 2, lambda: c(v("[int]"), ".filter(", self.lamb(s, ["int"], "bool", d - 1), ")")),
            ("map", 2, lambda: c(v("[int]"), ".map(", self.lamb(s, ["int"], "int", d - 1), ")")),
            ("copy", 1, lambda: c(v("[int]"), ".copy()")),
        ] + ([] if not self.world else [
            ("bank-list", 3, lambda: c(v("Bank"), ".items")),
            ("stats-list", 1, lambda: c("Stats.of(", v("Player"), ")!.runs")),
            ("lot-list", 1, lambda: c("lot.by")),
        ]))

    def plain(self, s, d):
        any_case = lambda: lit("K", self.rng.choice(["K.Low", "K.Mid", "K.High"]))
        if d <= 0:
            return self.leaf("K", s, any_case)
        return self.pick([
            ("leaf", 3, lambda: self.leaf("K", s, any_case)),
            ("case", 1, any_case),
            ("field-case", 3, lambda: self.call("K", self.base(s, d - 1), ".k")),
            ("spark-case", 1, lambda: self.call("K", self.value("Spark", s, d - 1), ".k")),
            ("if", 1, lambda: self.ask("K", s, d)),
        ])

    def case(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("E", *parts)
        if d <= 0:
            return self.leaf("E", s, lambda: c("gp.e"))
        return self.pick([
            ("leaf", 3, lambda: self.leaf("E", s, lambda: c("gp.e"))),
            ("field-enum", 3, lambda: c(self.base(s, d - 1), ".e")),
            ("case-one", 3, lambda: c("E.B(", v("int"), ")")),
            ("case-two", 2, lambda: c("E.C(", v("[int]"), ", ", v("int"), ")")),
            ("if", 1, lambda: self.ask("E", s, d)),
        ])

    def pair(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("V", *parts)
        if d <= 0:
            return self.leaf("V", s, lambda: lit("V", "V(x: 1, y: 2)"))
        return self.pick([
            ("leaf", 3, lambda: self.leaf("V", s, lambda: c("gp.v"))),
            ("make-value", 4, lambda: c("V(x: ", v("int"), ", y: ", v("int"), ")")),
            ("plus", 2, lambda: c("(", v("V"), " + ", v("V"), ")")),
            ("flip", 1, lambda: c(v("V"), ".flip()")),
            ("field-value", 2, lambda: c(self.base(s, d - 1), ".v")),
        ])

    def struct(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("P", *parts)
        if d <= 0:
            return self.leaf("P", s, lambda: name("gp", "P"))
        return self.pick([
            ("leaf", 12, lambda: self.struct(s, 0)),
            ("make", 2, lambda: c("P(a: ", v("int"), ", b: ", v("int"), ")")),
            ("make-more", 1, lambda: c("P(xs: ", v("[int]"), ", k: ", v("K"), ", e: ", v("E"), ", a: ", v("int"), ")")),
            ("copy-struct", 1, lambda: c(v("P"), ".copy()")),
            ("member", 3, lambda: c("member(", v("int"), ")")),
            ("team", 2, lambda: c("team[", self.place(v("int")), "]")),
            ("mark", 2, lambda: c("mark(", v("P"), ", ", v("int"), ")")),
            ("with", 1, lambda: c(v("P"), ".with(", v("int"), ")")),
        ])

    def spark(self, s, d):
        v = lambda t: self.value(t, s, d - 1)
        c = lambda *parts: self.call("Spark", *parts)
        make = lambda: c("spark(", self.int(s, 0), ")")
        if d <= 0:
            return self.leaf("Spark", s, make)
        return self.pick([
            ("leaf", 6, lambda: self.leaf("Spark", s, make)),
            ("spark-add", 2, lambda: c("Spark.add(at: ", v("int"), f", {self.heat}: ", v("int"), ")")),
            ("spark-fn", 2, lambda: c("spark(", v("int"), ")")),
        ])

    def lamp(self, s, d):
        c = lambda *parts: self.call("Lamp", *parts)
        make = lambda: c("lamp(", self.int(s, 0), ")")
        if d <= 0:
            return self.leaf("Lamp", s, make)
        return self.pick([
            ("leaf", 6, lambda: self.leaf("Lamp", s, make)),
            ("lamp-fn", 1, lambda: c("lamp(", self.int(s, d - 1), ")")),
            ("lamp-add", 2, lambda: c('Lamp.add(Part(Name: "M", Parent: workspace), power: ', self.int(s, d - 1), ")")),
        ])

    def player(self, s, d):
        c = lambda *parts: self.call("Player", *parts)
        some = lambda: name(self.rng.choice(s.of("Player")), "Player")
        if d <= 0 or self.rng.random() < 0.8:
            return some()
        return c("pick(", some(), ", ", some(), ", ", self.bool(s, d - 1), ")")

    def bank(self, s, d):
        make = lambda: self.call("Bank", "Bank.of(", self.player(s, d - 1), ")!")
        return self.leaf("Bank", s, make) if self.rng.random() < 0.5 else make()

    def base(self, s, d):
        """A struct whose field is read or set."""
        value = self.value("P", s, d)
        if "field-of-new" in self.off and value.text().startswith("P("):
            return self.call("P", "same(", value, ")")
        return value

    # Lines

    def lines(self, s, n):
        out = []
        for _ in range(n):
            out += self.line(s)
        return out

    def body(self, s, low, high):
        return block(self.lines(s, self.rng.randint(low, high)))

    def let(self, s, letter, type, mutable=False, value=None):
        n = self.fresh(letter)
        value = value or self.value(type, s, 2)
        s.names[n] = (type, mutable)
        return [Node("let", [f"{'var' if mutable else 'let'} {n}: {type} = ", value], name=n, of=type, mutable=mutable)]

    def small(self, s, d=2):
        """An int kept small, so sums in loops stay whole numbers."""
        return self.call("int", "(", self.int(s, d), " % 997)", pure=True)

    def line(self, s):
        r = self.rng
        v = lambda t, d=2: self.value(t, s, d)
        n = lambda kind, *parts, **info: [Node(kind, parts, **info)]
        gone = 0 if "set-spark-by-call" in self.off else 1  # how deep a value goes that might remove the Spark
        out = [
            ("var", 5, lambda: self.let(s, "m", "int", True, self.small(s))),
            ("let", 6, lambda: self.let(s, "v", "int", value=self.small(s))),
            ("let-list", 3, lambda: self.let(s, "l", "[int]", value=self.list(s, 2))),
            ("let-struct", 3, lambda: self.let(s, "p", "P")),
            ("let-value", 2, lambda: self.let(s, "w", "V", r.random() < 0.5)),
            ("let-case", 2, lambda: self.let(s, "e", "E", r.random() < 0.6)),
            ("let-plain", 1, lambda: self.let(s, "k", "K", r.random() < 0.6)),
            ("let-maybe", 3, lambda: self.let(s, "o", "int?", r.random() < 0.6)),
            ("let-kept", 3, lambda: self.let(s, "w", "P?", value=Node("call", ["kept[", v("int", 0 if "call-in-key" in self.off else 1), "]"], "P?"))),
            ("let-string", 1, lambda: self.let(s, "s", "string", r.random() < 0.5)),
            ("let-spark", 3, lambda: self.let(s, "d", "Spark")),
            ("let-map", 1, lambda: self.let(s, "g", "[int: int]", value=lit("[int: int]", "[:]"))),
            ("let-two", 2, lambda: self.two(s)),
            ("let-apart", 1, lambda: self.apart(s)),
            ("print", 5, lambda: n("print", 'print("', self.fresh("#"), " {", v(r.choice(["int", "int", "E", "V", "K", "[int]", "P"])), "} {", v("int"), '}")')),
            ("print-one", 2, lambda: n("print", "print(", v(r.choice(["int", "string", "[int]", "V", "int?", "bool"])), ")")),
            ("set-field", 5, lambda: n("set", self.base(s, 1), r.choice([".a", ".b"]), " = ", self.small(s))),
            ("add-field", 3, lambda: self.add_field(s)),
            ("set-list-field", 1, lambda: n("set", self.base(s, 1), ".xs = ", v("[int]", 1), ".copy()")),
            ("set-case", 2, lambda: n("set", self.base(s, 1), ".e = ", v("E"))),
            ("set-plain", 1, lambda: n("set", self.base(s, 1), ".k = ", v("K"))),
            ("set-value", 1, lambda: n("set", self.base(s, 1), ".v = ", v("V"))),
            ("set-maybe", 1, lambda: n("set", self.base(s, 1), ".o = ", v("int?"))),
            ("push", 4, lambda: self.push(s)),
            ("set-item", 3, lambda: self.item(s)),
            ("set-map", 3, lambda: n("set", self.map(s), "[", self.small(s, 1), "]", r.choice([" = ", " += "]), self.small(s, 1))),
            ("remove-map", 1, lambda: n("do", self.map(s), ".remove(", v("int", 1), ")")),
            ("clear", 1, lambda: n("do", v("[int]", 1), ".clear()")),
            ("sort", 1, lambda: n("do", v("[int]", 1), ".sort(|x, y| x < y)")),
            ("retain", 1, lambda: n("do", v("[int]", 1), ".retain(", self.lamb(s, ["int"], "bool", 1), ")")),
            ("turn", 2, lambda: n("do", v("P", 1), ".turn()")),
            ("call", 3, lambda: n("do", "let _ = ", v("int"))),
            ("set-spark", 4, lambda: self.move(s)),
            ("light-spark", 1, lambda: n("set", v("Spark", 1), ".lit = ", v("bool", gone))),
            ("mark-spark", 1, lambda: n("set", v("Spark", 1), ".mark = ", v("int?", gone))),
            ("set-mate", 2, lambda: n("set", self.base(s, 1), ".mate = ", r.choice(["nil", "gb"]))),
            ("new-mate", 1, lambda: n("set", self.base(s, 1), ".mate = Box(item: ", v("int"), ")")),
            ("push-foe", 2, lambda: n("raw", "if foes.len() < 30 ", block(n("do", "foes.push(Foe(x: ", v("int"), ", hp: ", v("int", 0 if "call-in-pushed-foe" in self.off else 2), "))")))),
            ("retain-foes", 2, lambda: n("raw", "foes.retain(|f| f.hp > ", self.number(), ")")),
            ("retain-foes-early", 2, lambda: n("raw", "foes.retain(|f| ", block([Node("raw", ["if f.hp > ", self.number(), " ", block([Node("return", ["return ", self.bool(s.value(), 0)])])]), Node("tail", ["f.hp > ", self.number()])]), ")")),
            ("clear-foes", 1, lambda: n("raw", "foes.clear()")),
            ("set-tile", 2, lambda: n("set", "tiles[", v("V"), "]", r.choice([" = ", " += "]), self.small(s))),
            ("see", 2, lambda: n("do", r.choice(["seen.add(", "seen.remove("]), v("int"), ")")),
            ("open", 2, lambda: n("raw", "if hall.door is .Shut ", block(n("raw", "hall.door = .Open(", v("int"), ")")))),
            ("shut", 3, lambda: n("raw", "if hall.door is not .Shut ", block(n("raw", "hall.door = .Shut")))),
            ("lock", 1, lambda: n("raw", "if hall.door is .Shut ", block(n("raw", "hall.door = .Locked(key: ", v("int"), ")")))),
            ("set-chief", 2, lambda: n("set", name("chief", "P"), r.choice([".a = ", ".b += ", ".a -= "]), self.small(s))),
            ("new-chief", 1, lambda: n("raw", "chief = ", v("P"))),
            ("set-rooms", 1, lambda: n("set", "hall.rooms += ", self.small(s))),
            ("set-kit", 1, lambda: n("set", self.rng.choice(["kit.way.n", "kit.p.b", "kit.gold.count"]), " += ", self.small(s))),
            ("set-grown", 2, lambda: n("set", r.choice(["ups[", "downs["]), v("int", 1), r.choice(["] = ", "] += "]), self.small(s))),
            ("add-value", 1, lambda: n("set", self.base(s, 1), ".v += ", v("V"))),
            ("insert", 4, lambda: self.insert(s)),
            ("library", 3, lambda: n("do", "table.", r.choice(["clear", "sort"]), "(", self.owned(s), ")")),
            ("library-remove", 2, lambda: self.remove_first(s)),
            ("move", 2, lambda: self.moved(s)),
            ("add-to", 4, lambda: n("do", r.choice(["add_to(", "put_first("]), self.owned(s), ", ", self.small(s), ")")),
            ("add-other", 2, lambda: n("do", r.choice(["add_to(", "put_first("]), *r.choice([("team, ", v("P")), ("grid, ", v("[int]"), ".copy()"), ("foes, Foe(x: ", v("int"), ")")]), ")")),
            ("turn-over", 2, lambda: n("do", "turn_over(", r.choice([self.owned(s), "team", "foes", "grid"]), ")")),
            ("store", 2, lambda: n("do", *r.choice([("store(", self.map(s), ", ", v("int", 1), ", ", self.small(s)), ("store(kept, ", self.small(s, 1), ", ", v("P"))]), ")")),
            ("write-byte", 2, lambda: n("do", "buffer.writei32(bytes, wire(", v("int"), "), ", self.small(s), ")")),
            ("share", 4, lambda: self.fraction(s)),
            ("copy-bytes", 1, lambda: n("do", "buffer.", r.choice(["copy(bytes, 8, bytes, 0, 24)", "fill(bytes, 4, 1, 8)"]))),
            ("push-row", 2, lambda: n("raw", "if grid.len() < 9 ", block(n("do", "grid.push(", v("[int]"), ".copy())")))),
            ("set-cell", 2, lambda: n("set", f"grid[{r.choice([1, 2])}][1]", r.choice([" = ", " += "]), self.small(s))),
            ("keep-call", 2, lambda: n("raw", "if calls.len() < 9 ", block(n("do", "calls.push(", self.fn_value(s, 2), ")")))),
            ("keep", 2, lambda: n("set", "kept[", v("int", 0 if "call-in-key" in self.off else 1), "] = ", v("P"))),
            ("sort-by", 2, lambda: n("do", v("[int]", 1), ".sort(|x, y| (x * ", self.number(1, 5), " % 7) < (y * ", self.number(1, 5), " % 7))")),
            ("sub-list", 1, lambda: self.sub_list(s)),
            ("take", 2, lambda: self.take(s)),
            ("bell", 3, lambda: n("do", "bell(", v("int"), ")")),
            ("print-number", 1, lambda: n("print", "print(half(", v("int", 0 if "learned-in-math" in self.off else 2), " * 0.5))")),
            ("remove-spark", 1, lambda: n("do", "Spark.remove(", v("Spark", 1), ")")),
        ]
        for type in ("int", "V", "E", "K", "int?", "string"):
            if names := s.of(type, True):
                value = lambda type=type: self.small(s) if type == "int" else self.value(type, s, 2)
                out.append(("set", 6 if type == "int" else 2, lambda names=names, value=value: n("set", r.choice(names), " = ", value())))
        if names := s.of("int", True):
            out.append(("add", 4, lambda: n("set", r.choice(names), r.choice([" += ", " -= "]), self.small(s))))
        if self.world:
            out += [
                ("let-lamp", 4, lambda: self.let(s, "lamp", "Lamp")),
                ("let-bank", 2, lambda: self.let(s, "bank", "Bank")),
                ("set-lamp", 5, lambda: self.set_lamp(s)),
                ("light-lamp", 1, lambda: n("set", v("Lamp", 1), ".lit = ", v("bool", 1))),
                ("mark-lamp", 1, lambda: n("set", v("Lamp", 1), ".mark = ", v("int?", 1))),
                ("note-lamp", 1, lambda: n("set", v("Lamp", 1), ".note = ", v("string", 1))),
                ("remove-lamp", 1, lambda: n("do", "Lamp.remove(", v("Lamp", 1), ")")),
                ("show-lamp", 3, lambda: n("print", 'print("lamp {', v("Lamp", 1), ".lit} {", v("Lamp", 1), ".note} {", v("int"), '}")')),
                ("set-bank", 4, lambda: n("set", v("Bank", 1), ".coins", r.choice([" = ", " += "]), self.small(s))),
                ("best-bank", 1, lambda: n("set", v("Bank", 1), ".best = ", v("int?", 1))),
                ("seen-bank", 1, lambda: n("do", v("Bank", 1), ".seen.add(", v("int", 1), ")")),
                ("lot-bank", 1, lambda: n("do", v("Bank", 1), ".lots.push(Sold(bid: ", v("int"), ", by: ", v("[int]"), ".copy()))")),
                ("set-stats", 2, lambda: n("set", "Stats.of(", v("Player", 1), ")!.hits += ", self.small(s))),
                ("shuffle", 1, lambda: n("do", "Random.new(", self.number(1, 9), ").Shuffle(", self.owned(s), ")")),
                ("set-lot", 2, lambda: n("set", "lot.bid", r.choice([" = ", " += "]), self.small(s))),
                ("new-lot", 1, lambda: n("raw", "lot = Lot(bid: ", v("int"), ", goal: .Rest(", v("int"), "))")),
                ("weigh-lot", 2, lambda: n("do", "lot.weight", r.choice([" = ", " += "]), self.small(s), " / 10")),
                ("hide-lot", 1, lambda: n("do", "lot.secret = ", self.small(s))),
                ("push-lot", 1, lambda: n("raw", "if lot.by.len() < 30 ", block(n("do", "lot.by.push(", v("int"), ")")))),
                ("ring", 3, lambda: n("do", "rang(", v("int"), ")")),
                ("hear", 3, lambda: n("do", "hear(", v("Player", 1), ", ", self.small(s), ", ", v("[int]"), ", ", v("E"), ", Foe(x: ", v("int"), "))")),
                ("say", 1, lambda: n("do", "say(", v("Player", 1), ", ", v("string"), ")")),
            ]
            if s.waits and not (s.ends and "trade-cut-short" in self.off):
                out.append(("deal", 4, lambda: n("print", 'print("deal {await deal(', v("Player", 1), ", ", v("Player", 1), ", ", v("int"), ')}")')))
                out.append(("trade", 4, lambda: self.trade(s)))
        if s.depth < 4:
            out += [
                ("if", 5, lambda: self.branch(s)),
                ("if-let", 3, lambda: self.if_let(s)),
                ("match-lines", 3, lambda: self.arms(s)),
                ("if-case", 3, lambda: self.if_case(s)),
                ("for", 4, lambda: self.each(s)),
                ("for-place", 1, lambda: self.places(s)),
                ("for-map", 1, lambda: self.entries(s)),
                ("range", 4, lambda: self.count_up(s)),
                ("while", 2, lambda: self.turns(s)),
                ("until-long", 6, lambda: self.until_long(s)),
                ("handed", 2, lambda: self.handed(s)),
                ("tested", 5, lambda: self.tested(s)),
                ("for-next", 2, lambda: self.walk(s)),
                ("seat", 2, lambda: self.seated(s)),
                ("for-foe", 4, lambda: self.each_foe(s)),
                ("for-team", 2, lambda: self.each_member(s)),
                ("door-arms", 3, lambda: self.at_door(s)),
                ("while-let", 1, lambda: self.drain(s)),
                ("labelled", 2, lambda: self.rows(s)),
                ("for-spark", 3, lambda: self.sparks(s)),
                ("spark-in-step", 2, lambda: self.newborns(s)),
                ("closure", 4, lambda: self.closure(s)),
                ("local-fn", 2, lambda: self.closure(s, named=True)),
                ("spawn", 1, lambda: n("raw", "spawn ", self.body(s.inner(result=None, loop=False, waits=True), 1, 4))),
                ("ticks", 2, lambda: self.ticks(s)),
                ("later", 1, lambda: n("raw", f"task.delay({r.randint(1, 3)}, || ", block(self.lines(s.value(), r.randint(1, 2)) + n("raw", 'print("later {g0}")')), ")")),
                ("life", 1, lambda: self.life(s)),
                ("defer", 1, lambda: n("raw", "defer ", self.body(s.inner(result=None, loop=False, waits=False, defer=True), 1, 2))),
            ]
        if self.maybes(s):
            if s.depth < 4:
                out.append(("if-found", 5, lambda: self.if_found(s)))
            if s.loop or s.result:
                out.append(("leave-missing", 5, lambda: self.leave_missing(s)))
        if s.loop:
            out.append(("leave", 3, lambda: n("raw", "if ", self.bool(s, 1), " ", block([Node("leave", [r.choice(["continue", "break"])])]))))
            out.append(("else-leave", 2, lambda: self.let(s, "u", "int", value=self.lazy("int", v("int?"), r.choice([" ?? continue", " ?? break"])))))
        if s.result:
            out.append(("return", 1, lambda: n("raw", "if ", self.bool(s, 1), " ", block([Node("return", ["return ", self.value(s.result, s, 2)])]))))
            out.append(("else-return", 3, lambda: self.let(s, "u", "int", value=self.lazy("int", v("int?"), " ?? return ", self.value(s.result, s, 1)))))
        if s.waits:
            if s.depth < 4:
                out += [("twice", 3, lambda: self.twice(s)), ("paced", 4, lambda: self.paced(s))]
            out.append(("wait", 2, lambda: n("raw", f"await task.wait({r.randint(1, 4)})")))
            out.append(("add-waited", 5, lambda: self.add_waited(s)))
        return self.pick(out)

    def add_field(self, s):
        owner = self.base(s, 1)
        return [Node("set", [owner, self.rng.choice([".a", ".b"]), self.change(owner, " += ", " -= "), self.small(s)])]

    def add_waited(self, s):
        """`x += await ...`: what other threads do to `x` while the line waits stays."""
        r = self.rng
        a, b = self.int(s, 1), self.int(s, 0)
        value = self.call("int", "((await slow(", a, ")) % 97)", waits=True)
        if r.random() < 0.3:
            value = self.lazy("int", "(if ", self.bool(s, 1), " { ", value, " } else { ", b, " })")
        places = [["gp.a"], [self.base(s, 1), ".a"], [self.map(s), "[", self.small(s, 1), "]"]]
        if "g0" in s.names:
            places += [["g0"], ["chief.b"], ["hall.rooms"], ["kit.p.b"]]
        if names := s.of("int", True):
            places += [[r.choice(names)]] * 3
        if self.world:
            places += [["lot.bid"], [self.value("Bank", s, 1), ".coins"], ["Stats.of(", self.player(s, 1), ")!.hits"]]
        return [Node("set", [*r.choice(places), r.choice([" += ", " -= "]), value])]

    def move(self, s):
        one = self.spark(s, 1)
        value = self.small(s, 0 if "set-spark-by-call" in self.off else 2)
        return [Node("set", [one, self.rng.choice([".at", f".{self.heat}"]), self.change(one, " += "), value])]

    def set_lamp(self, s):
        lamp = self.lamp(s, 1)
        return [Node("set", [lamp, ".power", self.change(lamp, " += "), self.small(s)])]

    def change(self, owner, *ops):
        """`=`, or one of `ops`, for a field of `owner`."""
        op = self.rng.choice([" = ", *ops])
        return " = " if "change-by-call" in self.off and "(" in owner.text() else op

    def push(self, s):
        xs = self.list(s, 0)
        push = Node("do", [xs.copy(), ".push(", self.small(s), ")"])
        return [Node("if", ["if ", self.call("bool", "(", xs, ".len() < 40)"), " ", block([push])])]

    def owned(self, s):
        """A list the program keeps, whose name can be written again and again."""
        kept = [*self.lists, *s.of("[int]")]
        if self.world:
            kept += ["lot.by", "lot.by", "lot.by"]
        return name(self.rng.choice(kept), "[int]")

    def insert(self, s):
        """An item put at a place of a list, the first, the last or one between."""
        xs = self.owned(s)
        i = self.rng.choice(["1", f"{xs.text()}.len() + 1", self.call("int", "(", self.int(s, 1), " % (", xs, ".len() + 1) + 1)")])
        put = Node("do", ["table.insert(", xs.copy(), ", ", i, ", ", self.leaf("int", s, self.number), ")"])
        return [Node("if", ["if ", self.call("bool", "(", xs, ".len() < 30)"), " ", block([put])])]

    def remove_first(self, s):
        xs = self.owned(s)
        i = self.rng.choice(["1", f"{xs.text()}.len()"])
        gone = Node("print", ["print(", self.rng.choice([f"table.remove({xs.text()}, {i}) ?? 0", f"{xs.text()}.remove({i})"]), ")"])
        return [Node("if", ["if ", self.call("bool", "(", xs, ".len() > 0)"), " ", block([gone])])]

    def moved(self, s):
        """Items of one list written into another, or further on in the same one."""
        xs, to = self.owned(s), self.owned(s)
        at = self.rng.choice(["1", f"{to.text()}.len() + 1"])
        move = Node("raw", [f"table.move({xs.text()}, 1, {xs.text()}.len(), {at}, {to.text()})"])
        return [Node("raw", [f"if {xs.text()}.len() < 12 and {to.text()}.len() < 20 ", block([move])])]

    def until_long(self, s):
        """A loop that ends once a list is long or short enough, whose lines make it so."""
        r = self.rng
        xs, turns = self.owned(s).text(), self.fresh("m")
        inner = s.inner(loop=True)
        inner.names[turns] = ("int", False)
        if r.random() < 0.6:
            test = f"{xs}.len() < {r.randint(3, 12)}"
            one = lambda: self.leaf("int", inner, self.number)
            change = r.choice([
                lambda: ["table.insert(", xs, ", 1, ", one(), ")"],
                lambda: ["add_to(", xs, ", ", one(), ")"],
                lambda: ["put_first(", xs, ", ", one(), ")"],
                lambda: [xs, ".push(", one(), ")"],
                lambda: ["let _ = grow(", xs, ", ", one(), ")"],
                lambda: ["table.move([7, 8], 1, 2, ", xs, ".len() + 1, ", xs, ")"],
            ])()
        else:
            test = f"{xs}.len() > {r.randint(0, 3)}"
            change = r.choice([
                [f"table.remove({xs})"],
                [f"table.remove({xs}, 1)"],
                [f"table.clear({xs})"],
                [f"let _ = last_of({xs})"],
                [f"let _ = shrink({xs})"],
                [f"{xs}.pop()"],
            ])
        lines = [Node("raw", [f"{turns} += 1"]), *self.lines(inner, r.randint(0, 1)), Node("raw", change)]
        show = Node("print", [f'print("until {{{turns}}} {{{xs}.len()}}")'])
        return [Node("raw", [f"var {turns} = 0"]), Node("raw", [f"while {test} and {turns} < 40 ", block(lines)]), show]

    def handed(self, s):
        """A function Luau's own code runs: `string.gsub`, a coroutine, or `task.spawn` with one held as `any`."""
        r = self.rng
        xs, f, turns = self.owned(s).text(), self.fresh("f"), self.fresh("m")
        change = f"let _ = grow({xs}, {r.randint(1, 9)})"
        made, run = r.choice([
            (f"let {f}: any = || {{ {change} }}", f'let _ = string.gsub("a", "a", {f})'),
            (f"let {f}: any = || {{ {change} }}", f"task.spawn({f})"),
            (f"let {f} = coroutine.create(|| {{\n    loop {{\n        {change}\n        coroutine.yield()\n    }}\n}})", f"coroutine.resume({f})"),
        ])
        text = f"""{made}
var {turns} = 0
while {xs}.len() < {r.randint(3, 9)} and {turns} < 12 {{
    {turns} += 1
    {run}
}}
print("handed {{{turns}}} {{{xs}.len()}}")"""
        return from_text(text)

    def item(self, s):
        xs = self.list(s, 0)
        i = self.call("int", "(", self.int(s, 1), " % ", xs.copy(), ".len() + 1)")
        change = Node("set", [xs.copy(), "[", i, "]", self.rng.choice([" = ", " += ", " -= "]), self.small(s)])
        return [Node("if", ["if ", self.call("bool", "(", xs, ".len() > 0)"), " ", block([change])])]

    def two(self, s):
        a, b = self.fresh("v"), self.fresh("v")
        out = [Node("raw", [f"let ({a}, {b}) = both(", self.int(s, 2), ")"])]
        s.names[a] = s.names[b] = ("int", False)
        return out

    def apart(self, s):
        a, xs = self.fresh("v"), self.fresh("l")
        out = [Node("raw", [f"let P(a: {a}, xs: {xs}) = ", self.struct(s, 1)])]
        s.names[a] = ("int", False)
        s.names[xs] = ("[int]", False)
        return out

    def branch(self, s):
        parts = ["if ", self.bool(s, 2), " ", self.body(s.inner(), 1, 3)]
        if self.rng.random() < 0.5:
            parts += [" else ", self.body(s.inner(), 1, 2)]
        return [Node("if", parts)]

    def if_let(self, s):
        inner = s.inner()
        n = self.fresh("q")
        value = self.maybe(s, 2)
        inner.names[n] = ("int", False)
        parts = [f"if let {n} = ", value, " ", self.body(inner, 1, 3)]
        if self.rng.random() < 0.4:
            parts += [" else ", self.body(s.inner(), 1, 2)]
        return [Node("if", parts)]

    def if_case(self, s):
        """`if let B(n) = ...`, with another case after it now and then."""
        parts = []
        for _ in range(self.rng.choice([1, 1, 2])):
            case, names = self.takes_case(s)
            inner = s.inner()
            inner.names.update(names)
            parts += [" else " if parts else "", f"if let {case} = ", self.case(s, 2), " ", self.body(inner, 1, 3)]
        if self.rng.random() < 0.4:
            parts += [" else ", self.body(s.inner(), 1, 2)]
        return [Node("if", parts)]

    def if_found(self, s):
        """A block where a name that may be nil is there, as a test before it said."""
        n = self.rng.choice(self.maybes(s))
        there, missing = self.body(self.found(s, n), 1, 3), self.body(s.inner(), 1, 2)
        if self.rng.random() < 0.5:
            return [Node("if", ["if ", Node("raw", [f"{n} != nil"]), " ", there])]
        return [Node("if", ["if ", Node("raw", [f"{n} == nil"]), " ", missing, " else ", there])]

    def leave_missing(self, s):
        """`if n == nil { return }`: past it, `n` is there."""
        n = self.rng.choice(self.maybes(s))
        lines = self.lines(s.inner(), self.rng.randint(0, 1))
        if s.loop and (not s.result or self.rng.random() < 0.5):
            lines.append(Node("leave", [self.rng.choice(["continue", "break"])]))
        else:
            lines.append(Node("return", ["return ", self.value(s.result, s, 1)]))
        s.names[n] = (s.names[n][0].removesuffix("?"), False)
        return [Node("raw", ["if ", Node("raw", [f"{n} == nil"]), " ", block(lines)])]

    def arms(self, s):
        """`match` on lines, a line an arm."""
        n, xs, m = self.fresh("n"), self.fresh("xs"), self.fresh("n")
        value = self.case(s, 2)
        one, two = s.inner(), s.inner()
        one.names[n] = ("int", False)
        two.names[xs] = ("[int]", False)
        two.names[m] = ("int", False)
        arms = [Node("raw", ["A => ", self.body(s.inner(), 0, 2)])]
        if self.rng.random() < 0.5 and self.guards(value):
            k = self.fresh("n")
            three = s.inner()
            three.names[k] = ("int", False)
            arms.append(Node("raw", [f"B({k}) if ", self.bool(three, 1), " => ", self.body(three, 1, 2)]))
        arms.append(Node("raw", [f"B({n}) => ", self.body(one, 1, 2)]))
        arms.append(Node("raw", [f"C({xs}, {m}) => ", self.body(two, 1, 3)]))
        return [Node("if", ["match ", value, " ", cases(arms)])]

    def each(self, s):
        n = self.fresh("x")
        xs = self.list(s, self.head)
        inner = s.inner(loop=True)
        inner.names[n] = ("int", False)
        return [Node("for", [f"for {n} in ", xs, " ", self.body(inner, 1, 3)], name=n)]

    def places(self, s):
        i, n = self.fresh("i"), self.fresh("x")
        xs = self.list(s, self.head)
        inner = s.inner(loop=True)
        inner.names[i] = inner.names[n] = ("int", False)
        return [Node("raw", [f"for ({i}, {n}) in ", xs, ".enumerate() ", self.body(inner, 1, 3)])]

    def entries(self, s):
        """A map's entries come in no set order, so the loop only adds them up."""
        k, n = self.fresh("i"), self.fresh("x")
        total = self.fresh("m")
        s.names[total] = ("int", True)
        add = Node("raw", [f"{total} += {k} * 3 + {n}"])
        out = [Node("let", [f"var {total}: int = ", lit("int")], name=total, of="int", mutable=True)]
        return out + [Node("raw", [f"for ({k}, {n}) in ", self.map(s), " ", block([add])])]

    def count_up(self, s):
        n = self.fresh("i")
        high = self.call("int", "(", self.int(s, self.head), " % 5)", pure=True) if self.rng.random() < 0.6 else self.number(1, 4)
        low = self.number(-1, 2)
        inner = s.inner(loop=True)
        inner.names[n] = ("int", False)
        return [Node("range", [f"for {n} in ", low, "..", high, " ", self.body(inner, 1, 3)], name=n)]

    def turns(self, s):
        """A `while` that a count of its own ends."""
        n = self.fresh("t")
        inner = s.inner(loop=True)
        inner.names[n] = ("int", False)
        body = self.body(inner, 1, 3)
        body.parts.insert(0, Node("raw", [f"{n} += 1"]))
        test = self.lazy("bool", self.call("bool", f"({n} < {self.rng.randint(1, 4)})"), " and ", self.bool(s, 1))
        out = [Node("let", [f"var {n}: int = ", lit("int")], name=n, of="int", mutable=True)]
        return out + [Node("while", ["while ", test, " ", body])]

    def sparks(self, s):
        """Entities come in no set order, so each turn changes only its own, and a count."""
        n, total = self.fresh("d"), self.fresh("m")
        s.names[total] = ("int", True)
        r = self.rng
        own = Scope({n: ("Spark", False), "g0": ("int", False)}, loop=False)
        own.names.update({k: t for k, t in s.names.items() if t in (("int", False), ("K", False))})
        less = Maker(r, self.off | QUIET)
        less.count = self.count + 500
        tries = [
            lambda: [f"{n}.at = (", less.int(own, 2), " % 997)"],
            lambda: [f"{n}.{self.heat} += (", less.int(own, 1), " % 97)"],
            lambda: [f"{n}.lit = ", less.bool(own, 1)],
            lambda: [f"{n}.mark = if ", less.bool(own, 1), " { ", less.int(own, 1), " } else { nil }"],
            lambda: ["if ", less.bool(own, 2), " ", block([Node("raw", [f"Spark.remove({n})"]), Node("leave", ["continue"])])],
            lambda: [f"{total} += (", less.int(own, 1), " % 97)"],
        ]
        body = [Node("raw", r.choice(tries)()) for _ in range(r.randint(1, 4))]
        self.count = max(self.count, less.count)
        out = [Node("let", [f"var {total}: int = ", lit("int")], name=total, of="int", mutable=True)]
        return out + [Node("raw", [f"for {n} in Spark ", block(body)])]

    def newborns(self, s):
        """Entities made in the step over them, and removed there: a loop may meet a new one or not, so it passes it by."""
        d, one, total = self.fresh("d"), self.fresh("d"), self.fresh("m")
        s.names[total] = ("int", True)
        r = self.rng
        born = lambda n: Node("raw", [f"if {n}.mark == -7 ", block([Node("leave", ["continue"])])])
        body = [
            born(d),
            Node("raw", [f"let {one} = Spark.add(at: {d}.at + {r.randint(0, 3)}, k: {d}.k, mark: -7)"]),
            Node("raw", [f"{total} += {one}.at % 97 + {one}.{self.heat}"]),
        ]
        body += r.sample([
            Node("raw", [f"if {d}.at % 2 == 0 ", block([Node("raw", [f"Spark.remove({one})"])])]),
            Node("raw", [f"if {d}.at % 3 == 0 ", block([Node("raw", [f"Spark.remove({d})"]), Node("leave", ["continue"])])]),
            Node("raw", [f"if Spark.has({one}) ", block([Node("raw", [f"{total} += {one}.at"])])]),
            Node("raw", [f"{d}.{self.heat} += 1"]),
        ], r.randint(1, 4))
        after = Node("raw", [f"for {d} in Spark ", block([Node("raw", [f"if {d}.mark == -7 ", block([Node("raw", [f"{d}.mark = nil"])])])])])
        loop = Node("raw", ["if Spark.len() < 40 ", block([Node("raw", [f"for {d} in Spark ", block(body)]), after])])
        return [Node("let", [f"var {total}: int = ", lit("int")], name=total, of="int", mutable=True), loop]

    def ticks(self, s):
        """A thread whose loop reads and changes what is around it, and waits each turn."""
        inner = s.inner(result=None, loop=True, waits=True)
        n = self.fresh("t")
        inner.names[n] = ("int", False)
        body = self.lines(inner, self.rng.randint(1, 3))
        body.append(Node("raw", [f"await task.wait({self.rng.randint(1, 2)})"]))
        body.append(Node("print", ['print("tick {', self.int(inner, 2), "} {", self.int(inner, 2), '}")']))
        loop = Node("raw", [f"for {n} in 1..{self.rng.randint(2, 4)} ", block(body)])
        return [Node("raw", ["spawn ", block([loop])])]

    def paced(self, s):
        """A loop that waits each turn, here."""
        inner = s.inner(loop=True)
        n = self.fresh("t")
        inner.names[n] = ("int", False)
        body = [Node("print", ['print("paced {', self.int(inner, 2), '}")'])] + self.lines(inner, self.rng.randint(0, 2))
        body.append(Node("raw", [f"await task.wait({self.rng.randint(1, 2)})"]))
        head = self.rng.choice([f"for {n} in 1..{self.rng.randint(2, 3)} ", f"for {n} in {self.list(s, 0).text()}.copy() "])
        return [Node("raw", [head, block(body)])]

    def each_foe(self, s):
        """Every foe, whose list may be kept one list a field."""
        n, a, b = self.fresh("f"), self.fresh("n"), self.fresh("n")
        inner = s.inner(loop=True)
        more = self.lines(inner, self.rng.randint(0, 1))
        own = [
            lambda: Node("set", [f"{n}.x = ", self.small(inner)]),
            lambda: Node("set", [f"{n}.hp -= ", self.number(0, 3)]),
            lambda: Node("set", [f"{n}.goal = .Hunt(", self.call("int", name(n, "Foe"), ".x"), ", since: ", self.int(inner, 1), ")"]),
            lambda: Node("raw", [f"{n}.goal = .Idle"]),
            lambda: Node("raw", [f'print("foe {{{n}.x}} {{{n}.hp}} {{{n}.goal}}")']),
            lambda: Node("raw", [f"if {n}.goal is .Idle ", block([Node("set", [f"{n}.goal = .Rest(", self.int(inner, 1), ")"])])]),
            lambda: Node(
                "raw",
                [
                    f"match {n}.goal ",
                    cases([
                        Node("raw", ["Idle => {}"]),
                        Node("raw", [f"Hunt({a}, since: {b}) => ", block([Node("raw", [f"{n}.x = {a} + {b} % 97"])])]),
                        Node("raw", [f"Rest({a}) if {a} > ", self.number(), " => ", block([Node("raw", [f"{n}.goal = .Hunt({a}, since: {n}.hp)"]), Node("raw", [f"g0 = ({a} + g0) % 1009"])])]),
                        Node("raw", ["Rest(_) => {}"]),
                    ]),
                ],
            ),
        ]
        body = more + [self.rng.choice(own)() for _ in range(self.rng.randint(1, 3))]
        return [Node("raw", [f"for {n} in foes ", block(body)])]

    def each_member(self, s):
        n = self.fresh("p")
        inner = s.inner(loop=True)
        inner.names[n] = ("P", False)
        return [Node("raw", [f"for {n} in team ", self.body(inner, 1, 3)])]

    def at_door(self, s):
        n, m = self.fresh("n"), self.fresh("n")
        one, two = s.inner(), s.inner()
        one.names[n] = ("int", False)
        two.names[m] = ("int", False)
        arms = [
            Node("raw", ["Shut => ", self.body(s.inner(), 1, 2)]),
            Node("raw", [f"Open({n}) => ", self.body(one, 1, 2)]),
            Node("raw", [f"Locked({m}) => ", self.body(two, 1, 2)]),
        ]
        return [Node("raw", ["match hall.door ", cases(arms)])]

    def drain(self, s):
        """A list emptied from its end; the body puts nothing back in it."""
        n = self.fresh("q")
        inner = s.inner(loop=True)
        inner.names[n] = ("int", False)
        xs = self.fresh("l")
        out = [Node("let", [f"let {xs}: [int] = ", self.list(s, 1), ".copy()"], name=xs, of="[int]", mutable=False)]
        s.names[xs] = ("[int]", False)
        return out + [Node("raw", [f"while let {n} = {xs}.pop() ", self.body(inner, 1, 2)])]

    def rows(self, s):
        """A loop left, or gone on with, from a loop inside it."""
        row, a, b = self.fresh("row"), self.fresh("i"), self.fresh("i")
        outer = s.inner(loop=True)
        outer.names[a] = ("int", False)
        inner = outer.inner()
        inner.names[b] = ("int", False)
        body = self.lines(inner, self.rng.randint(0, 1))
        go = Node("leave", [self.rng.choice(["break ", "continue "]) + row])
        body.append(Node("raw", ["if ", self.bool(inner, 1), " ", block([go])]))
        body += self.lines(inner, 1)
        loop = Node("raw", [f"for {b} in 1..", self.number(1, 3), " ", block(body)])
        return [Node("raw", [f"{row}: for {a} in 1..", self.number(1, 3), " ", block([loop] + self.lines(outer, 1))])]

    def sub_list(self, s):
        xs = self.list(s, 0)
        end = self.call("int", "(", self.int(s, 1), " % (", xs.copy(anew=True), ".len() + 1))")
        return self.let(s, "l", "[int]", value=self.call("[int]", xs, "[1..", end, "]"))

    def take(self, s):
        """An item taken out of a list at a place it has."""
        xs = self.list(s, 0)
        one = self.call("int", xs.copy(anew=True), ".remove(", self.rng.choice(["1", f"{xs.text()}.len()"]), ")")
        return [Node("if", ["if ", self.call("bool", "(", xs, ".len() > 1)"), " ", block([Node("print", ["print(", one, ")"])])])]

    def walk(self, s):
        n = self.fresh("x")
        inner = s.inner(loop=True)
        inner.names[n] = ("int", False)
        return [Node("raw", [f"for {n} in Countdown(left: ", self.int(s, self.head), " % 4) ", self.body(inner, 1, 3)])]

    def seated(self, s):
        """A tuple that may not be there, taken apart."""
        a, b = self.fresh("q"), self.fresh("s")
        inner = s.inner()
        inner.names[a], inner.names[b] = ("int", False), ("string", False)
        parts = [f"if let ({a}, {b}) = seat(", self.int(s, 1), ") ", self.body(inner, 1, 2)]
        return [Node("raw", parts + ([" else ", self.body(s.inner(), 1, 2)] if self.rng.random() < 0.5 else []))]

    def twice(self, s):
        """Lines given to a function that runs them twice."""
        n = self.fresh("n")
        inner = s.inner(result=None, loop=False)
        inner.names[n] = ("int", False)
        return [Node("raw", [f"await twice() |{n}| ", self.body(inner, 1, 3)])]

    def trade(self, s):
        a, b, t = self.fresh("x"), self.fresh("x"), self.fresh("t")
        inner = s.value()
        inner.names[a] = inner.names[b] = ("Bank", False)
        call = [f"let {t} = await Bank.trade(", self.player(s, 1), ", ", self.player(s, 1), f", |{a}, {b}| "]
        return [Node("raw", call + [self.body(inner, 1, 4), ")"]), Node("raw", [f'print("trade {{{t}}}")'])]

    def closure(self, s, named=False):
        """A function value that reads and sets the names around it."""
        f, n = self.fresh("c"), self.fresh("a")
        inner = s.inner(result="int", loop=False, waits=False)
        if "closure-sets-local" in self.off:
            inner.names = {k: (t, m and k in GLOBALS) for k, (t, m) in inner.names.items()}
        inner.names[n] = ("int", False)
        body = self.lines(inner, self.rng.randint(0, 3)) + [Node("tail", [self.small(inner)])]
        head = f"fn {f}({n}: int) -> int " if named else f"let {f} = |{n}: int| -> int "
        s.names[f] = ("fn(int) -> int", False)
        return [Node("raw", [head, block(body)])]

    def life(self, s):
        """Lines tied to a lifetime, and its end."""
        n = self.fresh("life")
        inner = lambda: s.inner(result=None, loop=False, waits=False)
        out = [Node("raw", [f"let {n} = Lifetime()"])]
        out.append(Node("raw", [f"on {n}.ended ", self.body(inner(), 1, 2)]))
        spawn = self.body(s.inner(result=None, loop=False, waits=True, ends=True), 1, 3)
        spawn.parts.insert(0, Node("raw", [f"await task.wait({self.rng.randint(1, 3)})"]))
        out.append(Node("raw", [f"spawn until {n} ", spawn]))
        out.append(Node("raw", [f"after({self.rng.randint(1, 4)}) until {n} ", self.body(inner(), 1, 2)]))
        if s.waits:
            out.append(Node("raw", [f"await task.wait({self.rng.randint(1, 3)})"]))
        return out + [Node("raw", [f"{n}.end()"])]

    # The program

    def function(self, short):
        types = ["int", "int", "P", "[int]", "V", "E", "Spark"] + (["Player", "Lamp", "Bank"] if self.world else [])
        params = [(self.fresh("a"), t) for t in self.rng.choices(types, k=self.rng.randint(1, 3))]
        if self.world:
            params.append((self.fresh("a"), "Player"))
        s = Scope({**self.globals, **{n: (t, False) for n, t in params}}, result="int")
        lines = [] if short else self.lines(s, self.rng.randint(2, 5))
        lines.append(Node("tail", [self.small(s)]))
        f = self.fresh("f")
        head = f"fn {f}({', '.join(f'{n}: {t}' for n, t in params)}) -> int "
        return Node("fn", [head, block(lines)], name=f, params=params, result="int", short=short)

    def program(self):
        common = COMMON.replace("    n: int = 1\n    lit", f"    {self.heat}: int = 1\n    lit")
        lines = from_text(common + (WORLD if self.world else ""))
        for _ in range(self.rng.randint(2, 8)):
            f = self.function(self.rng.random() < 0.3)
            lines.append(f)
            self.fns.append(f)
        given = {"n": ("int", False), "ps": ("[int]", False), "q": ("P", False)}
        head = "fn work(n: int, ps: [int], q: P) -> int "
        if self.world:
            given |= {"ana": ("Player", False), "bo": ("Player", False)}
            head = "fn work(n: int, ps: [int], q: P, ana: Player, bo: Player) -> int "
        s = Scope({**self.globals, **given}, result="int")
        size = (60, 200) if self.rng.random() < 0.03 and "long" not in self.off else (4, 9)
        work = self.lines(s, self.rng.randint(*size)) + [Node("tail", [self.small(s)])]
        lines.append(Node("fn", [head, block(work)], name="work", params=(), result="int"))
        return Node("program", lines + self.bells() + (self.players_side() + self.on_server() if self.world else self.alone()))

    def players_side(self):
        """What each player's client runs: a remote it hears, and lines that wait and read what is synced."""
        side = Side(self.rng, self.off)
        side.count = self.count + 1000
        given = {"n": ("int", False), "xs": ("[int]", False), "e": ("E", False)}
        fn = side.lines(Scope({**CLIENTS, "n": ("int", False)}, result="int"), self.rng.randint(1, 4))
        heard = side.lines(Scope({**CLIENTS, **given}, waits=True), self.rng.randint(1, 4))
        heard += from_text('side += n % 97\nprint("hear {n} {xs} {e} {f.x} {f.hp} {f.goal} {side} {shown(n)}")')
        loop = Scope(CLIENTS, loop=True, waits=True)
        turn = side.lines(loop, self.rng.randint(1, 4)) + [Node("raw", ["ask(", side.small(loop), ", ", side.list(loop, 2), ")"])]
        turn += from_text('await task.wait(2)\nprint("side {side} {cp} {total_bid} {lot.bid} {lot.by} {lot.goal} {Stats.mine.hits}")')
        self.count = side.count
        return from_text(CLIENT) + [
            Node("raw", ["client fn shown(n: int) -> int ", block([*fn, Node("tail", ["n % 7"])])]),
            Node("raw", ["client remote fn hear(n: int, xs: [int], e: E, f: Foe) ", block(heard)]),
            Node("raw", ["client ", block([Node("raw", ["for _ in 1..4 ", block(turn)])])]),
        ]

    def bells(self):
        """Handlers of an event of the program's own."""
        out = []
        self.off.add("bell")  # one that rang it again would never end
        world, fns = self.world, self.fns
        if world:  # it has no player to name
            self.world, self.fns = False, []
        for _ in range(self.rng.randint(0, 2)):
            n = self.fresh("n")
            s = Scope({**self.globals, n: ("int", False)}, waits=True)
            show = Node("raw", [f'print("bell {{{n}}}")'])
            out.append(Node("raw", [f"on bell |{n}| ", block([show] + self.lines(s, self.rng.randint(1, 3)))]))
        self.world, self.fns = world, fns
        return out

    def alone(self):
        """The calls of a program that runs on Luau alone, each on a thread of its own, so a stop ends only it."""
        lines = []
        s = Scope(self.globals)
        calls = [Node("raw", [c]) for c in ("work(1, gl, gp)", "work(6, [3, 2], P(a: 1, b: 0))", "work(2, gp.xs, gp)")]
        for f in self.fns * 2:
            values = [part for _, type in f.info["params"] for part in (self.value(type, s, 1), ", ")]
            calls.append(Node("raw", [f.info["name"] + "(", *values[:-1], ")"]))
        for call in calls:
            lines.append(Node("raw", ["spawn ", block([Node("raw", ['print("back {', call, '}")'])])]))
        return lines + [Node("raw", ["spawn ", block([Node("raw", ["await task.wait(60)"]), *self.shown()])])]

    def fraction(self, s):
        """A line that works out a number with a fraction, whose last digit native code must share."""
        still = s.inner(waits=False)  # a wait after `share` is read would lose what others set it to: an error
        n = lambda: self.small(still)
        part = str(self.rng.randint(1, 99) / 100)
        value = self.rng.choice([
            lambda: ["math.lerp(share, ", n(), f" * 0.31 % 1, {part})"],
            lambda: ["math.lerp(", n(), " / 7, share, share)"],
            lambda: [f"(share * {part} + ", n(), " / 3) % 1"],
            lambda: ["math.sqrt(math.abs(share + ", n(), f" * {part})) % 1"],
            lambda: [f"math.sin(share + {part}) ^ 2"],
            lambda: ["(Vector3(share, ", n(), f", 1) * {part}).Magnitude % 1"],
        ])
        return [Node("do", ["share = ", *value()])]

    def shown(self, more=()):
        """Lines that print what every top-level name holds."""
        names = ("gl", "gp", "g0", "Spark.len()", "gb", "hall", "kit", "ups", "downs", "tiles", "seen", "team", "gm", "grid", "kept", "bag", "string.len(buffer.tostring(bytes))", "share", *more)
        return [Node("raw", [f"print({n})"]) for n in names] + from_text(END)

    def on_server(self):
        """An event's handler, and the test two players play, whose saves are read again once they left."""
        n = self.fresh("n")
        heard = Node("raw", [f"on rang |{n}| ", block(from_text(f'total_bid += {n} % 50\nprint("rang {{{n}}} {{total_bid}}")'))])
        s = Scope({**self.globals, "ana": ("Player", False), "bo": ("Player", False)}, waits=True)
        body = from_text('let ana = await join("Ana")\nlet bo = await join("Bo")\nprint("back {work(1, gl, gp, ana, bo)}")')
        body += self.lines(s, self.rng.randint(1, 3))
        body += from_text('print("back {work(6, [3, 2], gp, bo, ana)}")\nawait task.wait(30)')
        body += self.shown(("total_bid", "lot", "Bank.of(ana)!", "Bank.of(bo)!", "Stats.of(ana)!", 'say.last(bo) ?? "-"'))
        body += from_text("await compare(ana)\nawait compare(bo)")
        body += from_text('await leave(ana)\nlet back = await join("Ana")\nprint(Bank.of(back)!)')
        return [heard, Node("raw", ['test("random") ', block(body)])]


# Code that changes something, left out where the order of turns isn't set.
QUIET = {
    "bump", "grow", "shrink", "poke", "yes", "maybe", "pop", "box", "douse", "mark", "with", "spark-add", "spark-fn",
    "own-fn", "closure", "hook", "steps", "await", "index", "field", "deep-field", "best", "score", "size", "len", "at", "divide", "sure", "stop",
    "index-name", "divide-name", "lines-in-lambda",
    "total", "map-read", "map-len", "box-read", "apply", "spark-len", "value-field", "contains", "is-value", "empty",
    "field-maybe", "map-get", "find", "any", "count", "end", "least", "case-asked", "case-whole", "if-case-value", "found-both", "let-kept", "match", "or-else", "is-nil", "result", "tried", "add-foe", "foes-len", "rise",
    "grown", "grown-at", "tile", "mate", "rooms", "seen", "door-is", "member", "team", "again",
    "many-list", "named-values", "defaults", "many", "own-type", "grid", "called", "kept", "string-len", "parsed",
    "match-int", "if-let-value", "lamp-field", "lamp-mark", "dim", "bank-field", "bank-lots", "pay", "hit", "lot-field", "stats-field", "three-same",
}  # fmt: skip


CLIENT = """
client var side = 0
client let cl: [int] = [5, 1, 4]
client let cm: [int: int] = [2: 7]
client let cp = P(a: 1, b: 2)
client let ce: E = .B(3)
client var cv = V(x: 1, y: 2)
client entity struct Mote {
    at: int
    n: int = 1
}
"""
CLIENTS = {
    "side": ("int", True),
    "cl": ("[int]", False),
    "cm": ("[int: int]", False),
    "cp": ("P", False),
    "ce": ("E", False),
    "cv": ("V", True),
}


class Side(Maker):
    """Writes the lines a player's client runs, from the kinds of code that use no name of the server's."""

    table = "cm"
    lists = ("cl", "cp.xs")
    KINDS = set(
        """
        leaf arithmetic rest minus max field deep-field value-field len at index-name total three three-same grow shrink score size best or-else
        map-read map-len result apply same pick mate many many-list defaults named-values own-type rounded clamped string-len parsed match-int
        if-let-value if-case-value count any end least case-asked case-whole found-both if-case if-found leave-missing if match steps closure compare and-or not contains is-case is-value is-nil empty shown shown-two join map-get find pop
        field-maybe field-list written filter map copy case field-case field-enum case-one case-two make-value plus flip field-value make
        make-more copy-struct mark with var let let-list let-struct let-value let-case let-plain let-maybe let-string let-map let-apart print
        print-one set-field add-field set-list-field set-case set-plain set-value set-maybe push set-item set-map remove-map clear sort retain
        turn call new-mate add-value sort-by sub-list take add if-let match-lines for for-place for-map range while tested for-next while-let
        labelled local-fn spawn ticks defer leave else-leave return else-return wait paced lot-field
        last-of table-remove pop-owned owned-len insert library library-remove move add-to until-long handed
        """.split()
    )

    def takes(self, kind):
        return kind in self.KINDS and kind not in self.off

    def lines(self, s, n):
        return super().lines(s, n) + (self.motes(s) if self.rng.random() < 0.15 else [])

    def motes(self, s):
        """The client's own entities, added, changed and removed."""
        m, total = self.fresh("d"), self.fresh("m")
        out = from_text(f"""var {total} = 0""")
        out.append(Node("raw", ["if Mote.len() < 30 ", block([Node("raw", ["Mote.add(at: ", self.small(s), ", n: ", self.small(s), ")"])])]))
        gone = Node("raw", [f"if {m}.n % 3 == 0 ", block([Node("raw", [f"Mote.remove({m})"]), Node("leave", ["continue"])])])
        body = [Node("raw", [f"{m}.at += {self.rng.randint(1, 9)}"]), gone, Node("raw", [f"{total} += {m}.at % 97"])]
        self.rng.shuffle(body)
        if body[-1] is not gone:
            body.append(Node("raw", [f"{m}.n += 1"]))
        out.append(Node("raw", [f"for {m} in Mote ", block(body)]))
        return out + from_text(f'print("motes {{{total}}} {{Mote.len()}}")')


def known():
    """The kinds of code left out because of a bug already listed, one a line in known.txt."""
    lines = (Path(__file__).parent / "known.txt").read_text().splitlines()
    return [line.split()[0] for line in lines if line.strip() and not line.startswith("#")]


def make(rng, off=(), world=False):
    """A program; with `world`, one that runs on the stand-in server, with players, saves and Instances."""
    return Maker(rng, off, world).program()
