//! A screen that is switched off waits, and nobody can tell: `tests/hidden/`
//! plays each way in which somebody could. What the screens cost is told by
//! `rivet_spend`, on a clock of this test's own.

use std::path::{Path, PathBuf};
use std::process::Command;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_binary() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return p.into();
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

#[test]
fn nobody_sees_an_old_value() {
    for args in [&["-O0"][..], &["-O1"], &["--ping", "150", "--loss", "2"]] {
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .arg("test")
            .args(args)
            .arg("tests/hidden")
            .current_dir(repo())
            .env("RIVET_LUAU", luau_binary())
            .output()
            .unwrap();
        let said = format!(
            "{}{}",
            String::from_utf8_lossy(&out.stderr),
            String::from_utf8_lossy(&out.stdout)
        );
        assert!(out.status.success(), "{args:?}:\n{said}");
        assert!(said.contains("10 passed"), "{args:?}:\n{said}");
        assert!(!said.contains("warning"), "{args:?}:\n{said}");
    }
}

/// Each long loop has its place in the profiler, also when it stops; and the
/// `slow:` line comes when nearly every frame took over a millisecond, names
/// the loop that took most of it, and comes again only for twice as much.
#[test]
fn what_the_screens_cost_is_said() {
    let script = [
        r#"
local now = 0
local os = { clock = function() return now end }
local debug = {
	profilebegin = function(name) print("begin " .. name) end,
	profileend = function() print("end") end,
}
local function warn(text) print(text) end
"#,
        rivet::runtime::hidden::COSTS,
        r#"
-- So many frames of so many ms, of which a loop took a share.
local function frames(n, ms, share)
	for i = 1, n do
		rivet_loops["`for` at map.rivet:170"] = (rivet_loops["`for` at map.rivet:170"] or 0) + ms / 1000 * share
		rivet_spend(ms / 1000)
	end
end
rivet_loop("`for` at map.rivet:170", function(a, b) now += 0.002 print("runs", a, b) end, 1, 2)
print(rivet_loops["`for` at map.rivet:170"])
print(pcall(rivet_loop, "`for` at map.rivet:9", error, "stopped", 0))
print("cheap") frames(240, 0.9, 1)
print("a few dear frames") frames(100, 3, 1) frames(140, 0.1, 1)
print("dear") frames(120, 2.9, 0.9)
print("as dear") frames(240, 3.1, 0.9)
print("twice as dear, in no one place") frames(120, 6.4, 0.4)
"#,
    ]
    .concat();
    let dir = std::env::temp_dir().join(format!("rivet-hidden-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("costs.luau");
    std::fs::write(&path, script).unwrap();
    let out = Command::new(luau_binary()).arg(&path).output().unwrap();
    std::fs::remove_dir_all(&dir).unwrap();
    let said = String::from_utf8_lossy(&out.stdout).replace("\r\n", "\n");
    let wanted = "\
begin `for` at map.rivet:170
runs\t1\t2
end
0.002
begin `for` at map.rivet:9
end
false\tstopped
cheap
a few dear frames
dear
slow: the screens take 2.9 ms of every frame (a frame has 16.7 ms), most of it the `for` at map.rivet:170
as dear
twice as dear, in no one place
slow: the screens take 6.4 ms of every frame (a frame has 16.7 ms)
";
    assert_eq!(said, wanted, "{}", String::from_utf8_lossy(&out.stderr));
}
