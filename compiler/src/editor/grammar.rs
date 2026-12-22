//! The TextMate grammar the VS Code extension ships, written from the
//! lexer's own words, so its colours match the compiler's before the
//! language server answers and where it never does, such as a code block in
//! Markdown. It colours only what the lexer alone knows: words, strings,
//! numbers, comments and operators. What a name is comes from the server. `tests/lsp.rs` checks `editors/vscode/syntaxes/anvil.tmLanguage.json`
//! is what this writes; `ANVIL_ACCEPT=1 cargo test` writes it again.

use crate::json::{Json, obj};
use crate::syntax::lexer::keywords;

/// The words before a declaration, which are names to the parser.
pub const MODIFIERS: &[&str] = &[
    "pub", "saved", "tag", "entity", "server", "client", "remote", "synced", "input", "asset",
    "event", "player", "value",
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
        ("name", "string.quoted.double.anvil"),
        ("begin", "\""),
        ("end", "\""),
        (
            "patterns",
            vec![
                pattern("constant.character.escape.anvil", "\\\\.".into()),
                obj![
                    ("name", "meta.interpolation.anvil"),
                    ("begin", "\\{"),
                    ("end", "\\}"),
                    (
                        "beginCaptures",
                        obj![(
                            "0",
                            obj![("name", "punctuation.section.interpolation.begin.anvil")]
                        )]
                    ),
                    (
                        "endCaptures",
                        obj![(
                            "0",
                            obj![("name", "punctuation.section.interpolation.end.anvil")]
                        )]
                    ),
                    ("patterns", vec![obj![("include", "$self")]]),
                ],
            ]
        ),
    ];
    let grammar = obj![
        ("$schema", "https://raw.githubusercontent.com/martinring/tmlanguage/master/tmlanguage.json"),
        ("name", "Anvil"),
        ("scopeName", "source.anvil"),
        ("fileTypes", vec![Json::from("av")]),
        (
            "patterns",
            vec![
                pattern("comment.line.double-dash.anvil", "--.*$".into()),
                string,
                pattern(
                    "constant.numeric.anvil",
                    "\\b(?:0x[0-9a-fA-F_]+|0b[01_]+|[0-9][0-9_]*(?:\\.[0-9_]+)?(?:[eE][+-]?[0-9_]+)?)\\b".into()
                ),
                pattern("constant.language.anvil", words(&["true", "false", "nil"])),
                pattern("variable.language.self.anvil", words(&["self"])),
                pattern("storage.modifier.anvil", format!("{}(?=\\s+(?:{}|fn|struct|enum|let|var|type|trait)\\b)", words(&mods), mods.join("|"))),
                pattern("keyword.control.anvil", words(&control)),
                pattern("meta.attribute.anvil", "@[A-Za-z_][A-Za-z0-9_]*".into()),
                pattern(
                    "keyword.operator.anvil",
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
/// language server answers (`editors/nvim/syntax/anvil.vim`).
pub fn vim() -> String {
    let mut control: Vec<&str> = keywords()
        .filter(|w| !matches!(*w, "true" | "false" | "nil" | "self"))
        .collect();
    control.sort();
    let mut mods = MODIFIERS.to_vec();
    mods.sort();
    let mut out = String::from(
        "\" Anvil's colours for Neovim and Vim, written by the compiler from its lexer's\n\
         \" words (compiler/src/editor/grammar.rs): `ANVIL_ACCEPT=1 cargo test` writes it\n\
         \" again. The language server colours what a name is on top of these.\n\n\
         if exists('b:current_syntax')\n  finish\nendif\n\n",
    );
    for chunk in control.chunks(12) {
        out.push_str(&format!(
            "syntax keyword anvilKeyword {}\n",
            chunk.join(" ")
        ));
    }
    out.push_str("syntax keyword anvilConstant true false nil\n");
    out.push_str("syntax keyword anvilSelf self\n");
    out.push_str(&format!(
        "syntax match anvilModifier /\\v<({})>\\ze\\s+({}|fn|struct|enum|let|var|type|trait)>/\n",
        mods.join("|"),
        mods.join("|")
    ));
    out.push_str(
        "syntax match anvilAttribute /@\\h\\w*/\n\
         syntax match anvilNumber /\\v<(0x[0-9a-fA-F_]+|0b[01_]+|\\d[0-9_]*(\\.[0-9_]+)?([eE][+-]?[0-9_]+)?)>/\n\
         syntax match anvilOperator /\\v\\?\\?|\\?\\.|-\\>|\\=\\>|\\.\\.\\.?|\\/\\/\\=?|[-+*/%^=!<>]\\=?/\n\
         syntax region anvilString start=/\"/ skip=/\\\\./ end=/\"/ contains=anvilEscape,anvilInterpolation\n\
         syntax match anvilEscape /\\\\./ contained\n\
         syntax region anvilInterpolation matchgroup=anvilInterpolationDelimiter start=/{/ end=/}/ contained contains=TOP\n\
         syntax match anvilComment /--.*$/ contains=@Spell\n\n\
         highlight default link anvilKeyword Keyword\n\
         highlight default link anvilConstant Constant\n\
         highlight default link anvilSelf Identifier\n\
         highlight default link anvilModifier StorageClass\n\
         highlight default link anvilAttribute PreProc\n\
         highlight default link anvilNumber Number\n\
         highlight default link anvilOperator Operator\n\
         highlight default link anvilString String\n\
         highlight default link anvilEscape SpecialChar\n\
         highlight default link anvilInterpolationDelimiter Delimiter\n\
         highlight default link anvilComment Comment\n\n\
         let b:current_syntax = 'anvil'\n",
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
