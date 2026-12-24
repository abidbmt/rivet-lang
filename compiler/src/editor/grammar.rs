//! The TextMate grammar the VS Code extension ships, written from the
//! lexer's own words, so its colours match the compiler's before the
//! language server answers and where it never does, such as a code block in
//! Markdown. It colours only what the lexer alone knows: words, strings,
//! numbers, comments and operators. What a name is comes from the server. `tests/lsp.rs` checks `editors/vscode/syntaxes/rivet.tmLanguage.json`
//! is what this writes; `RIVET_ACCEPT=1 cargo test` writes it again.

use crate::json::{Json, obj};
use crate::syntax::lexer::keywords;

/// The words before a declaration, which are names to the parser.
pub const MODIFIERS: &[&str] = &[
    "pub", "saved", "tag", "entity", "server", "client", "remote", "synced", "input", "asset",
    "event", "player", "value", "test",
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
                    "\\?\\?|\\?\\.|->|=>|\\.\\.\\.?|//=?|[-+*/%^=!<>]=?|[?!]".into()
                ),
            ]
        ),
    ];
    let mut out = String::new();
    pretty(&grammar, 0, &mut out);
    out.push('\n');
    out
}

/// The same colours as a Vim syntax file, for Neovim and Vim before the
/// language server answers (`editors/nvim/syntax/rivet.vim`).
pub fn vim() -> String {
    let mut control: Vec<&str> = keywords()
        .filter(|w| !matches!(*w, "true" | "false" | "nil" | "self"))
        .collect();
    control.sort();
    let mut mods = MODIFIERS.to_vec();
    mods.sort();
    let mut out = String::from(
        "\" Rivet's colours for Neovim and Vim, written by the compiler from its lexer's\n\
         \" words (compiler/src/editor/grammar.rs): `RIVET_ACCEPT=1 cargo test` writes it\n\
         \" again. The language server colours what a name is on top of these.\n\n\
         if exists('b:current_syntax')\n  finish\nendif\n\n",
    );
    for chunk in control.chunks(12) {
        out.push_str(&format!(
            "syntax keyword rivetKeyword {}\n",
            chunk.join(" ")
        ));
    }
    out.push_str("syntax keyword rivetConstant true false nil\n");
    out.push_str("syntax keyword rivetSelf self\n");
    out.push_str(&format!(
        "syntax match rivetModifier /\\v<({})>\\ze\\s+({}|fn|struct|enum|let|var|type|trait)>/\n",
        mods.join("|"),
        mods.join("|")
    ));
    out.push_str(
        "syntax match rivetAttribute /@\\h\\w*/\n\
         syntax match rivetNumber /\\v<(0x[0-9a-fA-F_]+|0b[01_]+|\\d[0-9_]*(\\.[0-9_]+)?([eE][+-]?[0-9_]+)?)>/\n\
         syntax match rivetOperator /\\v\\?\\?|\\?\\.|-\\>|\\=\\>|\\.\\.\\.?|\\/\\/\\=?|[-+*/%^=!<>]\\=?/\n\
         syntax region rivetString start=/\"/ skip=/\\\\./ end=/\"/ contains=rivetEscape,rivetInterpolation\n\
         syntax match rivetEscape /\\\\./ contained\n\
         syntax region rivetInterpolation matchgroup=rivetInterpolationDelimiter start=/{/ end=/}/ contained contains=TOP\n\
         syntax match rivetComment /--.*$/ contains=@Spell\n\n\
         highlight default link rivetKeyword Keyword\n\
         highlight default link rivetConstant Constant\n\
         highlight default link rivetSelf Identifier\n\
         highlight default link rivetModifier StorageClass\n\
         highlight default link rivetAttribute PreProc\n\
         highlight default link rivetNumber Number\n\
         highlight default link rivetOperator Operator\n\
         highlight default link rivetString String\n\
         highlight default link rivetEscape SpecialChar\n\
         highlight default link rivetInterpolationDelimiter Delimiter\n\
         highlight default link rivetComment Comment\n\n\
         let b:current_syntax = 'rivet'\n",
    );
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
