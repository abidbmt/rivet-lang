// Rivet in VS Code: starts `rivet lsp`, Rivet's own language server, for every
// .rivet file. Colours, errors, completion, going to a name, renaming, hovering
// and formatting all come from it: this file only finds and starts it, and
// `rivet debug` for breakpoints on Rivet lines.

const fs = require("fs");
const http = require("http");
const path = require("path");
const vscode = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

let client;

// The `rivet` command: the setting, then the one inside the extension, then
// the PATH's.
function rivetCommand(context) {
  const set = vscode.workspace.getConfiguration("rivet").get("path");
  if (set) return set;
  const inside = path.join(context.extensionPath, "bin", process.platform === "win32" ? "rivet.exe" : "rivet");
  if (fs.existsSync(inside)) return inside;
  return "rivet";
}

async function start(context) {
  const command = rivetCommand(context);
  client = new LanguageClient(
    "rivet",
    "Rivet",
    { command, args: ["lsp"] },
    {
      documentSelector: [{ scheme: "file", language: "rivet" }],
      // After a value's name, `size: `, VS Code asks what fits there; and it
      // marks where each line runs.
      initializationOptions: { asksAgain: true, sides: true },
      synchronize: { fileEvents: vscode.workspace.createFileSystemWatcher("**/*.rivet") },
    },
  );
  client.onNotification("rivet/sides", ({ uri, marks }) => {
    sides.set(client.protocol2CodeConverter.asUri(uri).toString(), marks);
    showSides();
  });
  try {
    await client.start();
  } catch (e) {
    vscode.window.showErrorMessage(
      `Rivet could not start \`${command} lsp\`: ${e.message}. Set "rivet.path" to the rivet command.`,
    );
  }
}

// Where each line runs, as the server last said, by file. `S` in the margin
// starts code the server runs, `C` code each player's client runs, `SC` code
// both run, and a thin line goes down the rest of it.
const sides = new Map();
const MARKS = {};

function makeMarks(context) {
  for (const side of ["server", "client", "both"]) {
    for (const part of ["first", "rest"]) {
      const icon = (theme) => vscode.Uri.file(path.join(context.extensionPath, "icons", `${side}-${part}-${theme}.svg`));
      const mark = vscode.window.createTextEditorDecorationType({
        gutterIconSize: "contain",
        dark: { gutterIconPath: icon("dark") },
        light: { gutterIconPath: icon("light") },
        // A line added at the end of a function is still in it.
        rangeBehavior: vscode.DecorationRangeBehavior.OpenClosed,
      });
      MARKS[`${side}-${part}`] = mark;
      context.subscriptions.push(mark);
    }
  }
}

// Shows them in the editors in view.
function showSides() {
  const on = vscode.workspace.getConfiguration("rivet").get("marks");
  for (const editor of vscode.window.visibleTextEditors) {
    if (editor.document.languageId !== "rivet") continue;
    const at = {};
    for (const { from, to, side } of (on && sides.get(editor.document.uri.toString())) || []) {
      (at[`${side}-first`] ||= []).push(new vscode.Range(from, 0, from, 0));
      if (to > from) (at[`${side}-rest`] ||= []).push(new vscode.Range(from + 1, 0, to, 0));
    }
    for (const [name, mark] of Object.entries(MARKS)) editor.setDecorations(mark, at[name] || []);
  }
}

// Rivet: Go to Where It Changes. Each line that changes the state under the
// cursor, or sends the remote there.
async function goToChanges() {
  const editor = vscode.window.activeTextEditor;
  if (!client || !editor || editor.document.languageId !== "rivet") return;
  const at = editor.selection.active;
  const found = await client.sendRequest(
    "rivet/changes",
    client.code2ProtocolConverter.asTextDocumentPositionParams(editor.document, at),
  );
  const places = found.map((l) => client.protocol2CodeConverter.asLocation(l));
  await vscode.commands.executeCommand(
    "editor.action.goToLocations",
    editor.document.uri,
    at,
    places,
    "peek",
    "Nothing changes or sends this.",
  );
}

