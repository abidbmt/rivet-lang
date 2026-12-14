// Counts the forms a roblox-ts file is written in, from TypeScript's own syntax tree (the typescript package, the
// version in forms_ts.py). Reads file paths from stdin, one a line; writes one JSON line a file:
// {"path": ..., "ok": true, "forms": {...}, "names": {...}}. Called by forms_ts.py.
const ts = require('typescript');
const fs = require('fs');
const readline = require('readline');

const K = ts.SyntaxKind;
const SPAWN = new Set(['spawn', 'defer', 'delay']);

function count(path) {
  const src = fs.readFileSync(path, 'utf8');
  const kind = path.endsWith('.tsx') ? ts.ScriptKind.TSX : ts.ScriptKind.TS;
  const sf = ts.createSourceFile(path, src, ts.ScriptTarget.Latest, true, kind);
  if (sf.parseDiagnostics && sf.parseDiagnostics.length) return null;
  const c = {}; const names = {};
  const add = (k, n = 1) => { c[k] = (c[k] || 0) + n; };
  const name = (k) => { names[k] = (names[k] || 0) + 1; };
  const plain = (e) => ts.isIdentifier(e) || ts.isPropertyAccessExpression(e) || ts.isElementAccessExpression(e)
    || e.kind === K.ThisKeyword;

  function cond(e) {
    while (ts.isParenthesizedExpression(e)) e = e.expression;
    if (plain(e)) add('cond.truthy');
    else if (ts.isPrefixUnaryExpression(e) && e.operator === K.ExclamationToken && plain(e.operand)) add('cond.not_truthy');
    else if (ts.isCallExpression(e)) add('cond.call');
    else if (ts.isBinaryExpression(e) && [K.EqualsEqualsEqualsToken, K.ExclamationEqualsEqualsToken, K.EqualsEqualsToken,
      K.ExclamationEqualsToken].includes(e.operatorToken.kind) && [e.left, e.right].some((s) => s.kind === K.UndefinedKeyword
        || (ts.isIdentifier(s) && s.text === 'undefined') || s.kind === K.NullKeyword)) add('cond.nil_compare');
    else if (ts.isBinaryExpression(e) && [K.AmpersandAmpersandToken, K.BarBarToken].includes(e.operatorToken.kind)) add('cond.and_or');
    else if (ts.isBinaryExpression(e)) add('cond.compare');
    else add('cond.other');
  }

  function fnShape(f) {
    add('function');
    const k = f.parameters.length;
    add('fn.params.' + (k >= 4 ? '4+' : k));
    if (f.typeParameters && f.typeParameters.length) add('fn.generic');
    if (f.type) add('fn.typed_return');
  }

  function visit(n, parent) {
    switch (n.kind) {
      case K.VariableStatement: {
        const list = n.declarationList;
        add(list.flags & ts.NodeFlags.Const ? 'const' : 'let');
        for (const d of list.declarations) {
          if (ts.isObjectBindingPattern(d.name)) add('destructure.object');
          if (ts.isArrayBindingPattern(d.name)) add('destructure.array');
          if (d.type) add('local.typed');
          if (!d.initializer) add('local.no_value');
        }
        break;
      }
      case K.IfStatement: {
        if (parent && ts.isIfStatement(parent) && parent.elseStatement === n) add('if.elseif'); else add('if');
        if (n.elseStatement && !ts.isIfStatement(n.elseStatement)) add('if.else');
        const t = n.thenStatement; const body = ts.isBlock(t) ? t.statements : [t];
        if (!n.elseStatement && body.length === 1) {
          if (ts.isReturnStatement(body[0])) add(body[0].expression ? 'if.guard_return' : 'if.guard_return_nothing');
          else if (ts.isContinueStatement(body[0])) add('if.guard_continue');
          else if (ts.isBreakStatement(body[0])) add('if.guard_break');
        }
        cond(n.expression);
        break;
      }
      case K.ForOfStatement: {
        add('for.of');
        const init = n.initializer;
        const d = ts.isVariableDeclarationList(init) ? init.declarations[0].name : init;
        if (ts.isArrayBindingPattern(d)) add('for.of.pair');
        else if (ts.isObjectBindingPattern(d)) add('for.of.object');
        else add('for.of.one_name');
        const e = n.expression;
        if (ts.isCallExpression(e) && ts.isIdentifier(e.expression) && ['pairs', 'ipairs'].includes(e.expression.text)) add('for.of.' + e.expression.text);
        break;
      }
      case K.ForInStatement: add('for.in'); break;
      case K.ForStatement: add('for.classic'); break;
      case K.WhileStatement: {
        add('while');
        if (n.expression.kind === K.TrueKeyword) add('while.true'); else cond(n.expression);
        break;
      }
      case K.DoStatement: add('do_while'); break;
      case K.BreakStatement: add('break'); break;
      case K.ContinueStatement: add('continue'); break;
      case K.SwitchStatement: add('switch'); add('switch.cases', n.caseBlock.clauses.length); break;
      case K.ReturnStatement: add('return'); if (!n.expression) add('return.nothing'); break;
      case K.ExpressionStatement: if (ts.isCallExpression(n.expression)) add('call_statement'); break;
      case K.FunctionDeclaration: add('fn.declaration'); fnShape(n); break;
      case K.MethodDeclaration: add('fn.method'); fnShape(n); break;
      case K.Constructor: add('fn.constructor'); fnShape(n); break;
      case K.ClassDeclaration: add('class'); break;
      case K.InterfaceDeclaration: add('interface'); break;
      case K.TypeAliasDeclaration: add('type_alias'); break;
      case K.EnumDeclaration: add('enum'); break;
      case K.Decorator: add('decorator'); break;
      case K.ArrowFunction:
      case K.FunctionExpression: {
        add('closure'); fnShape(n);
        if (n.kind === K.ArrowFunction && !ts.isBlock(n.body)) add('closure.one_value');
        let where = 'other';
        if (parent && (ts.isCallExpression(parent) || ts.isNewExpression(parent)) && parent.arguments && parent.arguments.includes(n)) {
          where = 'arg';
          const f = parent.expression;
          if (ts.isPropertyAccessExpression(f)) {
            const m = f.name.text;
            if (m === 'Connect' || m === 'Once') where = 'connect';
            else if (ts.isIdentifier(f.expression) && f.expression.text === 'task' && SPAWN.has(m)) where = 'spawn';
          } else if (ts.isIdentifier(f) && ['pcall', 'xpcall'].includes(f.text)) where = 'pcall';
        } else if (parent && ts.isPropertyAssignment(parent)) where = 'table_field';
        else if (parent && ts.isVariableDeclaration(parent)) where = 'local';
        add('closure.' + where);
        break;
      }
      case K.CallExpression: {
        add('call');
        const f = n.expression;
        if (!n.arguments.length) add('call.no_values'); else if (n.arguments.length >= 4) add('call.4+_values');
        if (n.questionDotToken) add('call.optional');
        if (n.arguments.length === 1 && ts.isObjectLiteralExpression(n.arguments[0]) && n.arguments[0].properties.length) add('call.one_record');
        if (ts.isPropertyAccessExpression(f)) {
          const recv = f.expression;
          const m = f.name.text;
          if (ts.isIdentifier(recv) && ['math', 'string', 'table', 'task', 'coroutine', 'buffer', 'bit32', 'utf8', 'os', 'debug', 'vector'].includes(recv.text)) {
            add('call.library'); name(recv.text + '.' + m);
          } else { add('call.method'); name('.' + m); if (recv.kind === K.ThisKeyword) add('call.method.this'); }
          if (m === 'GetService' && ts.isIdentifier(recv) && recv.text === 'game') add('call.game_GetService');
          if (m === 'WaitForChild') add('call.WaitForChild');
          if (m.startsWith('FindFirst')) add('call.FindFirst');
        } else if (ts.isIdentifier(f)) { add('call.plain'); name(f.text + '()'); }
        else add('call.other');
        break;
      }
      case K.NewExpression: add('new'); if (ts.isIdentifier(n.expression)) name('new ' + n.expression.text); break;
      case K.PropertyAccessExpression: {
        if (!(parent && ts.isCallExpression(parent) && parent.expression === n)) add('field');
        if (n.expression.kind === K.ThisKeyword) add('field.this');
        if (n.questionDotToken) add('optional_chain');
        break;
      }
      case K.ElementAccessExpression: add('index'); if (n.questionDotToken) add('optional_chain'); break;
      case K.ObjectLiteralExpression: {
        add('table'); add('table.items', n.properties.length);
        const ps = n.properties;
        if (!ps.length) add('table.empty');
        else {
          add('table.record'); add('table.record.fields', ps.length);
          if (ps.some((p) => ts.isShorthandPropertyAssignment(p))) add('table.record.shorthand');
          if (ps.some((p) => ts.isSpreadAssignment(p))) add('table.record.spread');
        }
        break;
      }
      case K.ArrayLiteralExpression: add('table'); add('table.items', n.elements.length); add(n.elements.length ? 'table.list' : 'table.empty_list'); break;
      case K.ConditionalExpression: add('if_expr'); break;
      case K.NonNullExpression: add('non_null'); break;
      case K.AsExpression: add('cast'); break;
      case K.TemplateExpression: add('interp'); break;
      case K.NoSubstitutionTemplateLiteral: case K.StringLiteral: add('string'); break;
      case K.NumericLiteral: add(/[.eE]/.test(n.text) && !/^0[xX]/.test(n.text) ? 'number.point' : 'number.whole'); break;
      case K.ThisKeyword: add('name.this'); break;
      case K.Identifier: if (n.text === 'undefined') add('nil'); break;
      case K.PrefixUnaryExpression:
        add({ [K.ExclamationToken]: 'op.not', [K.MinusToken]: 'op.neg', [K.PlusPlusToken]: 'op.++', [K.MinusMinusToken]: 'op.--' }[n.operator] || 'op.unary');
        break;
      case K.PostfixUnaryExpression: add(n.operator === K.PlusPlusToken ? 'op.++' : 'op.--'); break;
      case K.BinaryExpression: {
        const op = n.operatorToken.kind;
        const t = ts.tokenToString(op);
        if ([K.PlusEqualsToken, K.MinusEqualsToken, K.AsteriskEqualsToken, K.SlashEqualsToken, K.PercentEqualsToken,
          K.AsteriskAsteriskEqualsToken, K.QuestionQuestionEqualsToken, K.BarBarEqualsToken, K.AmpersandAmpersandEqualsToken].includes(op)) {
          add('compound'); add('compound.' + t);
        } else if (op === K.EqualsToken) {
          add('assign');
          if (ts.isPropertyAccessExpression(n.left)) add(n.left.expression.kind === K.ThisKeyword ? 'assign.field.this' : 'assign.field');
        } else {
          add('op.' + t);
          if (op === K.BarBarToken || op === K.QuestionQuestionToken) {
            const r = n.right;
            if ([K.StringLiteral, K.NumericLiteral, K.ObjectLiteralExpression, K.ArrayLiteralExpression, K.TemplateExpression,
              K.NoSubstitutionTemplateLiteral, K.ArrowFunction].includes(r.kind)) add('or.default');
          }
          if (op === K.PlusToken && [n.left, n.right].some((s) => ts.isStringLiteral(s) || ts.isTemplateExpression(s)
            || ts.isNoSubstitutionTemplateLiteral(s))) add('concat');
          if ([K.EqualsEqualsEqualsToken, K.ExclamationEqualsEqualsToken, K.EqualsEqualsToken, K.ExclamationEqualsToken].includes(op)
            && [n.left, n.right].some((s) => (ts.isIdentifier(s) && s.text === 'undefined') || s.kind === K.NullKeyword)) add('op.nil_compare');
        }
        break;
      }
      default: break;
    }
    ts.forEachChild(n, (ch) => visit(ch, n));
  }
  visit(sf, null);
  return { forms: c, names };
}

const rl = readline.createInterface({ input: process.stdin });
rl.on('line', (p) => {
  let r = null;
  try { r = count(p); } catch (e) { r = null; }
  process.stdout.write(JSON.stringify(r ? { path: p, ok: true, ...r } : { path: p, ok: false }) + '\n');
});
