//! `@leaderboard`: a field or method of a player's struct, shown on Roblox's
//! leaderboard. Before checking, each `saved struct` or `player struct` that
//! has one gains a handler right after it, as if the game had written it:
//!
//! ```text
//! on Hero.added |rivet_player, rivet_it| {
//!     let rivet_board = rivet_player.FindFirstChild("leaderstats") ?? Folder(Name: "leaderstats", Parent: rivet_player)
//!     IntValue(Name: "Kills", Value: rivet_it.kills, Parent: rivet_board)
//! }
//! ```
//!
//! Each value follows what it reads, as any property does, so it changes as
//! the field does. The checker says what is wrong with an `@leaderboard` it
//! can't show; this adds only the ones it can, so a mistake gives one error.

use crate::source::Span;
use crate::syntax::tree::{
    Arg, Attr, BinOp, Block, DeclKind, ExprId, ExprKind, Member, Name, Param, PatKind, StmtKind,
    Tree, TypeId, TypeKind,
};

/// The Roblox class that holds a value of this written type on the
/// leaderboard, if it is one the leaderboard shows.
pub fn class_of(tree: &Tree, ty: Option<TypeId>) -> Option<&'static str> {
    let TypeKind::Path(path, args) = &tree.ty(ty?).kind else {
        return None;
    };
    if path.len() != 1 || !args.is_empty() {
        return None;
    }
    match path[0].text.as_str() {
        "int" => Some("IntValue"),
        "number" => Some("NumberValue"),
        "string" => Some("StringValue"),
        "bool" => Some("BoolValue"),
        // A type of its own, `type Tickets: int`, shows as its base does.
        name => tree.top.iter().find_map(|&id| match &tree.stmt(id).kind {
            StmtKind::Decl {
                decl:
                    DeclKind::TypeAlias {
                        name: n,
                        ty,
                        distinct: true,
                        ..
                    },
                ..
            } if n.text == name => class_of(tree, Some(*ty)),
            _ => None,
        }),
    }
}

/// The column's name: the one given, or the field's with its first letter
/// a capital and each `_` a space, so `best_wave` is "Best wave".
pub fn column(tree: &Tree, attr: &Attr, field: &str) -> Option<String> {
    match attr.args.as_deref() {
        None | Some([]) => {
            let mut out = String::new();
            for (i, ch) in field.chars().enumerate() {
                match ch {
                    '_' => out.push(' '),
                    c if i == 0 => out.extend(c.to_uppercase()),
                    c => out.push(c),
                }
            }
            Some(out)
        }
        Some(
            [
                Arg {
                    name: None,
                    value,
                    spread: false,
                },
            ],
        ) => match &tree.expr(*value).kind {
            ExprKind::String(s) => Some(s.clone()),
            _ => None,
        },
        Some(_) => None,
    }
}

/// One value the handler makes: its class, its column, what it reads (a
/// field, or a method it calls) and where the `@leaderboard` is.
struct Shown {
    class: &'static str,
    column: String,
    name: String,
    method: bool,
    at: Span,
}

