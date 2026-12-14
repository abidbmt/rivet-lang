//! STAND-IN: Rojo turns the build folder into Roblox files, until Rivet writes
//! them itself. Pinned to Rojo 7.7.1, the first that saves Roblox's `Content`
//! properties (platform/log.md, 2026-11-04). It makes two:
//!
//! - `place.rbxl`, a whole place with a baseplate, to open offline in Studio;
//! - `rivet.rbxm`, Rivet's scripts alone, as the folder `Rivet`. A run on real
//!   Roblox puts this into the test place as it is, so the owner's settings
//!   stay (decisions.md, 2026-12-13).

use std::path::{Path, PathBuf};
use std::process::Command;

use crate::project::Layout;

pub const VERSION: &str = "7.7.1";
pub const PLACE_CONFIG: &str = "standin-rojo.place.project.json";
pub const MODEL_CONFIG: &str = "standin-rojo.model.project.json";
pub const INSTALL: &str = "cargo install rojo --version 7.7.1 --locked";

/// The files Rojo makes from one build folder.
pub struct Outputs {
    pub place: PathBuf,
    pub model: PathBuf,
}

/// Writes the two Rojo project files for a build folder's layout.
pub fn write_configs(build: &Path, layout: &Layout) -> std::io::Result<()> {
    let scripts_of = |list: &[crate::project::Script], indent: &str| -> String {
        list.iter()
            .map(|s| {
                format!(
                    "{indent}{}: {{ \"$path\": {} }}",
                    json_string(&s.name),
                    json_string(&s.path.replace('\\', "/"))
                )
            })
            .collect::<Vec<_>>()
            .join(",\n")
    };
    let scripts = |indent: &str| scripts_of(&layout.scripts, indent);
    let client = if layout.client_scripts.is_empty() {
        String::new()
    } else {
        format!(
            concat!(
                ",\n    \"StarterPlayer\": {{\n",
                "      \"$className\": \"StarterPlayer\",\n",
                "      \"StarterPlayerScripts\": {{\n",
                "        \"$className\": \"StarterPlayerScripts\",\n",
                "        \"Rivet\": {{\n",
                "          \"$className\": \"Folder\",\n",
                "{}\n",
                "        }}\n",
                "      }}\n",
                "    }}"
            ),
            scripts_of(&layout.client_scripts, "          ")
        )
    };
    let workspace = if layout.baseplate {
        concat!(
            "    \"Workspace\": {\n",
            "      \"$className\": \"Workspace\",\n",
            "      \"Baseplate\": {\n",
            "        \"$className\": \"Part\",\n",
            // A place file puts a part where its CFrame says: Position does not
            // load (BasePart.Position, CanLoad false in Studio 0.750's API
            // dump). Rojo reads a CFrame as its position, then its three rows
            // (src/resolution.rs, Rojo 7.7.1). The top is at y = 0.
            "        \"$properties\": {\n",
            "          \"Anchored\": true, \"Locked\": true, \"Size\": [2048, 16, 2048],\n",
            "          \"CFrame\": [0, -8, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]\n",
            "        }\n",
            "      }\n",
            "    },\n",
        )
    } else {
        ""
    };
    let place = format!(
        "{{\n  \"name\": {},\n  \"tree\": {{\n    \"$className\": \"DataModel\",\n{}    \"ServerScriptService\": {{\n      \"$className\": \"ServerScriptService\",\n      \"Rivet\": {{\n        \"$className\": \"Folder\",\n{}\n      }}\n    }}{}\n  }}\n}}\n",
        json_string(&layout.name),
        workspace,
        scripts("        "),
        client
    );
    let model = format!(
        "{{\n  \"name\": \"Rivet\",\n  \"tree\": {{\n    \"$className\": \"Folder\",\n{}\n  }}\n}}\n",
        scripts("    ")
    );
    std::fs::write(build.join(PLACE_CONFIG), place)?;
    std::fs::write(build.join(MODEL_CONFIG), model)
}

/// Runs Rojo on the build folder: the place file and the model of Rivet's scripts.
pub fn build(build: &Path) -> Result<Outputs, String> {
    let outputs = Outputs {
        place: build.join("place.rbxl"),
        model: build.join("rivet.rbxm"),
    };
    for (config, output) in [
        (PLACE_CONFIG, &outputs.place),
        (MODEL_CONFIG, &outputs.model),
    ] {
        let out = Command::new("rojo")
            .arg("build")
            .arg(build.join(config))
            .arg("--output")
            .arg(output)
            .output()
            .map_err(|e| {
                format!("could not run Rojo, the stand-in that builds places ({e}). Install it with: {INSTALL}")
            })?;
        if !out.status.success() {
            return Err(format!(
                "Rojo, the stand-in that builds places, failed:\n{}{}",
                String::from_utf8_lossy(&out.stdout),
                String::from_utf8_lossy(&out.stderr)
            ));
        }
    }
    Ok(outputs)
}

fn json_string(s: &str) -> String {
    format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""))
}
