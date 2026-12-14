# Counts the forms real Luau is written in, across the collected projects: which statements, calls, tables,
# closures, loops and operators people write, and how often, per 1,000 lines. Plan.md, research way 3: the forms
# written most often should be the clearest and shortest in Rivet.
#
# Each file is read by Luau's own parser (luau-ast, from Luau 0.750, the release the tests run on), so a form is
# counted from the syntax tree, not guessed from text. The files are the ones research/pains counted: the same
# folders skipped, tests left out (pains.TEST_PATH), and a file copied into several repositories counted once, in
# the repository whose history starts first. A file Luau cannot parse (Lua 5.x with goto, a template with holes) is
# left out and its lines are reported, and so is a file of data (at least 100 table items, and 0.8 or more a
# line: icon lists, translations, generated style rules).
#
# Run as: python3 forms.py /tmp/rc/heads out/forms.json        (about 5 minutes on 4 cores)
# Needs luau-ast:  cmake --build ~/.cache/rivet-luau/0.750/build --target Luau.Ast.CLI   (after tools/build-luau.sh)
import hashlib, json, os, subprocess, sys
from collections import Counter, defaultdict
from multiprocessing import Pool

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, '..', 'pains'))
from pains import SKIP_DIRS, TEST_PATH            # noqa: E402
from code import strip_luau, license_of          # noqa: E402

LUAU_AST = os.environ.get('LUAU_AST', os.path.expanduser('~/.cache/rivet-luau/0.750/build/luau-ast'))

LUAU_LIBS = {'math', 'string', 'table', 'task', 'coroutine', 'buffer', 'bit32', 'utf8', 'os', 'debug', 'vector'}
DATATYPES = {'Vector3', 'Vector2', 'CFrame', 'Color3', 'UDim', 'UDim2', 'Instance', 'TweenInfo', 'Ray', 'Region3',
             'NumberRange', 'NumberSequence', 'NumberSequenceKeypoint', 'ColorSequence', 'ColorSequenceKeypoint',
             'BrickColor', 'Rect', 'Random', 'DateTime', 'OverlapParams', 'RaycastParams', 'PhysicalProperties',
             'Font', 'Axes', 'Faces', 'Vector3int16', 'Vector2int16', 'Region3int16', 'PathWaypoint', 'SharedTable',
             'Content', 'Path2DControlPoint', 'RotationCurveKey', 'FloatCurveKey', 'CatalogSearchParams'}
SPAWNERS = {('task', 'spawn'), ('task', 'defer'), ('task', 'delay'), ('coroutine', 'wrap'), ('coroutine', 'create')}
BINOP = {'Add': '+', 'Sub': '-', 'Mul': '*', 'Div': '/', 'FloorDiv': '//', 'Mod': '%', 'Pow': '^', 'Concat': '..',
         'CompareNe': '~=', 'CompareEq': '==', 'CompareLt': '<', 'CompareLe': '<=', 'CompareGt': '>',
         'CompareGe': '>=', 'And': 'and', 'Or': 'or'}
# Every member name of Roblox's API as the compiler reads it (compiler/roblox/api.txt), and every class name: a
# capitalised field that is neither, read from an Instance, is a child found by its name (`model.Glow`).
_API = os.path.join(here, '..', '..', 'compiler', 'roblox', 'api.txt')
MEMBERS, CLASSES, YIELDS = set(), set(), {'Wait'}     # YIELDS: methods api.txt marks `yields`, and an event's Wait
for _l in open(_API):
    _w = _l.split()
    if len(_w) >= 2 and _l.startswith('  '): MEMBERS.add(_w[1].split('(')[0].split(':')[0])
    elif len(_w) >= 2 and _w[0] == 'class': CLASSES.add(_w[1])
    if _l.startswith('  fn ') and _l.rstrip().endswith(' yields'): YIELDS.add(_w[1].split('(')[0])
ANCHOR_FIELDS = {'Parent', 'Character', 'LocalPlayer', 'PlayerGui', 'PrimaryPart', 'Backpack', 'PlayerScripts'}
ANCHOR_CALLS = {'WaitForChild', 'FindFirstChild', 'FindFirstChildOfClass', 'FindFirstChildWhichIsA', 'FindFirstAncestor',
                'FindFirstAncestorOfClass', 'FindFirstAncestorWhichIsA', 'Clone', 'GetService'}
