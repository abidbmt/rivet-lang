// Anvil in VS Code: starts `anvil lsp`, Anvil's own language server, for every
// .av file. Colours, errors, completion, going to a name, renaming, hovering
// and formatting all come from it: this file only finds and starts it, and
// `anvil debug` for breakpoints on Anvil lines.

const fs = require("fs");
const http = require("http");
const path = require("path");
const vscode = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

let client;

// The `anvil` command: the setting, then the one inside the extension, then
// the PATH's.
function anvilCommand(context) {
  const set = vscode.workspace.getConfiguration("anvil").get("path");
  if (set) return set;
  const inside = path.join(context.extensionPath, "bin", process.platform === "win32" ? "anvil.exe" : "anvil");
  if (fs.existsSync(inside)) return inside;
  return "anvil";
}

async function start(context) {
  const command = anvilCommand(context);
  client = new LanguageClient(
    "anvil",
    "Anvil",
    { command, args: ["lsp"] },
    {
      documentSelector: [{ scheme: "file", language: "anvil" }],
      synchronize: { fileEvents: vscode.workspace.createFileSystemWatcher("**/*.av") },
    },
  );
  try {
    await client.start();
  } catch (e) {
    vscode.window.showErrorMessage(
      `Anvil could not start \`${command} lsp\`: ${e.message}. Set "anvil.path" to the anvil command.`,
    );
  }
}

// The game a file is in: the nearest folder above it holding main.av.
function gameOf(file) {
  let dir = path.dirname(file);
  for (;;) {
    if (fs.existsSync(path.join(dir, "main.av"))) return dir;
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

// An `anvil dev` or `anvil play` of this game already running: asked for a
// playtest, it starts one in the Studio that has the place.
async function askRunning(dir) {
  const real = fs.realpathSync(dir);
  for (let port = 34890; port <= 34894; port++) {
    const body = await ask(port, "GET", "/anvil");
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

// Anvil: Play in Studio. `anvil play` in a terminal of its own, in the game's
// folder, so Studio's output there links each `main.av:12` to its line.
async function play(context) {
  const editor = vscode.window.activeTextEditor;
  let dir = editor && editor.document.uri.scheme === "file" ? gameOf(editor.document.uri.fsPath) : null;
  if (!dir) {
    for (const f of vscode.workspace.workspaceFolders || []) {
      if (fs.existsSync(path.join(f.uri.fsPath, "main.av"))) dir = f.uri.fsPath;
    }
  }
  if (!dir) {
    vscode.window.showErrorMessage("No Anvil game here: a game is a folder with main.av.");
    return;
  }
  await vscode.workspace.saveAll(false);
  const name = `Anvil: ${path.basename(dir)}`;
  const open = vscode.window.terminals.find((t) => t.name === name && t.exitStatus === undefined);
  if (open && (await askRunning(dir))) {
    open.show(true);
    return;
  }
  if (open) open.dispose();
  const term = vscode.window.createTerminal({ name, cwd: dir, shellPath: anvilCommand(context), shellArgs: ["play", "."] });
  term.show(true);
}

async function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand("anvil.restart", async () => {
      if (client) await client.stop();
      await start(context);
    }),
    vscode.commands.registerCommand("anvil.play", () => play(context)),
    // The debugger is `anvil debug`: a game's tests, stopped at breakpoints
    // on Anvil lines.
    vscode.debug.registerDebugAdapterDescriptorFactory("anvil", {
      createDebugAdapterDescriptor: () => new vscode.DebugAdapterExecutable(anvilCommand(context), ["debug"]),
    }),
    vscode.debug.registerDebugConfigurationProvider("anvil", {
      // F5 with no launch.json: the tests of the open file's game.
      resolveDebugConfiguration(folder, config) {
        const open = vscode.window.activeTextEditor?.document;
        const file = open && open.languageId === "anvil" ? open.uri.fsPath : undefined;
        if (!config.type && !config.request && !config.name) {
          if (!file) return undefined;
          Object.assign(config, { type: "anvil", request: "launch", name: "Anvil: debug the tests" });
        }
        if (!config.program) config.program = file || folder?.uri.fsPath;
        return config;
      },
    }),
  );
  await start(context);
  return { client: () => client };
}

async function deactivate() {
  if (client) await client.stop();
}

module.exports = { activate, deactivate };
