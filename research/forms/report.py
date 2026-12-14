# Writes counts.md from forms.py's and forms_ts.py's counts: every form, how often it is written per 1,000 lines
# in each kind of project, and the methods, library calls and globals called most.
#
# As research/pains/rank.py does: a project's number is its count per 1,000 lines of its code (tests and data
# left out); a kind's number is the mean over its projects with at least 300 lines, so one big repository does not
# decide a kind; "all" is the mean of the four Luau kinds, so games count as much as libraries though they are
# fewer. roblox-ts projects are a column of their own, tools left out.
#
# Run as: python3 report.py out/forms.json out/forms-ts.json      (writes counts.md and out/summary.json)
import csv, json, os, sys
from collections import Counter, defaultdict

here = os.path.dirname(os.path.abspath(__file__))
MIN_LINES = 300
KINDS = ['game', 'library', 'framework', 'tool']

# The forms shown, in sections; each with how it is written in Luau. A key not listed here is counted but not shown.
LUAU = [
    ('Names and values', [
        ('local', '`local x = v`, a statement'),
        ('local.names', 'a name made by `local`'),
        ('local.names.assigned_later', '... that a later line assigns to again'),
        ('local.several', '`local a, b = ...`'),
        ('local.from_one_call', '`local ok, err = f()`: several names from one call'),
        ('local.no_value', '`local x` with no value'),
        ('local.typed', '`local x: T = v`'),
        ('local.const', '`const x = v` (Luau 0.7xx)'),
        ('local.require', '`local M = require(path)`'),
        ('local.service', '`local Players = game:GetService("Players")`'),
        ('assign', '`target = v`, a statement'),
        ('assign.name', '`x = v`'),
        ('assign.field', '`a.b = v`'),
        ('assign.field.Capital', '`part.Anchored = true`: a field with a capital, mostly a Roblox property'),
        ('assign.field.self', '`self.x = v`'),
        ('assign.index', '`t[k] = v`'),
        ('assign.several', '`a, b = v, w`'),
        ('assign.nil', '`x = nil`'),
        ('compound', '`x += v`, every operator'),
        ('compound.+', '`x += v`'),
        ('compound.-', '`x -= v`'),
        ('compound...', '`s ..= v`'),
        ('assign.could_be_compound', '`x = x + v`, written long'),
        ('assign.x_or_default', '`x = x or v`'),
        ('assign.append_hash_plus_1', '`t[#t + 1] = v`'),
    ]),
    ('Calls', [
        ('call', 'every call'),
        ('call_statement', 'a call as a statement'),
        ('call.method', '`obj:m(...)`'),
        ('call.method.self', '`self:m(...)`'),
        ('call.local', '`f(...)`, f a local'),
        ('call.global', '`print(...)`, a global'),
        ('call.library', '`math.floor(x)`, Luau\'s libraries'),
        ('call.dot', '`Module.f(...)`, a function in a table'),
        ('call.datatype', '`Vector3.new(...)`, Roblox\'s data types'),
        ('call.dot_new', '`Class.new(...)`, any other `.new`'),
        ('call.no_values', '`f()`'),
        ('call.4+_values', '`f(a, b, c, d)`: four values or more'),
        ('call.one_record', '`f({a = 1, b = 2})`: values by name, in a table'),
        ('call.no_parens', '`f"x"`, `f{...}`'),
        ('call.game_GetService', '`game:GetService("X")`'),
        ('call.WaitForChild', '`x:WaitForChild("Name")`'),
        ('call.FindFirst', '`x:FindFirstChild("Name")` and its kin'),
        ('call.chained_find', '`x:FindFirstChild("A"):FindFirstChild("B")`'),
        ('call.waits', 'a call to a Roblox method that waits (`yields` in the API), or `task.wait`'),
        ('call.waits.then_more', '... whose value goes on in a chain: `x:WaitForChild("A").Value`'),
    ]),
    ('Fields and indexes', [
        ('field', '`a.b`, read'),
        ('field.Capital', '`part.Position`: a field with a capital'),
        ('field.self', '`self.x`'),
        ('field.Enum', '`Enum.Material.Neon`'),
        ('field.child_by_name', '`workspace.Map.Door`: a child reached by its name, not a Roblox member'),
        ('field.game_Service', '`game.Players`: a service as a field'),
        ('index', '`t[k]`, read or written'),
        ('index.number', '`t[1]`'),
        ('index.string', '`t["name"]`'),
        ('index.other', '`t[k]`, k a name or more'),
    ]),
    ('Functions', [
        ('function', 'every function, named or not'),
        ('fn.local', '`local function f()`'),
        ('fn.field', '`function M.f()`'),
        ('fn.field.new', '`function M.new()`'),
        ('fn.method', '`function C:m()`'),
        ('fn.global', '`function f()`, a global'),
        ('fn.ends_in_return', 'a function whose last line is `return v`'),
        ('fn.params.0', 'no parameters'),
        ('fn.params.1', 'one parameter'),
        ('fn.params.2', 'two'),
        ('fn.params.3', 'three'),
        ('fn.params.4+', 'four or more'),
        ('fn.varargs', '`function f(...)`'),
        ('fn.typed_params', 'a parameter with a type'),
        ('fn.typed_return', '`function f(): T`'),
        ('fn.generic', '`function f<T>()`'),
        ('closure', '`function(...) ... end` as a value'),
        ('closure.one_line', '... whose body is one line or none'),
        ('closure.one_value', '... whose body is `return v` alone'),
        ('closure.connect', '... given to `:Connect` or `:Once`'),
        ('closure.spawn', '... given to `task.spawn`, `defer`, `delay`, `coroutine.wrap`'),
        ('closure.pcall', '... given to `pcall`'),
        ('closure.arg', '... given to any other call'),
        ('closure.table_field', '... as a table\'s field: `{ f = function() end }`'),
        ('closure.assign_field', '... set on a field: `M.f = function() end`'),
        ('closure.return', '... returned'),
        ('closure.local', '`local f = function() end`'),
        ('return', '`return`, every kind'),
        ('return.one', '`return v`'),
        ('return.several', '`return a, b`'),
        ('return.nothing', '`return` alone'),
        ('return.table', '`return { ... }`'),
        ('varargs', '`...` as a value'),
    ]),
    ('Control flow', [
        ('if', '`if c then`'),
        ('if.elseif', '`elseif c then`'),
        ('if.else', '`else`'),
        ('if.guard_return', '`if c then return v end`'),
        ('if.guard_return_nothing', '`if c then return end`'),
        ('if.guard_continue', '`if c then continue end`'),
        ('if.guard_break', '`if c then break end`'),
        ('if.not_x_then_x_=', '`if not x then x = v end`'),
        ('cond.compare', 'a condition that compares: `a > b`, `a == b`'),
        ('cond.truthy', '`if x then`, x a name or field'),
        ('cond.and_or', 'a condition joined with `and` or `or`'),
        ('cond.not_truthy', '`if not x then`'),
        ('cond.nil_compare', '`if x ~= nil then`, `== nil`'),
        ('cond.call', '`if f(x) then`'),
        ('cond.not_call', '`if not f(x) then`'),
        ('if_expr', '`if c then a else b` as a value'),
        ('for.in', '`for ... in ... do`'),
        ('for.in.plain', '`for k, v in t do`'),
        ('for.in.pairs', '`for k, v in pairs(t) do`'),
        ('for.in.ipairs', '`for i, v in ipairs(t) do`'),
        ('for.in.plain_call', '`for _, c in x:GetChildren() do`'),
        ('for.in.other_call', '`for ... in f(x) do`, another call'),
        ('for.in.next', '`for k, v in next, t do`'),
        ('for.in.string_iter', '`for w in string.gmatch(s, p) do`'),
        ('for.in.value_only', 'two names, and the body reads only the second'),
        ('for.in.key_and_value', 'two names, and the body reads both'),
        ('for.in.key_only', 'two names, and the body reads only the first'),
        ('for.in.one_name', 'one name'),
        ('for.in.underscore_key', 'the first name is `_`'),
        ('for.count', '`for i = a, b do`'),
        ('for.count_from_1', '`for i = 1, n do`'),
        ('for.count_to_len', '`for i = 1, #t do`'),
        ('for.count_step', '`for i = a, b, step do`'),
        ('while', '`while c do`'),
        ('while.true', '`while true do`'),
        ('repeat', '`repeat ... until c`'),
        ('break', '`break`'),
        ('continue', '`continue`'),
        ('do_block', '`do ... end`'),
    ]),
    ('Tables', [
        ('table', '`{ ... }`, every table made'),
        ('table.empty', '`{}`'),
        ('table.list', '`{a, b, c}`'),
        ('table.record', '`{x = 1, y = 2}`'),
        ('table.record.fields', 'a field in such a table'),
        ('table.record.as_value', '... given to a call'),
        ('table.record.same_name', '`{x = x}`: a field set from a local of its own name'),
        ('table.items', 'an item in a list'),
        ('table.keyed', '`{[k] = v}`'),
        ('table.keyed.strings', '`{["a b"] = v}`, keys all strings'),
        ('table.mixed', 'items and keys in one table'),
    ]),
    ('Operators and small values', [
        ('string', 'a string'),
        ('interp', '`` `x is {x}` ``'),
        ('concat_chain', '`a .. b .. c`, one chain'),
        ('number.whole', '`3`'),
        ('number.point', '`0.5`, `1e3`'),
        ('nil', '`nil`'),
        ('bool', '`true`, `false`'),
        ('op.==', '`==`'),
        ('op.~=', '`~=`'),
        ('op.nil_compare', '`x == nil`, `x ~= nil`'),
        ('op.type_check', '`typeof(x) == "Instance"`, `type(x) == "table"`'),
        ('op.<', '`<`'), ('op.<=', '`<=`'), ('op.>', '`>`'), ('op.>=', '`>=`'),
        ('op.and', '`and`'),
        ('op.or', '`or`'),
        ('or.default', '`x or v`, v a literal, table or function'),
        ('or.ternary', '`c and a or b`'),
        ('op.not', '`not`'),
        ('op.+', '`+`'), ('op.-', '`-`'), ('op.*', '`*`'), ('op./', '`/`'), ('op.//', '`//`'), ('op.%', '`%`'),
        ('op.^', '`^`'), ('op.neg', '`-x`'),
        ('op...', '`..`'),
        ('op.#', '`#t`'),
        ('parens', '`(a + b)`'),
    ]),
    ('Types', [
        ('type_alias', '`type T = ...`'),
        ('type_alias.export', '`export type T = ...`'),
        ('cast', '`x :: T`'),
    ]),
]