PLAIN = ('AstExprLocal', 'AstExprGlobal', 'AstExprIndexName', 'AstExprIndexExpr')
VALUES = ('AstExprConstantString', 'AstExprConstantNumber', 'AstExprTable',
          'AstExprFunction', 'AstExprInterpString')


def same(a, b):
    """Two expressions written the same way, places aside."""
    if type(a) is not type(b): return False
    if isinstance(a, dict):
        if a.keys() != b.keys(): return False
        return all(k == 'location' or k == 'indexLocation' or same(a[k], b[k]) for k in a
                   if k not in ('location', 'indexLocation'))
    if isinstance(a, list):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    return a == b


def from_instance(e):
    """Whether an index chain plainly starts from an Instance: script, game, workspace, a `.Parent`, a `:WaitForChild`."""
    while True:
        t = e['type']
        if t == 'AstExprGlobal': return e['global'] in ('script', 'game', 'workspace', 'Workspace')
        if t == 'AstExprIndexName':
            if e['index'] in ANCHOR_FIELDS: return True
            e = e['expr']; continue
        if t == 'AstExprIndexExpr': e = e['expr']; continue
        if t == 'AstExprCall':
            f = e['func']
            return f['type'] == 'AstExprIndexName' and f['index'] in ANCHOR_CALLS
        return False


def root_name(e):
    """The name an index chain starts from: `a` in a.b.c, or None."""
    while e['type'] in ('AstExprIndexName', 'AstExprIndexExpr'):
        e = e['expr']
    if e['type'] == 'AstExprGlobal': return e['global']
    if e['type'] == 'AstExprLocal': return e['local']['name']
    return None


