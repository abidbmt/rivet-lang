//! `text`: a game's lines for players, once per language.
//!
//! ```text
//! pub text Say in English {
//!     Rare(who: string, odds: int) => "<b>{who}</b> hatched a Phoenix, 1 in {grouped(odds)}"
//! }
//!
//! text Say in Spanish {
//!     Rare(who, odds) => "<b>{who}</b> incubó un Fénix, 1 de cada {grouped(odds)}"
//! }
//! ```
//!
//! The block that writes each value's type declares the lines: before
//! checking it gains an enum of them, as if the game had written it, with a
//! method that shows a line in a language, falling back to the declaring
//! block's own:
//!
//! ```text
//! pub enum Say {
//!     Rare(who: string, odds: int)
//!
//!     fn text(self, language: Language) -> Rich {
//!         match language {
//!             Spanish => self.text_in_Spanish()
//!             _ => self.text_in_English()
//!         }
//!     }
//! }
//! ```
//!
//! Each block becomes that method for its language, `fn text_in_Spanish(self)
//! -> Rich { match self { Rare(who, odds) => ... } }`, which the checker reads
//! in the block's own file, so a line reads that file's names. Here the
//! blocks are checked against each other: every line in every language, each
//! with the values its declaration names and every one of them shown; in a
//! block, `rivet.text`'s functions speak its language (`language: .Spanish`
//! is given them), and `match plural(n)` names exactly the forms its language
//! has (CLDR 48, `text/cldr.rs`). The checker does the rest: types, rich
//! text, and a line shown where a `Rich` is wanted.
//!
//! One set of lines is Rivet's own to declare, `SentAway` (`text/away.rs`).

pub mod away;
pub mod cldr;

use std::collections::{HashMap, HashSet};

use crate::diag::Diagnostic;
use crate::source::{Part, Span};
use crate::syntax::tree::{
    Arg, Arm, Block, CaseField, CaseMember, ClosureBody, Cond, DeclKind, Else, ExprId, ExprKind,
    FnDecl, Method, Name, Param, PatKind, Piece, StmtId, StmtKind, TextLine, Tree, TypeKind,
    UseKind,
};

/// The type of the language a declared lines' `text` method takes: Rivet's
/// framework's `Language`, which the checker finds by this name whatever
/// the file has in scope.
pub const LANGUAGE_TYPE: &str = "rivet·Language";

/// The method that shows a line in a language.
pub const SHOW: &str = "text";

/// The method of the lines in one language.
pub fn method_name(language: &str) -> String {
    format!("text_in_{language}")
}

/// `rivet.text`'s functions that take `language:`, and so speak a block's.
const SPEAKERS: &[&str] = &["grouped", "short", "count", "ordinal", "listed", "plural"];

/// A declared line: its name, and each value with its type's id in the tree.
type Declared = (Name, Vec<(Name, Option<u32>)>);

pub fn language(name: &str) -> Option<&'static cldr::Lang> {
    cldr::LANGUAGES.iter().find(|l| l.name == name)
}

fn languages_list() -> String {
    let names: Vec<&str> = cldr::LANGUAGES.iter().map(|l| l.name).collect();
    names.join(", ")
}

fn unknown_language(l: &Name) -> Diagnostic {
    let d = Diagnostic::new(l.span, format!("Rivet has no language `{}`", l.text));
    match crate::check::nearest_name(&l.text, cldr::LANGUAGES.iter().map(|x| x.name)) {
        Some(c) => d.help(format!("did you mean `{c}`?")),
        None => d.help(format!("the languages are Roblox's: {}", languages_list())),
    }
}

/// One `text` block, as the tree has it.
struct Found {
    /// Its index in `tree.top`.
    at: usize,
    id: StmtId,
    name: Name,
    language: Name,
    lines: Vec<TextLine>,
    public: Option<Span>,
    span: Span,
    /// Whether any of its values has a type: the block that declares.
    typed: bool,
}