TS = [
    ('call', 'every call'), ('call.method', '`obj.m(...)`'), ('call.method.this', '`this.m(...)`'),
    ('call.plain', '`f(...)`'), ('call.library', '`math.floor(x)`'), ('new', '`new X(...)`'),
    ('call.one_record', '`f({ a: 1 })`'), ('call.optional', '`f?.()`'),
    ('field', '`a.b`'), ('field.this', '`this.x`'), ('index', '`t[k]`'), ('optional_chain', '`a?.b`'),
    ('non_null', '`x!`'), ('cast', '`x as T`'),
    ('const', '`const x = v`'), ('let', '`let x = v`'), ('local.no_value', '`let x;`'),
    ('destructure.array', '`const [a, b] = ...`'), ('destructure.object', '`const { a, b } = ...`'),
    ('assign', '`x = v`'), ('assign.field', '`a.b = v`'), ('assign.field.this', '`this.x = v`'), ('compound', '`x += v`'),
    ('op.++', '`i++`'), ('op.--', '`i--`'),
    ('function', 'every function'), ('fn.declaration', '`function f()`'), ('fn.method', 'a method in a class'),
    ('fn.constructor', '`constructor()`'), ('class', '`class C`'), ('interface', '`interface I`'),
    ('type_alias', '`type T = ...`'), ('enum', '`enum E`'), ('decorator', '`@Decorator()`'),
    ('closure', '`(x) => ...`, `function () {}` as a value'), ('closure.one_value', '`(x) => x.y`'),
    ('closure.connect', '... given to `.Connect`'), ('closure.arg', '... given to any other call'),
    ('fn.generic', '`f<T>()`'),
    ('return', '`return`'),
    ('if', '`if (c)`'), ('if.elseif', '`else if`'), ('if.else', '`else`'),
    ('if.guard_return', '`if (c) return v;`'), ('if.guard_return_nothing', '`if (c) return;`'),
    ('if.guard_continue', '`if (c) continue;`'),
    ('if_expr', '`c ? a : b`'), ('switch', '`switch`'),
    ('for.of', '`for (const x of xs)`'), ('for.of.pair', '`for (const [k, v] of m)`'),
    ('for.of.one_name', '`for (const x of xs)`'), ('for.of.pairs', '`for (const [k, v] of pairs(t))`'),
    ('for.classic', '`for (let i = 0; i < n; i++)`'), ('while', '`while (c)`'), ('while.true', '`while (true)`'),
    ('table', 'an object or array made'), ('table.empty', '`{}`'), ('table.empty_list', '`[]`'), ('table.list', '`[a, b]`'),
    ('table.record', '`{ a: 1 }`'), ('table.record.shorthand', '`{ a, b }`'), ('table.record.spread', '`{ ...o }`'),
    ('string', 'a string'), ('interp', '`` `x is ${x}` ``'), ('concat', '`"a" + b`'),
    ('op.===', '`===`'), ('op.!==', '`!==`'), ('op.nil_compare', '`x === undefined`'), ('op.&&', '`&&`'), ('op.||', '`||`'),
    ('op.??', '`??`'), ('or.default', '`x ?? v`, `x || v`, v a literal'), ('op.not', '`!x`'),
]


