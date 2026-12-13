//! STAND-IN: Rojo turns the build folder into a place file, until Rivet writes
//! place files itself. Pinned to Rojo 7.7.1, the first that saves Roblox's
//! `Content` properties (carried/platform/log.md, 2026-11-04).

use std::path::Path;
use std::process::Command;

use crate::project::Layout;

pub const VERSION: &str = "7.7.1";
pub const CONFIG: &str = "standin-rojo.project.json";
pub const INSTALL: &str = "cargo install rojo --version 7.7.1 --locked";

/// Writes the Rojo project file for a build folder's layout.
pub fn write_config(build: &Path, layout: &Layout) -> std::io::Result<()> {
    let mut entries = Vec::new();
    for s in &layout.scripts {
        let path = s.path.replace('\\', "/");
        entries.push(format!(
            "        {}: {{ \"$path\": {} }}",
            json_string(&s.name),
            json_string(&path)
        ));
    }
    let workspace = if layout.baseplate {
        concat!(
            "    \"Workspace\": {\n",
            "      \"$className\": \"Workspace\",\n",
            "      \"Baseplate\": {\n",
            "        \"$className\": \"Part\",\n",
            "        \"$properties\": { \"Anchored\": true, \"Locked\": true, \"Size\": [2048, 16, 2048], \"Position\": [0, -8, 0] }\n",
            "      }\n",
            "    },\n",
        )
    } else {
        ""
    };
    let text = format!(
        "{{\n  \"name\": {},\n  \"tree\": {{\n    \"$className\": \"DataModel\",\n{}    \"ServerScriptService\": {{\n      \"$className\": \"ServerScriptService\",\n      \"Rivet\": {{\n        \"$className\": \"Folder\",\n{}\n      }}\n    }}\n  }}\n}}\n",
        json_string(&layout.name),
        workspace,
        entries.join(",\n")
    );
    std::fs::write(build.join(CONFIG), text)
}

/// Runs Rojo on the build folder and gives the place file's path.
pub fn build_place(build: &Path) -> Result<std::path::PathBuf, String> {
    let place = build.join("place.rbxl");
    let out = Command::new("rojo")
        .arg("build")
        .arg(build.join(CONFIG))
        .arg("--output")
        .arg(&place)
        .output()
        .map_err(|e| format!("could not run Rojo, the stand-in that builds places ({e}). Install it with: {INSTALL}"))?;
    if !out.status.success() {
        return Err(format!(
            "Rojo, the stand-in that builds places, failed:\n{}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        ));
    }
    Ok(place)
}

fn json_string(s: &str) -> String {
    format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""))
}