/// The tree with each `text` block's enum and methods, or `None` when it has
/// none; what the game says itself to a player sent away over a save; and
/// what is wrong with the blocks.
pub fn add(tree: &Tree, parts: &[Part]) -> (Option<Tree>, Vec<away::Said>, Vec<Diagnostic>) {
    let mut found: Vec<Found> = Vec::new();
    let mut away: Vec<Found> = Vec::new();
    let mut diags = Vec::new();
    for (at, &id) in tree.top.iter().enumerate() {
        let stmt = tree.stmt(id);
        let StmtKind::Decl { attrs, mods, decl } = &stmt.kind else {
            continue;
        };
        let DeclKind::Text {
            name,
            language,
            lines,
            ..
        } = decl
        else {
            continue;
        };
        if let Some(a) = attrs.first() {
            diags.push(Diagnostic::new(
                a.span,
                "a `text` block of a game's lines takes no attributes",
            ));
        }
        let mut public = None;
        let mut text = false;
        for m in mods {
            match m.text.as_str() {
                "pub" if public.is_none() && !text => public = Some(m.span),
                "text" if !text => text = true,
                _ => diags.push(
                    Diagnostic::new(
                        m.span,
                        format!("`{}` doesn't go before a `text` block of a game's lines", m.text),
                    )
                    .help(format!("write `text {} in {} {{ ... }}`, with `pub` first where the lines are declared", name.text, language.text)),
                ),
            }
        }
        if !text {
            diags.push(
                Diagnostic::new(
                    name.span,
                    format!(
                        "`{} in {}` is a game's lines when `text` comes first",
                        name.text, language.text
                    ),
                )
                .help(format!(
                    "write `text {} in {} {{ ... }}`",
                    name.text, language.text
                )),
            );
            continue;
        }
        let typed = lines
            .iter()
            .flat_map(|l| l.values.iter().flatten())
            .any(|(_, ty)| ty.is_some());
        // Rivet declares these, and shows them itself.
        let blocks = if name.text == away::NAME {
            &mut away
        } else {
            &mut found
        };
        blocks.push(Found {
            at,
            id,
            name: name.clone(),
            language: language.clone(),
            lines: lines.clone(),
            public,
            span: stmt.span,
            typed,
        });
    }
    let said = away::read(tree, &away, &mut diags);
    if found.is_empty() {
        return (None, said, diags);
    }

    // The blocks of each set of lines, in the order the game runs them.
    let mut order: Vec<String> = Vec::new();
    let mut by_name: HashMap<String, Vec<usize>> = HashMap::new();
    for (i, f) in found.iter().enumerate() {
        if !by_name.contains_key(&f.name.text) {
            order.push(f.name.text.clone());
        }
        by_name.entry(f.name.text.clone()).or_default().push(i);
    }

    let mut t = tree.clone();
    // What goes before each block's statement: the declaring one's enum.
    let mut before: HashMap<usize, StmtId> = HashMap::new();
    for name in &order {
        let blocks = &by_name[name];
        // The declaring block: the one with types, else the `pub` one, else
        // the first.
        let typed: Vec<usize> = blocks.iter().copied().filter(|&i| found[i].typed).collect();
        let source = match typed.as_slice() {
            [one] => *one,
            [first, rest @ ..] => {
                for &r in rest {
                    diags.push(
                        Diagnostic::new(
                            found[r].language.span,
                            format!(
                                "the lines `{name}` are declared in {}: the {} lines name each value without its type",
                                found[*first].language.text, found[r].language.text
                            ),
                        )
                        .help("write a value's type only where the lines are declared, `Rare(who: string)`; in another language, `Rare(who)`"),
                    );
                }
                *first
            }
            [] => blocks
                .iter()
                .copied()
                .find(|&i| found[i].public.is_some())
                .unwrap_or(blocks[0]),
        };
        for &b in blocks {
            if b != source
                && let Some(p) = found[b].public
            {
                diags.push(
                    Diagnostic::new(
                        p,
                        format!(
                            "`pub` goes where the lines `{name}` are declared, in {}",
                            found[source].language.text
                        ),
                    )
                    .help("a block in another language only adds its lines to them"),
                );
            }
        }

        // The languages: each one Rivet knows, once.
        let mut langs: Vec<(usize, &'static cldr::Lang)> = Vec::new();
        let mut seen: HashMap<&str, Span> = HashMap::new();
        for &b in blocks {
            let l = &found[b].language;
            let Some(lang) = language(&l.text) else {
                diags.push(unknown_language(l));
                continue;
            };
            if let Some(&first) = seen.get(lang.name) {
                let _ = first;
                diags.push(
                    Diagnostic::new(
                        l.span,
                        format!("the lines `{name}` are in {} twice", lang.name),
                    )
                    .help("write each language's lines in one block"),
                );
                continue;
            }
            seen.insert(lang.name, l.span);
            langs.push((b, lang));
        }

        // The declared lines, and each one's values.
        let src = &found[source];
        let mut declared: Vec<Declared> = Vec::new();
        let mut line_names: HashSet<&str> = HashSet::new();
        for line in &src.lines {
            if !line_names.insert(&line.name.text) {
                diags.push(
                    Diagnostic::new(
                        line.name.span,
                        format!(
                            "the line `{}` is written twice in {}",
                            line.name.text, src.language.text
                        ),
                    )
                    .help("name each line once"),
                );
                continue;
            }
            if !line.name.text.starts_with(|c: char| c.is_ascii_uppercase()) {
                diags.push(Diagnostic::new(
                    line.name.span,
                    format!(
                        "a line's name starts with a capital, as a case's does: `{}`",
                        capitalised(&line.name.text)
                    ),
                ));
            }
            let values = line.values.clone().unwrap_or_default();
            if src.typed {
                for (v, ty) in &values {
                    if ty.is_none() {
                        diags.push(
                            Diagnostic::new(
                                v.span,
                                format!("the value `{}` of a declared line needs its type", v.text),
                            )
                            .help(format!("write `{}: string` or the type it is", v.text)),
                        );
                    }
                }
            } else if let Some((v, _)) = values.first() {
                diags.push(
                    Diagnostic::new(
                        v.span,
                        format!("the value `{}` of a declared line needs its type", v.text),
                    )
                    .help(format!(
                        "the lines `{name}` are declared in {}: write each value's type there, `{}: string`",
                        src.language.text, v.text
                    )),
                );
            }
            let mut names: HashSet<&str> = HashSet::new();
            for (v, _) in &values {
                if !names.insert(&v.text) {
                    diags.push(Diagnostic::new(
                        v.span,
                        format!(
                            "the value `{}` is named twice in `{}`",
                            v.text, line.name.text
                        ),
                    ));
                }
            }
            declared.push((line.name.clone(), values));
        }

        // The enum, before the declaring block.
        let span = src.span;
        let mut members: Vec<CaseMember> = declared
            .iter()
            .map(|(n, values)| CaseMember::Case {
                name: n.clone(),
                fields: if values.is_empty() {
                    None
                } else {
                    Some(
                        values
                            .iter()
                            .map(|(v, ty)| CaseField {
                                name: Some(v.clone()),
                                ty: ty.unwrap_or_else(|| {
                                    t.add_type(
                                        TypeKind::Path(vec![name_at("any", v.span)], Vec::new()),
                                        v.span,
                                    )
                                }),
                            })
                            .collect(),
                    )
                },
                goes: None,
            })
            .collect();
        members.push(CaseMember::Method(show_method(
            &mut t,
            name,
            &langs,
            found[source].language.text.as_str(),
            src.name.span,
        )));
        let mut mods = Vec::new();
        if let Some(p) = src.public {
            mods.push(name_at("pub", p));
        }
        let enum_stmt = t.add_stmt(
            StmtKind::Decl {
                attrs: Vec::new(),
                mods,
                decl: DeclKind::Enum {
                    name: src.name.clone(),
                    generics: Vec::new(),
                    supers: Vec::new(),
                    members,
                },
            },
            span,
        );
        before.insert(src.at, enum_stmt);

        // Each block: its lines against the declared ones, and its method.
        for &(b, lang) in &langs {
            let block = &found[b];
            let speakers = speakers_in(tree, parts, block.span);
            let mut arms = Vec::new();
            let mut written: HashSet<&str> = HashSet::new();
            for line in &block.lines {
                let Some((_, values)) = declared.iter().find(|(n, _)| n.text == line.name.text)
                else {
                    if b != source {
                        let close = crate::check::nearest_name(
                            &line.name.text,
                            declared.iter().map(|(n, _)| n.text.as_str()),
                        );
                        let d = Diagnostic::new(
                            line.name.span,
                            format!(
                                "the lines `{name}` have no line `{}`: they are declared in {}",
                                line.name.text, src.language.text
                            ),
                        );
                        diags.push(match close {
                            Some(c) => d.help(format!("did you mean `{c}`?")),
                            None => d.help(format!(
                                "declare it with its values' types in {}'s block first",
                                src.language.text
                            )),
                        });
                    }
                    continue;
                };
                if !written.insert(&line.name.text) {
                    if b != source {
                        diags.push(
                            Diagnostic::new(
                                line.name.span,
                                format!(
                                    "the line `{}` is written twice in {}",
                                    line.name.text, block.language.text
                                ),
                            )
                            .help("name each line once"),
                        );
                    }
                    continue;
                }
                let given = line.values.clone().unwrap_or_default();
                if b != source {
                    for (v, ty) in &given {
                        if let Some(ty) = ty {
                            let _ = ty;
                            diags.push(
                                Diagnostic::new(
                                    v.span,
                                    format!(
                                        "the type of `{}` is written where the lines are declared, in {}",
                                        v.text, src.language.text
                                    ),
                                )
                                .help(format!("write the value's name alone: `{}`", v.text)),
                            );
                        }
                    }
                }
                // Each declared value, by name, in the declared order.
                let mut ok = true;
                for (v, _) in &given {
                    if !values.iter().any(|(d, _)| d.text == v.text) {
                        ok = false;
                        let close = crate::check::nearest_name(
                            &v.text,
                            values.iter().map(|(d, _)| d.text.as_str()),
                        );
                        let d = Diagnostic::new(
                            v.span,
                            format!("the line `{}` has no value `{}`", line.name.text, v.text),
                        );
                        diags.push(match close {
                            Some(c) => d.help(format!("did you mean `{c}`?")),
                            None => d.help(format!(
                                "its values are {}",
                                and_list(values.iter().map(|(d, _)| format!("`{}`", d.text)))
                            )),
                        });
                    }
                }
                let missing: Vec<String> = values
                    .iter()
                    .filter(|(d, _)| !given.iter().any(|(v, _)| v.text == d.text))
                    .map(|(d, _)| format!("`{}`", d.text))
                    .collect();
                if !missing.is_empty() {
                    ok = false;
                    let all: Vec<&str> = values.iter().map(|(d, _)| d.text.as_str()).collect();
                    diags.push(
                        Diagnostic::new(
                            line.name.span,
                            format!(
                                "the {} line `{}` leaves out {}",
                                block.language.text,
                                line.name.text,
                                and_list(missing.into_iter())
                            ),
                        )
                        .help(format!(
                            "every language shows every value: `{}({}) => ...`",
                            line.name.text,
                            all.join(", ")
                        )),
                    );
                }
                // Every value shown.
                let mut names = HashSet::new();
                names_in_stmt(&t, line.body, &mut names);
                if ok {
                    for (v, _) in &given {
                        if !names.contains(v.text.as_str()) {
                            diags.push(
                                Diagnostic::new(
                                    v.span,
                                    format!(
                                        "the {} line `{}` never shows `{}`",
                                        block.language.text, line.name.text, v.text
                                    ),
                                )
                                .help(format!("put it in the text, `{{{}}}`", v.text)),
                            );
                        }
                    }
                }
                // A line whose values are wrong says nothing more: its body
                // reads names its arm can't give.
                let body = if ok {
                    speak(
                        &mut t,
                        line.body,
                        lang,
                        &speakers,
                        &block.language,
                        &mut diags,
                    );
                    line.body
                } else {
                    let empty = t.add(ExprKind::String(String::new()), line.name.span);
                    t.add_stmt(StmtKind::Expr(empty), line.name.span)
                };
                let pats = values
                    .iter()
                    .map(|(d, _)| {
                        let at = given
                            .iter()
                            .find(|(v, _)| v.text == d.text)
                            .map_or(line.name.span, |(v, _)| v.span);
                        let kind = if given.iter().any(|(v, _)| v.text == d.text) {
                            PatKind::Name(d.text.clone())
                        } else {
                            PatKind::Name("_".into())
                        };
                        t.add_pat(kind, at)
                    })
                    .collect::<Vec<_>>();
                let pat = t.add_pat(
                    PatKind::Case {
                        path: vec![line.name.clone()],
                        args: if values.is_empty() { None } else { Some(pats) },
                    },
                    line.name.span,
                );
                arms.push(Arm {
                    pats: vec![pat],
                    guard: None,
                    body,
                });
            }
            if b != source {
                let left_out: Vec<&Name> = declared
                    .iter()
                    .map(|(n, _)| n)
                    .filter(|n| !written.contains(n.text.as_str()))
                    .collect();
                // A line named in lower case is told once, where declared.
                let missing: Vec<String> = left_out
                    .iter()
                    .filter(|n| n.text.starts_with(|c: char| c.is_ascii_uppercase()))
                    .map(|n| format!("`{}`", n.text))
                    .collect();
                let n = missing.len();
                if n > 0 {
                    diags.push(
                        Diagnostic::new(
                            block.language.span,
                            format!(
                                "the {} lines `{name}` have no {} for {}",
                                block.language.text,
                                if n == 1 { "line" } else { "lines" },
                                and_list(missing.into_iter())
                            ),
                        )
                        .help("every language writes every line its declaration has"),
                    );
                }
                if !left_out.is_empty() {
                    // The rest, said once above, not again by the checker.
                    let any = t.add_pat(PatKind::Name("_".into()), block.language.span);
                    let empty = t.add(ExprKind::String(String::new()), block.language.span);
                    let body = t.add_stmt(StmtKind::Expr(empty), block.language.span);
                    arms.push(Arm {
                        pats: vec![any],
                        guard: None,
                        body,
                    });
                }
            }
            let made = in_language(&mut t, lang.name, arms, &block.language, block.span);
            if let StmtKind::Decl {
                decl: DeclKind::Text { made: m, .. },
                ..
            } = &mut t.stmts[block.id as usize].kind
            {
                *m = Some(Box::new(made));
            }
        }
    }
    let mut top = Vec::with_capacity(t.top.len() + before.len());
    for (i, &id) in tree.top.iter().enumerate() {
        if let Some(&e) = before.get(&i) {
            top.push(e);
        }
        top.push(id);
    }
    t.top = top;
    (Some(t), said, diags)
}

fn name_at(text: &str, span: Span) -> Name {
    Name {
        text: text.to_string(),
        span,
    }
}

fn capitalised(s: &str) -> String {
    let mut c = s.chars();
    match c.next() {
        Some(f) => f.to_uppercase().collect::<String>() + c.as_str(),
        None => String::new(),
    }
}

fn and_list(items: impl Iterator<Item = String>) -> String {
    let items: Vec<String> = items.collect();
    match items.as_slice() {
        [] => String::new(),
        [one] => one.clone(),
        [rest @ .., last] => format!("{} and {last}", rest.join(", ")),
    }
}

fn rich(t: &mut Tree, span: Span) -> u32 {
    t.add_type(
        TypeKind::Path(vec![name_at("Rich", span)], Vec::new()),
        span,
    )
}

fn self_param(span: Span) -> Param {
    Param {
        name: name_at("self", span),
        is_self: true,
        ty: None,
        default: None,
        many: false,
    }
}

/// `fn text(self, language: Language) -> Rich`, a `match` on the language
/// that calls each language's method, the declaring one's for any other.
fn show_method(
    t: &mut Tree,
    _name: &str,
    langs: &[(usize, &'static cldr::Lang)],
    source: &str,
    span: Span,
) -> Method {
    let call = |t: &mut Tree, lang: &str| {
        let me = t.add(ExprKind::SelfValue, span);
        let f = t.add(ExprKind::Field(me, name_at(&method_name(lang), span)), span);
        let c = t.add(ExprKind::Call(f, Vec::new()), span);
        t.add_stmt(StmtKind::Expr(c), span)
    };
    let lang = t.add(ExprKind::Name("language".into()), span);
    let mut arms = Vec::new();
    for &(_, l) in langs {
        if l.name == source {
            continue;
        }
        let pat = t.add_pat(
            PatKind::Case {
                path: vec![name_at(l.name, span)],
                args: None,
            },
            span,
        );
        let body = call(t, l.name);
        arms.push(Arm {
            pats: vec![pat],
            guard: None,
            body,
        });
    }
    let body = if arms.is_empty() {
        // One language: the line in it, whatever the language asked.
        let lang_stmt = t.add_stmt(StmtKind::Expr(lang), span);
        let _ = lang_stmt;
        call(t, source)
    } else {
        let any = t.add_pat(PatKind::Name("_".into()), span);
        let body = call(t, source);
        arms.push(Arm {
            pats: vec![any],
            guard: None,
            body,
        });
        let m = t.add(
            ExprKind::Match {
                scrutinee: lang,
                arms,
            },
            span,
        );
        t.add_stmt(StmtKind::Expr(m), span)
    };
    let lang_ty = t.add_type(
        TypeKind::Path(vec![name_at(LANGUAGE_TYPE, span)], Vec::new()),
        span,
    );
    let ret = rich(t, span);
    Method {
        attrs: Vec::new(),
        mods: Vec::new(),
        f: FnDecl {
            name: name_at(SHOW, span),
            generics: Vec::new(),
            params: vec![
                self_param(span),
                Param {
                    name: name_at(
                        if langs.len() > 1 {
                            "language"
                        } else {
                            "_language"
                        },
                        span,
                    ),
                    is_self: false,
                    ty: Some(lang_ty),
                    default: None,
                    many: false,
                },
            ],
            ret: Some(ret),
            until: None,
            body: Some(Block {
                stmts: vec![body],
                span,
            }),
        },
    }
}

/// `fn text_in_Spanish(self) -> Rich { match self { ...arms } }`, named at
/// the block's language, so the checker finds it by that span.
fn in_language(t: &mut Tree, lang: &str, arms: Vec<Arm>, at: &Name, span: Span) -> Method {
    let me = t.add(ExprKind::SelfValue, at.span);
    let m = t.add(
        ExprKind::Match {
            scrutinee: me,
            arms,
        },
        span,
    );
    let body = t.add_stmt(StmtKind::Expr(m), span);
    let ret = rich(t, at.span);
    Method {
        attrs: Vec::new(),
        mods: Vec::new(),
        f: FnDecl {
            name: name_at(&method_name(lang), at.span),
            generics: Vec::new(),
            params: vec![self_param(at.span)],
            ret: Some(ret),
            until: None,
            body: Some(Block {
                stmts: vec![body],
                span,
            }),
        },
    }
}

/// The names `rivet.text` gives the file a block is in that take
/// `language:`, each by what the file calls it.
fn speakers_in(tree: &Tree, parts: &[Part], at: Span) -> HashMap<String, String> {
    let file = module_of(parts, at);
    let mut out = HashMap::new();
    for &id in &tree.top {
        let stmt = tree.stmt(id);
        if module_of(parts, stmt.span) != file {
            continue;
        }
        if let StmtKind::Decl {
            decl:
                DeclKind::Use {
                    path,
                    kind: UseKind::Names(names),
                },
            ..
        } = &stmt.kind
            && path.len() == 2
            && path[0].text == crate::framework::NAME
            && path[1].text == "text"
        {
            for n in names {
                if SPEAKERS.contains(&n.name.text.as_str()) {
                    out.insert(n.here().text.clone(), n.name.text.clone());
                }
            }
        }
    }
    out
}

fn module_of(parts: &[Part], span: Span) -> usize {
    if parts.len() <= 1 {
        return 0;
    }
    match parts.binary_search_by_key(&span.start, |p| p.start) {
        Ok(i) => i,
        Err(i) => i.saturating_sub(1),
    }
}

/// In a block of `lang`: `rivet.text`'s calls given `language:`, and each
/// `match plural(n)` held to the forms the language has.
fn speak(
    t: &mut Tree,
    body: StmtId,
    lang: &cldr::Lang,
    speakers: &HashMap<String, String>,
    at: &Name,
    diags: &mut Vec<Diagnostic>,
) {
    let mut exprs = Vec::new();
    exprs_in_stmt(t, body, &mut exprs);
    for e in exprs {
        match t.expr(e).kind.clone() {
            ExprKind::Call(f, args) => {
                let ExprKind::Name(callee) = &t.expr(f).kind else {
                    continue;
                };
                let Some(callee) = speakers.get(callee) else {
                    continue;
                };
                let span = t.expr(e).span;
                if callee == "count" && lang.name != "English" {
                    let forms: Vec<&str> = lang.plurals.to_vec();
                    let simple = forms.contains(&"One")
                        && forms.iter().all(|f| matches!(*f, "One" | "Many" | "Other"));
                    if !simple {
                        diags.push(
                            Diagnostic::new(
                                span,
                                format!(
                                    "{} counts with {}, so `count` can't pick the word",
                                    lang.name,
                                    and_list(forms.iter().map(|f| format!("`{f}`")))
                                ),
                            )
                            .help("write each form: `match plural(n) { ... }`"),
                        );
                    } else if args.iter().filter(|a| a.name.is_none()).count() < 3 {
                        diags.push(
                            Diagnostic::new(
                                span,
                                format!("{}'s plurals aren't the word with `s` added, so `count` takes both words", lang.name),
                            )
                            .help("give the word for many too: `count(n, \"huevo\", \"huevos\")`"),
                        );
                    }
                }
                if callee == "ordinal" && !lang.ordinal {
                    diags.push(
                        Diagnostic::new(
                            span,
                            format!(
                                "CLDR gives {} no short ordinal, so `ordinal` can't write one",
                                lang.name
                            ),
                        )
                        .help("write the place as the language does, as in `{n}.`"),
                    );
                }
                if lang.name == "English"
                    || args
                        .iter()
                        .any(|a| a.name.as_ref().is_some_and(|n| n.text == "language"))
                {
                    continue;
                }
                let case = t.add(ExprKind::Case(name_at(lang.name, at.span)), at.span);
                let mut args = args.clone();
                args.push(Arg {
                    name: Some(name_at("language", at.span)),
                    value: case,
                    spread: false,
                });
                t.exprs[e as usize].kind = ExprKind::Call(f, args);
            }
            ExprKind::Match { scrutinee, arms } => {
                let is_plural = matches!(&t.expr(scrutinee).kind, ExprKind::Call(f, _)
                    if matches!(&t.expr(*f).kind, ExprKind::Name(n) if speakers.get(n).is_some_and(|s| s == "plural")));
                if !is_plural {
                    continue;
                }
                plural_arms(t, e, scrutinee, arms, lang, diags);
            }
            _ => {}
        }
    }
}

/// A `match plural(n)` in a block: its arms are the language's forms, each
/// once; the last becomes `_`, so the checker, which sees every form of
/// `Plural`, finds it covered.
fn plural_arms(
    t: &mut Tree,
    e: ExprId,
    scrutinee: ExprId,
    mut arms: Vec<Arm>,
    lang: &cldr::Lang,
    diags: &mut Vec<Diagnostic>,
) {
    let span = t.expr(scrutinee).span;
    let mut named: Vec<&'static str> = Vec::new();
    let mut ok = true;
    for arm in &arms {
        if arm.guard.is_some() {
            continue;
        }
        for &p in &arm.pats {
            let form = match &t.pat(p).kind {
                PatKind::Name(n) if n == "_" => {
                    diags.push(
                        Diagnostic::new(
                            t.pat(p).span,
                            format!("in a {} line, `match plural(n)` names each form", lang.name),
                        )
                        .help(format!(
                            "{} has {}",
                            lang.name,
                            and_list(lang.plurals.iter().map(|f| format!("`{f}`")))
                        )),
                    );
                    ok = false;
                    continue;
                }
                PatKind::Name(n) => n.clone(),
                PatKind::Case { path, args: None } if path.len() == 1 => path[0].text.clone(),
                _ => continue,
            };
            match lang.plurals.iter().find(|f| **f == form) {
                Some(f) => {
                    if named.contains(f) {
                        continue;
                    }
                    named.push(f);
                }
                None if ["Zero", "One", "Two", "Few", "Many", "Other"].contains(&form.as_str()) => {
                    ok = false;
                    diags.push(
                        Diagnostic::new(
                            t.pat(p).span,
                            format!("no whole count is `{form}` in {}", lang.name),
                        )
                        .help(format!(
                            "{} has {}",
                            lang.name,
                            and_list(lang.plurals.iter().map(|f| format!("`{f}`")))
                        )),
                    );
                }
                None => {}
            }
        }
    }
    let missing: Vec<String> = lang
        .plurals
        .iter()
        .filter(|f| !named.contains(f))
        .map(|f| format!("`{f}`"))
        .collect();
    if !missing.is_empty() {
        ok = false;
        diags.push(
            Diagnostic::new(
                span,
                format!(
                    "a count in {} can be {} too, and this `match plural(n)` has no arm for it",
                    lang.name,
                    and_list(missing.into_iter())
                ),
            )
            .help(format!(
                "{} has {}",
                lang.name,
                and_list(lang.plurals.iter().map(|f| format!("`{f}`")))
            )),
        );
    }
    let _ = ok;
    // The last arm without a guard stands for the forms the language never
    // gives a whole count too, so the checker, which sees every form of
    // `Plural`, says nothing more.
    let named: Vec<String> = arms
        .iter()
        .flat_map(|a| a.pats.iter())
        .filter_map(|&p| match &t.pat(p).kind {
            PatKind::Name(n) => Some(n.clone()),
            PatKind::Case { path, .. } => path.last().map(|n| n.text.clone()),
            _ => None,
        })
        .collect();
    if let Some(last) = arms.iter_mut().rev().find(|a| a.guard.is_none()) {
        let at = t.pat(last.pats[0]).span;
        for form in ["Zero", "One", "Two", "Few", "Many", "Other"] {
            if !named.iter().any(|n| n == form) {
                let pat = t.add_pat(
                    PatKind::Case {
                        path: vec![name_at(form, at)],
                        args: None,
                    },
                    at,
                );
                last.pats.push(pat);
            }
        }
    }
    t.exprs[e as usize].kind = ExprKind::Match { scrutinee, arms };
}

/// Every name read in a statement.
fn names_in_stmt<'a>(t: &'a Tree, s: StmtId, out: &mut HashSet<&'a str>) {
    let mut exprs = Vec::new();
    exprs_in_stmt(t, s, &mut exprs);
    for e in exprs {
        if let ExprKind::Name(n) = &t.expr(e).kind {
            out.insert(n.as_str());
        }
    }
}

/// Every expression in a statement, outermost first.
fn exprs_in_stmt(t: &Tree, s: StmtId, out: &mut Vec<ExprId>) {
    match &t.stmt(s).kind {
        StmtKind::Expr(e) => exprs_in(t, *e, out),
        StmtKind::Block(b) => exprs_in_block(t, b, out),
        StmtKind::Assign(_, a, b) => {
            exprs_in(t, *a, out);
            exprs_in(t, *b, out);
        }
        StmtKind::Passed {
            callee,
            until,
            params,
            block,
        } => {
            exprs_in(t, *callee, out);
            if let Some(u) = until {
                exprs_in(t, u.owner, out);
            }
            for p in params.iter().flatten() {
                if let Some(d) = p.default {
                    exprs_in(t, d, out);
                }
            }
            exprs_in_block(t, block, out);
        }
        StmtKind::Lasts(e, u) => {
            exprs_in(t, *e, out);
            exprs_in(t, u.owner, out);
        }
        StmtKind::On {
            signal,
            until,
            block,
            ..
        } => {
            exprs_in(t, *signal, out);
            if let Some(u) = until {
                exprs_in(t, u.owner, out);
            }
            exprs_in_block(t, block, out);
        }
        StmtKind::While(c, b) => {
            exprs_in_cond(t, c, out);
            exprs_in_block(t, b, out);
        }
        StmtKind::For(_, e, b) => {
            exprs_in(t, *e, out);
            exprs_in_block(t, b, out);
        }
        StmtKind::Loop(b) => exprs_in_block(t, b, out),
        StmtKind::Label(_, s) => exprs_in_stmt(t, *s, out),
        StmtKind::Decl { decl, .. } => match decl {
            DeclKind::Let {
                value, children, ..
            } => {
                exprs_in(t, *value, out);
                if let Some(b) = children {
                    exprs_in_block(t, b, out);
                }
            }
            DeclKind::Var { value: Some(v), .. } => exprs_in(t, *v, out),
            DeclKind::Fn(f) => {
                if let Some(b) = &f.body {
                    exprs_in_block(t, b, out);
                }
            }
            _ => {}
        },
    }
}

fn exprs_in_block(t: &Tree, b: &Block, out: &mut Vec<ExprId>) {
    for &s in &b.stmts {
        exprs_in_stmt(t, s, out);
    }
}

fn exprs_in_cond(t: &Tree, c: &Cond, out: &mut Vec<ExprId>) {
    match c {
        Cond::Expr(e) | Cond::Let(_, e) => exprs_in(t, *e, out),
    }
}

fn exprs_in(t: &Tree, e: ExprId, out: &mut Vec<ExprId>) {
    out.push(e);
    match &t.expr(e).kind {
        ExprKind::Number(..)
        | ExprKind::String(_)
        | ExprKind::Bool(_)
        | ExprKind::Nil
        | ExprKind::Name(_)
        | ExprKind::SelfValue
        | ExprKind::Unit
        | ExprKind::Case(_)
        | ExprKind::Break(_)
        | ExprKind::Continue(_) => {}
        ExprKind::Interp(pieces) => {
            for p in pieces {
                if let Piece::Expr(x) = p {
                    exprs_in(t, *x, out);
                }
            }
        }
        ExprKind::Tuple(xs) | ExprKind::List(xs) => {
            for &x in xs {
                exprs_in(t, x, out);
            }
        }
        ExprKind::Map(kvs) => {
            for &(k, v) in kvs {
                exprs_in(t, k, out);
                exprs_in(t, v, out);
            }
        }
        ExprKind::If { cond, then, els } => {
            exprs_in_cond(t, cond, out);
            exprs_in_block(t, then, out);
            match els {
                Some(Else::Block(b)) => exprs_in_block(t, b, out),
                Some(Else::If(x)) => exprs_in(t, *x, out),
                None => {}
            }
        }
        ExprKind::Match { scrutinee, arms } => {
            exprs_in(t, *scrutinee, out);
            for a in arms {
                if let Some(g) = a.guard {
                    exprs_in(t, g, out);
                }
                exprs_in_stmt(t, a.body, out);
            }
        }
        ExprKind::Closure { params, body, .. } => {
            for p in params {
                if let Some(d) = p.default {
                    exprs_in(t, d, out);
                }
            }
            match body {
                ClosureBody::Expr(x) => exprs_in(t, *x, out),
                ClosureBody::Block(b) => exprs_in_block(t, b, out),
            }
        }
        ExprKind::Return(x) => {
            if let Some(x) = x {
                exprs_in(t, *x, out);
            }
        }
        ExprKind::Binary(_, a, b) => {
            exprs_in(t, *a, out);
            exprs_in(t, *b, out);
        }
        ExprKind::Prefix(_, x)
        | ExprKind::Is(x, _, _)
        | ExprKind::IsCase(x, _, _)
        | ExprKind::As(x, _)
        | ExprKind::AsOpt(x, _)
        | ExprKind::Field(x, _)
        | ExprKind::OptField(x, _)
        | ExprKind::Unwrap(x) => exprs_in(t, *x, out),
        ExprKind::Call(f, args) => {
            exprs_in(t, *f, out);
            for a in args {
                exprs_in(t, a.value, out);
            }
        }
        ExprKind::Index(x, ix) => {
            exprs_in(t, *x, out);
            for &i in ix {
                exprs_in(t, i, out);
            }
        }
    }
}
