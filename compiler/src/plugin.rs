//! Studio plugins written in Rivet. A folder whose `rivet.toml` has a
//! `[plugin]` table is a plugin, not a game: it is checked against Roblox's
//! API for plugins (`roblox::plugin_base`: `plugin`, `Selection.Get`,
//! `ChangeHistoryService`), and it builds into one model, a Script that
//! Studio runs from its plugins folder (`build/plugin.rbxm`, which `rivet dev`
//! puts there as `<folder>.rbxm` after each build). A plugin runs in Studio's
//! editor, so what only a game has, players, a client, remotes and saves, is
//! an error in one (`mistakes`).

use std::path::{Path, PathBuf};

use crate::diag::Diagnostic;
use crate::place::{Dom, Instance, Value};
use crate::project::Layout;
use crate::syntax::tree::{ExprKind, StmtKind, Tree};

/// What `rivet place` makes for a plugin, in the build folder.
pub const MODEL: &str = "plugin.rbxm";

/// Words before a declaration that only a game has a use for.
const GAME_WORDS: [&str; 6] = ["client", "remote", "saved", "player", "synced", "input"];

/// What a plugin's files declare that only a game can have: one error each.
pub fn mistakes(tree: &Tree) -> Vec<Diagnostic> {
    let mut out = Vec::new();
    for &s in &tree.top {
        let stmt = tree.stmt(s);
        match &stmt.kind {
            StmtKind::Decl { mods, .. } => {
                if mods.iter().any(|m| GAME_WORDS.contains(&m.text.as_str())) {
                    let words: Vec<&str> = mods.iter().map(|m| m.text.as_str()).collect();
                    out.push(
                        Diagnostic::new(
                            mods[0].span,
                            format!(
                                "a Studio plugin has no players, client or saves, so `{}` has nothing to do in one",
                                words.join(" ")
                            ),
                        )
                        .help("a plugin runs in Studio's editor; a game is a folder without `[plugin]` in its rivet.toml"),
                    );
                }
            }
            StmtKind::Passed { callee, .. } => {
                let c = tree.expr(*callee);
                if matches!(&c.kind, ExprKind::Name(n) if n == "client") {
                    out.push(
                        Diagnostic::new(c.span, "a Studio plugin has no client, so a `client` block has nothing to do in one")
                            .help("a plugin runs in Studio's editor; a game is a folder without `[plugin]` in its rivet.toml"),
                    );
                }
            }
            _ => {}
        }
    }
    out
}

/// The plugin as a model: a Folder named for it, holding the program as a
/// Script, `main`, which Studio runs as a plugin with `plugin` set, and the
/// program's `Packages` beside it, where `main` requires them from.
pub fn model(layout: &Layout) -> Result<Vec<u8>, String> {
    let mut dom = Dom::default();
    let folder = dom.add(Instance::new("Folder", &layout.name), None);
    let main = layout
        .scripts
        .iter()
        .find(|s| s.name == "main")
        .ok_or("the build has no main script")?;
    let mut script = Instance::new("Script", "main");
    script.set("Source", Value::String(main.source.as_bytes().to_vec()));
    dom.add(script, Some(folder));
    if let Some(p) = &layout.packages {
        crate::project::item(&mut dom, p, folder);
    }
    dom.write()
}

/// Writes the plugin's model into the build folder.
pub fn write(build: &Path, layout: &Layout) -> Result<PathBuf, String> {
    let path = build.join(MODEL);
    let bytes = model(layout)?;
    std::fs::write(&path, bytes).map_err(|e| format!("{}: {e}", path.display()))?;
    Ok(path)
}

/// Puts the plugin in Studio's plugins folder as `<name>.rbxm`, or says why
/// not. Studio loads it when it starts, and again on each change when its
/// "Reload plugins on file changed" setting is on.
pub fn install(layout: &Layout) -> Result<Option<PathBuf>, String> {
    if layout.name.eq_ignore_ascii_case("rivet") {
        return Err(
            "a plugin named `Rivet` would take the place of Rivet's own: rename its folder".into(),
        );
    }
    let Some(dir) = crate::sync::plugins_dir() else {
        return Ok(None);
    };
    let file = dir.join(format!("{}.rbxm", layout.name));
    let bytes = model(layout)?;
    if std::fs::read(&file).is_ok_and(|b| b == bytes) {
        return Ok(Some(file));
    }
    std::fs::create_dir_all(&dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    std::fs::write(&file, &bytes).map_err(|e| format!("{}: {e}", file.display()))?;
    Ok(Some(file))
}
