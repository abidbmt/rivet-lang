//! `rivet setup` and `rivet update` put a new rivet over one that runs, also
//! while the one before it still runs: on Windows neither can be overwritten
//! or deleted.

use std::path::Path;
use std::process::{Child, Command, Stdio};

/// `rivet lsp`, which runs until its input ends.
fn start(rivet: &Path) -> Child {
    Command::new(rivet)
        .arg("lsp")
        .stdin(Stdio::piped())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap()
}

#[test]
fn a_running_rivet_is_replaced_again_and_again() {
    let built = Path::new(env!("CARGO_BIN_EXE_rivet"));
    let dir = std::env::temp_dir().join(format!("rivet-replace-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).unwrap();
    let rivet = dir.join(built.file_name().unwrap());

    let mut running = Vec::new();
    for _ in 0..3 {
        rivet::setup::put_program(built, &rivet).unwrap();
        running.push(start(&rivet));
    }
    for child in &mut running {
        assert!(child.try_wait().unwrap().is_none(), "rivet lsp has ended");
        child.kill().unwrap();
        child.wait().unwrap();
    }

    // Once none runs, the next one clears the old ones away.
    rivet::setup::put_program(built, &rivet).unwrap();
    let left = std::fs::read_dir(&dir).unwrap().count();
    assert_eq!(left, 2, "rivet and the one just replaced");
    let _ = std::fs::remove_dir_all(&dir);
}
