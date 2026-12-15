//! The TextMate grammar the VS Code extension ships, written from the
//! lexer's own words, so its colours match the compiler's before the
//! language server answers and where it never does, such as a code block in
//! Markdown. It colours only what the lexer alone knows: words, strings,
//! numbers, comments and operators. What a name is comes from the server. `tests/lsp.rs` checks `editors/vscode/syntaxes/rivet.tmLanguage.json`
//! is what this writes; `RIVET_ACCEPT=1 cargo test` writes it again.

use crate::json::{Json, obj};
use crate::syntax::lexer::keywords;

/// The words before a declaration, which are names to the parser.
const MODIFIERS: &[&str] = &[
    "pub", "saved", "tag", "entity", "server", "client", "remote", "synced", "input", "asset",
    "event", "player",
];

pub fn textmate() -> String {
    let mut control: Vec<&str> = keywords()
        .filter(|w| !matches!(*w, "true" | "false" | "nil" | "self"))
        .collect();
    control.sort();
    let mut mods = MODIFIERS.to_vec();
    mods.sort();
    let pattern = |name: &str, re: String| obj![("name", name), ("match", re)];
    let words = |ws: &[&str]| format!("\\b(?:{})\\b", ws.join("|"));
    let string = obj![
        ("name", "string.quoted.double.rivet"),
        ("begin", "\""),
        ("end", "\""),
        (
            "patterns",
            vec![
                pattern("constant.character.escape.rivet", "\\\\.".into()),
                obj![
                    ("name", "meta.interpolation.rivet"),
                    ("begin", "\\{"),
                    ("end", "\\}"),
                    (
                        "beginCaptures",
                        obj![(
                            "0",
                            obj![("name", "punctuation.section.interpolation.begin.rivet")]
                        )]
                    ),
                    (
                        "endCaptures",
                        obj![(
                            "0",
                            obj![("name", "punctuation.section.interpolation.end.rivet")]
                        )]
                    ),
                    ("patterns", vec![obj![("include", "$self")]]),
                ],
            ]
        ),
    ];
    let grammar = obj![
        ("$schema", "https://raw.githubusercontent.com/martinring/tmlanguage/master/tmlanguage.json"),
        ("name", "Rivet"),
        ("scopeName", "source.rivet"),
        ("fileTypes", vec![Json::from("rivet")]),
        (
            "patterns",
            vec![
                pattern("comment.line.double-dash.rivet", "--.*$".into()),
                string,
                pattern(
                    "constant.numeric.rivet",
                    "\\b(?:0x[0-9a-fA-F_]+|0b[01_]+|[0-9][0-9_]*(?:\\.[0-9_]+)?(?:[eE][+-]?[0-9_]+)?)\\b".into()
                ),
                pattern("constant.language.rivet", words(&["true", "false", "nil"])),
                pattern("variable.language.self.rivet", words(&["self"])),
                pattern("storage.modifier.rivet", format!("{}(?=\\s+(?:{}|fn|struct|enum|let|var|type|trait)\\b)", words(&mods), mods.join("|"))),
                pattern("keyword.control.rivet", words(&control)),
                pattern("meta.attribute.rivet", "@[A-Za-z_][A-Za-z0-9_]*".into()),
                pattern(
                    "keyword.operator.rivet",
                    "\\?\\?|\\?\\.|->|=>|\\.\\.|//=?|[-+*/%^=!<>]=?|[?!]".into()
                ),
            ]
        ),
    ];
    let mut out = String::new();
    pretty(&grammar, 0, &mut out);
    out.push('\n');
    out
}

/// JSON laid out two spaces a level, as editors write theirs.
fn pretty(j: &Json, indent: usize, out: &mut String) {
    let pad = |n: usize| "  ".repeat(n);
    match j {
        Json::Arr(a) if !a.is_empty() => {
            out.push_str("[\n");
            for (i, v) in a.iter().enumerate() {
                out.push_str(&pad(indent + 1));
                pretty(v, indent + 1, out);
                out.push_str(if i + 1 < a.len() { ",\n" } else { "\n" });
            }
            out.push_str(&pad(indent));
            out.push(']');
        }
        Json::Obj(kv) if !kv.is_empty() => {
            out.push_str("{\n");
            for (i, (k, v)) in kv.iter().enumerate() {
                out.push_str(&pad(indent + 1));
                Json::Str(k.clone()).write_to(out);
                out.push_str(": ");
                pretty(v, indent + 1, out);
                out.push_str(if i + 1 < kv.len() { ",\n" } else { "\n" });
            }
            out.push_str(&pad(indent));
            out.push('}');
        }
        other => other.write_to(out),
    }
}