class Count:
    def __init__(self, src):
        self.c = Counter()           # form -> times
        self.names = Counter()       # method names, library calls, globals called
        self.lines = src.split('\n')
        self.used = Counter()        # declaration place -> times read
        self.declared = []           # where each `local` name is declared
        self.assigned = set()        # declarations a later line assigns to

    def text(self, loc):
        a, b = loc.split(' - ')
        l1, c1 = map(int, a.split(',')); l2, c2 = map(int, b.split(','))
        if l1 == l2: return self.lines[l1][c1:c2]
        return '\n'.join([self.lines[l1][c1:]] + self.lines[l1 + 1:l2] + [self.lines[l2][:c2]])

    # ---- the walk ----

    def walk(self, n, parent=None, field=None):
        if isinstance(n, list):
            for x in n: self.walk(x, parent, field)
            return
        if not isinstance(n, dict): return
        t = n.get('type')
        if not isinstance(t, str): t = None
        f = getattr(self, t, None) if t else None
        if f: f(n, parent, field)
        for k, v in n.items():
            if k in ('local', 'luauType', 'location') or not isinstance(v, (dict, list)): continue
            if k == 'vars' and t in ('AstStatLocal', 'AstStatForIn'): continue
            if t and t.startswith('AstType'): continue
            self.walk(v, n, k)

    def uses(self, n):
        if isinstance(n, list):
            for x in n: self.uses(x)
        elif isinstance(n, dict):
            if n.get('type') == 'AstExprLocal': self.used[n['local']['location']] += 1
            for k, v in n.items():
                if k != 'local' and isinstance(v, (dict, list)): self.uses(v)

    # ---- statements ----

    def AstStatLocal(self, n, p, f):
        c = self.c; c['local'] += 1
        self.declared.extend(v['location'] for v in n['vars'])
        if len(n['vars']) > 1: c['local.several'] += 1
        if any(v['luauType'] for v in n['vars']): c['local.typed'] += 1
        if not n['values']: c['local.no_value'] += 1
        if any(v.get('isConst') for v in n['vars']): c['local.const'] += 1
        if len(n['vars']) > 1 and len(n['values']) == 1 and n['values'][0]['type'] == 'AstExprCall':
            c['local.from_one_call'] += 1
        for v in n['values']:
            if v['type'] == 'AstExprCall':
                fn = v['func']
                if fn['type'] == 'AstExprIndexName' and fn['index'] == 'GetService' and v['self']:
                    c['local.service'] += 1
                if fn['type'] == 'AstExprGlobal' and fn['global'] == 'require':
                    c['local.require'] += 1

    def AstStatAssign(self, n, p, f):
        c = self.c; c['assign'] += 1
        for v in n['vars']:
            if v['type'] == 'AstExprLocal': self.assigned.add(v['local']['location'])
        if len(n['vars']) > 1: c['assign.several'] += 1
        v0 = n['vars'][0]
        if v0['type'] == 'AstExprIndexName':
            c['assign.field'] += 1
            if v0['index'][:1].isupper(): c['assign.field.Capital'] += 1
            if root_name(v0) == 'self': c['assign.field.self'] += 1
        elif v0['type'] == 'AstExprIndexExpr': c['assign.index'] += 1
        else: c['assign.name'] += 1
        if len(n['vars']) == 1 and len(n['values']) == 1:
            v = n['values'][0]
            if v['type'] == 'AstExprBinary' and same(v['left'], v0) and v['op'] in BINOP and v['op'] not in ('And', 'Or') \
                    and not v['op'].startswith('Compare'):
                c['assign.could_be_compound'] += 1
            if v['type'] == 'AstExprBinary' and v['op'] == 'Or' and same(v['left'], v0):
                c['assign.x_or_default'] += 1
            if v0['type'] == 'AstExprIndexExpr' and v['type'] != 'AstExprConstantNil':
                k = v0['index']
                if k['type'] == 'AstExprBinary' and k['op'] == 'Add' and k['left']['type'] == 'AstExprUnary' \
                        and k['left']['op'] == 'Len':
                    c['assign.append_hash_plus_1'] += 1
            if v['type'] == 'AstExprConstantNil': c['assign.nil'] += 1

    def AstStatCompoundAssign(self, n, p, f):
        if n['var']['type'] == 'AstExprLocal': self.assigned.add(n['var']['local']['location'])
        self.c['compound'] += 1; self.c['compound.' + BINOP.get(n['op'], n['op'])] += 1

    def AstStatExpr(self, n, p, f):
        self.c['call_statement' if n['expr']['type'] == 'AstExprCall' else 'expr_statement'] += 1

    def AstStatIf(self, n, p, f):
        c = self.c
        if f == 'elsebody': c['if.elseif'] += 1
        else: c['if'] += 1
        e = n.get('elsebody')
        if e and e['type'] == 'AstStatBlock': c['if.else'] += 1
        body = n['thenbody']['body']
        if not e and len(body) == 1:
            k = body[0]['type']
            if k == 'AstStatReturn': c['if.guard_return' + ('' if body[0]['list'] else '_nothing')] += 1
            elif k == 'AstStatContinue': c['if.guard_continue'] += 1
            elif k == 'AstStatBreak': c['if.guard_break'] += 1
        self.condition(n['condition'])
        if f != 'elsebody' and not e and len(body) == 1 and body[0]['type'] in ('AstStatAssign',) \
                and n['condition']['type'] == 'AstExprUnary' and n['condition']['op'] == 'Not' \
                and same(n['condition']['expr'], body[0]['vars'][0]):
            c['if.not_x_then_x_='] += 1           # if not x then x = ... end: a default filled in

    def condition(self, e):
        c = self.c
        while e['type'] == 'AstExprGroup': e = e['expr']
        t = e['type']
        if t in PLAIN: c['cond.truthy'] += 1
        elif t == 'AstExprUnary' and e['op'] == 'Not' and e['expr']['type'] in PLAIN: c['cond.not_truthy'] += 1
        elif t == 'AstExprCall': c['cond.call'] += 1
        elif t == 'AstExprUnary' and e['op'] == 'Not' and e['expr']['type'] == 'AstExprCall': c['cond.not_call'] += 1
        elif t == 'AstExprBinary' and e['op'] in ('CompareEq', 'CompareNe') and \
                'AstExprConstantNil' in (e['left']['type'], e['right']['type']):
            c['cond.nil_compare'] += 1
        elif t == 'AstExprBinary' and e['op'] in ('And', 'Or'): c['cond.and_or'] += 1
        elif t == 'AstExprBinary': c['cond.compare'] += 1
        else: c['cond.other'] += 1

    def AstStatWhile(self, n, p, f):
        c = self.c; c['while'] += 1
        if n['condition']['type'] == 'AstExprConstantBool' and n['condition']['value']: c['while.true'] += 1
        else: self.condition(n['condition'])

    def AstStatRepeat(self, n, p, f): self.c['repeat'] += 1
    def AstStatBreak(self, n, p, f): self.c['break'] += 1
    def AstStatContinue(self, n, p, f): self.c['continue'] += 1

    def AstStatBlock(self, n, p, f):
        if p is not None and p.get('type') == 'AstStatBlock' and f == 'body': self.c['do_block'] += 1

    def AstStatReturn(self, n, p, f):
        c = self.c; c['return'] += 1
        k = len(n['list'])
        c['return.' + ('nothing' if k == 0 else 'one' if k == 1 else 'several')] += 1
        if k == 1 and n['list'][0]['type'] == 'AstExprTable': c['return.table'] += 1

    def AstStatFor(self, n, p, f):
        c = self.c; c['for.count'] += 1
        if n.get('step'): c['for.count_step'] += 1
        fr, to = n['from'], n['to']
        if fr['type'] == 'AstExprConstantNumber' and fr['value'] == 1: c['for.count_from_1'] += 1
        if to['type'] == 'AstExprUnary' and to['op'] == 'Len': c['for.count_to_len'] += 1

    def AstStatForIn(self, n, p, f):
        c = self.c; c['for.in'] += 1
        vals = n['values']; vars_ = n['vars']
        how = 'other'
        if len(vals) == 1 and vals[0]['type'] == 'AstExprCall' and vals[0]['func']['type'] == 'AstExprGlobal':
            g = vals[0]['func']['global']
            if g in ('ipairs', 'pairs'): how = g
        elif len(vals) >= 1 and vals[0]['type'] == 'AstExprGlobal' and vals[0]['global'] == 'next': how = 'next'
        if how == 'other' and len(vals) == 1:
            v = vals[0]
            if v['type'] == 'AstExprCall':
                fn = v['func']
                if fn['type'] == 'AstExprIndexName' and v['self'] and fn['index'] in ('GetChildren', 'GetDescendants', 'GetPlayers', 'GetTagged'):
                    how = 'plain_call'
                elif fn['type'] == 'AstExprIndexName' and root_name(fn) == 'string':
                    how = 'string_iter'
                else: how = 'other_call'
            else: how = 'plain'
        c['for.in.' + how] += 1
        # which loop names the body reads: both, the value only, or the key only
        self.uses(n['body'])
        names = [v['name'] for v in vars_]
        read = [self.used[v['location']] > 0 and v['name'] != '_' for v in vars_]
        if len(vars_) == 1: c['for.in.one_name'] += 1
        elif len(vars_) == 2:
            if read[0] and read[1]: c['for.in.key_and_value'] += 1
            elif read[1]: c['for.in.value_only'] += 1
            elif read[0]: c['for.in.key_only'] += 1
            else: c['for.in.neither'] += 1
        else: c['for.in.three_or_more'] += 1
        if names and names[0] == '_': c['for.in.underscore_key'] += 1
        if any(v['luauType'] for v in vars_): c['for.in.typed'] += 1

    def AstStatLocalFunction(self, n, p, f): self.c['fn.local'] += 1; self.func_shape(n['func'])

    def AstStatFunction(self, n, p, f):
        c = self.c
        nm = n['name']
        if nm['type'] == 'AstExprIndexName':
            c['fn.method' if nm['op'] == ':' else 'fn.field'] += 1
            if nm['op'] == '.' and nm['index'] == 'new': c['fn.field.new'] += 1
        else: c['fn.global'] += 1
        self.func_shape(n['func'])

    def func_shape(self, fn):
        c = self.c; c['function'] += 1
        k = len(fn['args'])
        c['fn.params.' + ('0' if k == 0 else '1' if k == 1 else '2' if k == 2 else '3' if k == 3 else '4+')] += 1
        if fn['vararg']: c['fn.varargs'] += 1
        if fn.get('generics'): c['fn.generic'] += 1
        if any(a['luauType'] for a in fn['args']): c['fn.typed_params'] += 1
        if fn.get('returnAnnotation'): c['fn.typed_return'] += 1
        body = fn['body']['body']
        if body and body[-1]['type'] == 'AstStatReturn' and body[-1]['list']: c['fn.ends_in_return'] += 1

    def AstStatTypeAlias(self, n, p, f):
        self.c['type_alias'] += 1
        if n.get('exported'): self.c['type_alias.export'] += 1

    def AstStatTypeFunction(self, n, p, f): self.c['type_function'] += 1
    def AstStatDeclareGlobal(self, n, p, f): self.c['declare'] += 1

    # ---- expressions ----

    def AstExprFunction(self, n, p, f):
        pt = p.get('type') if p else None
        if pt in ('AstStatLocalFunction', 'AstStatFunction'): return
        c = self.c; c['closure'] += 1
        self.func_shape(n)
        body = n['body']['body']
        if len(body) == 1 and body[0]['type'] == 'AstStatReturn' and len(body[0]['list']) == 1:
            c['closure.one_value'] += 1
        if len(body) <= 1: c['closure.one_line'] += 1
        where = 'other'
        if pt == 'AstExprCall' and f == 'args':
            fn = p['func']
            where = 'arg'
            if fn['type'] == 'AstExprIndexName':
                if p['self'] and fn['index'].lower() in ('connect', 'once', 'connectparallel'): where = 'connect'
                elif (root_name(fn), fn['index']) in SPAWNERS: where = 'spawn'
                elif root_name(fn) == 'table' and fn['index'] == 'sort': where = 'sort'
            elif fn['type'] == 'AstExprGlobal':
                if fn['global'] in ('pcall', 'xpcall'): where = 'pcall'
                elif fn['global'] in ('spawn', 'delay'): where = 'spawn'
        elif pt == 'AstExprTableItem': where = 'table_field'
        elif pt == 'AstStatLocal': where = 'local'
        elif pt == 'AstStatAssign': where = 'assign_field' if p['vars'][0]['type'] != 'AstExprLocal' and p['vars'][0]['type'] != 'AstExprGlobal' else 'assign'
        elif pt == 'AstStatReturn': where = 'return'
        c['closure.' + where] += 1

    def AstExprCall(self, n, p, f):
        c = self.c; c['call'] += 1
        fn = n['func']; nm = self.names
        waits = (n['self'] and fn['index'] in YIELDS) or (fn['type'] == 'AstExprGlobal' and fn['global'] == 'wait') \
            or (fn['type'] == 'AstExprIndexName' and not n['self'] and fn['expr']['type'] == 'AstExprGlobal'
                and fn['expr']['global'] == 'task' and fn['index'] == 'wait')
        if waits:
            c['call.waits'] += 1                                           # a call that yields
            if p and p.get('type') in ('AstExprIndexName', 'AstExprIndexExpr') and f == 'expr':
                c['call.waits.then_more'] += 1                             # x:WaitForChild("A"):WaitForChild("B"), ...).Value
        if not n['args']: c['call.no_values'] += 1
        elif len(n['args']) >= 4: c['call.4+_values'] += 1
        fe = fn['location'].split(' - ')[1]; a0 = n['argLocation'].split(' - ')[0]
        if '(' not in self.text(fe + ' - ' + a0):
            c['call.no_parens'] += 1                                       # f{...} or f"..."
        if len(n['args']) == 1 and n['args'][0]['type'] == 'AstExprTable' and n['args'][0]['items'] \
                and all(i['kind'] == 'record' for i in n['args'][0]['items']):
            c['call.one_record'] += 1                                      # f({a = 1}) : named values
        if fn['type'] == 'AstExprIndexName':
            if n['self']:
                c['call.method'] += 1; nm[':' + fn['index']] += 1
                if root_name(fn) == 'self': c['call.method.self'] += 1
                if fn['index'] in ('WaitForChild',): c['call.WaitForChild'] += 1
                if fn['index'].startswith('FindFirst'): c['call.FindFirst'] += 1
                if fn['expr']['type'] == 'AstExprCall' and fn['expr']['func']['type'] == 'AstExprIndexName' \
                        and fn['expr']['func']['index'].startswith(('FindFirst', 'WaitForChild')):
                    c['call.chained_find'] += 1
                if fn['index'] == 'GetService' and root_name(fn) == 'game': c['call.game_GetService'] += 1
            else:
                r = root_name(fn)
                inner = fn['expr']
                if r in LUAU_LIBS and inner['type'] == 'AstExprGlobal':
                    c['call.library'] += 1; nm[r + '.' + fn['index']] += 1
                elif r in DATATYPES and inner['type'] == 'AstExprGlobal':
                    c['call.datatype'] += 1; nm[r + '.' + fn['index']] += 1
                elif fn['index'] == 'new': c['call.dot_new'] += 1
                else:
                    c['call.dot'] += 1
                    if r == 'self': c['call.dot.self'] += 1
        elif fn['type'] == 'AstExprGlobal':
            c['call.global'] += 1; nm[fn['global'] + '()'] += 1
        elif fn['type'] == 'AstExprLocal':
            c['call.local'] += 1
        else:
            c['call.other'] += 1

    def AstExprIndexName(self, n, p, f):
        if p and p.get('type') == 'AstExprCall' and f == 'func': return
        if p and p.get('type') == 'AstStatAssign' and f == 'vars': return
        if p and p.get('type') == 'AstStatFunction' and f == 'name': return
        c = self.c; c['field'] += 1
        r = root_name(n)
        if r == 'self': c['field.self'] += 1
        if r == 'Enum': c['field.Enum'] += 1 if n['expr']['type'] == 'AstExprIndexName' else 0
        if n['index'][:1].isupper():
            c['field.Capital'] += 1
            ix = n['index']
            if ix not in MEMBERS and from_instance(n['expr']):
                if n['expr']['type'] == 'AstExprGlobal' and n['expr']['global'] == 'game' and ix in CLASSES:
                    c['field.game_Service'] += 1                         # game.Players
                else:
                    c['field.child_by_name'] += 1                        # model.Glow, script.Parent.Remotes

    def AstExprIndexExpr(self, n, p, f):
        c = self.c; c['index'] += 1
        k = n['index']['type']
        c['index.' + ('string' if k == 'AstExprConstantString' else 'number' if k == 'AstExprConstantNumber' else 'other')] += 1

    def AstExprTable(self, n, p, f):
        c = self.c; c['table'] += 1; c['table.items'] += len(n['items'])
        kinds = {i['kind'] for i in n['items']}
        k = 'empty' if not kinds else 'list' if kinds == {'item'} else 'record' if kinds == {'record'} \
            else 'keyed' if kinds == {'general'} else 'mixed'
        c['table.' + k] += 1
        if k == 'record':
            c['table.record.fields'] += len(n['items'])
            c['table.record.same_name'] += sum(1 for i in n['items'] if i['value']['type'] == 'AstExprLocal'
                                               and i['value']['local']['name'] == i['key']['value'])   # {root = root}
            pt = p.get('type') if p else None
            if pt == 'AstExprCall': c['table.record.as_value' if f == 'args' else 'table.record.other'] += 1
        if k == 'keyed':
            keys = {i['key']['type'] for i in n['items']}
            if keys == {'AstExprConstantString'}: c['table.keyed.strings'] += 1

    def AstExprConstantString(self, n, p, f):
        if p and p.get('type') == 'AstExprTableItem' and f == 'key' and p['kind'] == 'record': return
        self.c['string'] += 1

    def AstExprInterpString(self, n, p, f): self.c['interp'] += 1

    def AstExprConstantNumber(self, n, p, f):
        t = self.text(n['location']).lower()
        whole = not ('.' in t or ('e' in t and not t.startswith('0x')) or 'inf' in t or 'nan' in t)
        self.c['number.whole' if whole else 'number.point'] += 1

    def AstExprConstantNil(self, n, p, f): self.c['nil'] += 1
    def AstExprConstantBool(self, n, p, f): self.c['bool'] += 1
    def AstExprVarargs(self, n, p, f): self.c['varargs'] += 1
    def AstExprGroup(self, n, p, f): self.c['parens'] += 1
    def AstExprIfElse(self, n, p, f): self.c['if_expr'] += 1
    def AstExprTypeAssertion(self, n, p, f): self.c['cast'] += 1

    def AstExprLocal(self, n, p, f):
        self.c['name.local'] += 1
        if n['local']['name'] == 'self': self.c['name.self'] += 1

    def AstExprGlobal(self, n, p, f):
        self.c['name.global'] += 1

    def AstExprUnary(self, n, p, f):
        self.c['op.' + {'Not': 'not', 'Minus': 'neg', 'Len': '#'}.get(n['op'], n['op'])] += 1

    def AstExprBinary(self, n, p, f):
        c = self.c; op = n['op']; c['op.' + BINOP.get(op, op)] += 1
        if op == 'Concat' and not (p and p.get('type') == 'AstExprBinary' and p['op'] == 'Concat'):
            c['concat_chain'] += 1
        if op == 'Or' and not (p and p.get('type') in ('AstStatIf', 'AstStatWhile', 'AstStatRepeat', 'AstExprUnary')):
            l = n['left']
            if l['type'] == 'AstExprBinary' and l['op'] == 'And': c['or.ternary'] += 1     # a and b or c
            elif n['right']['type'] in VALUES: c['or.default'] += 1                       # x or 0, x or {}
        if op in ('CompareEq', 'CompareNe'):
            if 'AstExprConstantNil' in (n['left']['type'], n['right']['type']): c['op.nil_compare'] += 1
            for s in (n['left'], n['right']):
                if s['type'] == 'AstExprCall' and s['func']['type'] == 'AstExprGlobal' \
                        and s['func']['global'] in ('typeof', 'type'):
                    c['op.type_check'] += 1