/// The tree with a handler after each struct that shows something, or
/// `None` when none does.
pub fn add(tree: &Tree) -> Option<Tree> {
    let mut plans: Vec<(usize, String, &'static str, Vec<Shown>, Span)> = Vec::new();
    for (i, &id) in tree.top.iter().enumerate() {
        let StmtKind::Decl { mods, decl, .. } = &tree.stmt(id).kind else {
            continue;
        };
        let DeclKind::Struct { name, members, .. } = decl else {
            continue;
        };
        let words: Vec<&str> = mods
            .iter()
            .map(|m| m.text.as_str())
            .filter(|m| *m != "pub")
            .collect();
        let signal = match words.as_slice() {
            ["saved"] => "added",
            ["player"] => "added",
            _ => continue,
        };
        let mut shown = Vec::new();
        for m in members {
            let (attrs, field, ty, method) = match m {
                Member::Field {
                    attrs, name, ty, ..
                } => (attrs, name, Some(*ty), false),
                // A method that takes more than `self` is an error, and shows nothing.
                Member::Method(m) if m.f.params.len() == 1 && m.f.params[0].is_self => {
                    (&m.attrs, &m.f.name, m.f.ret, true)
                }
                Member::Method(_) => continue,
            };
            let Some(a) = attrs.iter().find(|a| a.name.text == "leaderboard") else {
                continue;
            };
            let (Some(class), Some(column)) = (class_of(tree, ty), column(tree, a, &field.text))
            else {
                continue;
            };
            shown.push(Shown {
                class,
                column,
                name: field.text.clone(),
                method,
                at: a.span,
            });
        }
        if !shown.is_empty() {
            plans.push((i, name.text.clone(), signal, shown, name.span));
        }
    }
    if plans.is_empty() {
        return None;
    }
    let mut t = tree.clone();
    let mut top = Vec::with_capacity(t.top.len() + plans.len());
    let mut next = plans.into_iter().peekable();
    for (i, &id) in tree.top.iter().enumerate() {
        top.push(id);
        if next.peek().is_some_and(|(at, ..)| *at == i) {
            let (_, name, signal, shown, span) = next.next().expect("peeked");
            top.push(handler(&mut t, &name, signal, &shown, span));
        }
    }
    t.top = top;
    Some(t)
}

fn name(text: &str, span: Span) -> Name {
    Name {
        text: text.to_string(),
        span,
    }
}

fn call(t: &mut Tree, callee: &str, args: Vec<(&str, ExprId)>, span: Span) -> ExprId {
    let f = t.add(ExprKind::Name(callee.to_string()), span);
    let args = args
        .into_iter()
        .map(|(n, value)| Arg {
            name: Some(name(n, span)),
            value,
            spread: false,
        })
        .collect();
    t.add(ExprKind::Call(f, args), span)
}

/// `on Hero.added |rivet_player, rivet_it| { ... }`, as the module's doc
/// shows it.
fn handler(t: &mut Tree, of: &str, signal: &str, shown: &[Shown], span: Span) -> u32 {
    let player = |t: &mut Tree| t.add(ExprKind::Name("rivet_player".into()), span);

    // let rivet_board = rivet_player.FindFirstChild("leaderstats") ?? Folder(...)
    let p = player(t);
    let find = t.add(ExprKind::Field(p, name("FindFirstChild", span)), span);
    let stats = t.add(ExprKind::String("leaderstats".into()), span);
    let found = t.add(
        ExprKind::Call(
            find,
            vec![Arg {
                name: None,
                value: stats,
                spread: false,
            }],
        ),
        span,
    );
    let stats = t.add(ExprKind::String("leaderstats".into()), span);
    let p = player(t);
    let made = call(t, "Folder", vec![("Name", stats), ("Parent", p)], span);
    let board = t.add(ExprKind::Binary(BinOp::Coalesce, found, made), span);
    let pat = t.add_pat(PatKind::Name("rivet_board".into()), span);
    let mut stmts = vec![t.add_stmt(
        StmtKind::Decl {
            attrs: Vec::new(),
            mods: Vec::new(),
            decl: DeclKind::Let {
                pat,
                ty: None,
                value: board,
                children: None,
                until: None,
                mutable: false,
            },
        },
        span,
    )];

    // IntValue(Name: "Kills", Value: rivet_it.kills, Parent: rivet_board)
    for s in shown {
        let at = s.at;
        let column = t.add(ExprKind::String(s.column.clone()), at);
        let it = t.add(ExprKind::Name("rivet_it".into()), at);
        let mut value = t.add(ExprKind::Field(it, name(&s.name, at)), at);
        if s.method {
            value = t.add(ExprKind::Call(value, Vec::new()), at);
        }
        let parent = t.add(ExprKind::Name("rivet_board".into()), at);
        let made = call(
            t,
            s.class,
            vec![("Name", column), ("Value", value), ("Parent", parent)],
            at,
        );
        stmts.push(t.add_stmt(StmtKind::Expr(made), at));
    }

    let of = t.add(ExprKind::Name(of.to_string()), span);
    let signal = t.add(ExprKind::Field(of, name(signal, span)), span);
    let param = |n: &str| Param {
        name: name(n, span),
        is_self: false,
        ty: None,
        default: None,
        many: false,
    };
    t.add_stmt(
        StmtKind::On {
            signal,
            until: None,
            params: Some(vec![param("rivet_player"), param("rivet_it")]),
            block: Block { stmts, span },
        },
        span,
    )
}