def load_groups(forms, ts):
    kinds = {r['repository']: r for r in csv.DictReader(open(os.path.join(here, '..', 'pains', 'kinds.tsv')), delimiter='\t')}
    groups = {k: sorted(d for d, a in forms.items() if kinds[d]['language'] == 'luau' and kinds[d]['kind'] == k
                        and a['lines'] >= MIN_LINES) for k in KINDS}
    groups['roblox-ts'] = sorted(d for d, a in ts.items() if a['lines'] >= MIN_LINES)
    return groups


def rate(data, repos, key, field='forms'):
    if not repos: return 0.0
    return sum(data[d][field].get(key, 0) * 1000 / data[d]['lines'] for d in repos) / len(repos)


def fmt(x):
    return '' if x is None else f'{x:,.1f}' if x < 100 else f'{x:,.0f}'


def main(forms_path, ts_path):
    forms = json.load(open(forms_path)); ts = json.load(open(ts_path))
    groups = load_groups(forms, ts)
    luau_repos = [d for k in KINDS for d in groups[k]]
    summary = {}
    out = []
    w = out.append
    lines = {k: sum(forms[d]['lines'] for d in groups[k]) for k in KINDS}
    tot = lambda f: sum(a[f] for a in forms.values())
    w('# Which forms real code is written in\n')
    w('Written by `research/forms/report.py` from `forms.py` and `forms_ts.py`. What the numbers mean is in [README.md](README.md).\n')
    w(f'Luau: {tot("lines"):,} lines in {tot("files"):,} files of {len(forms):,} repositories, read by Luau 0.750\'s parser. '
      f'Left out: {tot("unparsed_lines"):,} lines in {tot("unparsed_files"):,} files Luau could not parse, and '
      f'{tot("data_lines"):,} lines in {tot("data_files"):,} files of data. '
      'roblox-ts: ' + f'{sum(a["lines"] for a in ts.values()):,} lines in {sum(a["files"] for a in ts.values()):,} files of '
      f'{len(ts):,} repositories, read by TypeScript 5.9.3; {sum(a["data_lines"] for a in ts.values()):,} lines of data left out.\n')
    w('Projects with at least 300 lines, which make each column: ' + ', '.join(
        f'{len(groups[k])} {k}s ({lines[k]:,} lines)' if k != 'library' else f'{len(groups[k])} libraries ({lines[k]:,} lines)'
        for k in KINDS) + f', {len(groups["roblox-ts"])} roblox-ts projects.\n')
    w('Each number is how many times the form is written per 1,000 lines. **all** is the mean of the four Luau kinds; '
      '**projects** is the share of the Luau projects (all four kinds) that write it at least once.\n')
    for title, rows in LUAU:
        w(f'## {title}\n')
        w('| Form | Luau | games | libraries | frameworks | tools | all | projects |')
        w('|---|---|---:|---:|---:|---:|---:|---:|')
        for key, label in rows:
            r = [rate(forms, groups[k], key) for k in KINDS]
            allr = sum(r) / 4
            share = sum(1 for d in luau_repos if forms[d]['forms'].get(key, 0) > 0) / len(luau_repos)
            summary[key] = dict(zip(KINDS, r), all=allr, projects=share)
            w(f'| `{key}` | {label} | ' + ' | '.join(fmt(x) for x in r) + f' | **{fmt(allr)}** | {share:.0%} |')
        w('')
    # names called most
    def names_table(title, pred, n):
        keys = Counter()
        for d in luau_repos:
            for k, v in forms[d]['names'].items():
                if pred(k): keys[k] += v
        scored = []
        for k in keys:
            r = [rate(forms, groups[g], k, 'names') for g in KINDS]
            scored.append((sum(r) / 4, k, r))
        scored.sort(reverse=True)
        w(f'## {title}\n')
        w('| Call | games | libraries | frameworks | tools | all |')
        w('|---|---:|---:|---:|---:|---:|')
        for allr, k, r in scored[:n]:
            w(f'| `{k}` | ' + ' | '.join(fmt(x) for x in r) + f' | **{fmt(allr)}** |')
        w('')
    names_table('Methods called most (`x:Name(...)`)', lambda k: k.startswith(':'), 40)
    names_table('Library and data type calls called most', lambda k: '.' in k and not k.startswith(':'), 40)
    names_table('Globals called most', lambda k: k.endswith('()'), 25)
    w('## roblox-ts\n')
    w(f'The {len(groups["roblox-ts"])} roblox-ts projects with at least 300 lines, tools left out, per 1,000 lines, '
      'and the share of them that write each form.\n')
    w('| Form | TypeScript | roblox-ts | projects |')
    w('|---|---|---:|---:|')
    rts = groups['roblox-ts']
    for key, label in TS:
        r = rate(ts, rts, key)
        share = sum(1 for d in rts if ts[d]['forms'].get(key, 0) > 0) / len(rts)
        summary['ts:' + key] = dict(rate=r, projects=share)
        w(f'| `{key}` | {label} | {fmt(r)} | {share:.0%} |')
    w('')
    keys = Counter()
    for d in rts:
        for k, v in ts[d]['names'].items():
            if k.startswith('.'): keys[k] += v
    scored = sorted(((rate(ts, rts, k, 'names'), k) for k in keys), reverse=True)[:25]
    w('Methods called most in roblox-ts: ' + ', '.join(f'`{k}` {fmt(r)}' for r, k in scored) + '.\n')
    open(os.path.join(here, 'counts.md'), 'w').write('\n'.join(out))
    json.dump(summary, open(os.path.join(here, 'out', 'summary.json'), 'w'), indent=1, sort_keys=True)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
