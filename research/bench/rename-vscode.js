// STAND-IN for VS Code, for the two rename extensions in research/bench/rename.py: RePath and Luix.
// Each extension's TypeScript is compiled file by file with the TypeScript the bench installs, and
// its `require("vscode")` gets the few calls below, which read and write the project's files as
// VS Code would. Nothing here shapes Anvil.
//   node rename-vscode.js repath <extension src> <typescript> <project> <old file> <new file>
//   node rename-vscode.js luix <extension src> <typescript> <file> <line> <character> <new name>
// The extensions' own dependencies (RePath's `ignore`) come from NODE_PATH, which the bench sets.
// Prints one line of JSON: what the extension did, or what it said.
const fs = require("fs");
const path = require("path");
const Module = require("module");

const [mode, src, tsPath, ...rest] = process.argv.slice(2);
const ts = require(tsPath);

// Compile the extension's files into a folder beside its source, once per run.
const out = fs.mkdtempSync(path.join(require("os").tmpdir(), "ext-"));
for (const f of fs.readdirSync(src)) {
	if (!f.endsWith(".ts") || f.endsWith(".d.ts")) continue;
	const js = ts.transpileModule(fs.readFileSync(path.join(src, f), "utf8"), {
		// each extension's own settings say CommonJS without esModuleInterop
		compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 },
	}).outputText;
	fs.writeFileSync(path.join(out, f.replace(/\.ts$/, ".js")), js);
}

const said = [];
const handlers = {};
class Uri {
	constructor(p) {
		this.fsPath = p;
		this.path = p;
		this.scheme = "file";
	}
	static file(p) {
		return new Uri(p);
	}
	static joinPath(u, ...parts) {
		return new Uri(path.join(u.fsPath, ...parts));
	}
	toString() {
		return "file://" + this.fsPath;
	}
}
class Position {
	constructor(line, character) {
		this.line = line;
		this.character = character;
	}
}
class Range {
	constructor(a, b) {
		this.start = a;
		this.end = b;
	}
}
class WorkspaceEdit {
	constructor() {
		this.edits = [];
	}
	replace(uri, range, text) {
		this.edits.push({ uri, range, text });
	}
}
function document(uri) {
	const text = fs.readFileSync(uri.fsPath, "utf8");
	return {
		uri,
		getText: () => text,
		positionAt(offset) {
			const before = text.slice(0, offset).split("\n");
			return new Position(before.length - 1, before[before.length - 1].length);
		},
		offsetAt(p) {
			const lines = text.split("\n");
			let o = 0;
			for (let i = 0; i < p.line; i++) o += lines[i].length + 1;
			return o + p.character;
		},
	};
}
function walk(dir, found = []) {
	for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
		if (e.name === "node_modules" || e.name.startsWith(".")) continue;
		const p = path.join(dir, e.name);
		if (e.isDirectory()) walk(p, found);
		else if (/\.(lua|luau)$/.test(e.name)) found.push(new Uri(p));
	}
	return found;
}
let root = null;
const disposable = { dispose() {} };
const vscode = {
	Uri,
	Position,
	Range,
	WorkspaceEdit,
	workspace: {
		getConfiguration: () => ({ get: () => undefined }),
		onDidChangeConfiguration: () => disposable,
		onDidRenameFiles: (f) => ((handlers.rename = f), disposable),
		onDidChangeTextDocument: () => disposable,
		onDidOpenTextDocument: () => disposable,
		getWorkspaceFolder: () => ({ uri: new Uri(root), name: "project", index: 0 }),
		findFiles: async () => walk(root),
		openTextDocument: async (u) => document(u),
		textDocuments: [],
		fs: {
			readFile: async (u) => fs.readFileSync(u.fsPath),
		},
		applyEdit: async (edit) => {
			for (const e of edit.edits) {
				const d = document(e.uri);
				const text = d.getText();
				const a = d.offsetAt(e.range.start);
				const b = d.offsetAt(e.range.end);
				fs.writeFileSync(e.uri.fsPath, text.slice(0, a) + e.text + text.slice(b));
			}
			return true;
		},
	},
	window: {
		showInformationMessage: async (m) => (said.push(m), undefined),
		showErrorMessage: async (m) => (said.push(m), undefined),
		showWarningMessage: async (m) => (said.push(m), undefined),
	},
	commands: { registerCommand: () => disposable },
};
const resolve = Module._resolveFilename;
Module._resolveFilename = function (request, ...args) {
	if (request === "vscode") return "vscode";
	return resolve.call(this, request, ...args);
};
require.cache.vscode = { id: "vscode", filename: "vscode", loaded: true, exports: vscode };
console.log = () => {};
console.error = () => {};

async function repath([project, oldFile, newFile]) {
	root = project;
	require(path.join(out, "extension.js")).activate({ subscriptions: [] });
	fs.mkdirSync(path.dirname(newFile), { recursive: true });
	fs.renameSync(oldFile, newFile);
	await handlers.rename({ files: [{ oldUri: new Uri(oldFile), newUri: new Uri(newFile) }] });
	return { said };
}

function luix([file, line, character, newName]) {
	const r = require(path.join(out, "rename.js"));
	const d = document(new Uri(file));
	const offset = d.offsetAt(new Position(Number(line), Number(character)));
	try {
		const changes = r.planBindingRename(d.getText(), offset, newName);
		return { changes: changes.length };
	} catch (e) {
		return { refused: e.message };
	}
}

(async () => {
	const result = mode === "repath" ? await repath(rest) : luix(rest);
	process.stdout.write(JSON.stringify(result) + "\n");
})().catch((e) => {
	process.stdout.write(JSON.stringify({ failed: String(e && e.message) }) + "\n");
});
