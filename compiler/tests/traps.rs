//! What `rivet place` says of a place with four traps in it (`tests/traps`)
//! before anybody plays it: three of them. And what it says of a card of
//! leaves, whose two sides flicker or are lit alike.

use std::path::{Path, PathBuf};
use std::process::Command;

use rivet::assets::glb::Glb;
use rivet::json::Json;
use rivet::traps::in_glb;

fn repo() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn luau_binary() -> PathBuf {
    if let Ok(path) = std::env::var("RIVET_LUAU") {
        return PathBuf::from(path);
    }
    let version = std::fs::read_to_string(repo().join("tools/luau-version")).unwrap();
    let home = std::env::var_os("RIVET_LUAU_HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(std::env::var_os("HOME").unwrap()).join(".cache/rivet-luau")
        });
    home.join(version.trim()).join("build/luau")
}

/// A .glb with each face's corners the other way round.
fn turned(mut glb: Vec<u8>) -> Vec<u8> {
    let long = u32::from_le_bytes(glb[12..16].try_into().unwrap()) as usize;
    let told = Json::parse(std::str::from_utf8(&glb[20..20 + long]).unwrap()).unwrap();
    let whole = |j: Option<&Json>| j.and_then(Json::num).unwrap_or(0.0) as usize;
    let mut done = std::collections::HashSet::new();
    for shape in told
        .at("meshes")
        .arr()
        .iter()
        .flat_map(|m| m.at("primitives").arr())
    {
        let i = whole(shape.get("indices"));
        if !done.insert(i) {
            continue;
        }
        let a = &told.at("accessors").arr()[i];
        let wide = match whole(a.get("componentType")) {
            5121 => 1,
            5123 => 2,
            _ => 4,
        };
        let view = &told.at("bufferViews").arr()[whole(a.get("bufferView"))];
        let start = 28 + long + whole(view.get("byteOffset")) + whole(a.get("byteOffset"));
        for face in 0..whole(a.get("count")) / 3 {
            let second = start + (face * 3 + 1) * wide;
            for b in second..second + wide {
                glb.swap(b, b + wide);
            }
        }
    }
    glb
}

#[test]
fn three_of_four_traps_are_told_before_anybody_sees_them() {
    let dir = std::env::temp_dir().join(format!("rivet-traps-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(dir.join("art")).unwrap();
    for file in ["main.rivet", "rivet.toml", "credits.toml"] {
        std::fs::copy(repo().join("tests/traps").join(file), dir.join(file)).unwrap();
    }
    let right = std::fs::read(repo().join("tests/art/art/carbine.glb")).unwrap();
    let said = |glb: &[u8]| {
        std::fs::write(dir.join("art/crate.glb"), glb).unwrap();
        let out = Command::new(env!("CARGO_BIN_EXE_rivet"))
            .args(["place", dir.to_str().unwrap()])
            .env("RIVET_LUAU", luau_binary())
            .output()
            .unwrap();
        let said = String::from_utf8(out.stderr).unwrap();
        assert!(out.status.success(), "{said}");
        said
    };
    let all = said(&turned(right.clone()));
    for trap in [
        "pieces that are inside out",
        "`Ground` is asked to be 3,000 studs long",
        "`Floor` and `Path` have a face in one place",
    ] {
        assert!(all.contains(trap), "{trap} isn't in:\n{all}");
    }
    // The same file as it was made is right.
    let less = said(&right);
    assert!(!less.contains("inside out"), "{less}");
    assert!(less.contains("`Ground`"), "{less}");
    let _ = std::fs::remove_dir_all(&dir);
}

/// A card with a picture of leaves: its front, and `apart` behind it its back,
/// cut the other way across. Each is lit from where it says.
fn card(apart: f32, front: [f32; 3], back: [f32; 3]) -> Glb {
    let mut bin = Vec::new();
    for x in [0.0, -apart] {
        for (y, z) in [(0.0f32, 0.0f32), (4.0, 0.0), (4.0, 4.0), (0.0, 4.0)] {
            bin.extend([x, y, z].map(f32::to_le_bytes).concat());
        }
    }
    for lit in [front, back] {
        bin.extend([lit; 4].concat().iter().flat_map(|v| v.to_le_bytes()));
    }
    bin.extend([0u8, 1, 2, 0, 2, 3, 7, 6, 5, 7, 5, 4]);
    let json = r#"{"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"name":"Oak","mesh":0}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0,"NORMAL":1},"indices":2,"material":0}]}],
        "materials":[{"alphaMode":"MASK","pbrMetallicRoughness":{"baseColorTexture":{"index":0}}}],
        "textures":[{"source":0}],"images":[{}],"buffers":[{"byteLength":204}],
        "bufferViews":[{"buffer":0,"byteLength":96},{"buffer":0,"byteOffset":96,"byteLength":96},{"buffer":0,"byteOffset":192,"byteLength":12}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":8,"type":"VEC3"},{"bufferView":1,"componentType":5126,"count":8,"type":"VEC3"},{"bufferView":2,"componentType":5121,"count":12,"type":"SCALAR"}]}"#;
    let mut json = json.as_bytes().to_vec();
    json.resize(json.len().next_multiple_of(4), b' ');
    let long = |n: usize| (n as u32).to_le_bytes();
    let mut glb = [&b"glTF"[..], &long(2), &long(28 + json.len() + bin.len())].concat();
    glb.extend([&long(json.len())[..], b"JSON", &json].concat());
    glb.extend([&long(bin.len())[..], b"BIN\0", &bin].concat());
    Glb::read(&glb).unwrap()
}

#[test]
fn leaves_that_flicker_or_are_lit_from_behind() {
    let said = |glb: Glb| in_glb("oak.glb", &glb).concat();
    let (east, west) = ([1.0, 0.0, 0.0], [-1.0, 0.0, 0.0]);
    assert_eq!(said(card(0.02, east, west)), "");
    let flickers = said(card(0.0, east, west));
    assert!(
        flickers.contains("`Oak` has two faces in one place"),
        "{flickers}"
    );
    assert!(!flickers.contains("lit from behind"), "{flickers}");
    let white = said(card(0.02, east, east));
    assert!(
        white.contains("`Oak` has faces that are lit from behind"),
        "{white}"
    );
    assert!(!white.contains("one place"), "{white}");
    // Both sides lit alike and in one place: nobody sees which is drawn.
    let alike = said(card(0.0, east, east));
    assert!(!alike.contains("one place"), "{alike}");
}
