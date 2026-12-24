//! Luau's limits as Rivet counts them (`compiler/src/luau/limits.rs`), held
//! to `luau-compile` 0.750, which answers as Roblox does
//! (research/limits-and-native.md).
//!
//! - Each limit, at the most Luau compiles and one more: the count must say
//!   the same as `luau-compile`.
//! - The seven shapes of the research, written by hand in Luau: the five
//!   Luau refuses must be past a limit, the two it takes must not.
//!
//! `cases.rs` holds every case's and game's Luau to the same count.
//!
//! Luau comes from $RIVET_LUAU, else from the build `tools/build-luau.sh`
//! leaves in ~/.cache/rivet-luau.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::luau::limits::{LUAU, Limit, check};

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .unwrap()
        .to_path_buf()
}

fn luau_compile() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return PathBuf::from(p).with_file_name("luau-compile");
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau-compile")
}

/// Whether `luau-compile` takes the Luau, at -O1 as the research asked it.
fn compiles(text: &str, scratch: &Path, name: &str) -> bool {
    let path = scratch.join(format!("{name}.luau"));
    std::fs::write(&path, text).unwrap();
    let out = Command::new(luau_compile())
        .args(["-O1", "--null"])
        .arg(&path)
        .output()
        .expect("luau-compile runs; set $RIVET_LUAU");
    out.status.success() && out.stderr.is_empty()
}

