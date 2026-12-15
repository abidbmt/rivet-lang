#!/usr/bin/env python3
"""What the collection's code does with states: fields set and compared by hand, moves through a library,
and the checks on a move (pain 60, research/state-machines.md).

    python3 research/scripts/states.py /tmp/rc/repos research/pains/kinds.tsv > research/out/states.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, with comments taken out (block comments too), it counts:

    state sets          a state field set to a name or an enum's value: `state = "Chase"`,
                        `self.State = States.Idle`, `roundState = RoundState.Intermission`;
                        not a type's declaration, nor a call (`PlayerState.get(player)`)
    state compares      the same fields compared with a name or value: `if state == "Chase"`
    files with states   files with a state set
    moves by call       a library's or a game's own move: `:ChangeState(`, `:SetState(`,
                        `:TransitionTo(`, `:transition("Idle")`, `machine.send(`; not React's
                        `setState`, a Humanoid's `ChangeState`, a definition, a tween's
                        `transition({ ... })` that names no state, nor a UI field's `SetState`
    enter and exit      functions named for a state's start or end: `OnEnter`, `onExit`, `Enter`
    move checks         a check that a move is allowed: `CanChangeState`, `canTransition`,
                        `CanTransition`, a table of `transitions`, `allowedTransitions`
    machines            names of a state machine or behaviour tree: `StateMachine`, `FSM`,
                        `createMachine`, `BehaviorTree`

A row a project, then totals and the number of projects with each, then the same for the
projects research/pains/kinds.tsv calls games. An npm package's code is in its `out` folder,
which is read there and skipped elsewhere.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
KINDS_FILE = sys.argv[2] if len(sys.argv) > 2 else None
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|_Index|Packages|DevPackages|"
    r"\.lune|\.lpm|target|dist|out|vendor)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT = re.compile(r"^\s*(--|//)")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

FIELD = (r"(?:\b(?:self|this)\.)?\b(?:state|State|currentState|CurrentState|current_state|phase|Phase|gameState|GameState|"
         r"game_state|roundState|RoundState|round_state|status|Status|mode|Mode)\b")
# A name or an enum's value, not a call on a module named for states (`PlayerState.get(player)`).
VALUE = r"(?:\"[A-Za-z_ ]+\"|'[A-Za-z_ ]+'|[A-Z][A-Za-z]*(?:States?|Phases?|Status|Modes?)\.[A-Za-z_]+(?![\w.(:]))"
SET = re.compile(FIELD + r"\s*=\s*" + VALUE)
COMPARE = re.compile(FIELD + r"\s*(?:==|~=|!=|===|!==)\s*" + VALUE)
# A type's declaration, `type State = "idle" | "busy"`, sets nothing.
TYPE_LINE = re.compile(r"^\s*(?:export\s+)?type\s")
# Not React's or Roact's `setState`, a component's own state, nor a Humanoid's `ChangeState(Enum.HumanoidStateType...)`.
# `moves` drops the rest that are no move: a Humanoid's `ChangeState("Ragdoll")`, a definition, a type's
# signature, a tween's or a switcher's `transition({ ... })` with no state named, a UI field's `SetState`.
MOVES = re.compile(r"[.:](?:ChangeState|SetState|TransitionTo|Transition|SwitchState|EnterState|GoToState|changeState|"
                   r"transitionTo|transition|switchState|goToState)\s*\((?!\s*Enum\.)|\b(?:machine|actor|service|fsm)\s*[.:]\s*send\s*\(")
HUMANOID = re.compile(r"(?i)hum\w*\"?\)?\??\s*[.:]\s*(?:ChangeState|SetState)\b")
FIELD_SET = re.compile(r"(?i)field\w*(?:\.\w+)*\s*[.:]\s*SetState\b")
SIGNATURE = re.compile(r"^\(\s*\w+\s*:\s*\w")


def moves(line):
    n = 0
    for m in MOVES.finditer(line):
        args = line[m.end() - 1:]
        name = m.group(0).lstrip(".:").split("(")[0].strip()
        if HUMANOID.search(line) or FIELD_SET.search(line) or SIGNATURE.match(args):
            continue
        if re.search(r"\bfunction\b", line[:m.start()]):
            continue
        if name.lower() == "transition" and not re.search(r"[\"']", args.split(")")[0]):
            continue
        n += 1
    return n


ENTER = re.compile(r"\b(?:function\s+(?:\w+[.:])*|(?:\w+\.)?)(?:OnEnter|OnExit|onEnter|onExit|OnLeave|onLeave|Enter|Exit|enter|exit)"
                   r"\s*(?:=\s*function\s*)?\(")
CHECKS = re.compile(r"\b(?:CanChangeState|canChangeState|canTransition|CanTransition|CanTransitionTo|canTransitionTo|"
                    r"allowedTransitions|AllowedTransitions|validTransitions|ValidTransitions)\b|\b[Tt]ransitions\s*=\s*\{")
MACHINES = re.compile(r"\b(?:StateMachine|FiniteStateMachine|FSM|HSM|createMachine|BehaviorTree\d?|BehaviourTree)\b")
ORDER = ["state sets", "state compares", "files with states", "moves by call", "enter and exit", "move checks", "machines"]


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
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d) or (npm and d == "out")]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def main():
    print("project\t" + "\t".join(ORDER))
    totals = collections.Counter()
    having = collections.Counter()
    kind_of = {}
    if KINDS_FILE:
        for line in open(KINDS_FILE, encoding="utf-8").read().split("\n")[1:]:
            cells = line.split("\t")
            if len(cells) > 1:
                kind_of[cells[0]] = cells[1]
    games = sum(1 for k in kind_of.values() if k == "game")
    game_totals = collections.Counter()
    game_having = collections.Counter()
    for name, path in projects(REPOS):
        count = collections.Counter()
        for f in files(path, name.startswith("npm/")):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000:
                continue
            text = BLOCK_TS.sub("", text) if f.endswith((".ts", ".tsx")) else BLOCK_LUAU.sub("", text)
            lines = ["" if COMMENT.match(line) else line for line in text.split("\n")]
            sets = sum(len(SET.findall(line)) for line in lines if not TYPE_LINE.match(line))
            count["state sets"] += sets
            count["state compares"] += sum(len(COMPARE.findall(line)) for line in lines)
            if sets:
                count["files with states"] += 1
            count["moves by call"] += sum(moves(line) for line in lines)
            count["enter and exit"] += sum(len(ENTER.findall(line)) for line in lines)
            count["move checks"] += sum(len(CHECKS.findall(line)) for line in lines)
            count["machines"] += sum(len(MACHINES.findall(line)) for line in lines)
        if not any(count.values()):
            continue
        print("\t".join([name] + [str(count[k]) for k in ORDER]))
        for k in ORDER:
            totals[k] += count[k]
            if count[k]:
                having[k] += 1
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                if count[k]:
                    game_having[k] += 1
    print()
    for k in ORDER:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in ORDER:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