def parse(path):
    r = subprocess.run([LUAU_AST, path], capture_output=True)
    if r.returncode != 0: return None
    try: return json.loads(r.stdout)
    except ValueError: return None


def count_file(job):
    path, = job
    src = open(path, errors='replace').read()
    tree = parse(path)
    if tree is None: return None
    k = Count(src)
    k.walk(tree['root'])
    k.c['local.names'] = len(k.declared)
    k.c['local.names.assigned_later'] = sum(1 for d in k.declared if d in k.assigned)
    return dict(k.c), dict(k.names)


def files_of(root, d):
    p = os.path.join(root, d)
    for dp, dn, fn in os.walk(p):
        dn[:] = sorted(x for x in dn if x not in SKIP_DIRS)
        for f in sorted(fn):
            if not f.endswith(('.lua', '.luau')) or f.endswith(('.d.luau', '.d.lua')): continue
            fp = os.path.join(dp, f)
            yield fp, os.path.relpath(fp, p).replace(os.sep, '/')


def main(root, out_path):
    code = json.load(open(os.path.join(here, '..', 'pains', 'out', 'code.json')))
    jobs, meta, owner = [], [], {}
    for d in sorted(os.listdir(root)):
        if d not in code: continue
        for fp, rel in files_of(root, d):
            try: src = open(fp, errors='replace').read()
            except OSError: continue
            if len(src) > 2_000_000: continue
            lines = [l for l in strip_luau(src).splitlines() if l.strip()]
            if not lines: continue
            h = hashlib.sha1('\n'.join(l.strip() for l in lines).encode()).hexdigest()
            test = bool(TEST_PATH.search(rel))
            meta.append((d, rel, fp, h, len(lines), test))
            if not test and (h not in owner or (code[d]['first'], d) < (code[owner[h]]['first'], owner[h])):
                owner[h] = d
    todo = [(d, rel, fp, h, nl) for d, rel, fp, h, nl, test in meta if not test and owner.get(h) == d]
    seen, uniq = set(), []
    for t in todo:
        if t[3] in seen: continue
        seen.add(t[3]); uniq.append(t)
    print(f'{len(uniq)} files to read', file=sys.stderr)
    with Pool(4) as pool:
        results = pool.map(count_file, [(t[2],) for t in uniq], chunksize=16)
    repos = defaultdict(lambda: dict(lines=0, files=0, unparsed_lines=0, unparsed_files=0, data_lines=0, data_files=0,
                                     forms=Counter(),
                                     names=Counter()))
    per_file = []
    for (d, rel, fp, h, nl), r in zip(uniq, results):
        a = repos[d]
        if r is None:
            a['unparsed_lines'] += nl; a['unparsed_files'] += 1; continue
        forms, names = r
        if forms.get('table.items', 0) >= max(100, 0.8 * nl):          # a file of data: a table written by a tool
            a['data_lines'] += nl; a['data_files'] += 1; continue
        a['lines'] += nl; a['files'] += 1
        a['forms'].update(forms); a['names'].update(names)
        if 40 <= nl <= 400 and code[d]['license']:
            per_file.append(dict(repo=d, path=rel, lines=nl, forms=forms))
    out = {d: dict(a, forms=dict(a['forms']), names=dict(a['names']), license=code[d]['license'],
                   head=code[d]['head']) for d, a in sorted(repos.items())}
    json.dump(out, open(out_path, 'w'), indent=0)
    json.dump(per_file, open(os.path.join(os.path.dirname(out_path), 'files.json'), 'w'))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