fn scratch(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("rivet-limits-{name}-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

fn names(prefix: &str, n: usize) -> Vec<String> {
    (0..n).map(|i| format!("{prefix}{i}")).collect()
}

/// Each limit as research/bench/limits-around.py writes it, and the most
/// Luau 0.750 compiles.
#[allow(clippy::type_complexity)]
const EDGES: &[(&str, fn(usize) -> String, usize)] = &[
    ("live locals", live_locals, 200),
    ("summed locals", summed_locals, 127),
    ("summed fields", summed_fields, 252),
    ("joined reads", joined_reads, 252),
    ("interpolated", interpolated, 251),
    ("call values", call_values, 253),
    ("upvalues", upvalues, 200),
    ("branches", branches, 997),
];

fn live_locals(n: usize) -> String {
    let v = names("v", n);
    let made: String = v
        .iter()
        .map(|v| format!("local {v} = os.clock()\n"))
        .collect();
    let read: String = v.iter().map(|v| format!("print({v})\n")).collect();
    format!("{made}\n{read}")
}

fn summed_locals(n: usize) -> String {
    let v = names("v", n);
    let made: String = v
        .iter()
        .map(|v| format!("local {v} = os.clock()\n"))
        .collect();
    format!("{made}print({})\n", v.join(" + "))
}

fn summed_fields(n: usize) -> String {
    let k: Vec<String> = (0..n).map(|i| format!("t.k{i}")).collect();
    format!("local t = {{}}\n\nprint({})\n", k.join(" + "))
}

fn joined_reads(n: usize) -> String {
    let k: Vec<String> = (0..n).map(|i| format!("t[{}]", i + 1)).collect();
    format!("local t = {{}}\n\nprint({})\n", k.join(" .. "))
}

fn interpolated(n: usize) -> String {
    let k: String = (0..n).map(|i| format!("{{t[{}]}}", i + 1)).collect();
    format!("local t = {{}}\n\nprint(`{k}`)\n")
}

fn call_values(n: usize) -> String {
    let k: Vec<String> = (0..n).map(|i| format!("t[{}]", i + 1)).collect();
    format!("local t = {{}}\n\nprint({})\n", k.join(", "))
}

fn upvalues(n: usize) -> String {
    let u = names("u", n);
    let made: String = u
        .iter()
        .map(|u| format!("\tlocal {u} = os.clock()\n"))
        .collect();
    format!(
        "local function make()\n{made}\treturn function()\n\t\treturn {}\n\tend\nend\n\nprint(make()())\n",
        u.join(", ")
    )
}

fn branches(n: usize) -> String {
    let arms: String = (0..n)
        .map(|i| {
            let kw = if i == 0 { "if" } else { "elseif" };
            format!("\t{kw} n == {i} then\n\t\treturn {}\n", i * 2)
        })
        .collect();
    format!(
        "local function pick(n: number): number\n{arms}\tend\n\n\treturn 0\nend\n\nprint(pick(7))\n"
    )
}

#[test]
fn the_count_agrees_with_luau_compile_at_each_limit() {
    let dir = scratch("edges");
    let mut failures = Vec::new();
    for (what, write, most) in EDGES {
        for n in [*most, most + 1] {
            let text = write(n);
            let luau = compiles(&text, &dir, &format!("{}-{n}", what.replace(' ', "-")));
            let past = check(&text, LUAU).past;
            if luau != (n == *most) {
                failures.push(format!(
                    "{what} at {n}: luau-compile {} it, where the most it took was {most}",
                    if luau { "takes" } else { "refuses" }
                ));
            }
            if luau == !past.is_empty() {
                failures.push(format!(
                    "{what} at {n}: luau-compile {} it, and the count finds {past:?}",
                    if luau { "takes" } else { "refuses" }
                ));
            }
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
    assert!(failures.is_empty(), "\n{}", failures.join("\n"));
}

/// The research's seven shapes in Luau by hand (research/bench/limits.py):
/// 250 top-level locals, 250 in a function, a closure reading 210, a string
/// joined from 300, 1,000 branches; then 250 each read once, and 250 that
/// hold constants, which Luau takes.
#[test]
fn the_research_shapes_are_past_where_luau_refuses_them() {
    let v = names("v", 250);
    let sum = v.join(" + ");
    let in_fn =
        |body: &str| format!("local function big(n: number): number\n{body}end\n\nprint(big(1))\n");
    let shapes: Vec<(&str, String, Option<Limit>)> = vec![
        (
            "A",
            format!(
                "{}print({sum})\n",
                (0..250)
                    .map(|i| format!("local v{i} = os.clock() + {i}\n"))
                    .collect::<String>()
            ),
            Some(Limit::Registers),
        ),
        (
            "B",
            in_fn(&format!(
                "{}\treturn {sum}\n",
                (0..250)
                    .map(|i| format!("\tlocal v{i} = n + {i}\n"))
                    .collect::<String>()
            )),
            Some(Limit::Locals),
        ),
        ("C", upvalues(210), Some(Limit::Upvalues)),
        ("D", joined_reads(300), Some(Limit::Registers)),
        ("E", branches(1000), Some(Limit::Depth)),
        (
            "F",
            in_fn(&format!(
                "{}\treturn 0\n",
                (0..250)
                    .map(|i| format!("\tlocal v{i} = n + {i}\n\tprint(v{i})\n"))
                    .collect::<String>()
            )),
            None,
        ),
        (
            "G",
            format!(
                "{}print({})\n",
                (0..250)
                    .map(|i| format!("local K{i} = {i}\n"))
                    .collect::<String>(),
                names("K", 250).join(" + ")
            ),
            None,
        ),
    ];
    let dir = scratch("shapes");
    let mut failures = Vec::new();
    for (name, text, limit) in &shapes {
        let luau = compiles(text, &dir, name);
        let past = check(text, LUAU).past;
        if luau != limit.is_none() {
            failures.push(format!(
                "{name}: luau-compile no longer answers as in the research"
            ));
        }
        match limit {
            None if !past.is_empty() => failures.push(format!("{name}: past {past:?}")),
            Some(l) if !past.iter().any(|p| p.limit == *l) => {
                failures.push(format!("{name}: not past {l:?}, but {past:?}"))
            }
            _ => {}
        }
    }
    let _ = std::fs::remove_dir_all(&dir);
    assert!(failures.is_empty(), "\n{}", failures.join("\n"));
}

/// Luau keeps a script's native code in one block of 4 MB, and past about 3.6
/// MB drops all of it without a word. A step that needs far more stays below
/// it, and what runs most often is what is kept.
#[test]
fn a_step_too_large_for_native_code_keeps_what_runs_most() {
    let mut text =
        String::from("struct Thing {\n    at: number = 0\n}\n\nlet things: [Thing] = []\n");
    let part = |name: &str| {
        let line = "    thing.at = math.clamp(thing.at * 1.5 + thing.at / 3, thing.at - 2, 90)\n";
        format!("\nfn {name}(thing: Thing) {{\n{}}}\n", line.repeat(24))
    };
    let mut once = String::new();
    let mut each = String::new();
    for i in 0..100 {
        text += &part(&format!("rare_{i}"));
        text += &part(&format!("often_{i}"));
        once += &format!("    rare_{i}(first)\n");
        each += &format!("        often_{i}(thing)\n");
    }
    text += &format!(
        "\nlet first = Thing()\n\non RunService.Heartbeat {{\n{once}\n    for thing in things {{\n{each}    }}\n}}\n"
    );
    let file = rivet::source::SourceFile::new("large-step.rivet", text);
    let luau = rivet::compile_sides(&file, rivet::optimize::Level::O1)
        .map_err(|d| rivet::diag::render_all(&d, &file))
        .unwrap()
        .server
        .text;
    let kept = |name: &str| {
        let native = |l: &&str| l.starts_with("@native ") && l.contains(name);
        luau.lines().filter(native).count()
    };
    let (often, rare) = (kept("often_"), kept("rare_"));
    assert_eq!(often, 100, "all that runs for each thing is native");
    assert!(
        (1..200).contains(&rare),
        "{rare} of 200 that run once a step"
    );

    let dir = scratch("native");
    let (script, stats) = (dir.join("large.luau"), dir.join("large.json"));
    std::fs::write(&script, luau).unwrap();
    let out = Command::new(luau_compile())
        .args([
            "--codegennull",
            "--target=x64",
            "-O2",
            "--record-stats=total",
        ])
        .arg(format!("--stats-file={}", stats.display()))
        .arg(&script)
        .output()
        .expect("luau-compile runs; set $RIVET_LUAU");
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
    let said = std::fs::read_to_string(&stats).unwrap();
    let size = said
        .split("\"codegen\":")
        .nth(1)
        .expect("the size of the native code");
    let size: usize = size
        .trim_start()
        .split(|c: char| !c.is_ascii_digit())
        .next()
        .unwrap()
        .parse()
        .unwrap();
    assert!(
        (2_500_000..3_600_000).contains(&size),
        "{size} bytes of native code"
    );
}
