// Rivet in VS Code: starts `rivet lsp`, Rivet's own language server, for every
// .rivet file. Colours, errors, completion, going to a name, renaming, hovering
// and formatting all come from it: this file only finds and starts it.

const fs = require("fs");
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
      synchronize: { fileEvents: vscode.workspace.createFileSystemWatcher("**/*.rivet") },
    },
  );
  try {
    await client.start();
  } catch (e) {
    vscode.window.showErrorMessage(
      `Rivet could not start \`${command} lsp\`: ${e.message}. Set "rivet.path" to the rivet command.`,
    );
  }
}

async function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand("rivet.restart", async () => {
      if (client) await client.stop();
      await start(context);
    }),
  );
  await start(context);
  return { client: () => client };
}

async function deactivate() {
  if (client) await client.stop();
}

module.exports = { activate, deactivate };