// The game a file is in: the nearest folder above it holding main.rivet.
function gameOf(file) {
  let dir = path.dirname(file);
  for (;;) {
    if (fs.existsSync(path.join(dir, "main.rivet"))) return dir;
    const up = path.dirname(dir);
    if (up === dir) return null;
    dir = up;
  }
}

function ask(port, method, route) {
  return new Promise((resolve) => {
    const req = http.request({ host: "127.0.0.1", port, method, path: route, timeout: 400 }, (res) => {
      let body = "";
      res.on("data", (d) => (body += d));
      res.on("end", () => resolve(res.statusCode === 200 ? body : null));
    });
    req.on("error", () => resolve(null));
    req.on("timeout", () => req.destroy());
    req.end();
  });
}

// A `rivet dev` or `rivet play` of this game already running: asked for a
// playtest, it starts one in the Studio that has the place.
async function askRunning(dir) {
  const real = fs.realpathSync(dir);
  for (let port = 34890; port <= 34894; port++) {
    const body = await ask(port, "GET", "/rivet");
    if (!body) continue;
    try {
      const info = JSON.parse(body);
      if (info.dir && fs.existsSync(info.dir) && fs.realpathSync(info.dir) === real) {
        return (await ask(port, "POST", "/play")) !== null;
      }
    } catch {}
  }
  return false;
}

// Rivet: Play in Studio. `rivet play` in a terminal of its own, in the game's
// folder, so Studio's output there links each `main.rivet:12` to its line.
async function play(context) {
  const editor = vscode.window.activeTextEditor;
  let dir = editor && editor.document.uri.scheme === "file" ? gameOf(editor.document.uri.fsPath) : null;
  if (!dir) {
    for (const f of vscode.workspace.workspaceFolders || []) {
      if (fs.existsSync(path.join(f.uri.fsPath, "main.rivet"))) dir = f.uri.fsPath;
    }
  }
  if (!dir) {
    vscode.window.showErrorMessage("No Rivet game here: a game is a folder with main.rivet.");
    return;
  }
  await vscode.workspace.saveAll(false);
  const name = `Rivet: ${path.basename(dir)}`;
  const open = vscode.window.terminals.find((t) => t.name === name && t.exitStatus === undefined);
  if (open && (await askRunning(dir))) {
    open.show(true);
    return;
  }
  if (open) open.dispose();
  const term = vscode.window.createTerminal({ name, cwd: dir, shellPath: rivetCommand(context), shellArgs: ["play", "."] });
  term.show(true);
}

async function activate(context) {
  makeMarks(context);
  context.subscriptions.push(
    vscode.window.onDidChangeVisibleTextEditors(showSides),
    vscode.workspace.onDidChangeConfiguration((e) => e.affectsConfiguration("rivet.marks") && showSides()),
    vscode.workspace.onDidCloseTextDocument((d) => sides.delete(d.uri.toString())),
    vscode.commands.registerCommand("rivet.changes", goToChanges),
    vscode.commands.registerCommand("rivet.restart", async () => {
      if (client) await client.stop();
      await start(context);
    }),
    vscode.commands.registerCommand("rivet.play", () => play(context)),
    // The debugger is `rivet debug`: a game's tests, stopped at breakpoints
    // on Rivet lines.
    vscode.debug.registerDebugAdapterDescriptorFactory("rivet", {
      createDebugAdapterDescriptor: () => new vscode.DebugAdapterExecutable(rivetCommand(context), ["debug"]),
    }),
    vscode.debug.registerDebugConfigurationProvider("rivet", {
      // F5 with no launch.json: the tests of the open file's game.
      resolveDebugConfiguration(folder, config) {
        const open = vscode.window.activeTextEditor?.document;
        const file = open && open.languageId === "rivet" ? open.uri.fsPath : undefined;
        if (!config.type && !config.request && !config.name) {
          if (!file) return undefined;
          Object.assign(config, { type: "rivet", request: "launch", name: "Rivet: debug the tests" });
        }
        if (!config.program) config.program = file || folder?.uri.fsPath;
        return config;
      },
    }),
  );
  await start(context);
  return { client: () => client, sides };
}

async function deactivate() {
  if (client) await client.stop();
}

module.exports = { activate, deactivate };
