// Inside VS Code: each check is what the editor shows the owner. Run by run.js.

const assert = require("assert");
const fs = require("fs");
const http = require("http");
const path = require("path");
const vscode = require("vscode");

function get(port, route) {
  return new Promise((resolve) => {
    http
      .get({ host: "127.0.0.1", port, path: route, timeout: 20000 }, (res) => {
        let body = "";
        res.on("data", (d) => (body += d));
        res.on("end", () => resolve(res.statusCode === 200 ? body : null));
      })
      .on("error", () => resolve(null));
  });
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function until(what, get, ms = 20000) {
  const end = Date.now() + ms;
  for (;;) {
    const v = await get();
    if (v) return v;
    if (Date.now() > end) throw new Error(`waited ${ms} ms for ${what}`);
    await sleep(100);
  }
}

function file(name) {
  return vscode.Uri.file(path.join(vscode.workspace.workspaceFolders[0].uri.fsPath, name));
}

// The position of the nth `what` in a document, plus `by` characters.
function find(doc, what, by = 0, nth = 0) {
  let at = -1;
  for (let i = 0; i <= nth; i++) at = doc.getText().indexOf(what, at + 1);
  assert.notStrictEqual(at, -1, `no ${what} in ${doc.fileName}`);
  return doc.positionAt(at + by);
}

const checks = [];
const check = (name, f) => checks.push([name, f]);

check("an error shows under a mistake as it is typed, before saving", async () => {
  const doc = await vscode.workspace.openTextDocument(file("round.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  const ext = vscode.extensions.getExtension("rivet-lang.rivet");
  await until("the extension", () => ext.isActive);
  // Clean to start with.
  await until("the first check", async () => {
    await sleep(300);
    return vscode.languages.getDiagnostics(doc.uri).length === 0;
  });
  const at = find(doc, "left -= dt");
  await editor.edit((e) => e.replace(new vscode.Range(at, at.translate(0, 4)), "lft"));
  assert.ok(doc.isDirty, "the change is not saved");
  const diags = await until("the error", () => {
    const d = vscode.languages.getDiagnostics(doc.uri);
    return d.length ? d : null;
  });
  assert.strictEqual(diags.length, 1);
  assert.strictEqual(diags[0].message, "no name `lft` here\nhelp: did you mean `left`?");
  assert.strictEqual(diags[0].severity, vscode.DiagnosticSeverity.Error);
  assert.deepStrictEqual(
    [diags[0].range.start.line, diags[0].range.start.character, diags[0].range.end.character],
    [at.line, at.character, at.character + 3],
  );
  // Fixed, it goes.
  await vscode.commands.executeCommand("undo");
  await until("the error to go", () => vscode.languages.getDiagnostics(doc.uri).length === 0);
});

check("a warning shows beside its lint, and code that does nothing is faded", async () => {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  await until("the first check", async () => {
    await sleep(300);
    return vscode.languages.getDiagnostics(doc.uri).length === 0;
  });
  const at = find(doc, "    let full = 10 + level * 3").translate(1, 0);
  await editor.edit((e) => e.insert(at, "    let spare = full * 2\n"));
  const diags = await until("the warning", () => {
    const d = vscode.languages.getDiagnostics(doc.uri);
    return d.length ? d : null;
  });
  assert.strictEqual(diags.length, 1);
  assert.strictEqual(diags[0].message, "`spare` is never read\nhelp: remove it");
  assert.strictEqual(diags[0].severity, vscode.DiagnosticSeverity.Warning);
  assert.strictEqual(diags[0].code, "unused");
  assert.deepStrictEqual(diags[0].tags, [vscode.DiagnosticTag.Unnecessary]);
  assert.deepStrictEqual(
    [diags[0].range.start.line, diags[0].range.start.character, diags[0].range.end.character],
    [at.line, 8, 13],
  );
  await vscode.commands.executeCommand("undo");
  await until("the warning to go", () => vscode.languages.getDiagnostics(doc.uri).length === 0);
});

check("colours come from the compiler", async () => {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  await vscode.window.showTextDocument(doc);
  const legend = await until("the legend", () =>
    vscode.commands.executeCommand("vscode.provideDocumentSemanticTokensLegend", doc.uri),
  );
  const tokens = await until("the colours", () =>
    vscode.commands.executeCommand("vscode.provideDocumentSemanticTokens", doc.uri),
  );
  const d = tokens.data;
  const seen = new Map();
  let line = 0;
  let col = 0;
  for (let i = 0; i < d.length; i += 5) {
    line += d[i];
    col = d[i] === 0 ? col + d[i + 1] : d[i + 1];
    const text = doc.lineAt(line).text.slice(col, col + d[i + 2]);
    seen.set(text, legend.tokenTypes[d[i + 3]]);
  }
  const want = { Side: "enum", Red: "enumMember", orb_damage: "function", level: "parameter", math: "namespace", Vector3: "class", ORB_REACH: "variable", next_swing: "property", pub: "keyword" };
  for (const [k, v] of Object.entries(want)) assert.strictEqual(seen.get(k), v, k);
});

check("completion after a dot gives the struct's fields", async () => {
  const doc = await vscode.workspace.openTextDocument(file("round.rivet"));
  const pos = find(doc, "a.stage == b.stage", 2);
  const list = await vscode.commands.executeCommand("vscode.executeCompletionItemProvider", doc.uri, pos, ".");
  const labels = list.items.map((i) => (typeof i.label === "string" ? i.label : i.label.label));
  for (const f of ["stage", "seconds", "red", "blue", "winner"]) assert.ok(labels.includes(f), f);
});

check("go to definition crosses files", async () => {
  const doc = await vscode.workspace.openTextDocument(file("round.rivet"));
  const pos = find(doc, "side_name(", 2);
  const locs = await vscode.commands.executeCommand("vscode.executeDefinitionProvider", doc.uri, pos);
  assert.strictEqual(locs.length, 1);
  const loc = locs[0];
  const uri = loc.uri || loc.targetUri;
  const range = loc.range || loc.targetRange;
  assert.strictEqual(path.basename(uri.fsPath), "rules.rivet");
  const rules = await vscode.workspace.openTextDocument(uri);
  assert.strictEqual(rules.getText(range), "side_name");
});

check("rename changes every file, and a saved field keeps its old name", async () => {
  const doc = await vscode.workspace.openTextDocument(file("fighter.rivet"));
  const edit = await vscode.commands.executeCommand(
    "vscode.executeDocumentRenameProvider",
    doc.uri,
    find(doc, "coins: int", 1),
    "gold",
  );
  const files = edit.entries().map(([u]) => path.basename(u.fsPath)).sort();
  assert.ok(files.includes("fighter.rivet") && files.includes("round.rivet"), files.join(" "));
  assert.ok(await vscode.workspace.applyEdit(edit));
  assert.ok(doc.getText().includes("    @was(coins)\n    gold: int = 0\n"), doc.getText());
  await vscode.commands.executeCommand("undo");
});

check("hover shows what a name is", async () => {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  const hovers = await vscode.commands.executeCommand("vscode.executeHoverProvider", doc.uri, find(doc, "orb_damage", 1));
  const text = hovers.map((h) => h.contents.map((c) => c.value || c).join("")).join("");
  assert.ok(text.includes("fn orb_damage(level: int, flown: number) -> int"), text);
});

check("each file is told where its lines run, and where state changes is a jump away", async () => {
  const doc = await vscode.workspace.openTextDocument(file("round.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  const { sides } = vscode.extensions.getExtension("rivet-lang.rivet").exports;
  const marks = await until("the marks", () => sides.get(doc.uri.toString()));
  assert.ok(marks.every((m) => ["server", "client", "both"].includes(m.side) && m.from <= m.to), JSON.stringify(marks));
  assert.ok(marks.some((m) => m.side === "server" && m.from === find(doc, "pub fn run_round").line), JSON.stringify(marks));
  const at = find(doc, "left -= dt");
  editor.selection = new vscode.Selection(at, at);
  await vscode.commands.executeCommand("rivet.changes");
});

check("format puts the file in Rivet's layout", async () => {
  const doc = await vscode.workspace.openTextDocument(file("main.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  const before = doc.getText();
  await editor.edit((e) => e.replace(new vscode.Range(doc.positionAt(0), doc.positionAt(before.length)), before.replace("    await", "  await")));
  const edits = await vscode.commands.executeCommand("vscode.executeFormatDocumentProvider", doc.uri, { tabSize: 4, insertSpaces: true });
  const w = new vscode.WorkspaceEdit();
  for (const e of edits) w.replace(doc.uri, e.range, e.newText);
  await vscode.workspace.applyEdit(w);
  assert.strictEqual(doc.getText(), before);
});

check("an error's own fix is one click", async () => {
  const doc = await vscode.workspace.openTextDocument(file("round.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  await until("a clean file", async () => {
    await sleep(300);
    return vscode.languages.getDiagnostics(doc.uri).length === 0;
  });
  const good = doc.getText();
  const at = find(doc, "left -= dt");
  await editor.edit((e) => e.replace(new vscode.Range(at, at.translate(0, 4)), "lft"));
  await until("the error", () => vscode.languages.getDiagnostics(doc.uri).length === 1);
  // What the light bulb lists, and what picking its first entry does.
  const range = new vscode.Range(at, at.translate(0, 3));
  const actions = await until("the quick fix", async () => {
    const a = await vscode.commands.executeCommand("vscode.executeCodeActionProvider", doc.uri, range);
    return a && a.length ? a : null;
  });
  assert.strictEqual(actions[0].title, "Change to `left`");
  assert.strictEqual(actions[0].kind.value, "quickfix");
  assert.ok(actions[0].isPreferred);
  await vscode.workspace.applyEdit(actions[0].edit);
  assert.strictEqual(doc.getText(), good);
  await until("the error to go", () => vscode.languages.getDiagnostics(doc.uri).length === 0);
  // The command VS Code runs for the preferred fix, from the keyboard.
  await editor.edit((e) => e.replace(new vscode.Range(at, at.translate(0, 4)), "lft"));
  await until("the error", () => vscode.languages.getDiagnostics(doc.uri).length === 1);
  editor.selection = new vscode.Selection(at, at);
  await until("the fix made", async () => {
    await vscode.commands.executeCommand("editor.action.autoFix");
    await sleep(300);
    return doc.getText() === good;
  });
});

check("a call shows what it takes, and the outline what a file declares", async () => {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  await vscode.window.showTextDocument(doc);
  const at = find(doc, "math.min(1, ", "math.min(1, ".length);
  const help = await vscode.commands.executeCommand("vscode.executeSignatureHelpProvider", doc.uri, at, ",");
  assert.ok(help.signatures[0].label.startsWith("math.min("), help.signatures[0].label);
  assert.strictEqual(help.activeParameter, 1);
  const symbols = await vscode.commands.executeCommand("vscode.executeDocumentSymbolProvider", doc.uri);
  const names = symbols.map((s) => s.name);
  for (const n of ["Side", "Goal", "orb_damage", "price"]) assert.ok(names.includes(n), `${n}: ${names}`);
  const hints = await vscode.commands.executeCommand(
    "vscode.executeInlayHintProvider",
    doc.uri,
    new vscode.Range(new vscode.Position(0, 0), new vscode.Position(doc.lineCount, 0)),
  );
  const full = find(doc, "let full", 8);
  const hint = hints.find((h) => h.position.line === full.line);
  assert.ok(hint, "a hint on `let full`");
  assert.strictEqual(typeof hint.label === "string" ? hint.label : hint.label.map((p) => p.value).join(""), ": int");
});

check("Play opens Studio on the game's place, and plays again through the same rivet", async () => {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  await vscode.window.showTextDocument(doc);
  const dir = vscode.workspace.workspaceFolders[0].uri.fsPath;
  const opened = path.join(dir, ".studio-opened");
  await vscode.commands.executeCommand("rivet.play");
  const said = await until("Studio opened", () => fs.existsSync(opened) && fs.readFileSync(opened, "utf8").trim(), 60000);
  assert.strictEqual(said, `--task EditFile --localPlaceFile ${fs.realpathSync(path.join(dir, "build", "place.rbxl"))}`);
  const term = vscode.window.terminals.find((t) => t.name === `Rivet: ${path.basename(dir)}`);
  assert.ok(term, "the terminal rivet play runs in");
  // Again: the running `rivet play` is asked, and no second one starts.
  await vscode.commands.executeCommand("rivet.play");
  assert.strictEqual(vscode.window.terminals.filter((t) => t.name === term.name).length, 1);
  const port = await until("rivet play's port", async () => {
    for (let p = 34890; p <= 34894; p++) {
      const body = await get(p, "/rivet");
      if (body && JSON.parse(body).game === path.basename(dir)) return p;
    }
    return null;
  });
  const sync = JSON.parse(await get(port, "/sync?after=0&good=0&place=check"));
  assert.strictEqual(sync.play, 2, JSON.stringify(sync).slice(0, 200));
  term.dispose();
});

// RIVET_SHOT=seconds: before the checks, show a mistake with its error and
// hold still that long, for a screenshot of the window.
check("a breakpoint on a Rivet line stops the game's tests there, with each name's value", async () => {
  const rules = file("rules.rivet");
  const line = fs.readFileSync(rules.fsPath, "utf8").split("\n").findIndex((l) => l.includes("let past ="));
  assert.ok(line > 0, "no `let past =` in rules.rivet");
  const doc = await vscode.workspace.openTextDocument(rules);
  await vscode.window.showTextDocument(doc);
  const bp = new vscode.SourceBreakpoint(new vscode.Location(rules, new vscode.Position(line, 0)));
  vscode.debug.addBreakpoints([bp]);
  const seen = [];
  const tracking = vscode.debug.registerDebugAdapterTrackerFactory("rivet", {
    createDebugAdapterTracker: () => ({ onDidSendMessage: (m) => seen.push(m) }),
  });
  const ended = new Promise((resolve) => {
    const d = vscode.debug.onDidTerminateDebugSession((s) => {
      d.dispose();
      resolve(s);
    });
  });
  try {
    // No program named: the open file's game.
    const config = { type: "rivet", request: "launch", name: "Rivet: debug the tests" };
    assert.ok(await vscode.debug.startDebugging(vscode.workspace.workspaceFolders[0], config));
    await until("the stop", () => seen.some((m) => m.type === "event" && m.event === "stopped"));
    const session = vscode.debug.activeDebugSession;
    assert.strictEqual(session.type, "rivet");
    const trace = await session.customRequest("stackTrace", { threadId: 1 });
    const top = trace.stackFrames[0];
    assert.strictEqual(top.name, "orb_damage");
    assert.strictEqual(top.line, line + 1);
    assert.strictEqual(path.basename(top.source.path), "rules.rivet");
    assert.match(trace.stackFrames[1].name, /^test\("an orb hits/);
    const scopes = await session.customRequest("scopes", { frameId: top.id });
    const vars = await session.customRequest("variables", {
      variablesReference: scopes.scopes[0].variablesReference,
    });
    const shown = vars.variables.map((v) => `${v.name} = ${v.value}`);
    assert.deepStrictEqual(shown, ["level = 1", "flown = 160", "full = 13"]);
    await session.customRequest("continue", { threadId: 1 });
    await ended;
    const printed = seen
      .filter((m) => m.type === "event" && m.event === "output")
      .map((m) => m.body.output)
      .join("");
    assert.match(printed, /2 tests: 2 passed, 0 failed/);
  } finally {
    tracking.dispose();
    vscode.debug.removeBreakpoints([bp]);
  }
});

async function shot(seconds) {
  const doc = await vscode.workspace.openTextDocument(file("rules.rivet"));
  const editor = await vscode.window.showTextDocument(doc);
  await until("the extension", () => vscode.extensions.getExtension("rivet-lang.rivet").isActive);
  await vscode.commands.executeCommand("workbench.action.closeAuxiliaryBar");
  await vscode.commands.executeCommand("notifications.clearAll");
  const at = find(doc, "full * (1 - past", 0);
  await editor.edit((e) => e.replace(new vscode.Range(at, at.translate(0, 4)), "ful"));
  await until("the error", () => vscode.languages.getDiagnostics(doc.uri).length > 0);
  editor.selection = new vscode.Selection(at.translate(0, 1), at.translate(0, 1));
  editor.revealRange(new vscode.Range(at.translate(-12, 0), at), vscode.TextEditorRevealType.AtTop);
  await sleep(1500);
  await vscode.commands.executeCommand("editor.action.showHover");
  console.log("RIVET_SHOT ready");
  await sleep(seconds * 1000);
  await vscode.commands.executeCommand("undo");
}

async function run() {
  if (process.env.RIVET_SHOT) await shot(Number(process.env.RIVET_SHOT));
  const failed = [];
  for (const [name, f] of checks) {
    try {
      await f();
      console.log(`ok    ${name}`);
    } catch (e) {
      console.log(`FAIL  ${name}\n${e.stack}`);
      failed.push(name);
    }
  }
  if (failed.length) throw new Error(`${failed.length} of ${checks.length} failed`);
  console.log(`${checks.length} checks passed in VS Code ${vscode.version}`);
}

module.exports = { run };
