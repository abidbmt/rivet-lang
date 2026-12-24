//! docs/style.md, the guide to writing Rivet well: its code is what it says.
//! Every ```rivet block is one program, which compiles, tests included, and
//! gives no warning that points to a better form; every ```rivet,avoid block
//! is Rivet that reads, never built, and so is a ```rivet,piece block, which
//! needs a file the page doesn't have. All of them are in `rivet fmt`'s layout.
//! A ```luau block, the library a game would reach for instead, compiles
//! with Luau's own compiler.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::lints::Lint;
use rivet::optimize::Level;
use rivet::source::SourceFile;
use rivet::syntax::format::format;

fn guide() -> String {
    let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../docs/style.md");
    std::fs::read_to_string(path).unwrap()
}

/// The guide's blocks, as (info string, code, line it starts on).
fn blocks(text: &str) -> Vec<(String, String, usize)> {
    let mut out = Vec::new();
    let mut open: Option<(String, String, usize)> = None;
    for (n, line) in text.lines().enumerate() {
        match open.take() {
            None => {
                if let Some(info) = line.strip_prefix("```")
                    && (info.starts_with("rivet") || info == "luau")
                {
                    open = Some((info.to_string(), String::new(), n + 2));
                }
            }
            Some(b) if line == "```" => out.push(b),
            Some(mut b) => {
                b.1.push_str(line);
                b.1.push('\n');
                open = Some(b);
            }
        }
    }
    assert!(open.is_none(), "docs/style.md leaves a block open");
    out
}

fn luau_compile() -> PathBuf {
    if let Some(p) = std::env::var_os("RIVET_LUAU") {
        return PathBuf::from(p).with_file_name("luau-compile");
    }
    let repo = Path::new(env!("CARGO_MANIFEST_DIR")).parent().unwrap();
    let version = std::fs::read_to_string(repo.join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    let p = home.join(version.trim()).join("build/luau-compile");
    assert!(
        p.exists(),
        "no Luau at {}: run `eval \"$(sh tools/build-luau.sh)\"` first",
        p.display()
    );
    p
}

/// The ideal blocks, built together with Rivet's framework, compile, with
/// their tests, and give no warning but those a sample alone gives: a name
/// the rest of the page doesn't use.
#[test]
fn the_guide_compiles_and_warns_of_nothing() {
    let text = guide();
    let code: String = blocks(&text)
        .into_iter()
        .filter(|(info, _, _)| info == "rivet")
        .map(|(_, code, _)| code)
        .collect();
    assert!(code.len() > 1000, "docs/style.md has its samples");
    let mut files: Vec<(String, String)> = rivet::framework::FILES
        .iter()
        .map(|(n, t)| (n.to_string(), t.to_string()))
        .collect();
    files.push(("style.md".to_string(), code));
    let file = SourceFile::join(files);
    if let Err(d) = rivet::compile(&file, Level::O1) {
        panic!("{}", rivet::diag::render_all(&d, &file));
    }
    if let Err(d) = rivet::compile_tests(&file, Level::O1) {
        panic!("{}", rivet::diag::render_all(&d, &file));
    }
    let warnings = rivet::warnings(&file).unwrap();
    let real: Vec<_> = warnings
        .into_iter()
        .filter(|d| {
            !matches!(
                d.lint,
                Some(Lint::Unused | Lint::Uncalled | Lint::UnusedUse | Lint::NeverSet)
            )
        })
        .collect();
    assert!(
        real.is_empty(),
        "docs/style.md's ideal code warns:\n{}",
        rivet::diag::render_all(&real, &file)
    );
}

/// Every ```luau block compiles.
#[test]
fn the_guides_luau_compiles() {
    let text = guide();
    let scratch = std::env::temp_dir().join(format!("rivet-style-{}", std::process::id()));
    std::fs::create_dir_all(&scratch).unwrap();
    let mut seen = 0;
    for (info, code, line) in blocks(&text) {
        if info != "luau" {
            continue;
        }
        seen += 1;
        let file = scratch.join(format!("{line}.luau"));
        std::fs::write(&file, &code).unwrap();
        let run = Command::new(luau_compile())
            .arg("--null")
            .arg(&file)
            .output()
            .unwrap();
        assert!(
            run.status.success(),
            "docs/style.md:{line}: this Luau doesn't compile:\n{}{}",
            String::from_utf8_lossy(&run.stdout),
            String::from_utf8_lossy(&run.stderr)
        );
    }
    assert!(seen > 0, "docs/style.md has its Luau");
}

/// Every Rivet block, ideal or to avoid, reads as Rivet and is in the layout.
#[test]
fn the_guide_is_in_the_layout() {
    let text = guide();
    for (info, code, line) in blocks(&text) {
        if info == "luau" {
            continue;
        }
        assert!(
            matches!(info.as_str(), "rivet" | "rivet,avoid" | "rivet,piece"),
            "docs/style.md:{line}: a block is ```rivet, ```rivet,avoid, ```rivet,piece or ```luau, not ```{info}"
        );
        if let Err(d) = rivet::syntax::parse(&code) {
            panic!("docs/style.md:{line}: this block doesn't read: {d:?}");
        }
        let once = format(&code).unwrap();
        assert_eq!(
            once, code,
            "docs/style.md:{line}: not in rivet fmt's layout"
        );
    }
}
