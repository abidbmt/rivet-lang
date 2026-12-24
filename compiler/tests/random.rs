//! Random programs, the same ones each time: each must print the same at -O0,
//! at -O1 and written another way. `tools/random/README.md` says how to read a
//! finding, and a longer run hunts for new ones each night
//! (`.github/workflows/random.yml`).

use std::path::Path;
use std::process::Command;

#[test]
fn random_programs_print_the_same_every_way() {
    let run = Path::new(env!("CARGO_MANIFEST_DIR")).join("../tools/random/run.py");
    let out = Command::new("python3")
        .arg(run)
        .arg("--check")
        .env("RIVET", env!("CARGO_BIN_EXE_rivet"))
        .output()
        .expect("python3 runs tools/random/run.py");
    assert!(
        out.status.success(),
        "{}{}",
        String::from_utf8_lossy(&out.stdout),
        String::from_utf8_lossy(&out.stderr)
    );
}
