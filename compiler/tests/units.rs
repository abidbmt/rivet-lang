//! Small tests of single parts. The case tests in cases.rs cover the whole pipe.

use rivet::linemap::LineMap;
use rivet::optimize::Level;
use rivet::source::SourceFile;

#[test]
fn line_map_names_the_rivet_line() {
    let mut map = LineMap::new("main.rivet");
    for line in [0, 1, 3, 0] {
        map.push(line);
    }
    assert_eq!(map.rivet_line(1), None);
    assert_eq!(map.rivet_line(2), Some(1));
    assert_eq!(map.rivet_line(3), Some(3));
    // A Luau line from no Rivet line names the nearest one above.
    assert_eq!(map.rivet_line(4), Some(3));
    assert_eq!(
        map.translate(
            "ServerScriptService.Rivet.main:3: out of coins",
            "ServerScriptService.Rivet.main"
        ),
        "main.rivet:3: out of coins"
    );
    assert_eq!(
        map.to_json(),
        "{\"version\":1,\"source\":\"main.rivet\",\"lines\":[0,1,3,0]}\n"
    );
}

#[test]
fn numbers_are_written_back_exactly() {
    for (rivet, luau) in [
        ("print(0.1)", "print(0.1)"),
        ("print(1_000_000)", "print(1000000)"),
        ("print(-0)", "print(-0)"),
        ("print(10000000000000000000000)", "print(1e22)"),
        ("print(- -5)", "print(5)"),
        ("print(1 / 0)", "print(1 / 0)"),
    ] {
        let file = SourceFile::new("t.rivet", rivet);
        let out = rivet::compile(&file, Level::O1).unwrap().text;
        assert_eq!(out.lines().nth(2), Some(luau), "{rivet}");
    }
}

#[test]
fn nested_negation_never_writes_a_comment() {
    let file = SourceFile::new("t.rivet", "let a = 5\nprint(- -a)\n");
    let out = rivet::compile(&file, Level::O0).unwrap().text;
    assert!(out.contains("print(- -a)"), "{out}");
}

#[test]
fn a_rivet_name_that_is_a_luau_keyword_is_renamed() {
    let file = SourceFile::new(
        "t.rivet",
        "let end = 5\nlet end_ = 1\nlet print = 2\nerror(\"x\")\n",
    );
    let out = rivet::compile(&file, Level::O0).unwrap().text;
    assert!(out.contains("local end__ = 5"), "{out}");
    assert!(out.contains("local end_ = 1"), "{out}");
    assert!(out.contains("local print_ = 2"), "{out}");
}

/// The built forms in language.md compile, so the sheet never shows a built
/// form the compiler does not read.
#[test]
fn language_md_code_compiles() {
    let sheet =
        std::fs::read_to_string(concat!(env!("CARGO_MANIFEST_DIR"), "/../language.md")).unwrap();
    let built = sheet
        .split("\n## Built\n")
        .nth(1)
        .and_then(|rest| rest.split("\n## Planned\n").next())
        .expect("language.md has a Built section before its Planned one");
    // A block that starts `-- gems.rivet` is that file; the rest is one.
    // Only ```rivet blocks are Rivet: a ```text block shows a command's output.
    let mut code = String::new();
    let mut files: Vec<(String, String)> = Vec::new();
    let mut fence: Option<bool> = None;
    let mut own: Option<usize> = None;
    for line in built.lines() {
        if line.starts_with("```") {
            fence = match fence {
                Some(_) => None,
                None => Some(line == "```rivet"),
            };
            own = None;
        } else if fence == Some(true) {
            let named = line
                .strip_prefix("-- ")
                .filter(|n| n.ends_with(".rivet") && !n.contains(' '));
            if let (Some(name), None) = (named, own)
                && !files.iter().any(|(n, _)| n == name)
            {
                files.push((name.to_string(), String::new()));
                own = Some(files.len() - 1);
                continue;
            }
            let into = match own {
                Some(i) => &mut files[i].1,
                None => &mut code,
            };
            into.push_str(line);
            into.push('\n');
        }
    }
    assert!(!code.is_empty());
    files.push(("language.md".to_string(), code));
    let file = SourceFile::join(files);
    if let Err(d) = rivet::compile(&file, Level::O1) {
        panic!("{}", rivet::diag::render_all(&d, &file));
    }
}

/// Roblox's API file reads, and holds what game 1 uses.
#[test]
fn roblox_api_reads() {
    use rivet::roblox::{ApiType, Member, api};
    let api = api();
    let part = api.class("Part").unwrap();
    let base = api.class("BasePart").unwrap();
    assert!(api.classes[part].creatable);
    assert!(api.is_a(part, base));
    assert!(api.classes[api.class("Players").unwrap()].service);
    assert!(matches!(
        api.member(part, "Touched"),
        Some((_, Member::Event(p))) if p[0].ty == ApiType::Named("BasePart".into())
    ));
    assert!(matches!(
        api.member(part, "Parent"),
        Some((
            _,
            Member::Prop {
                ty: ApiType::Optional(_),
                readonly: false
            }
        ))
    ));
    assert!(
        api.enums[api.enum_index["PartType"]]
            .items
            .iter()
            .any(|(n, _)| n == "Cylinder")
    );
    let v3 = &api.datatypes[api.datatype_index["Vector3"]];
    assert!(
        v3.constructors
            .iter()
            .any(|(n, s)| n == "new" && s.params.len() == 3)
    );
    let math = &api.libraries[api.library_index["math"]];
    assert_eq!(
        math.functions.iter().filter(|(n, _)| n == "random").count(),
        3
    );
    assert!(api.source.starts_with("Studio 0.750"), "{}", api.source);
}

/// The place's baseplate has its top at y = 0. A place file puts a part where
/// its CFrame says; a Position there does not load, which left the baseplate
/// at y = 0 with game 1's coins inside it.
#[test]
fn baseplate_top_is_at_zero() {
    use rivet::project::Layout;
    use rivet::standin::rojo::{PLACE_CONFIG, write_configs};
    let dir = std::env::temp_dir().join(format!("rivet-baseplate-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let layout = Layout {
        name: "place".into(),
        scripts: vec![],
        client_scripts: vec![],
        baseplate: true,
    };
    write_configs(&dir, &layout).unwrap();
    let config = std::fs::read_to_string(dir.join(PLACE_CONFIG)).unwrap();
    std::fs::remove_dir_all(&dir).unwrap();
    assert!(
        config.contains("\"Size\": [2048, 16, 2048]")
            && config.contains("\"CFrame\": [0, -8, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]"),
        "{config}"
    );
    assert!(!config.contains("\"Position\""), "{config}");
}
