// Runs VS Code itself, with this extension, on a copy of the small game the
// compiler's editor tests use (compiler/tests/editor/game), and
// does what the owner would: open a file, type a mistake, look. The checks are
// in suite.js. Needs a display: on a server, `xvfb-run -a npm test`.
//
// RIVET_BIN names the rivet command to use; by default the compiler's debug
// build, `compiler/target/debug/rivet`.

const fs = require("fs");
const os = require("os");
const path = require("path");
const { runTests } = require("@vscode/test-electron");

async function main() {
  const repo = path.resolve(__dirname, "../../..");
  const bin = process.env.RIVET_BIN || path.join(repo, "compiler/target/debug/rivet");
  if (!fs.existsSync(bin)) throw new Error(`no rivet command at ${bin}: cargo build first, or set RIVET_BIN`);
  const game = fs.mkdtempSync(path.join(os.tmpdir(), "rivet-vscode-"));
  const from = path.join(repo, "compiler/tests/editor/game");
  for (const f of fs.readdirSync(from)) {
    if (f.endsWith(".rivet")) fs.copyFileSync(path.join(from, f), path.join(game, f));
  }
  // Studio, for "Rivet: Play in Studio": a program that writes down how it
  // was started.
  const studio = path.join(game, ".studio.sh");
  fs.writeFileSync(studio, `#!/bin/sh\necho "$@" > "${path.join(game, ".studio-opened")}"\n`, { mode: 0o755 });
  fs.mkdirSync(path.join(game, ".vscode"));
  // VS Code's own AI puts a "Fix" first in the light bulb, since 1.151.
  fs.writeFileSync(
    path.join(game, ".vscode/settings.json"),
    JSON.stringify({ "rivet.path": bin, "editor.formatOnSave": false, "chat.disableAIFeatures": true }, null, 2),
  );
  try {
    await runTests({
      version: process.env.VSCODE_VERSION || "stable",
      extensionDevelopmentPath: path.resolve(__dirname, ".."),
      extensionTestsPath: path.resolve(__dirname, "suite.js"),
      extensionTestsEnv: { RIVET_STUDIO: studio, RIVET_PLUGINS_DIR: path.join(game, ".plugins") },
      launchArgs: [game, "--disable-extensions", "--disable-workspace-trust", "--skip-welcome", "--skip-release-notes"],
    });
  } finally {
    fs.rmSync(game, { recursive: true, force: true });
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
