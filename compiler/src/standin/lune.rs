//! STAND-IN: Lune puts Rivet's scripts into a template place, until Rivet
//! reads and writes place files itself. Pinned to Lune 0.11.2, whose `roblox`
//! library reads and writes place files through rbx-dom.
//!
//! With `rivet place <project> --template <file.rbxl>`, the place is the
//! template as it is, every setting kept, with Rivet's two folders taken from
//! the place Rojo built: `ServerScriptService.Rivet` and
//! `StarterPlayer.StarterPlayerScripts.Rivet`. Any `Rivet` folder already there
//! is replaced, so a template saved from an earlier build works too.

use std::path::Path;
use std::process::Command;

pub const VERSION: &str = "0.11.2";
pub const SCRIPT: &str = "standin-lune.luau";
pub const INSTALL: &str = "cargo install lune --version 0.11.2 --locked";

const MERGE: &str = r#"-- STAND-IN, written by rivet place: puts Rivet's folders from Rojo's place into the template.
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local template_path, built_path, out_path = process.args[1], process.args[2], process.args[3]
local template = roblox.deserializePlace(fs.readFile(template_path))
local built = roblox.deserializePlace(fs.readFile(built_path))

local function find(root, path)
	local at = root
	for _, name in path do
		at = at:FindFirstChild(name)
		if at == nil then
			return nil
		end
	end
	return at
end

local function service(root, name)
	local found = root:FindFirstChildOfClass(name)
	if found == nil then
		found = roblox.Instance.new(name)
		found.Parent = root
	end
	return found
end

-- The template's own Rivet folders go first: one from an earlier build would run twice.
for _, path in { { "ServerScriptService", "Rivet" }, { "StarterPlayer", "StarterPlayerScripts", "Rivet" } } do
	local old = find(template, path)
	if old ~= nil then
		old:Destroy()
	end
end

local server = find(built, { "ServerScriptService", "Rivet" })
assert(server ~= nil, "Rojo's place has no ServerScriptService.Rivet")
server:Clone().Parent = service(template, "ServerScriptService")

local client = find(built, { "StarterPlayer", "StarterPlayerScripts", "Rivet" })
if client ~= nil then
	local player = service(template, "StarterPlayer")
	local scripts = player:FindFirstChildOfClass("StarterPlayerScripts")
	if scripts == nil then
		scripts = roblox.Instance.new("StarterPlayerScripts")
		scripts.Parent = player
	end
	client:Clone().Parent = scripts
end

fs.writeFile(out_path, roblox.serializePlace(template))
"#;

/// Writes `place` as the template with Rivet's folders from the place Rojo built.
pub fn merge(build: &Path, template: &Path, place: &Path) -> Result<(), String> {
    let script = build.join(SCRIPT);
    std::fs::write(&script, MERGE).map_err(|e| format!("{}: {e}", script.display()))?;
    let built = build.join("rojo-place.rbxl");
    std::fs::rename(place, &built).map_err(|e| e.to_string())?;
    let out = Command::new("lune")
        .arg("run")
        .arg(&script)
        .arg(template)
        .arg(&built)
        .arg(place)
        .output()
        .map_err(|e| {
            format!("could not run Lune, the stand-in that fills a template place ({e}). Install it with: {INSTALL}")
        })?;
    if !out.status.success() {
        return Err(format!(
            "Lune, the stand-in that fills a template place, failed:\n{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        ));
    }
    Ok(())
}
