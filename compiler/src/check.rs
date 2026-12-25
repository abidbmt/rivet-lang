//! Syntax tree to typed program: resolves names and works out types. Every
//! mistake it finds is a compile error, collected so one run shows them all.
//!
//! The parser reads every form in language.md. This checker takes the built
//! ones; a planned form is an error that names it, until it is built.
//!
//! Types flow both ways: an expression is checked with the type its place
//! wants, when the place says one, so `.Neon` knows its enum and `[:]` its
//! map.

use crate::fast::{HashMap, HashSet};

use crate::assets::found::{Found, Holds};
use crate::assets::model;
use crate::attributes;
use crate::both;
use crate::changes::Set;
use crate::diag::{Diagnostic, Fix};
use crate::names::{Names, Recv, Sym, Want as Wanted};
use crate::roblox::{self, Member, Sig, api};
use crate::source::{Part, Span};
use crate::syntax::tree::{
    self, Arg, AssignOp, Cond, DeclKind, Else, ExprId, ExprKind, PatKind, PrefixOp, StmtId,
    StmtKind, Tree, TypeKind,
};
use crate::tests::thousands;
use crate::typed::*;
use crate::types::{
    ANY, BOOL, BUFFER, ERROR, INT, LIFETIME, MOMENT, NEVER, NIL, NUMBER, RICH, STRING, Ty, TypeId,
    UNIT,
};

mod both;
mod copies;
mod habits;
mod lines;
mod luau_text;
mod owners;
mod planned;
mod rich;
mod show;
mod sided;
mod slips;
mod sure;
mod traits;
mod walks;
mod whose;
mod words;

pub(crate) use luau_text::captures;
pub(crate) use slips::{BLOCK_AFTER, HEARD, PLACES};

/// Checks a program: one file, or a project's files one after another in the
/// order they run, as `parts` lays them out. Each file is a module, with names
/// of its own; `use shop.{price}` brings in what another file marks `pub`.
pub fn check(tree: &Tree, parts: &[Part]) -> Result<Program, Vec<Diagnostic>> {
    let (program, diags, _) = check_names(tree, parts, None);
    if diags.is_empty() {
        Ok(program)
    } else {
        Err(diags)
    }
}

/// `check` for the editor: the program as far as it checked, every error,
/// and what each name means (`names.rs`). With `at`, also the names in
/// scope at that byte, for completion.
pub fn check_names(
    tree: &Tree,
    parts: &[Part],
    at: Option<u32>,
) -> (Program, Vec<Diagnostic>, Names) {
    let modules = parts.len().max(1);
    // `@leaderboard` adds a handler after its struct (`board.rs`).
    let shown = crate::board::add(tree);
    let tree = shown.as_ref().unwrap_or(tree);
    // `text` blocks gain their enum and methods (`text.rs`).
    let (texted, said, text_diags) = crate::text::add(tree, parts);
    let tree = texted.as_ref().unwrap_or(tree);
    let mut c = Checker {
        tree,
        p: Program {
            sent_away: said,
            ..Program::default()
        },
        scopes: vec![HashMap::default()],
        top: HashMap::default(),
        diags: Vec::new(),
        fns: vec![FnCtx {
            ret: None,
            loops: 0,
            once: true,
            defer: false,
            scopes_at: 1,
            id: None,
        }],
        owner: None,
        roblox_kids: HashMap::default(),
        aim: None,
        aim_buttons: Vec::new(),
        parts,
        cur: 0,
        tops: vec![HashMap::default(); modules],
        top_scopes: vec![HashMap::default(); modules],
        declared: vec![HashMap::default(); modules],
        pkg_uses: vec![HashSet::default(); modules],
        lines: HashMap::default(),
        language: None,
        game_names: HashMap::default(),
        brought: HashMap::default(),
        in_defaults: false,
        unmade: HashSet::default(),
        spread_taken: HashSet::default(),
        passing: None,
        callers_lives: HashSet::default(),
        line_reader: None,
        shown_lines: HashSet::default(),
        from_tuple: HashMap::default(),
        const_reads: Vec::new(),
        below: Vec::new(),
        turned_away: Vec::new(),
        every_case_fns: HashSet::default(),
        product_names: HashMap::default(),
        in_test: false,
        plays: Vec::new(),
        screen_presses: Vec::new(),
        loop_names: Vec::new(),
        escapes: Vec::new(),
        looping: None,
        in_bench: None,
        pinned: HashMap::default(),
        looped: None,
        through: HashSet::default(),
        as_is: None,
        type_params: HashMap::default(),
        aliases: Vec::new(),
        traits: Vec::new(),
        bounds: HashMap::default(),
        witnesses: HashMap::default(),
        conforms: HashMap::default(),
        of_alias: HashMap::default(),
        iterators: HashSet::default(),
        moves: HashSet::default(),
        asset_kids: HashMap::default(),
        defaulted: Vec::new(),
        show_fns: HashMap::default(),
        show_order: Vec::new(),
        walk_fns: HashMap::default(),
        walked: None,
        walkers: Vec::new(),
        walk_names: 0,
        rules: None,
        press: None,
        prelude: Vec::new(),
        inner: Vec::new(),
        inner_locals: Vec::new(),
        names: Names {
            at,
            ..Names::default()
        },
        made_by: HashMap::default(),
        nil_told: HashSet::default(),
        may_be_nil: None,
        use_near: HashSet::default(),
        below_reads: Vec::new(),
        promised: HashSet::default(),
        told: Vec::new(),
        left: None,
        gone: false,
        too_wide: HashSet::default(),
        naming: None,
        top_vars: HashSet::default(),
        one_side: HashMap::default(),
        not_same: Vec::new(),
        told_once: Vec::new(),
        across: Vec::new(),
        less: None,
    };
    c.diags.extend(text_diags);
    c.declared_names();
    c.unbuilt();
    c.declare_top();
    let mut body = c.block_stmts(&tree.top, Want::Nothing, Span::default());
    // The functions that show values as text come first, so every line can
    // call them.
    let shows: Vec<TStmt> = c
        .show_order
        .iter()
        .map(|&f| TStmt::Fn {
            f,
            span: c.p.fns[f as usize].span,
        })
        .collect();
    body.stmts.splice(0..0, shows);
    let lives = c.life_handlers();
    let at = body
        .stmts
        .iter()
        .take_while(|s| matches!(s, TStmt::Fn { .. }))
        .count();
    body.stmts.splice(at..at, lives);
    c.p.body = body;
    c.hidden_params();
    c.heard();
    c.helpers_in_tests();
    c.top_lines();
    c.changed_tables();
    c.made_on_both();
    c.changed_tables();
    c.changed_on_one();
    c.below_sides();
    if c.diags.is_empty() {
        c.top_level_order();
    }
    let sided = c.diags.is_empty();
    if sided {
        c.sides();
    }
    // Each of these only reads the program.
    let p = &c.p;
    let ((again, stops, mut waits), (goes, proven)) = both(
        || {
            let again = sided.then(|| crate::again::check(p, parts));
            (again, crate::opening::check(p), crate::waits::check(p))
        },
        || crate::goes::check(p),
    );
    c.p.goes_proven = proven;
    // A step that keeps something outside what it is given: the mistake
    // to tell where the name's side is wrong too, since `client let`
    // would not mend it.
    if let Some((mut again, names)) = again {
        c.diags.retain(|d| {
            !names.iter().any(|&l| {
                let name = &c.p.locals[l as usize].name;
                d.message.starts_with(&format!("`{name}` lives on "))
            })
        });
        again.retain(|d| {
            !c.told_once.iter().any(|(at, told)| {
                d.span.start <= at.start
                    && at.end <= d.span.end
                    && c.diags.iter().any(|d| d.span == *told)
            })
        });
        c.diags.extend(again);
    }
    // A call its function's first lines surely stop, `every(0)`.
    c.diags.extend(stops);
    // Waits are checked on what checked well, so one run shows every mistake.
    if !c.diags.is_empty() {
        waits.retain(|d| !d.message.contains("this one never does") || !c.wait_unsure(d));
    }
    c.diags.extend(waits);
    // A name only its own function's lines set can't change while it waits.
    let across = std::mem::take(&mut c.across);
    if !across.is_empty() {
        let shared = crate::effects::set_from_inside(&c.p);
        let lost = across
            .into_iter()
            .filter(|(name, _)| name.is_none_or(|l| shared.contains(&l)))
            .map(|(_, d)| d);
        c.diags.extend(lost);
    }
    // Where a state machine's place goes, proven before it runs.
    c.diags.extend(goes);
    c.top_level_waits();
    if c.diags.is_empty() {
        // What each property and block among an Instance's children follows.
        let follows = crate::follow::follow(&mut c.p);
        c.diags.extend(follows);
    }
    if c.diags.is_empty() {
        // `await` is only a mark: the passes after see the call alone.
        for i in 0..c.p.exprs.len() {
            if let TExprKind::Await(a) = c.p.exprs[i].kind {
                c.p.exprs[i].kind = c.p.exprs[a as usize].kind.clone();
            }
        }
    }
    for (read, def) in std::mem::take(&mut c.const_reads) {
        if let Some(l) = c.p.locals.iter().position(|l| l.span == def) {
            c.names.uses.push((read, Sym::Local(l as LocalId)));
        }
    }
    if c.diags.is_empty() {
        c.exports();
    }
    c.remotes_apart();
    c.diags.sort_by_key(|d| d.span.start);
    (c.p, c.diags, c.names)
}

/// `use Lighting`, which is no file: Roblox's own are in every file.
pub(crate) fn always_there(d: Diagnostic, module: &str, line: Span) -> Diagnostic {
    Checker::always_there(d, module, line)
}

/// The known name nearest a wrong one, if one is near enough to be meant.
pub fn nearest_name<'n>(wrong: &str, known: impl Iterator<Item = &'n str>) -> Option<String> {
    let limit = (wrong.chars().count() / 3).max(1);
    known
        .map(|k| {
            let near = edit_distance(&wrong.to_lowercase(), &k.to_lowercase());
            (near, edit_distance(wrong, k), k)
        })
        .filter(|&(d, _, _)| d <= limit)
        .min()
        .map(|(_, _, k)| k.to_string())
}

/// A case named among a case's values, `TooPoor` in `Err(TooPoor)`: the
/// value it is in, the test of it, and the case of a Rivet enum it is, when
/// the value can't be nil, for what the arm covers.
struct Inner {
    slot: usize,
    test: TExprId,
    case: Option<(EnumId, u32)>,
}

/// What a name among a case's values is.
enum InValue {
    /// A name that takes the value.
    Binds,
    /// A case of the value's Rivet enum.
    Own(EnumId, u32),
    /// An item of the value's Roblox enum.
    Item(TExprId),
    /// Neither, and said so.
    Wrong,
}

/// What a block's last line is for.
#[derive(Clone, Copy, PartialEq)]
enum Want {
    /// Nothing: every line is a statement.
    Nothing,
    /// A value, of this type if the place says one.
    Value(Option<TypeId>),
}

#[derive(Clone, Copy)]
enum Binding {
    Local(LocalId),
    Fn(FnId),
    Struct(StructId),
    Enum(EnumId),
    /// `type PlayerId = int`: another name for a type, by its index in
    /// `Checker::aliases`.
    Alias(u32),
    /// `trait Priced`, by its index in `Checker::traits`.
    Trait(u32),
}

/// What a method belongs to: a struct or an enum.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
enum Owner {
    Struct(StructId),
    Enum(EnumId),
    /// A Roblox class, whose methods an `impl` adds: `impl BasePart { }`.
    Class(u32),
}

/// `type PlayerId = int`, or `type Pair[T] = (T, T)`: another name for a
/// type, the same type wherever it is written.
struct AliasDef {
    name: String,
    span: Span,
    /// Its type parameters, each a `Ty::Param`, which a use puts its types in.
    params: Vec<TypeId>,
    /// The type it names, as written.
    written: tree::TypeId,
    module: usize,
    /// The type, once worked out; `ERROR` before.
    ty: TypeId,
    /// 0 not worked out yet, 1 being worked out, 2 worked out.
    state: u8,
    /// `type Coins: int`: a type of its own, not another name.
    distinct: bool,
}

/// Whether the words before a declaration are built.
fn mods_built(mods: &[tree::Name], decl: &DeclKind) -> bool {
    let words: Vec<&str> = mods.iter().map(|m| m.text.as_str()).collect();
    match decl {
        _ if words.is_empty() => true,
        DeclKind::Fn(_) => fn_mods(mods).is_some() || is_event(mods) || is_ruling(mods),
        DeclKind::Struct { .. } => matches!(
            words.as_slice(),
            ["saved"]
                | ["player"]
                | ["tag"]
                | ["entity"]
                | ["client", "entity"]
                | ["input"]
                | ["client", "input"]
                | ["asset"]
                | ["value"]
        ),
        DeclKind::Let { .. } | DeclKind::Var { .. } => words == ["client"] || words == ["synced"],
        // `text.rs` says what is wrong with the words before a `text` block.
        DeclKind::Text { .. } => true,
        _ => false,
    }
}

/// Whether the `@` options before a declaration are built: none, `@limit`
/// or `@product` before a `server remote fn`, `@latest` before a `client
/// remote fn`, or `@was` before a `saved struct` or a `tag struct`.
fn attrs_built(attrs: &[tree::Attr], mods: &[tree::Name], decl: &DeclKind) -> bool {
    attrs.is_empty()
        || struct_was(attrs, mods, decl)
        || (matches!(decl, DeclKind::Fn(_))
            && match fn_mods(mods) {
                Some((Side::Server, Remote::Server)) => attrs.iter().all(remote_attr),
                Some((Side::Client, Remote::Client)) => attrs.iter().all(client_attr),
                _ => false,
            })
}

/// Whether the `@` options are `@was(Garden)` before a `saved struct` or a
/// `tag struct`: its old name, which its saves or its tag keep.
fn struct_was(attrs: &[tree::Attr], mods: &[tree::Name], decl: &DeclKind) -> bool {
    matches!(decl, DeclKind::Struct { .. })
        && matches!(mods, [m] if m.text == "saved" || m.text == "tag")
        && attrs.iter().all(|a| a.name.text == "was")
}

/// An `@` option a server remote takes.
fn remote_attr(a: &tree::Attr) -> bool {
    a.name.text == "limit" || a.name.text == "product"
}

/// An `@` option a client remote takes.
fn client_attr(a: &tree::Attr) -> bool {
    a.name.text == "latest"
}

/// Rivet's own types whose names no type of a game takes.
const OWN_TYPES: &[&str] = &[
    "int", "number", "string", "bool", "buffer", "any", "Lifetime", "Moment", "Rich", "block",
];

/// What makes a folder a Studio plugin, said where a game uses what only a
/// plugin may.
const PLUGIN_HELP: &str = "a Studio plugin is a folder whose rivet.toml has `[plugin]`";

/// What a default may read, said where it reads something else.
const DEFAULT_READS: &str = "a default reads a `let` whose value is written out, or worked out from such `let`s: write the value here, or give it where the struct is made";

/// Whether a function's name is an operator, `fn +(self, other: Money)`.
pub(crate) fn is_operator(name: &str) -> bool {
    matches!(name, "+" | "-" | "*" | "/" | "//" | "%" | "^")
}

/// Luau's globals that Rivet writes another way: each name, what the error
/// says, and its help.
const LUAU_HABITS: &[(&str, &str, &str)] = &[
    (
        "tostring",
        "`tostring(x)` is `\"{x}\"` in Rivet",
        "a string's `{ }` shows any value as `print` does: a list, a map or a struct too",
    ),
    (
        "tonumber",
        "`tonumber(text)` is `int.parse(text)` or `number.parse(text)` in Rivet",
        "each gives `nil` when the text holds no number of its kind",
    ),
    (
        "typeof",
        "`typeof(x) == \"...\"` is `x is T` in Rivet: `found is BasePart`",
        "`found as? BasePart` gives it as one, or `nil`",
    ),
    (
        "pairs",
        "`for` walks a list, a map or a set as it is in Rivet: `for (key, value) in map`",
        "`for item in list` walks a list, and `for i in 1..list.len()` counts its places",
    ),
    (
        "ipairs",
        "`for` walks a list as it is in Rivet: `for item in list`",
        "`for i in 1..list.len()` counts its places",
    ),
    (
        "next",
        "`next` walks a table by hand, as `for` does in Rivet: `for (key, value) in map`",
        "`map.len() == 0` tells an empty map",
    ),
    (
        "select",
        "`select` reads Luau's `...`, which is a list in Rivet: `fn f(values: int...)`",
        "`values.len()` counts them, and `values[2]` reads one",
    ),
    (
        "unpack",
        "`unpack(list)` is `list...` in Rivet: `f(list...)`",
        "a list's values go to a function that takes any number of them",
    ),
    (
        "pcall",
        "`pcall` is `catch` before a Roblox call in Rivet: `catch await store.GetAsync(key)`",
        "it gives a `Result`; the game's own functions give back a `Result` with their errors",
    ),
    (
        "xpcall",
        "`xpcall` is `catch` before a Roblox call in Rivet: `catch await store.GetAsync(key)`",
        "it gives a `Result`; the game's own functions give back a `Result` with their errors",
    ),
    (
        "setmetatable",
        "Rivet has no metatables: a struct holds its own functions",
        "a struct's methods go inside it, `fn worth(self) -> int`, and so do its operators, `fn +(self, other: Coin) -> Coin`",
    ),
    (
        "getmetatable",
        "Rivet has no metatables: a struct holds its own functions",
        "a struct's methods go inside it, `fn worth(self) -> int`, and so do its operators, `fn +(self, other: Coin) -> Coin`",
    ),
    (
        "rawget",
        "Rivet has no metatables, so `t[k]` is already raw",
        "",
    ),
    (
        "rawset",
        "Rivet has no metatables, so `t[k] = v` is already raw",
        "",
    ),
    (
        "rawequal",
        "Rivet has no metatables, so `==` is already raw",
        "",
    ),
    (
        "rawlen",
        "Rivet has no metatables, so `t.len()` is already raw",
        "",
    ),
    (
        "Instance",
        "an Instance is made by its class's name in Rivet: `Part(...)`, not `Instance.new(\"Part\")`",
        "`Part(Size: Vector3(4, 1, 4), Anchored: true, Parent: workspace)`",
    ),
    (
        "wait",
        "`wait(n)` is `await task.wait(n)` in Rivet",
        "`after(n) { ... }` runs a block `n` seconds later, without waiting",
    ),
    (
        "delay",
        "`delay(n, f)` is `after(n) { ... }` in Rivet",
        "the block runs once, `n` seconds later",
    ),
];

/// The fewest bytes a value of this type packs into (luau/wire.rs): what a
/// remote sends at least, whatever its values hold.
fn fewest_bytes(p: &Program, ty: TypeId) -> u32 {
    match p.types.get(p.types.base(ty)) {
        Ty::Int
        | Ty::Bool
        | Ty::String
        | Ty::Rich
        | Ty::Optional(_)
        | Ty::List(_)
        | Ty::Map(..) => 1,
        Ty::Number | Ty::Moment => 8,
        // The case's byte, then the values of the case that takes fewest.
        Ty::OwnEnum(e, _) => {
            let cases = &p.enums[*e as usize].cases;
            let tag = if cases.len() <= 256 { 1 } else { 2 };
            let values = cases
                .iter()
                .map(|c| {
                    c.fields
                        .iter()
                        .map(|(_, t)| fewest_bytes(p, *t))
                        .sum::<u32>()
                })
                .min()
                .unwrap_or(0);
            tag + values
        }
        Ty::Data(d, _) => match api().datatypes[*d as usize].name.as_str() {
            "Vector3" | "Color3" => 12,
            "Vector2" => 8,
            "CFrame" => 48,
            _ => 0,
        },
        Ty::Struct(s, _) => p.structs[*s as usize]
            .fields
            .iter()
            .map(|(_, t, _)| fewest_bytes(p, *t))
            .sum(),
        _ => 0,
    }
}

/// The most bytes a buffer an `@latest` remote sends may hold: Roblox drops
/// an unreliable message past 1,000 bytes, "997 characters for a single
/// string" (release 656), and a buffer goes as a string does.
pub const LATEST_MOST: u32 = 997;

/// The side and remote kind the words before a `fn` give it, or `None` for
/// words that are not built.
fn fn_mods(mods: &[tree::Name]) -> Option<(Side, Remote)> {
    let words: Vec<&str> = mods.iter().map(|m| m.text.as_str()).collect();
    match words.as_slice() {
        [] => Some((Side::Both, Remote::No)),
        ["server"] => Some((Side::Server, Remote::No)),
        ["client"] => Some((Side::Client, Remote::No)),
        ["server", "remote"] => Some((Side::Server, Remote::Server)),
        ["client", "remote"] => Some((Side::Client, Remote::Client)),
        ["test"] => Some((Side::Server, Remote::No)),
        _ => None,
    }
}

/// `test fn`: a helper that only tests call.
fn is_helper(mods: &[tree::Name]) -> bool {
    mods.len() == 1 && mods[0].text == "test"
}

/// `event fn`: an event of the game's own.
fn is_event(mods: &[tree::Name]) -> bool {
    mods.len() == 1 && mods[0].text == "event"
}

/// `saved remote fn`: it runs on the server that has the player's save.
fn is_ruling(mods: &[tree::Name]) -> bool {
    matches!(mods, [a, b] if a.text == "saved" && b.text == "remote")
}

/// A loop's name, `outer` in `outer: for ...`.
struct LoopName {
    name: String,
    /// The function it is in, as `fns.len()`, and how many loops deep it
    /// is there, itself counted.
    fn_at: usize,
    depth: u32,
    /// Set true to leave it, or to go on to its next turn, from a loop
    /// inside it; made at its first such `break` or `continue`.
    leave: Option<LocalId>,
    next: Option<LocalId>,
}

/// After the loop `depth` deep in a function ends, `if flag { break }`, or
/// `continue` when `next` is set: how a `break outer` or `continue outer`
/// goes on out.
struct Escape {
    fn_at: usize,
    depth: u32,
    flag: LocalId,
    next: bool,
}

/// The function being checked.
struct FnCtx {
    /// What `return` gives back; `None` at the top level, where `return` is
    /// not allowed.
    ret: Option<TypeId>,
    /// How many loops `break` and `continue` are inside.
    loops: u32,
    /// The lines run once, when the program starts: the top level and a
    /// `client` block. Everywhere else they may run again and again.
    once: bool,
    /// A `defer`'s block, which runs to its end: nothing in it leaves it, but
    /// a loop inside it can be left.
    defer: bool,
    /// How many scopes are open in its own block, so a line can tell it is
    /// in that block itself, not a block inside it.
    scopes_at: usize,
    /// The function itself, when this is a declared function's body.
    id: Option<FnId>,
}

/// Names that are not values but hold values: `math`, `Vector3`, `Enum`,
/// `Enum.PartType`.
#[derive(Clone, Copy)]
enum Space {
    Library(usize),
    DataType(usize),
    Enums,
    Enum(usize),
}

/// What a call's line gives it besides its values: `every(5) until arena {
/// ... }` gives `every(5)` the `until` and the block.
#[derive(Clone)]
struct Passing {
    /// The call's place, so only that call takes it.
    call: Span,
    until: Option<tree::Until>,
    block: Option<(Option<Vec<tree::Param>>, tree::Block)>,
    /// The word a stop in the block names, `every` or `on`.
    word: String,
    /// The call as written, `every(5)`, for an error's help.
    written: String,
}

struct Checker<'a> {
    tree: &'a Tree,
    p: Program,
    /// Locals by name, innermost scope last. A later `let` of the same name
    /// hides the earlier one from then on.
    scopes: Vec<HashMap<String, LocalId>>,
    /// Functions and structs of the file, seen from everywhere in it.
    top: HashMap<String, Binding>,
    diags: Vec<Diagnostic>,
    fns: Vec<FnCtx>,
    /// Inside an Instance's block, `Frame(...) { ... }`: the Instance, which
    /// each Instance made on a line of the block goes in.
    owner: Option<LocalId>,
    /// The children Roblox makes itself, as types with children, made when
    /// first used: a player's `Character`, and a `Player`'s own children.
    roblox_kids: HashMap<&'static str, StructId>,
    /// `Aim`, where a player aims, made when first named.
    aim: Option<StructId>,
    /// Each `Aim` action that names a touch button: its struct, its name,
    /// and where `touch:` is (`aims_of`).
    aim_buttons: Vec<(StructId, String, Span)>,
    /// The files of the program, in the order they run.
    parts: &'a [Part],
    /// The module, the file, being checked. `top` and `scopes[0]` are its
    /// names; the other modules' wait in `tops` and `top_scopes`.
    cur: usize,
    tops: Vec<HashMap<String, Binding>>,
    top_scopes: Vec<HashMap<String, LocalId>>,
    /// Every name declared at each module's top level, where, and whether `pub`.
    declared: Vec<HashMap<String, (Span, bool)>>,
    /// The enum of each set of a game's lines, `text Say in English`.
    lines: HashMap<String, EnumId>,
    /// `Language`, the framework's, whose lines a reader gets.
    language: Option<EnumId>,
    /// The names a game gives once (`game_name`), and those Rivet's framework
    /// does, `true`.
    game_names: HashMap<(bool, String), whose::GameName>,
    /// What each file calls each name its `use`s bring in, with the file it is
    /// from and its name there.
    brought: HashMap<(usize, String), (usize, String)>,
    /// Checking a struct's field defaults, which come before any `let`.
    in_defaults: bool,
    /// The fields whose defaults aren't checked yet (`field_defaults`).
    unmade: HashSet<(StructId, Name)>,
    /// Each `list...` a call took as the values of a `T...` parameter.
    spread_taken: HashSet<ExprId>,
    /// What a call's line gives it besides its values, `until x` and the
    /// block after it, for the call at that place to take.
    passing: Option<Passing>,
    /// Each function's `life`, the `Lifetime` its call's `until` gave: the
    /// caller's, which it may tie to and never end.
    callers_lives: HashSet<LocalId>,
    /// Whose language a game's line given as a `Rich` is shown in, in a
    /// client remote's values; `None` elsewhere, where it is the client's own.
    line_reader: Option<lines::Reader>,
    /// Each `language_here` a line shown as a `Rich` calls, for its own
    /// message where it runs on the server.
    shown_lines: HashSet<TExprId>,
    /// Each name a `let (a, b) = ...` made, with that pattern.
    from_tuple: HashMap<LocalId, tree::PatId>,
    /// Each `let` a default read, by the read's place and the `let`'s name's,
    /// for the editor once the `let` has its local.
    const_reads: Vec<(Span, Span)>,
    /// Functions declared further down the blocks being checked, which a
    /// line above can't call yet.
    below: Vec<String>,
    /// Functions whose name was already taken, so their body is not checked.
    turned_away: Vec<Span>,
    /// Each function of an enum that gives every case in order, written by
    /// hand: an old form, which `Ore.cases` says.
    every_case_fns: HashSet<FnId>,
    /// Each developer product's name, where it was declared.
    product_names: HashMap<String, Span>,
    /// Checking a `test`'s block, where `expect` may be called.
    in_test: bool,
    /// Each `press`, `hold`, `release` or `tilt` in a test: its index in
    /// `Program::input_plays`, the key's span and what it names, which
    /// `heard` checks once the game is read.
    plays: Vec<(u32, Span, String, bool)>,
    /// Each `press` of what a player's screen shows, by its words.
    screen_presses: Vec<Span>,
    /// The loops named around the line being checked, `outer: for ...`,
    /// innermost last.
    loop_names: Vec<LoopName>,
    /// Lines to write after a loop that a `break outer` or `continue outer`
    /// leaves on its way out.
    escapes: Vec<Escape>,
    /// A loop `a_loop` is checking now, so `stmt` checks it itself.
    looping: Option<tree::StmtId>,
    /// Checking a `bench`'s block: the depth of its own scope, where its
    /// `measure` goes, and whether it has one yet.
    in_bench: Option<(usize, bool)>,
    /// Tree expressions already checked, read as this instead: the value
    /// before `?.`, as the local it is held in.
    pinned: HashMap<ExprId, TExprId>,
    /// What the `for` being checked goes over (`unwalked_matches`).
    looped: Option<Span>,
    /// The values before a `?.` whose chain is being checked: the `?.`
    /// after each reads on, as `.` does (`opt_chain`).
    through: HashSet<ExprId>,
    /// The `Character` of `player.Character as? Model`, read as the model
    /// it is rather than as Roblox's rig.
    as_is: Option<Span>,
    /// The type parameters of the generic function being checked, by name.
    type_params: HashMap<String, TypeId>,
    /// Every `type X = ...` without children, by `Binding::Alias`.
    aliases: Vec<AliasDef>,
    /// Every `trait`, by `Binding::Trait` (`traits.rs`).
    traits: Vec<traits::TraitDef>,
    /// The traits each type parameter is bound by: `T` in
    /// `fn cheapest[T: Priced]`, and each trait's own `Self`.
    bounds: HashMap<TypeId, Vec<u32>>,
    /// The value a function with a bound is given for each method of each
    /// trait a type parameter is bound by, `T_price`, by the type
    /// parameter, the trait and the method's place in it.
    witnesses: HashMap<(TypeId, u32, u32), LocalId>,
    /// The function of each method of a trait a struct says it is, in the
    /// trait's order: its own, or one that calls the trait's default.
    conforms: HashMap<(Owner, u32), Vec<FnId>>,
    /// The types an alias gives its struct, for the call of its function
    /// about to be read: `Field.of(.Wood)`.
    of_alias: HashMap<TypeId, TypeId>,
    /// Each struct that says it is an `Iterator`, which `for` walks through
    /// its `fn next(self) -> T?`.
    iterators: HashSet<StructId>,
    /// Each asset struct that says it is `Moves`: a character's moves, which
    /// `Heavy.animate(body)` gives it.
    moves: HashSet<StructId>,
    /// What an asset struct's model holds, and each part and point of it
    /// that holds more: the file it came from.
    asset_kids: HashMap<StructId, String>,
    /// A struct's or enum's method made for a trait's default,
    /// `Item.label`, with its owner, trait and the method's place, whose
    /// body is made last.
    defaulted: Vec<(Owner, u32, u32, FnId)>,
    /// The function that shows each type as text, for `print` and `{}`
    /// (`show.rs`), and the order they were made in.
    show_fns: HashMap<TypeId, FnId>,
    show_order: Vec<FnId>,
    /// What `rivet.act` does to a value of a type, by what it does, and the
    /// structs of framework/walks.rivet: the clock such a value runs on, and
    /// those that hold the functions made for a type (`check/walks.rs`).
    walk_fns: HashMap<(walks::Walk, TypeId), FnId>,
    walked: Option<StructId>,
    walkers: Vec<StructId>,
    walk_names: u32,
    /// `rivet.act`'s `Rules` and `Press`: a player's hands are sent by their
    /// types (`check/walks.rs`).
    rules: Option<StructId>,
    press: Option<StructId>,
    /// The `let`s a pattern's tuple adds at the start of its arm:
    /// `Ok((value, info))` binds the tuple, then takes it apart.
    prelude: Vec<TStmt>,
    /// The cases named among a case's values in the pattern being checked,
    /// `Err(TooPoor)`, each with the test the arm's guard makes of it.
    inner: Vec<Inner>,
    /// The name of each of an arm's case's values that a case is named in,
    /// by case and value, which the arm's alternatives share.
    inner_locals: Vec<((u32, usize), LocalId)>,
    /// What each name means, for the editor.
    names: Names,
    /// The Luau packages each module brings in with `use astar`.
    pkg_uses: Vec<HashSet<String>>,
    /// Each `let` with no type written, by the value that made it and how
    /// the code there leaves: where a nil it may hold is best handled.
    made_by: HashMap<LocalId, (ExprId, Leave)>,
    /// Names already said to be nil, so one slip is told once, where the
    /// name is first read.
    nil_told: HashSet<LocalId>,
    /// The expression whose value may be optional where it stands: a
    /// `let`'s whole value with no type written, or a line's own call. A
    /// read there goes through a nil with `?.`.
    may_be_nil: Option<Span>,
    /// Names a mistaken `use` would have brought in, by module: what
    /// `did you mean` offered there, so the file's reads of it say nothing
    /// more.
    use_near: HashSet<(usize, String)>,
    /// What the tests before this line said isn't nil (`sure.rs`).
    told: Vec<sure::Told>,
    /// What the block checked last learned by its end, or `None` when it
    /// never comes back.
    left: Option<Vec<sure::Told>>,
    /// The lines from here to the block's end never run: every way through
    /// an `if` above them leaves.
    gone: bool,
    /// Values, by their code, told to be of a class too wide for what is
    /// asked of them: `humanoid.Health` of an Instance. The next says nothing.
    too_wide: HashSet<(Option<FnId>, String)>,
    /// Reads of a top-level name made further down, in a function: the
    /// message, its name, and the function, so a read on the wrong side
    /// says that instead.
    below_reads: Vec<(usize, String, Option<FnId>)>,
    /// A product's saved struct, by module and function, when the function
    /// doesn't take it: its reads in the body say nothing more.
    promised: HashSet<(usize, String, String)>,
    /// The value a `let` or `var` with no type written starts with, and
    /// its words: `var sales`, for a message about an empty list there.
    naming: Option<(Span, String)>,
    /// The `var`s at the top level of a file: `until` takes one that holds
    /// a state machine.
    top_vars: HashSet<LocalId>,
    /// Each `let` of both sides that is one side's as its code alone changes
    /// it, and the call that does: `field.box(...)`.
    one_side: HashMap<LocalId, String>,
    /// Why each side can't make its own of a top-level `let`, by what making
    /// it does: "rolls a number".
    not_same: Vec<(LocalId, String)>,
    /// Where a step has a client read what only the server has, and where
    /// that is told with the `if at.server` it goes under.
    told_once: Vec<(Span, Span)>,
    /// Each line that sets a place from what it read there before it waited,
    /// and the name it sets, which only counts when other code sets it too.
    across: Vec<(Option<LocalId>, Diagnostic)>,
    /// What a client runs (`on_client::left_out`), once worked out. The sides
    /// its names live on are those of before `changed_on_one`.
    less: Option<Option<Program>>,
}

/// What a value is copied for: which types it may hold.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Copied {
    /// A data store, which has no players.
    Saved,
    /// A client's `.mine`, where a player who has left would leave nothing.
    Stays,
    /// The same, inside what does without them: an optional, or an item of
    /// a list, a map or a set.
    Goes,
}

fn is_player(class: u32) -> bool {
    api().classes[class as usize].name == "Player"
}

/// How the code at a line leaves when a value there is nil.
#[derive(Clone, Copy)]
enum Leave {
    /// In a test: `!` stops it with a message.
    Stop,
    /// `?? continue`, `?? return`, `?? return nil`.
    Or(&'static str),
    /// Where nothing leaves, or there is no value to give back: `if let`.
    IfLet,
}

/// A name read on the side it doesn't live on.
fn wrong_side(name: &str, lives: Side, here: Side, at: Span) -> Diagnostic {
    let help = if lives == Side::Server {
        "give the client its own with `client let`, or send it in a client remote"
    } else {
        "the server changes what a client has through a `client remote fn`, which runs there"
    };
    Diagnostic::new(
        at,
        format!(
            "`{name}` lives on {}, and this runs on {}",
            lives.name(),
            here.name()
        ),
    )
    .help(help)
}

/// Which sides reach each function, `[server, client]`: a `server` or
/// `client` function its own, a plain one each side that calls it.
fn reached_sides(p: &Program) -> Vec<[bool; 2]> {
    let less = crate::on_client::left_out(p);
    let runs = [p, less.as_ref().unwrap_or(p)];
    let mut seen = vec![[false; 2]; p.fns.len()];
    let mut work: Vec<(usize, &Block)> = Vec::new();
    let mut exprs: Vec<(usize, TExprId)> = Vec::new();
    for s in &p.body.stmts {
        match s {
            TStmt::Client { body, .. } => work.push((1, body)),
            TStmt::Fn { f, .. } => {
                let side = match p.fns[*f as usize].side {
                    Side::Server => 0,
                    Side::Client => 1,
                    Side::Both => continue,
                };
                seen[*f as usize][side] = true;
                work.push((side, &runs[side].fns[*f as usize].body));
            }
            TStmt::Let { local, .. } if p.locals[*local as usize].side == Side::Client => {
                p.each_expr_in_stmt(s, &mut |e| exprs.push((1, e)));
            }
            _ => p.each_expr_in_stmt(s, &mut |e| exprs.push((0, e))),
        }
    }
    loop {
        for (side, b) in work.drain(..) {
            runs[side].each_expr_in_block(b, &mut |e| exprs.push((side, e)));
        }
        if exprs.is_empty() {
            return seen;
        }
        for (side, e) in exprs.drain(..) {
            if let TExprKind::Fn(f) = runs[side].expr(e).kind
                && p.fns[f as usize].side == Side::Both
                && !seen[f as usize][side]
            {
                seen[f as usize][side] = true;
                work.push((side, &runs[side].fns[f as usize].body));
            }
        }
    }
}

impl Checker<'_> {
    /// The Luau package a name stands for in this file, by the name the
    /// checker knows it by: the game's names in the game's files, a Rivet
    /// package's own names in its files. In a file alone, names are as
    /// written.
    fn pkg_lib(&self, written: &str) -> Option<String> {
        let scope = &self.parts[self.cur].scope;
        if scope.is_empty() {
            return Some(written.to_string());
        }
        match scope.get(written) {
            Some(crate::packages::Named::Luau(n)) => Some(n.clone()),
            // A Luau module of the place is named in the file that uses it.
            None if api()
                .library_index
                .get(written)
                .is_some_and(|&l| api().libraries[l].place.is_some()) =>
            {
                Some(written.to_string())
            }
            _ => None,
        }
    }
}

/// A package's generic type's parameters, by name, with the types a value of
/// it gives them.
fn data_env(d: u32, args: &[TypeId]) -> HashMap<String, TypeId> {
    api().datatypes[d as usize]
        .params
        .iter()
        .cloned()
        .zip(args.iter().copied())
        .collect()
}

/// The words before a declaration, without a first `pub`, and where that was.
fn split_pub(mods: &[tree::Name]) -> (&[tree::Name], Option<Span>) {
    match mods.first() {
        Some(m) if m.text == "pub" => (&mods[1..], Some(m.span)),
        _ => (mods, None),
    }
}

/// The name a top-level declaration gives, if any.
fn declared_name(decl: &DeclKind, tree: &Tree) -> Option<(String, Span)> {
    match decl {
        DeclKind::Fn(f) => Some((f.name.text.clone(), f.name.span)),
        DeclKind::Struct { name, .. }
        | DeclKind::Enum { name, .. }
        | DeclKind::Var { name, .. }
        | DeclKind::Trait { name, .. }
        | DeclKind::TypeAlias { name, .. } => Some((name.text.clone(), name.span)),
        DeclKind::Let { pat, .. } => match &tree.pat(*pat).kind {
            PatKind::Name(n) => Some((n.clone(), tree.pat(*pat).span)),
            _ => None,
        },
        _ => None,
    }
}

/// A struct's field, with the default it is written with, if any.
struct FieldDefault<'a> {
    of: StructId,
    field: usize,
    name: &'a tree::Name,
    attrs: &'a [tree::Attr],
    value: Option<ExprId>,
    module: usize,
}

/// When `use` brings a name in: types first, then functions, then values.
#[derive(Clone, Copy, PartialEq)]
enum Stage {
    Types,
    Fns,
    Values,
}

fn decl_name(d: &DeclKind) -> &'static str {
    match d {
        DeclKind::Let { .. } => "a pattern after `let`",
        DeclKind::Var { .. } => "`var` without a value",
        DeclKind::Fn(_) => "this kind of `fn`",
        DeclKind::Struct { .. } => "this kind of `struct`",
        DeclKind::Enum { .. } => "`enum`",
        DeclKind::Trait { .. } => "`trait`",
        DeclKind::Impl { .. } => "`impl`",
        DeclKind::TypeAlias { .. } => "`type`",
        DeclKind::Text { .. } => "`text`",
        DeclKind::Use { .. } | DeclKind::UseLuau { .. } | DeclKind::RunLuau { .. } => "`use`",
    }
}

fn expr_name(e: &ExprKind) -> &'static str {
    match e {
        ExprKind::Interp(_) => "a `{value}` in a string",
        ExprKind::SelfValue => "`self`",
        ExprKind::Unit => "`()`",
        ExprKind::Tuple(_) => "a tuple",
        ExprKind::List(_) => "a list",
        ExprKind::Match { .. } => "`match`",
        ExprKind::Closure { .. } => "a function value, `|x| ...`",
        ExprKind::Prefix(PrefixOp::Await, _) => "`await`",
        ExprKind::Prefix(PrefixOp::Try, _) => "`try`",
        ExprKind::Prefix(PrefixOp::Catch, _) => "`catch`",
        ExprKind::Is(..) | ExprKind::IsCase(..) => "`is`",
        ExprKind::As(..) => "`as`",
        ExprKind::OptField(..) => "`?.`",
        ExprKind::Unwrap(_) => "`!`",
        _ => "this form",
    }
}

fn sym_of(b: Binding) -> Sym {
    match b {
        Binding::Local(l) => Sym::Local(l),
        Binding::Fn(f) => Sym::Fn(f),
        Binding::Struct(s) => Sym::Struct(s),
        Binding::Enum(e) => Sym::Enum(e),
        Binding::Alias(a) => Sym::Alias(a),
        Binding::Trait(t) => Sym::Trait(t),
    }
}

/// A value of a call, in its parameter's place: written, or the default.
/// The place of `prices: int...` holds the values given for it, or a list
/// given as them, `prices...`.
#[derive(Debug, Clone)]
enum Slot {
    Given(ExprId),
    Default(TExprId),
    Many(Vec<ExprId>),
    Spread(ExprId),
}

impl<'a> Checker<'a> {
    /// The top level runs line by line, so a line there can use only the
    /// functions declared above it, and the functions those use.
    fn top_level_order(&mut self) {
        let p = &self.p;
        let mut declared_at = vec![usize::MAX; p.fns.len()];
        for (i, s) in p.body.stmts.iter().enumerate() {
            if let TStmt::Fn { f, .. } = s {
                declared_at[*f as usize] = i;
            }
        }
        let uses = |b: &Block| {
            let mut out = Vec::new();
            p.each_expr_in_block(b, &mut |e| {
                if let TExprKind::Fn(f) = p.expr(e).kind {
                    out.push((f, p.expr(e).span));
                }
            });
            out
        };
        let calls: Vec<Vec<FnId>> = p
            .fns
            .iter()
            .map(|f| uses(&f.body).into_iter().map(|(g, _)| g).collect())
            .collect();
        let mut errors = Vec::new();
        for (i, s) in p.body.stmts.iter().enumerate() {
            if matches!(s, TStmt::Fn { .. }) {
                continue;
            }
            let mut direct = Vec::new();
            p.each_expr_in_stmt(s, &mut |e| {
                if let TExprKind::Fn(f) = p.expr(e).kind {
                    direct.push((f, p.expr(e).span));
                }
            });
            for (f, span) in direct {
                // Everything `f` uses, and what those use.
                let mut seen = vec![false; p.fns.len()];
                let mut stack = vec![(f, f)];
                while let Some((via, g)) = stack.pop() {
                    if std::mem::replace(&mut seen[g as usize], true) {
                        continue;
                    }
                    if declared_at[g as usize] > i {
                        let name = &p.fns[g as usize].name;
                        let (here, there) = (
                            self.module_of(p.body.stmts[i].span()),
                            self.module_of(p.fns[g as usize].span),
                        );
                        if here != there {
                            errors.push(
                                Diagnostic::new(
                                    span,
                                    format!(
                                        "`{name}` is in {}, which runs after this file, and this line runs as the game starts",
                                        self.file_name(there)
                                    ),
                                )
                                .help("a file runs after the files it uses; call it from a function, or move the line to a file that runs later"),
                            );
                            break;
                        }
                        let msg = if g == f {
                            format!(
                                "`{name}` is declared further down, and the top level runs in order"
                            )
                        } else {
                            format!(
                                "`{}` uses `{name}`, which is declared further down, and the top level runs in order",
                                p.fns[via as usize].name
                            )
                        };
                        errors.push(
                            Diagnostic::new(span, msg)
                                .help(format!("move this line below `fn {name}`")),
                        );
                        break;
                    }
                    for &h in &calls[g as usize] {
                        stack.push((g, h));
                    }
                }
            }
        }
        self.diags.extend(errors);
    }

    // ---- Modules ----

    /// A top-level `let` a file has, its own or one it `use`s, whose value is
    /// written out, or worked out from values written out and other such
    /// `let`s, `let LIMIT = 4 * 64`: its value and its written type. A
    /// default may read it, whichever of the two files runs first.
    fn constant_let(
        &self,
        m: usize,
        name: &str,
        depth: u32,
    ) -> Option<(ExprId, Option<tree::TypeId>, Span)> {
        if depth > 32 {
            return None;
        }
        if let Some((from, theirs)) = self.brought.get(&(m, name.to_string())) {
            return self.constant_let(*from, theirs, depth + 1);
        }
        for &s in &self.tree.top {
            let st = self.tree.stmt(s);
            let StmtKind::Decl { decl, mods, .. } = &st.kind else {
                continue;
            };
            let DeclKind::Let {
                pat,
                ty,
                value,
                children: None,
                until: None,
                mutable: false,
            } = decl
            else {
                continue;
            };
            if !matches!(&self.tree.pat(*pat).kind, PatKind::Name(n) if n == name)
                || mods.iter().any(|m| m.text != "pub")
                || self.module_of(st.span) != m
            {
                continue;
            }
            let at = self.tree.pat(*pat).span;
            return self.constant(*value, depth).then_some((*value, *ty, at));
        }
        None
    }

    /// Whether a value is written out, or worked out from such values and
    /// constant `let`s alone.
    fn constant(&self, e: ExprId, depth: u32) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Number(..) | ExprKind::String(_) | ExprKind::Bool(_) => true,
            ExprKind::Prefix(_, a) => self.constant(*a, depth),
            ExprKind::Binary(op, a, b) => {
                !matches!(op, tree::BinOp::Coalesce | tree::BinOp::Range)
                    && self.constant(*a, depth)
                    && self.constant(*b, depth)
            }
            ExprKind::Name(n) => {
                let m = self.module_of(self.tree.expr(e).span);
                self.constant_let(m, n, depth + 1).is_some()
            }
            _ => false,
        }
    }

    /// What keeps a top-level `let` a file has from being constant: the
    /// first name in it that isn't.
    fn unwritten_let(&self, m: usize, name: &str, depth: u32) -> Option<String> {
        if let Some((from, theirs)) = self.brought.get(&(m, name.to_string())) {
            return self.unwritten_let(*from, theirs, depth + 1);
        }
        let value = self.tree.top.iter().find_map(|&s| {
            let st = self.tree.stmt(s);
            match &st.kind {
                StmtKind::Decl {
                    decl: DeclKind::Let { pat, value, .. },
                    ..
                } if self.module_of(st.span) == m
                    && matches!(&self.tree.pat(*pat).kind, PatKind::Name(n) if n == name) =>
                {
                    Some(*value)
                }
                _ => None,
            }
        })?;
        self.unwritten(value, depth)
    }

    fn unwritten(&self, e: ExprId, depth: u32) -> Option<String> {
        if depth > 32 || self.constant(e, 0) {
            return None;
        }
        match &self.tree.expr(e).kind {
            ExprKind::Prefix(_, a) => self.unwritten(*a, depth),
            ExprKind::Binary(_, a, b) => self
                .unwritten(*a, depth)
                .or_else(|| self.unwritten(*b, depth)),
            ExprKind::Name(n) => {
                let m = self.module_of(self.tree.expr(e).span);
                self.unwritten_let(m, n, depth + 1).or(Some(n.clone()))
            }
            _ => None,
        }
    }

    /// A wait in a file's own lines holds every file that runs after it, with
    /// nothing said, so only main.rivet's, which run last, may wait.
    fn top_level_waits(&mut self) {
        if self.parts.len() <= 1 {
            return;
        }
        let main = self
            .parts
            .iter()
            .position(|p| p.module == "main")
            .unwrap_or(self.parts.len() - 1);
        let waits = crate::waits::waiting_fns(&self.p);
        let mut errors = Vec::new();
        for s in &self.p.body.stmts {
            let m = self.module_of(s.span());
            if m == main {
                continue;
            }
            if let Some(at) = crate::waits::stmt_wait(&self.p, &waits, s) {
                errors.push(
                    Diagnostic::new(
                        at,
                        format!(
                            "this waits as the game starts, and every file that runs after {} waits with it",
                            self.file_name(m)
                        ),
                    )
                    .help("wait inside `spawn { }`, which runs on its own, or in main.rivet, which runs last"),
                );
            }
        }
        self.diags.extend(errors);
    }

    fn module_of(&self, span: Span) -> usize {
        if self.parts.len() <= 1 {
            return 0;
        }
        match self.parts.binary_search_by_key(&span.start, |p| p.start) {
            Ok(i) => i,
            Err(i) => i.saturating_sub(1),
        }
    }

    /// Whether a file is one of Rivet's framework.
    fn rivets(&self, m: usize) -> bool {
        self.parts
            .get(m)
            .is_some_and(|p| crate::framework::owns(&p.name))
    }

    fn file_name(&self, m: usize) -> String {
        self.parts
            .get(m)
            .map_or("this file".to_string(), |p| p.name.clone())
    }

    /// Checks something written in another file, with that file's names, and
    /// comes back.
    fn in_file<R>(&mut self, m: usize, check: impl FnOnce(&mut Self) -> R) -> R {
        let here = self.cur;
        if m == here {
            return check(self);
        }
        let inner = self.scopes.split_off(1);
        let told = std::mem::take(&mut self.told);
        self.enter(m);
        let out = check(self);
        self.enter(here);
        self.told = told;
        self.scopes.extend(inner);
        out
    }

    /// Makes module `m`'s names the ones `top` and `scopes[0]` hold. Only at
    /// the top level, where `scopes` holds just the module's own.
    fn enter(&mut self, m: usize) {
        if m == self.cur || self.parts.len() <= 1 {
            return;
        }
        debug_assert_eq!(self.scopes.len(), 1);
        let cur = self.cur;
        std::mem::swap(&mut self.top, &mut self.tops[cur]);
        std::mem::swap(&mut self.scopes[0], &mut self.top_scopes[cur]);
        std::mem::swap(&mut self.top, &mut self.tops[m]);
        std::mem::swap(&mut self.scopes[0], &mut self.top_scopes[m]);
        self.cur = m;
        // A file reads nothing of what another tested.
        self.told.clear();
    }

    fn top_of(&self, m: usize) -> &HashMap<String, Binding> {
        if m == self.cur {
            &self.top
        } else {
            &self.tops[m]
        }
    }

    fn scope_of(&self, m: usize) -> &HashMap<String, LocalId> {
        if m == self.cur {
            &self.scopes[0]
        } else {
            &self.top_scopes[m]
        }
    }

    /// Every top-level name of every module, before anything is checked, so
    /// `use` can say what a file has.
    fn declared_names(&mut self) {
        for &id in &self.tree.top {
            let StmtKind::Decl { mods, decl, .. } = &self.tree.stmt(id).kind else {
                continue;
            };
            let m = self.module_of(self.tree.stmt(id).span);
            let public = split_pub(mods).1.is_some();
            if let Some((name, span)) = declared_name(decl, self.tree) {
                self.declared[m].entry(name).or_insert((span, public));
            }
        }
    }

    /// What each of the game's own files but `main.rivet` gives Luau code
    /// that requires it: its `pub` functions that Luau can call as they are
    /// (no remote, event, test or generic one), and its `pub` structs and
    /// enums that are plain values (no saved, player, tag, entity or generic
    /// one), in the order the file declares them.
    fn exports(&mut self) {
        for (m, part) in self.parts.iter().enumerate() {
            if part.name == "main.rivet"
                || part.name.ends_with("/main.rivet")
                || crate::framework::owns(&part.name)
                || crate::source::package_of(&part.name).is_some()
            {
                continue;
            }
            let mut names: Vec<(&String, &(Span, bool))> =
                self.declared[m].iter().filter(|(_, d)| d.1).collect();
            names.sort_by_key(|(_, d)| d.0.start);
            let mut export = Export {
                path: part.name.trim_end_matches(".rivet").to_string(),
                fns: Vec::new(),
                structs: Vec::new(),
                enums: Vec::new(),
                methods: Vec::new(),
            };
            for (name, _) in names {
                match self.top_of(m).get(name.as_str()) {
                    Some(Binding::Fn(f)) => {
                        let def = &self.p.fns[*f as usize];
                        if !def.tests()
                            && def.remote == Remote::No
                            && !def.event
                            && def.generics.is_empty()
                        {
                            export.fns.push((name.clone(), *f));
                        }
                    }
                    Some(Binding::Struct(s)) => {
                        let def = &self.p.structs[*s as usize];
                        if !def.saved
                            && !def.per_player
                            && def.tag.is_none()
                            && def.children.is_none()
                            && def.entity.is_none()
                            && def.params.is_empty()
                        {
                            export.structs.push(*s);
                        }
                    }
                    Some(Binding::Enum(e)) if self.p.enums[*e as usize].params.is_empty() => {
                        export.enums.push(*e);
                    }
                    _ => {}
                }
            }
            let callable = |f: FnId| {
                let def = &self.p.fns[f as usize];
                def.test.is_none() && def.generics.is_empty()
            };
            for &s in &export.structs {
                let def = &self.p.structs[s as usize];
                let methods: Vec<(String, FnId)> = def
                    .methods
                    .iter()
                    .filter(|(_, f)| callable(*f))
                    .cloned()
                    .collect();
                if !methods.is_empty() {
                    export.methods.push((def.name.clone(), methods));
                }
            }
            for &e in &export.enums {
                let def = &self.p.enums[e as usize];
                let methods: Vec<(String, FnId)> = def
                    .methods
                    .iter()
                    .filter(|(_, f)| callable(*f))
                    .cloned()
                    .collect();
                if !methods.is_empty() {
                    export.methods.push((def.name.clone(), methods));
                }
            }
            if !export.fns.is_empty() || !export.structs.is_empty() || !export.enums.is_empty() {
                self.p.exports.push(export);
            }
        }
    }

    /// Whether a struct, an enum or a trait may take this name in its file.
    /// One of Roblox's types may be hidden so, but never Rivet's own.
    fn free_type(&mut self, name: &tree::Name) -> bool {
        if self.top.contains_key(&name.text) {
            self.error(name.span, format!("`{}` is already declared", name.text));
            return false;
        }
        if OWN_TYPES.contains(&name.text.as_str()) {
            let msg = format!("`{}` is already a type of Rivet's own", name.text);
            self.diags
                .push(Diagnostic::new(name.span, msg).help("give this one another name"));
            // `Moment` is the game's from here on, so the lines that use it
            // aren't wrong too; `int` stays what every other line means.
            return name.text.starts_with(char::is_uppercase);
        }
        true
    }

    /// Every struct's defaults, once all fields have their types. One that
    /// makes a struct, `inner: Inner = Inner()`, holds that one's defaults
    /// too, so those come before it, wherever either struct is written.
    fn field_defaults(&mut self, all: &[FieldDefault]) {
        let mut of: HashMap<StructId, Vec<usize>> = HashMap::default();
        for (i, f) in all.iter().enumerate() {
            of.entry(f.of).or_default().push(i);
            if f.value.is_some() {
                self.unmade.insert((f.of, f.name.text.as_str().into()));
            }
        }
        let tree = self.tree;
        let mut names: Vec<(u32, &str)> = tree
            .exprs
            .iter()
            .filter_map(|e| match &e.kind {
                ExprKind::Name(n) => Some((e.span.start, n.as_str())),
                _ => None,
            })
            .collect();
        names.sort_unstable();
        // The defaults of each struct a default names.
        let first = |c: &Self, i: usize| -> Vec<usize> {
            let Some(value) = all[i].value else {
                return Vec::new();
            };
            let span = tree.expr(value).span;
            let from = names.partition_point(|n| n.0 < span.start);
            names[from..]
                .iter()
                .take_while(|n| n.0 < span.end)
                .filter_map(|n| match c.top_of(all[i].module).get(n.1) {
                    Some(Binding::Struct(s)) => of.get(s),
                    _ => None,
                })
                .flatten()
                .copied()
                .collect()
        };
        let mut begun = vec![false; all.len()];
        for i in 0..all.len() {
            let mut work = vec![(i, None)];
            while let Some((i, before)) = work.pop() {
                let mut before: Vec<usize> = match before {
                    Some(b) => b,
                    None if std::mem::replace(&mut begun[i], true) => continue,
                    None => first(self, i),
                };
                if let Some(b) = before.pop() {
                    work.push((i, Some(before)));
                    work.push((b, None));
                } else {
                    self.field_default(&all[i]);
                }
            }
        }
    }

    fn field_default(&mut self, f: &FieldDefault) {
        self.enter(f.module);
        let def = &self.p.structs[f.of as usize];
        let ty = def.fields[f.field].1;
        let params = def.params.clone();
        self.type_params = self.named_params(&params);
        self.in_defaults = true;
        let d = f.value.map(|d| self.expr_to(d, ty));
        self.in_defaults = false;
        self.p.structs[f.of as usize].fields[f.field].2 = d;
        self.unmade.remove(&(f.of, f.name.text.as_str().into()));
        self.sent_attr(f.of, f.attrs, ty, d, f.name);
        self.type_params.clear();
    }

    /// `use "@game/ServerScriptService/Shop" as shop { fn init() }`: a Luau
    /// module of the place, which `crate::modules` made a library of the API
    /// from this block. Here each type it names is checked, and must be one
    /// Luau holds as Rivet does.
    fn luau_module(&mut self, path: &str, name: &tree::Name, items: &[tree::LuauItem], span: Span) {
        let api = api();
        if !path.starts_with("@game/") {
            self.diags.push(
                Diagnostic::new(
                    span,
                    "a Luau module of the place is named by its path from `@game/`",
                )
                .help("as in `use \"@game/ReplicatedStorage/Modules/Shop\" as shop { fn init() }`"),
            );
            return;
        }
        match api
            .library_index
            .get(&name.text)
            .map(|&l| &api.libraries[l])
        {
            Some(lib) if lib.place.as_deref() == Some(path) => {}
            Some(lib) => {
                let why = match &lib.place {
                    Some(other) => format!("`{}` is already the module `{other}`", name.text),
                    None if lib.package => {
                        format!("`{}` is already a package of this game", name.text)
                    }
                    None => format!("`{}` is already a library of Luau's or Roblox's", name.text),
                };
                self.diags.push(
                    Diagnostic::new(name.span, why)
                        .help("name this module another way, after `as`"),
                );
                return;
            }
            None => {}
        }
        if items.is_empty() {
            // Read with its own types (`crate::modules`): it must be there.
            let lib = api
                .library_index
                .get(&name.text)
                .map(|&l| &api.libraries[l]);
            let why = match lib {
                Some(lib) => lib.left_out.get("").cloned(),
                None => Some(format!("`{path}` is not in the game's place/ folder")),
            };
            if let Some(why) = why {
                let file = path.trim_start_matches("@game/");
                let help = if why.ends_with("only a ModuleScript is used") {
                    format!(
                        "a Script runs by itself as the place starts; what the game calls of it goes in a ModuleScript, place/{file}.luau"
                    )
                } else {
                    format!(
                        "its Luau goes in place/{file}.luau; or say what the game uses of it in a block: `use \"{path}\" as {} {{ fn init() }}`",
                        name.text
                    )
                };
                self.diags.push(Diagnostic::new(span, why).help(help));
            }
            return;
        }
        let lib = api
            .library_index
            .get(&name.text)
            .map(|&l| &api.libraries[l]);
        let mut seen: Vec<&str> = Vec::new();
        for item in items {
            match item {
                tree::LuauItem::Let(n, t) => {
                    let ty = self.ty(*t);
                    self.luau_type(ty, *t);
                    if seen.contains(&n.text.as_str()) {
                        self.error(n.span, format!("`{}` is already named here", n.text));
                    }
                    seen.push(&n.text);
                }
                tree::LuauItem::Fn(f) => {
                    if !self.not_operator(&f.name) {
                        continue;
                    }
                    if seen.contains(&f.name.text.as_str()) {
                        self.error(
                            f.name.span,
                            format!("`{}` is already named here", f.name.text),
                        );
                    }
                    seen.push(&f.name.text);
                    if let Some(g) = f.generics.first() {
                        self.planned(g.name.span, "a generic function of a Luau module");
                        continue;
                    }
                    if let Some(b) = &f.body {
                        self.diags.push(
                            Diagnostic::new(b.span, "a function of a Luau module has no body here: its body is the module's")
                                .help(format!("write what it takes and gives: `fn {}(...) -> ...`", f.name.text)),
                        );
                        continue;
                    }
                    for p in &f.params {
                        if p.is_self {
                            self.error(p.name.span, "a function of a Luau module is called on the module, with no `self`");
                            continue;
                        }
                        let Some(t) = p.ty else {
                            self.error(p.name.span, format!("`{}` needs its type", p.name.text));
                            continue;
                        };
                        let ty = self.ty(t);
                        self.luau_type(ty, t);
                        if let Some(d) = p.default {
                            let at = self.tree.expr(d).span;
                            self.error(
                                at,
                                "a value a Luau module's function takes has no default here",
                            );
                        }
                    }
                    if let Some(t) = f.ret {
                        let ty = self.ty(t);
                        self.luau_type(ty, t);
                    }
                    // Two files that use one module must say the same of a function.
                    let mine = crate::modules::sig_of(self.tree, f);
                    if let Some(lib) = lib
                        && let Some((_, theirs)) =
                            lib.functions.iter().find(|(n, _)| *n == f.name.text)
                        && mine.as_ref().is_some_and(|m| m != theirs)
                    {
                        self.error(
                            f.name.span,
                            format!(
                                "`{}.{}` is declared another way in another file",
                                name.text, f.name.text
                            ),
                        );
                    }
                }
            }
        }
    }

    /// A type a Luau module's function takes or gives must be one Luau holds
    /// as Rivet does: not a struct, enum or set of Rivet's, nor a Result.
    fn luau_type(&mut self, ty: TypeId, at: tree::TypeId) {
        if let Some(t) = self.rivets_own(ty) {
            let at = self.tree.ty(at).span;
            let shown = self.name_of(t);
            self.diags.push(
                Diagnostic::new(at, format!("a Luau module takes and gives Luau's own values, and {shown} is Rivet's"))
                    .help("use numbers, strings, bools, buffers, Instances, Roblox's types and enums, lists, maps, tuples, functions of these, and `any`"),
            );
        }
    }

    /// The first part of a type that is Rivet's own, kept in Luau as Rivet
    /// chooses: a struct, enum or set, a Result, a type parameter.
    fn rivets_own(&self, ty: TypeId) -> Option<TypeId> {
        match self.p.types.get(ty) {
            Ty::Optional(t) | Ty::List(t) => self.rivets_own(*t),
            Ty::Map(k, v) => self.rivets_own(*k).or_else(|| self.rivets_own(*v)),
            Ty::Tuple(ts) => ts.iter().find_map(|&t| self.rivets_own(t)),
            Ty::Fn(ps, r) => ps
                .iter()
                .find_map(|&t| self.rivets_own(t))
                .or_else(|| self.rivets_own(*r)),
            Ty::Struct(..)
            | Ty::OwnEnum(..)
            | Ty::Set(_)
            | Ty::Result(..)
            | Ty::Tag(_)
            | Ty::Entity(_)
            | Ty::Kids(_)
            | Ty::Param(_) => Some(ty),
            _ => None,
        }
    }

    /// `use shop.{price, Item}` at one stage: types, functions, or values.
    /// Values come in where the line is, so a value from a file that runs
    /// later is an error; types and functions are known everywhere.
    fn import(&mut self, id: StmtId, stage: Stage) {
        let StmtKind::Decl { decl, mods, .. } = &self.tree.stmt(id).kind else {
            return;
        };
        let span = self.tree.stmt(id).span;
        let (path, kind) = match decl {
            DeclKind::Use { path, kind } => (path, kind),
            DeclKind::RunLuau { path } => {
                if stage == Stage::Values {
                    if !mods.is_empty() {
                        self.error(mods[0].span, "`use` takes no words before it");
                    }
                    if !path.starts_with("@game/") {
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                "a Luau module of the place is named by its path from `@game/`",
                            )
                            .help("as in `use \"@game/ServerScriptService/RoundHandler\"`"),
                        );
                    } else if self.p.runs.contains(path) {
                        self.error(span, format!("`{path}` is already run above"));
                    } else {
                        self.p.runs.push(path.clone());
                    }
                }
                return;
            }
            DeclKind::UseLuau { path, name, items } => {
                self.pkg_uses[self.cur].insert(name.text.clone());
                if stage == Stage::Values {
                    if !mods.is_empty() {
                        self.error(mods[0].span, "`use` takes no words before it");
                    }
                    self.luau_module(path, name, items, span);
                }
                return;
            }
            _ => return,
        };
        if stage == Stage::Values && !mods.is_empty() {
            self.error(mods[0].span, "`use` takes no words before it");
        }
        let module: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
        let path_span = path[0].span.to(path[path.len() - 1].span);
        // `use astar`: a Luau package, a library of this file from here on.
        if let Some(lib) = self.pkg_lib(module[0])
            && let Some(&l) = api().library_index.get(lib.as_str())
            && api().libraries[l].package
            && (self.parts[self.cur].root.is_empty() || !self.parts[self.cur].scope.is_empty())
        {
            let alias = module[0].to_string();
            match kind {
                tree::UseKind::Plain if module.len() == 1 => {
                    self.pkg_uses[self.cur].insert(lib);
                }
                _ if stage == Stage::Values => {
                    self.diags.push(
                        Diagnostic::new(
                            path_span,
                            format!("`{alias}` is a Luau package, used whole"),
                        )
                        .help(format!("write `use {alias}`, then `{alias}.name`")),
                    );
                }
                _ => {}
            }
            return;
        }
        if stage == Stage::Values
            && let [name] = module.as_slice()
            && !self.parts.iter().any(|p| p.module == *name)
            && let Some(c) = api().class(name)
            && api().classes[c].service
        {
            let d = Diagnostic::new(
                span,
                format!("`{name}` is a Roblox service, which needs no `use`: every file has it"),
            )
            .help(format!(
                "take the line away, and write `{name}` where it is used"
            ));
            self.diags.push(d);
            return;
        }
        // A Rivet package's own name for another Rivet package reads that
        // package's files, by its folder.
        let module = match self.parts[self.cur].scope.get(module[0]) {
            Some(crate::packages::Named::Rivet(folder)) => {
                let mut m = folder.clone();
                for rest in &module[1..] {
                    m.push('.');
                    m.push_str(rest);
                }
                m
            }
            // The framework is every package's as it is the game's, and a
            // package's `lib.rivet` goes by the package's name.
            _ if module[0] == crate::framework::NAME => module.join("."),
            _ => {
                let root = &self.parts[self.cur].root;
                match (root.strip_suffix('.'), module.as_slice()) {
                    (Some(package), ["lib"]) => package.to_string(),
                    _ => format!("{root}{}", module.join(".")),
                }
            }
        };
        let tree::UseKind::Names(names) = kind else {
            if stage == Stage::Values {
                let d = Diagnostic::new(
                    span,
                    format!("planned, not built yet: `use {module}` alone, with `{module}.name` after it"),
                )
                .help(format!("name what this file uses: `use {module}.{{name}}`"));
                self.diags.push(d);
            }
            return;
        };
        let Some(from) = self.parts.iter().position(|p| p.module == module) else {
            if stage == Stage::Values {
                let d = Diagnostic::new(
                    path_span,
                    format!("no file `{}.rivet` here", module.replace('.', "/")),
                );
                let d = Self::always_there(d, &module, span);
                self.diags.push(d);
            }
            return;
        };
        if from == self.cur {
            if stage == Stage::Values {
                self.error(path_span, "a file can't use itself");
            }
            return;
        }
        for used in names {
            let (n, here) = (&used.name, used.here());
            let found = match stage {
                Stage::Types => match self.top_of(from).get(&n.text) {
                    Some(
                        b @ (Binding::Struct(_)
                        | Binding::Enum(_)
                        | Binding::Alias(_)
                        | Binding::Trait(_)),
                    ) => Some(*b),
                    _ => None,
                },
                Stage::Fns => match self.top_of(from).get(&n.text) {
                    Some(b @ Binding::Fn(_)) => Some(*b),
                    _ => None,
                },
                Stage::Values => self.scope_of(from).get(&n.text).map(|&l| Binding::Local(l)),
            };
            if let Some(b) = found {
                self.names.uses.push((n.span, sym_of(b)));
                if used.called.is_some() {
                    self.names.uses.push((here.span, sym_of(b)));
                }
            }
            let public = self.declared[from].get(&n.text).map(|d| d.1);
            // Known before any default is worked out, which may read a `let`
            // of another file. The first of two files' names stays, and the
            // values' stage says that there are two.
            if stage == Stage::Types
                && public == Some(true)
                && !self.declared[self.cur].contains_key(&here.text)
            {
                self.brought
                    .entry((self.cur, here.text.clone()))
                    .or_insert((from, n.text.clone()));
            }
            if stage == Stage::Values {
                let file = self.file_name(from);
                match public {
                    None => {
                        let near = Self::nearest(
                            &n.text,
                            self.declared[from]
                                .iter()
                                .filter(|(_, d)| d.1)
                                .map(|(k, _)| k.as_str()),
                        );
                        let mut d = Diagnostic::new(n.span, format!("{file} has no `{}`", n.text));
                        if let Some(near) = near {
                            d = d.did_you_mean(&near);
                            self.use_near.insert((self.cur, near));
                        }
                        if used.called.is_some() {
                            self.use_near.insert((self.cur, here.text.clone()));
                        }
                        self.diags.push(d);
                        continue;
                    }
                    Some(false) => {
                        self.diags.push(
                            Diagnostic::new(n.span, format!("`{}` is not `pub` in {file}", n.text))
                                .help("mark it `pub` there for other files to use it"),
                        );
                        continue;
                    }
                    Some(true) => {}
                }
                if self.declared[self.cur].contains_key(&here.text) {
                    let msg = format!("`{}` is already a name in this file", here.text);
                    self.taken_name(used, msg, &module, from);
                    continue;
                }
                let key = (self.cur, here.text.clone());
                match self.brought.get(&key).cloned() {
                    // Another file's of the same name, which came first.
                    Some((other, name)) if (other, &name) != (from, &n.text) => {
                        let msg = format!(
                            "`{}` is {}'s here already, by a `use` above",
                            here.text,
                            self.file_name(other)
                        );
                        self.taken_name(used, msg, &module, from);
                        continue;
                    }
                    Some(_) => {}
                    None => _ = self.brought.insert(key, (from, n.text.clone())),
                }
                let already = match (self.top.get(&here.text), self.top_of(from).get(&n.text)) {
                    (Some(Binding::Fn(a)), Some(Binding::Fn(b))) => a == b,
                    (Some(Binding::Struct(a)), Some(Binding::Struct(b))) => a == b,
                    (Some(Binding::Enum(a)), Some(Binding::Enum(b))) => a == b,
                    (Some(Binding::Alias(a)), Some(Binding::Alias(b))) => a == b,
                    (Some(Binding::Trait(a)), Some(Binding::Trait(b))) => a == b,
                    _ => false,
                };
                if already {
                    continue;
                }
                match found {
                    Some(Binding::Local(l)) => {
                        if self.scopes[0].contains_key(&here.text) {
                            let msg = format!("`{}` is already a name in this file", here.text);
                            self.error(here.span, msg);
                        } else {
                            self.scopes[0].insert(here.text.clone(), l);
                        }
                    }
                    _ => {
                        self.diags.push(
                            Diagnostic::new(
                                n.span,
                                format!("`{}` is set when {file} runs, which is after this file", n.text),
                            )
                            .help("a file runs after the files it uses; in a circle of `use`s only functions, structs and enums go both ways"),
                        );
                        // Its uses in this file say nothing more.
                        self.use_near.insert((self.cur, here.text.clone()));
                    }
                }
                continue;
            }
            if let Some(b) = found
                && !self.declared[self.cur].contains_key(&here.text)
            {
                // The first of two files' names stays, and the values' stage
                // says that there are two.
                let key = (self.cur, here.text.clone());
                let first = self
                    .brought
                    .entry(key)
                    .or_insert_with(|| (from, n.text.clone()));
                if (first.0, &first.1) == (from, &n.text) {
                    self.top.insert(here.text.clone(), b);
                }
            }
        }
    }

    /// Brings in each file's `use`d names of one stage.
    fn imports(&mut self, stage: Stage) {
        for &id in &self.tree.top {
            // A Luau module of the place too, whose types a function's
            // signature may name.
            if let StmtKind::Decl {
                decl: DeclKind::Use { .. } | DeclKind::UseLuau { .. },
                ..
            } = &self.tree.stmt(id).kind
            {
                let m = self.module_of(self.tree.stmt(id).span);
                self.enter(m);
                self.import(id, stage);
            }
        }
    }

    // ---- Messages ----

    fn error(&mut self, span: Span, msg: impl Into<String>) {
        self.diags.push(Diagnostic::new(span, msg));
    }

    /// A Roblox callback, read or set: those Rivet has a form for name it,
    /// and the rest are planned.
    fn callback(&mut self, span: Span, name: &str) {
        let (msg, help) = match name {
            "OnServerInvoke" => (
                "Roblox's `OnServerInvoke` is a `server remote fn` that gives back a value, which checks what the client sends",
                "`server remote fn buy(player: Player, item: string) -> bool { ... }`, called on a client as `await buy(item)`",
            ),
            "OnClientInvoke" => (
                "Roblox's `OnClientInvoke` has no form in Rivet: the server would wait on a client, which could keep it waiting forever",
                "the server sends with a `client remote fn`, and the client answers with a `server remote fn` of its own",
            ),
            "ProcessReceipt" => (
                "Roblox's `ProcessReceipt` is `@product` before a `server remote fn`, which gives each purchase exactly once",
                "`@product(\"250 seeds\", robux: 25)` before `server remote fn seed_pack(player: Player, garden: Garden)`",
            ),
            "OnInvoke" => (
                "Roblox's `OnInvoke` is a function call in Rivet: a file's `pub fn` is called from any other file on its side",
                "`use shop.{buy}`, then `buy(item)`",
            ),
            _ => {
                self.planned(span, &format!("Roblox's callback `{name}`"));
                return;
            }
        };
        self.diags.push(Diagnostic::new(span, msg).help(help));
    }

    /// A type as this file calls it, for a message.
    fn name_of(&self, ty: TypeId) -> String {
        self.p.types.name_in(ty, self.cur)
    }

    /// Rivet text for an expression, for a message.
    fn text_of(&self, e: ExprId) -> String {
        crate::syntax::print::print_expr(self.tree, e)
    }

    /// Whether `!` or `?.` can follow the expression's text as it is.
    fn postfix(&self, e: ExprId) -> bool {
        matches!(
            self.tree.expr(e).kind,
            ExprKind::Name(_)
                | ExprKind::SelfValue
                | ExprKind::Call(..)
                | ExprKind::Index(..)
                | ExprKind::Field(..)
                | ExprKind::OptField(..)
                | ExprKind::Unwrap(_)
        )
    }

    /// How the code here leaves when a value is nil: `?? continue` in a
    /// loop, `?? return` with what the function gives back, `!` in a test,
    /// where a nil is a failure.
    fn leave_here(&self) -> Leave {
        let ctx = self.fns.last().unwrap();
        if self.in_test {
            return Leave::Stop;
        }
        if ctx.defer {
            return Leave::IfLet;
        }
        if ctx.loops > 0 {
            return Leave::Or("continue");
        }
        let Some(ret) = ctx.ret else {
            return Leave::IfLet;
        };
        match self.p.types.get(self.p.types.base(ret)) {
            Ty::Unit => Leave::Or("return"),
            Ty::Optional(_) => Leave::Or("return nil"),
            Ty::Bool => Leave::Or("return false"),
            Ty::Int | Ty::Number => Leave::Or("return 0"),
            Ty::String | Ty::Rich => Leave::Or("return \"\""),
            _ => Leave::IfLet,
        }
    }

    /// `let root = root_of(player) ?? return`, or what fits `leave`.
    fn handled(name: &str, value: &str, postfix: bool, leave: Leave) -> String {
        match leave {
            Leave::Stop if postfix => format!("let {name} = {value}!"),
            Leave::Stop => format!("let {name} = ({value})!"),
            Leave::Or(how) => format!("let {name} = {value} ?? {how}"),
            Leave::IfLet => format!("if let {name} = {value} {{ ... }}"),
        }
    }

    /// A name for what an expression gives: `Lid` for `chest.Lid`.
    fn name_for(&self, e: ExprId) -> String {
        let word = match &self.tree.expr(e).kind {
            ExprKind::Field(_, f) | ExprKind::OptField(_, f) => f.text.clone(),
            // `Keeper.of(ana)` gives a keeper.
            ExprKind::Call(callee, _) => match &self.tree.expr(*callee).kind {
                ExprKind::Field(of, f) if f.text == "of" => {
                    return self.name_for(*of);
                }
                _ => String::new(),
            },
            ExprKind::Name(n) => n.clone(),
            ExprKind::AsOpt(_, t) | ExprKind::As(_, t) => match &self.tree.ty(*t).kind {
                TypeKind::Path(path, _) => path.last().map_or(String::new(), |n| n.text.clone()),
                _ => String::new(),
            },
            _ => String::new(),
        };
        let mut out = String::new();
        for (i, ch) in word.chars().enumerate() {
            if ch.is_uppercase() && i > 0 {
                out.push('_');
            }
            out.extend(ch.to_lowercase());
        }
        if out.is_empty() || crate::syntax::lexer::keywords().any(|k| k == out) {
            "value".to_string()
        } else {
            out
        }
    }

    /// What a value that may be nil is called in a message, `root` or
    /// `player.Character`, and how to handle its nil: where the `let` that
    /// made it is, or before this line. `member` is the field or method read
    /// through it here; `through` says `?.` fits, since what it gives may be
    /// nil too. `None` once the name was told: the fix is in one place, so
    /// one message says it.
    fn nil_note(
        &mut self,
        o: TExprId,
        tree_o: Option<ExprId>,
        member: Option<&str>,
        through: bool,
    ) -> Option<(String, String)> {
        let leave = self.leave_here();
        if let TExprKind::Local(l) = self.p.expr(o).kind {
            // A name of the file's top, read in a function: its nil is handled
            // there, once in each, since a block round its `let` would hold
            // it alone.
            let inside = self.fns.len() > 1 && self.scopes[0].values().any(|x| *x == l);
            let told = if inside {
                let f = self.fns.iter().rev().find_map(|c| c.id);
                !self.too_wide.insert((f, format!("nil {l}")))
            } else {
                !self.nil_told.insert(l)
            };
            if told {
                return None;
            }
            let local = &self.p.locals[l as usize];
            let name = local.name.clone();
            let subject = format!("`{name}`");
            let made = self.made_by.get(&l).filter(|_| !local.mutable && !inside);
            if let Some(&(value, made)) = made {
                // An Instance of a kind too wide for what is read of it.
                if let Some(line) = member.and_then(|m| self.asked_for(o, tree_o, m)) {
                    return Some((subject, line));
                }
                if self.expected_there(&name, value, self.p.expr(o).span) {
                    let sure =
                        Self::handled(&name, &self.text_of(value), self.postfix(value), made);
                    return Some((
                        subject,
                        format!(
                            "`expect` doesn't make `{name}` sure: write `{sure}`, which stops the test at a nil, and leave that `expect` out"
                        ),
                    ));
                }
                let fix = Self::handled(&name, &self.text_of(value), self.postfix(value), made);
                return Some((
                    subject,
                    format!("handle the nil where `{name}` is made: `{fix}`"),
                ));
            }
            // `if winner != nil` makes a `let` sure, and not a `var`.
            if self.was_asked(&name) {
                return Some((
                    subject,
                    format!(
                        "a `var` can change after the test, so it isn't sure: `if let {name} = {name} {{ ... }}`"
                    ),
                ));
            }
            let leave = if local.mutable { Leave::IfLet } else { leave };
            let fix = Self::handled(&name, &name, true, leave);
            return Some((subject, format!("handle the nil first: `{fix}`")));
        }
        // What a block gives comes with no code of its own.
        let Some(t) = tree_o.or_else(|| self.written_at(self.p.expr(o).span)) else {
            return Some((
                "this".into(),
                "say what it is for a nil: `value ?? other`".into(),
            ));
        };
        let text = self.text_of(t);
        let subject = if text.chars().count() <= 40 {
            format!("`{text}`")
        } else {
            "this".to_string()
        };
        // `if goal.cover != nil`: what it holds can change after the test.
        if self.was_asked(&text) {
            let name = self.name_for(t);
            return Some((
                subject,
                format!(
                    "a field can change after the test, so it isn't sure: name it first, `let {name} = {text}`, and test `{name}`"
                ),
            ));
        }
        if let Some(member) = member
            && self.postfix(t)
        {
            if matches!(leave, Leave::Stop) {
                let help = format!("a test stops on a nil with `!`: `{text}!.{member}`");
                return Some((subject, help));
            }
            if through {
                let help = format!("read through the nil with `?.`: `{text}?.{member}`");
                return Some((subject, help));
            }
        }
        let fix = Self::handled(&self.name_for(t), &text, self.postfix(t), leave);
        Some((subject, format!("handle the nil first: `{fix}`")))
    }

    /// A number or string written out, of type `ty`, where `hint` is
    /// wanted: the distinct type wanted, `Coins`, when it is made of `ty`'s
    /// kind; `ty` otherwise.
    fn written_as(&self, ty: TypeId, hint: Option<TypeId>) -> TypeId {
        let Some(want) = hint.map(|h| self.p.types.strip_optional(h)) else {
            return ty;
        };
        match self.p.types.get(want) {
            Ty::Distinct(_) if self.p.types.fits(ty, self.p.types.base(want)) => want,
            _ => ty,
        }
    }

    /// Whether `e` is a number written out, `5` or `-2.5`, which takes the
    /// kind of number beside it: `coins + 5`.
    fn written_number(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::Number(_) => true,
            TExprKind::Neg(x) => matches!(self.p.expr(*x).kind, TExprKind::Number(_)),
            _ => false,
        }
    }

    fn err_expr(&mut self, span: Span) -> TExprId {
        self.p.add(TExprKind::Error, ERROR, span)
    }

    /// Checks that `e` fits `want`, with a message naming both if not.
    fn expect(&mut self, e: TExprId, want: TypeId) {
        self.expect_from(e, want, None)
    }

    /// `expect`, knowing the code `e` was checked from, so a help can
    /// show it changed.
    fn expect_from(&mut self, e: TExprId, want: TypeId, from: Option<ExprId>) {
        let ty = self.p.expr(e).ty;
        if !self.p.types.fits(ty, want) {
            let span = self.p.expr(e).span;
            let (wants, is) = (self.name_of(want), self.name_of(ty));
            if wants == is {
                let msg = format!("expected {wants}, and this is another {is}");
                self.diags.push(
                    Diagnostic::new(span, msg)
                        .help("two types have this name: give one of the game's another"),
                );
                return;
            }
            if matches!(self.p.types.get(want), Ty::Block(_))
                && let Some(d) = from.and_then(|f| self.given_block(f))
            {
                self.diags.push(d);
                return;
            }
            let mut d = Diagnostic::new(span, format!("expected {wants}, and this is {is}"));
            if let Some(help) = self.two_of_a_name(want, ty) {
                self.diags.push(d.help(help));
                return;
            }
            let inner = self.p.types.strip_optional(ty);
            let wanted = self.p.types.strip_optional(want);
            if matches!(self.p.types.get(wanted), Ty::Distinct(_))
                && self
                    .p
                    .types
                    .fits(self.p.types.base(inner), self.p.types.base(wanted))
                && inner != ERROR
            {
                let text = from
                    .map(|f| self.text_of(f))
                    .filter(|t| t.chars().count() <= 30);
                let what = match text {
                    Some(t) if from.is_some_and(|f| self.postfix(f)) => t,
                    Some(t) => format!("({t})"),
                    None => "x".to_string(),
                };
                d = d.help(format!(
                    "{} is a kind of its own: if this is one, say so, `{what} as {}`",
                    self.name_of(wanted),
                    self.name_of(wanted)
                ));
            } else if let Some(help) = self.for_a_nil(e, from, want) {
                d = d.help(help);
            } else if self.p.types.fits(inner, want) {
                match self.nil_note(e, from, None, false) {
                    Some((_, help)) => d = d.help(help),
                    None => return,
                }
            } else if let Some(help) = from
                .or_else(|| self.written_at(span))
                .and_then(|f| self.fit_help(e, f, want).or_else(|| self.unquoted(f, want)))
            {
                d = d.help(help);
            } else if let (Ty::Class(have), Ty::Class(need)) =
                (self.p.types.get(inner), self.p.types.get(want))
                && api().is_a(*need as usize, *have as usize)
            {
                let need = self.name_of(want);
                d = d.help(format!(
                    "it may be another kind of {}: check with `as? {need}`, as in `{}`",
                    self.name_of(inner),
                    self.sure_line(&slips::snake(&need), &format!("x as? {need}"))
                ));
            }
            self.diags.push(d);
        }
    }

    fn expr_to(&mut self, id: ExprId, want: TypeId) -> TExprId {
        let e = self.expr(id, Some(want));
        // A string where a `Rich` is wanted is shown as itself: its tags as
        // text.
        if self.wants_rich(Some(want)) && self.p.expr(e).ty == STRING {
            return self.escaped(e);
        }
        // A game's line where a `Rich` is wanted is shown in its reader's
        // language.
        if self.wants_rich(Some(want))
            && let Some(shown) = self.shown_line(e)
        {
            return shown;
        }
        self.expect_from(e, want, Some(id));
        e
    }

    /// How to turn a value into the type wanted, where one change does it:
    /// `//` for a division of ints, `.Position` for a CFrame's place, a
    /// case for a string that names one.
    fn fit_help(&self, e: TExprId, from: ExprId, want: TypeId) -> Option<String> {
        let ty = self.p.expr(e).ty;
        // What fits `User` fits a `User?`.
        let want = self.p.types.strip_optional(want);
        let text = self.text_of(from);
        match (self.p.types.get(ty), self.p.types.get(want)) {
            (Ty::Number, Ty::Int) => Some(match &self.tree.expr(from).kind {
                ExprKind::Number(n, _) if n.is_finite() => {
                    let (low, high) = (n.floor(), n.ceil());
                    format!(
                        "an int has no fraction: `{}` or `{}`",
                        crate::syntax::print::number(low, true),
                        crate::syntax::print::number(high, true)
                    )
                }
                ExprKind::Binary(tree::BinOp::Div, a, b) => format!(
                    "`/` always gives a number; `//` divides ints into an int: `{} // {}`",
                    self.text_of(*a),
                    self.text_of(*b)
                ),
                _ => format!(
                    "a number may have a fraction: make it whole with `math.round({text})`, `math.floor` or `math.ceil`"
                ),
            }),
            (Ty::Data(have, _), Ty::Data(need, _))
                if api().datatypes[*have as usize].name == "CFrame"
                    && api().datatypes[*need as usize].name == "Vector3"
                    && self.postfix(from) =>
            {
                Some(format!(
                    "a CFrame's place is its `Position`: `{text}.Position`"
                ))
            }
            // A chat message's `Text` is rich text: a player's `<` is `&lt;`
            // in it.
            (Ty::Rich, Ty::String) => Some(
                "a `Rich` holds tags and escapes (`&lt;` for `<`), so it goes where rich text is shown: a `Rich`, a label's `Text`, `DisplaySystemMessage`".to_string(),
            ),
            (Ty::OwnEnum(e, _), Ty::String) if self.p.texts.contains(e) => Some(format!(
                "a game's line is shown where a `Rich` goes, in its reader's language: take a `Rich` here, or write `{text}.text(language)`"
            )),
            (Ty::String, _) => {
                let ExprKind::String(s) = &self.tree.expr(from).kind else {
                    return self.fits_when(ty, want, from);
                };
                let Some(cases) = self.case_names(want) else {
                    return self.unquoted(from, want).or_else(|| self.fits_when(ty, want, from));
                };
                let near = Self::nearest(s, cases.iter().map(String::as_str))
                    .or_else(|| cases.first().cloned())?;
                Some(format!(
                    "a case of {} is written with a dot: `.{near}`",
                    self.name_of(want)
                ))
            }
            _ => self.fits_when(ty, want, from),
        }
    }

    /// What an empty list, map or set needs: its type, written after the
    /// name of the `let` it starts, if it starts one.
    fn empty_needs(&self, span: Span, ty: &str, empty: &str) -> String {
        let what = match empty {
            "[]" => "list",
            "[:]" => "map",
            _ => "set",
        };
        let named = match &self.naming {
            Some((at, words)) if *at == span => words.clone(),
            _ => match what {
                "list" => "let names".to_string(),
                "map" => "let scores".to_string(),
                _ => "let seen".to_string(),
            },
        };
        format!("an empty {what} needs its type: `{named}: {ty} = {empty}`")
    }

    /// A number or bool written as a string where one is wanted: `"47"`.
    fn unquoted(&self, e: ExprId, want: TypeId) -> Option<String> {
        let ExprKind::String(s) = &self.tree.expr(e).kind else {
            return None;
        };
        let fits = match self.p.types.get(want) {
            Ty::Int => s.parse::<i64>().is_ok(),
            Ty::Number => s.parse::<f64>().is_ok_and(f64::is_finite),
            Ty::Bool => s == "true" || s == "false",
            _ => false,
        };
        fits.then(|| {
            let what = self.name_of(want);
            let a = if what == "int" { "an" } else { "a" };
            format!("{a} {what} is written without quotes: `{s}`")
        })
    }

    /// The case names of an enum, Rivet's or Roblox's, with no values.
    fn case_names(&self, ty: TypeId) -> Option<Vec<String>> {
        match self.p.types.get(ty) {
            Ty::OwnEnum(e, _) => Some(
                self.p.enums[*e as usize]
                    .cases
                    .iter()
                    .map(|c| c.name.clone())
                    .collect(),
            ),
            Ty::Enum(e) => Some(
                api().enums[*e as usize]
                    .items
                    .iter()
                    .map(|(n, _)| n.clone())
                    .collect(),
            ),
            _ => None,
        }
    }

    // ---- Names ----

    fn lookup(&self, name: &str) -> Option<Binding> {
        for scope in self.scopes.iter().rev() {
            if let Some(&l) = scope.get(name) {
                return Some(Binding::Local(l));
            }
        }
        self.top.get(name).copied()
    }

    /// Notes what a name read in the code means, for the editor.
    fn saw(&mut self, id: ExprId) {
        let e = self.tree.expr(id);
        let ExprKind::Name(name) = &e.kind else {
            return;
        };
        if let Some(b) = self.lookup(name) {
            self.names.uses.push((e.span, sym_of(b)));
        }
        if self.names.asks(e.span) {
            let mut seen = Vec::new();
            for scope in self.scopes.iter().rev() {
                seen.extend(scope.iter().map(|(n, &l)| (n.clone(), Sym::Local(l))));
            }
            seen.extend(self.top.iter().map(|(n, &b)| (n.clone(), sym_of(b))));
            self.names.scope = Some((Wanted::Value, seen));
        }
    }

    /// Notes what a name after a `.` belongs to, for the editor.
    fn member(&mut self, span: Span, r: Recv) {
        self.names.members.push((span, r));
    }

    fn new_local(&mut self, name: &str, ty: TypeId, mutable: bool, span: Span) -> LocalId {
        let id = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: name.to_string(),
            ty,
            mutable,
            span,
            side: Side::Both,
            made: Made::No,
        });
        if name != "_" {
            self.scopes.last_mut().unwrap().insert(name.to_string(), id);
        }
        id
    }

    /// The known name closest in spelling to a mistyped one, if any is close.
    /// Case counts only between names equally close: `helpr` is `helper`
    /// before `Helper`.
    fn nearest<'n>(wrong: &str, known: impl Iterator<Item = &'n str>) -> Option<String> {
        nearest_name(wrong, known)
    }

    fn unknown_name(&mut self, name: &str, span: Span) -> TExprId {
        let api = api();
        let locals: Vec<String> = self
            .scopes
            .iter()
            .flat_map(|s| s.keys().cloned())
            .chain(self.top.keys().cloned())
            .collect();
        let near = Self::nearest(
            name,
            locals
                .iter()
                .map(String::as_str)
                .chain(Builtin::ALL.iter().map(|b| b.name()))
                .chain(["assert"])
                .chain(
                    api.classes
                        .iter()
                        .filter(|c| c.service || c.creatable)
                        .map(|c| c.name.as_str()),
                )
                .chain(api.datatypes.iter().map(|d| d.name.as_str()))
                .chain(api.libraries.iter().map(|l| l.name.as_str()))
                .chain([
                    "workspace",
                    "game",
                    "Enum",
                    "after",
                    "every",
                    "spawn",
                    "defer",
                    "client",
                    "test",
                    "bench",
                    "story",
                ]),
        );
        // What a slip already told says nothing more: a name a mistaken
        // `use` would bring, a product's saved struct it doesn't take.
        let fn_name = self
            .fns
            .iter()
            .rev()
            .find_map(|c| c.id)
            .map(|f| self.p.fns[f as usize].name.clone());
        if self.use_near.contains(&(self.cur, name.to_string()))
            || fn_name.is_some_and(|f| self.promised.contains(&(self.cur, f, name.to_string())))
        {
            return self.err_expr(span);
        }
        if let Some(d) = self.block_word(name, span) {
            self.diags.push(d);
            return self.err_expr(span);
        }
        let mut d = Diagnostic::new(span, format!("no name `{name}` here"));
        let elsewhere = self.elsewhere(name);
        // The file whose name a default reads, and its name there.
        let given = match self.brought.get(&(self.cur, name.to_string())) {
            Some(theirs) => Some(theirs.clone()),
            None if self.declared[self.cur].contains_key(name) => {
                Some((self.cur, name.to_string()))
            }
            None => None,
        };
        let package = self
            .pkg_lib(name)
            .and_then(|n| api.library_index.get(n.as_str()))
            .is_some_and(|&l| api.libraries[l].package);
        if package {
            d = Diagnostic::new(
                span,
                format!("`{name}` is a package of this game, not used here"),
            )
            .help(format!("write `use {name}` at the top of this file"))
            .fix(Fix::Use(name.to_string()));
        } else if roblox::plugin_base().globals.contains_key(name)
            && !api.globals.contains_key(name)
            || roblox::plugin_base().class(name).is_some() && api.class(name).is_none()
        {
            d = Diagnostic::new(span, format!("`{name}` is there only in a Studio plugin"))
                .help(PLUGIN_HELP);
        } else if self.below.iter().any(|n| n == name) {
            d = d.help(format!(
                "`{name}` is made further down: a function inside a block is called after it"
            ));
        } else if self.in_defaults
            && let Some((m, theirs)) = given
        {
            let has = |is: &dyn Fn(&DeclKind) -> bool| {
                self.tree.top.iter().any(|&s| {
                    let st = self.tree.stmt(s);
                    matches!(&st.kind, StmtKind::Decl { decl, .. } if is(decl))
                        && self.module_of(st.span) == m
                })
            };
            let changes = has(&|d| matches!(d, DeclKind::Var { name: n, .. } if n.text == theirs));
            let msg = if changes {
                format!("a default can't read `{name}`, a `var`, which changes")
            } else if has(&|d| matches!(d, DeclKind::Fn(f) if f.name.text == theirs)) {
                format!("a default can't call `{name}`, a function of this game")
            } else {
                format!("a default can't read `{name}`, whose value isn't written out")
            };
            d = Diagnostic::new(span, msg).help(match self.unwritten_let(m, &theirs, 0) {
                Some(n) => format!(
                    "`{n}` in it isn't. A default reads a `let` whose value is a number, a string or a bool written out, or worked out from such `let`s: write the value here, or give it where the struct is made"
                ),
                None => DEFAULT_READS.to_string(),
            });
        } else if let Some(decl) = self.below_here(name, span) {
            let f = self.fns.iter().rev().find_map(|c| c.id);
            d = match f {
                Some(f) => Diagnostic::new(
                    span,
                    format!("`{name}` is made further down, and a function reads only the top-level names made above it"),
                )
                .help(format!("move `{decl}` above `fn {}`", self.p.fns[f as usize].name)),
                None => Diagnostic::new(
                    span,
                    format!("`{name}` is made further down, and the top level runs in order"),
                )
                .help(format!("move `{decl}` above this line")),
            };
            self.below_reads
                .push((self.diags.len(), name.to_string(), f));
        } else if let Some(help) = elsewhere {
            d = d.help(help);
        } else if let Some(other) = self.other_name(name, span) {
            d = other.coded("no-name");
        } else if let Some((_, says, help)) = LUAU_HABITS.iter().find(|(n, ..)| *n == name) {
            d = Diagnostic::new(span, *says);
            if !help.is_empty() {
                d = d.help(*help);
            }
        } else if let Some(near) = near {
            let a_type = match self.top.get(&near) {
                Some(Binding::Struct(_) | Binding::Enum(_)) => true,
                Some(_) => false,
                None => api.class(&near).is_some() || api.datatype_index.contains_key(&near),
            };
            if a_type && near.to_lowercase() == name && name != near {
                d = d.help(format!(
                    "`{near}` is a type: a value of it is named first, as a function's value `{name}: {near}` or with `let {name} = ...`"
                ));
            } else {
                d = d.did_you_mean(&near);
            }
        }
        self.diags.push(d);
        self.err_expr(span)
    }

    /// A top-level `let` or `var` of this file made below `at`, as its
    /// line starts: `client let feed`.
    fn below_here(&self, name: &str, at: Span) -> Option<String> {
        let (made, _) = self.declared[self.cur].get(name)?;
        if made.start <= at.start {
            return None;
        }
        self.tree.top.iter().find_map(|&id| {
            let StmtKind::Decl { decl, mods, .. } = &self.tree.stmt(id).kind else {
                return None;
            };
            let word = match decl {
                DeclKind::Let { .. } => "let",
                DeclKind::Var { .. } => "var",
                _ => return None,
            };
            let (n, s) = declared_name(decl, self.tree)?;
            if n != name || s != *made {
                return None;
            }
            let mut words: Vec<&str> = mods
                .iter()
                .map(|m| m.text.as_str())
                .filter(|&w| w != "pub")
                .collect();
            words.push(word);
            words.push(name);
            Some(words.join(" "))
        })
    }

    /// A top-level `let` of a list or struct is on both sides, each its own
    /// copy, only while no code changes it: one changed in place, `moves.push(x)`
    /// or `best.score = 3`, is state, and the server's.
    fn changed_tables(&mut self) {
        let p = &self.p;
        let root = |mut e: TExprId| loop {
            match &p.expr(e).kind {
                TExprKind::Field(o, _) | TExprKind::ListIndex(o, _) | TExprKind::Index(o, _) => {
                    e = *o
                }
                TExprKind::Local(l) => return Some(*l),
                _ => return None,
            }
        };
        let mut changed: Vec<LocalId> = Vec::new();
        for e in 0..p.exprs.len() as TExprId {
            match &p.expr(e).kind {
                TExprKind::Push(o, _)
                | TExprKind::Clear(o)
                | TExprKind::Retain(o, _)
                | TExprKind::Sort(o, _)
                | TExprKind::ListRemove(o, _)
                | TExprKind::Pop(o)
                | TExprKind::Remove(o, _)
                | TExprKind::SetAdd(o, _) => changed.extend(root(*o)),
                _ => changed.extend(crate::effects::changes_given(p, e).and_then(root)),
            }
        }
        let mut blocks: Vec<&Block> = vec![&p.body];
        blocks.extend(p.fns.iter().map(|f| &f.body));
        for id in 0..p.exprs.len() as TExprId {
            blocks.extend(p.inner_blocks(id));
        }
        while let Some(b) = blocks.pop() {
            for s in &b.stmts {
                match s {
                    TStmt::Assign {
                        place: Place::Field(o, _) | Place::Index(o, _) | Place::ListIndex(o, _),
                        ..
                    } => changed.extend(root(*o)),
                    TStmt::While { body, .. }
                    | TStmt::Range { body, .. }
                    | TStmt::Each { body, .. }
                    | TStmt::On { body, .. }
                    | TStmt::After { body, .. }
                    | TStmt::Spawn { body, .. }
                    | TStmt::Client { body, .. }
                    | TStmt::Defer { body, .. } => blocks.push(body),
                    _ => {}
                }
            }
        }
        let top: HashSet<LocalId> = p
            .body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Let { local, .. } => Some(*local),
                _ => None,
            })
            .collect();
        for l in changed {
            let local = &mut self.p.locals[l as usize];
            if top.contains(&l)
                && !local.mutable
                && local.side == Side::Both
                && matches!(
                    self.p.types.get(self.p.types.base(local.ty)),
                    Ty::List(_) | Ty::Map(..) | Ty::Set(_) | Ty::Struct(..)
                )
            {
                local.side = Side::Server;
            }
        }
    }

    /// Reads of a name made further down whose function runs on the side
    /// the name doesn't live on: that is the mistake to tell, since moving
    /// the name up would not mend it.
    fn below_sides(&mut self) {
        if self.below_reads.is_empty() {
            return;
        }
        let reached = reached_sides(&self.p);
        for (i, name, f) in std::mem::take(&mut self.below_reads) {
            let Some(f) = f else { continue };
            let at = self.diags[i].span;
            let m = self.module_of(at);
            let Some(&l) = self.scope_of(m).get(&name) else {
                continue;
            };
            let lives = self.p.locals[l as usize].side;
            let here = match lives {
                Side::Client if reached[f as usize][0] => Side::Server,
                Side::Server if reached[f as usize][1] => Side::Client,
                _ => continue,
            };
            let mut wrong = wrong_side(&name, lives, here, at);
            if let Some(help) = self.other_side_help(l, here) {
                wrong = wrong.help(help);
            }
            self.diags[i] = wrong;
        }
    }

    // ---- Types written in the code ----

    fn ty(&mut self, id: tree::TypeId) -> TypeId {
        if let Some(meant) = self.other_type(id) {
            return meant;
        }
        let t = self.tree.ty(id);
        let span = t.span;
        match &t.kind {
            TypeKind::Path(path, args) if args.is_empty() => {
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                let t = self.named_type(&names, span);
                if let Ty::Data(d, _) = self.p.types.get(t)
                    && !api().datatypes[*d as usize].params.is_empty()
                {
                    let written = names.join(".");
                    let msg = self.takes_types(&written, api().datatypes[*d as usize].params.len());
                    self.error(span, msg);
                    return ERROR;
                }
                t
            }
            TypeKind::Path(path, args) if path.len() == 1 && path[0].text == "Result" => {
                if args.len() != 2 {
                    self.error(
                        span,
                        "a Result names what it holds and what goes wrong: `Result[int, string]`",
                    );
                    return ERROR;
                }
                let (t, e) = (self.ty(args[0]), self.ty(args[1]));
                self.result_type(t, e, span)
            }
            TypeKind::Path(path, args) if path.len() == 1 => {
                let name = path[0].text.clone();
                if let Some(&Binding::Alias(a)) = self.top.get(&name)
                    && !self.type_params.contains_key(&name)
                {
                    self.names.uses.push((path[0].span, Sym::Alias(a)));
                    let spans: Vec<Span> = args.iter().map(|a| self.tree.ty(*a).span).collect();
                    let args: Vec<TypeId> = args.iter().map(|a| self.ty(*a)).collect();
                    return self.alias_use(a, &name, &args, &spans, span);
                }
                let (params, made) = match self.top.get(&name) {
                    Some(&Binding::Struct(s))
                        if self.p.structs[s as usize].tag.is_none()
                            && self.p.structs[s as usize].children.is_none()
                            && self.p.structs[s as usize].entity.is_none() =>
                    {
                        self.names.uses.push((path[0].span, Sym::Struct(s)));
                        (
                            self.p.structs[s as usize].params.len(),
                            Ty::Struct(s, Vec::new()),
                        )
                    }
                    Some(&Binding::Enum(e)) => {
                        self.names.uses.push((path[0].span, Sym::Enum(e)));
                        (
                            self.p.enums[e as usize].params.len(),
                            Ty::OwnEnum(e, Vec::new()),
                        )
                    }
                    _ if name == "Set" => {
                        if args.len() != 1 {
                            self.error(span, "a set names what it holds: `Set[Part]`");
                            return ERROR;
                        }
                        let t = self.ty(args[0]);
                        if !self.set_item_ok(t, span) {
                            return ERROR;
                        }
                        return self.p.types.add(Ty::Set(t));
                    }
                    _ if !self.named_type_exists(&name)
                        && !self.type_params.contains_key(&name) =>
                    {
                        // Of what takes a type in `[]`, a set is Rivet's own.
                        if Self::nearest(&name, ["Set"].into_iter()).is_some() {
                            let d = Diagnostic::new(path[0].span, format!("no type `{name}`"));
                            self.diags.push(d.did_you_mean("Set"));
                            return ERROR;
                        }
                        return self.named_type(&[name.as_str()], path[0].span);
                    }
                    _ => {
                        let msg = format!("`{name}` takes no types in `[]`");
                        self.error(span, msg);
                        return ERROR;
                    }
                };
                let spans: Vec<Span> = args.iter().map(|a| self.tree.ty(*a).span).collect();
                let args: Vec<TypeId> = args.iter().map(|a| self.ty(*a)).collect();
                let declared = match made {
                    Ty::Struct(s, _) => self.p.structs[s as usize].params.clone(),
                    Ty::OwnEnum(e, _) => self.p.enums[e as usize].params.clone(),
                    _ => Vec::new(),
                };
                for ((&t, &u), &at) in declared.iter().zip(&args).zip(&spans) {
                    if !self.param_fits(t, u, at) {
                        return ERROR;
                    }
                }
                if args.len() != params {
                    let msg = match params {
                        0 => format!("`{name}` takes no types in `[]`"),
                        1 => format!("`{name}` takes one type in `[]`"),
                        n => format!("`{name}` takes {n} types in `[]`"),
                    };
                    self.error(span, msg);
                    return ERROR;
                }
                let ty = match made {
                    Ty::Struct(s, _) => Ty::Struct(s, args),
                    Ty::OwnEnum(e, _) => Ty::OwnEnum(e, args),
                    _ => unreachable!(),
                };
                self.p.types.add(ty)
            }
            TypeKind::Path(path, args) if path.len() == 2 => {
                // A package's generic type: `signal.Signal[number]`.
                let names: Vec<&str> = path.iter().map(|n| n.text.as_str()).collect();
                let t = self.named_type(&names, span);
                let Ty::Data(d, _) = *self.p.types.get(t) else {
                    if t != ERROR {
                        let msg = format!("`{}` takes no types in `[]`", names.join("."));
                        self.error(span, msg);
                    }
                    return ERROR;
                };
                let params = api().datatypes[d as usize].params.len();
                if args.len() != params {
                    let name = names.join(".");
                    let msg = match params {
                        0 => format!("`{name}` takes no types in `[]`"),
                        1 => format!("`{name}` takes one type in `[]`"),
                        n => format!("`{name}` takes {n} types in `[]`"),
                    };
                    self.error(span, msg);
                    return ERROR;
                }
                let args: Vec<TypeId> = args.iter().map(|a| self.ty(*a)).collect();
                self.p.types.add(Ty::Data(d, args))
            }
            TypeKind::Path(..) => {
                let msg = "only a struct or enum of the game takes types in `[]`";
                self.error(span, msg);
                ERROR
            }
            TypeKind::List(t) => {
                let t = self.ty(*t);
                self.list_item_ok(t, span);
                self.p.types.add(Ty::List(t))
            }
            TypeKind::Map(k, v) => {
                let (k, v) = (self.ty(*k), self.ty(*v));
                self.p.types.add(Ty::Map(k, v))
            }
            TypeKind::Unit => UNIT,
            TypeKind::Optional(t) => {
                let t = self.ty(*t);
                self.p.types.optional(t)
            }
            TypeKind::Tuple(ts) => {
                let ts: Vec<TypeId> = ts.iter().map(|t| self.ty(*t)).collect();
                if ts.contains(&UNIT) {
                    self.error(span, "a tuple holds values, and `()` is none");
                    return ERROR;
                }
                self.p.types.add(Ty::Tuple(ts))
            }
            TypeKind::Fn(ps, r) => {
                let ps = ps.iter().map(|p| self.ty(*p)).collect();
                let r = r.map_or(UNIT, |r| self.ty(r));
                self.p.types.add(Ty::Fn(ps, r))
            }
            TypeKind::Call(n, ps) => {
                if n.text != "block" {
                    for p in ps {
                        self.ty(*p);
                    }
                    let d = Diagnostic::new(
                        span,
                        format!("`{}(...)` is no type: types it takes go in `[ ]`", n.text),
                    )
                    .help(format!(
                        "`{}[...]`; or `block(Player)`, lines a call is given after it",
                        n.text
                    ));
                    self.diags.push(d);
                    return ERROR;
                }
                let ps = ps.iter().map(|p| self.ty(*p)).collect();
                self.p.types.add(Ty::Block(ps))
            }
        }
    }

    /// The type an alias names, worked out once, in its own file: an alias
    /// may name another, declared anywhere, but never itself.
    fn alias_type(&mut self, aid: u32) -> TypeId {
        let a = &self.aliases[aid as usize];
        match a.state {
            2 => return a.ty,
            1 => {
                let msg = format!(
                    "`{}` names itself: a type alias is another name for a type that is already there",
                    a.name
                );
                let at = a.span;
                self.aliases[aid as usize].state = 2;
                self.diags
                    .push(Diagnostic::new(at, msg).help(
                        "a struct or an enum can hold itself in a list or an optional field",
                    ));
                return ERROR;
            }
            _ => {}
        }
        let (written, module, params) = (a.written, a.module, a.params.clone());
        self.aliases[aid as usize].state = 1;
        let back = self.cur;
        self.enter(module);
        let named = self.named_params(&params);
        let outer = std::mem::replace(&mut self.type_params, named);
        let mut t = self.ty(written);
        self.type_params = outer;
        self.enter(back);
        if self.aliases[aid as usize].distinct && t != ERROR {
            t = self.distinct_type(aid, t, written);
        }
        let a = &mut self.aliases[aid as usize];
        if a.state == 1 {
            a.ty = t;
            a.state = 2;
        }
        a.ty
    }

    /// `type Coins: int`: a type of its own, made of `base`.
    fn distinct_type(&mut self, aid: u32, base: TypeId, written: tree::TypeId) -> TypeId {
        let name = self.aliases[aid as usize].name.clone();
        if !matches!(base, INT | NUMBER | STRING) {
            let msg = format!(
                "a type of its own is made of an int, a number or a string, and this is {}",
                self.name_of(base)
            );
            self.diags.push(
                Diagnostic::new(self.tree.ty(written).span, msg).help(format!(
                    "`type {name}: int`; another name for {} is `type {name} = {}`",
                    self.name_of(base),
                    self.name_of(base)
                )),
            );
            return ERROR;
        }
        let d = self.p.types.distinct_names.len() as u32;
        self.p.types.distinct_names.push(name);
        self.p.types.distinct_bases.push(base);
        self.call_distinct(aid, d);
        self.p.types.add(Ty::Distinct(d))
    }

    /// The plain struct an alias is another name for, `type Field =
    /// Boxes[Stuff]`, so that `Field()` makes one, and the whole type, where
    /// it names every type of it.
    fn alias_struct(&self, aid: u32) -> Option<(StructId, Option<TypeId>)> {
        let a = &self.aliases[aid as usize];
        let &Ty::Struct(s, _) = self.p.types.get(a.ty) else {
            return None;
        };
        let def = &self.p.structs[s as usize];
        let plain = !def.saved
            && !def.per_player
            && !def.asset
            && def.entity.is_none()
            && def.tag.is_none()
            && def.input.is_none()
            && def.children.is_none();
        (plain && !a.distinct).then(|| (s, a.params.is_empty().then_some(a.ty)))
    }

    /// A use of a type alias, with the types given in `[]`.
    fn alias_use(
        &mut self,
        aid: u32,
        name: &str,
        args: &[TypeId],
        spans: &[Span],
        span: Span,
    ) -> TypeId {
        let t = self.alias_type(aid);
        let params = self.aliases[aid as usize].params.clone();
        if params.is_empty() && !args.is_empty() {
            self.error(span, format!("`{name}` takes no types in `[]`"));
            return ERROR;
        }
        if args.len() != params.len() {
            let msg = if args.is_empty() {
                self.takes_types(name, params.len())
            } else if params.len() == 1 {
                format!("`{name}` takes one type in `[]`")
            } else {
                format!("`{name}` takes {} types in `[]`", params.len())
            };
            self.error(span, msg);
            return ERROR;
        }
        for ((&p, &u), &at) in params.iter().zip(args).zip(spans) {
            if !self.param_fits(p, u, at) {
                return ERROR;
            }
        }
        let map: HashMap<TypeId, TypeId> =
            params.iter().copied().zip(args.iter().copied()).collect();
        self.p.types.subst(t, &map)
    }

    /// A type inside a generic struct or enum, as one of its uses sees it:
    /// a field `value: T` of a `Box[int]` is an int.
    fn of_args(&mut self, owner: TypeId, ty: TypeId) -> TypeId {
        let map = self.args_of(owner);
        self.p.types.subst(ty, &map)
    }

    /// Each type parameter of a generic struct or enum, and the type a use
    /// of it gives.
    fn args_of(&self, owner: TypeId) -> HashMap<TypeId, TypeId> {
        let (params, args) = match self.p.types.get(owner) {
            Ty::Struct(s, args) => (&self.p.structs[*s as usize].params, args),
            Ty::OwnEnum(e, args) => (&self.p.enums[*e as usize].params, args),
            _ => return HashMap::default(),
        };
        params.iter().copied().zip(args.iter().copied()).collect()
    }

    /// Whether a type parameter may stand for a type: never one that may be
    /// nil, since a list of them would have holes, and never a Result.
    fn param_fits(&mut self, t: TypeId, u: TypeId, span: Span) -> bool {
        if self.p.types.is_optional(u) && u != ERROR && u != crate::types::ANY {
            let msg = format!(
                "`{}` would be {}, and a type parameter stands for a value that is never nil",
                self.name_of(t),
                self.name_of(u)
            );
            self.error(span, msg);
            return false;
        }
        if matches!(self.p.types.get(u), Ty::Tuple(_)) {
            let msg = format!(
                "`{}` would be {}, and a type parameter can't stand for a tuple",
                self.name_of(t),
                self.name_of(u)
            );
            self.diags.push(
                Diagnostic::new(span, msg)
                    .help("a struct names what it holds: `struct Pair { a: int  b: string }`"),
            );
            return false;
        }
        if matches!(self.p.types.get(u), Ty::Result(..)) {
            let msg = format!(
                "`{}` would be {}, and a type parameter can't stand for a Result",
                self.name_of(t),
                self.name_of(u)
            );
            self.error(span, msg);
            return false;
        }
        true
    }

    /// The message for a generic struct or enum named without its types.
    fn takes_types(&self, name: &str, n: usize) -> String {
        let ts = ["int", "string", "bool", "number"][..n.min(4)].join(", ");
        format!("`{name}` is given its types where it is named: `{name}[{ts}]`")
    }

    /// Whether a name already names a type: Rivet's own, a struct or enum of
    /// the game, or Roblox's.
    fn named_type_exists(&self, name: &str) -> bool {
        OWN_TYPES.contains(&name)
            || name == "Result"
            || matches!(
                self.top.get(name),
                Some(Binding::Struct(_) | Binding::Enum(_) | Binding::Alias(_) | Binding::Trait(_))
            )
            || api().class(name).is_some()
            || api().datatype_index.contains_key(name)
    }

    fn named_type(&mut self, names: &[&str], span: Span) -> TypeId {
        let api = api();
        let own = matches!(names, [n] if self.top.contains_key(*n));
        if let [name] = names {
            if let Some(&t) = self.type_params.get(*name) {
                self.names.uses.push((span, Sym::TypeParam(t)));
            } else if let Some(
                &b
                @ (Binding::Struct(_) | Binding::Enum(_) | Binding::Alias(_) | Binding::Trait(_)),
            ) = self.top.get(*name)
            {
                self.names.uses.push((span, sym_of(b)));
            }
            if self.names.asks(span) {
                let mut seen: Vec<(String, Sym)> = self
                    .type_params
                    .iter()
                    .map(|(n, &t)| (n.clone(), Sym::TypeParam(t)))
                    .collect();
                seen.extend(
                    self.top
                        .iter()
                        .filter(|(_, b)| {
                            matches!(
                                b,
                                Binding::Struct(_)
                                    | Binding::Enum(_)
                                    | Binding::Alias(_)
                                    | Binding::Trait(_)
                            )
                        })
                        .map(|(n, &b)| (n.clone(), sym_of(b))),
                );
                self.names.scope = Some((Wanted::Type, seen));
            }
        }
        if let Some(t) = self.asset_type(names, span) {
            return t;
        }
        match names {
            ["int"] => INT,
            ["number"] => NUMBER,
            ["string"] => STRING,
            ["bool"] => BOOL,
            ["buffer"] => BUFFER,
            ["any"] => ANY,
            ["Lifetime"] if !own => LIFETIME,
            ["Moment"] if !own => MOMENT,
            ["Rich"] if !own => RICH,
            ["block"] => self.p.types.add(Ty::Block(Vec::new())),
            [crate::text::LANGUAGE_TYPE] => match self.language {
                Some(eid) => self.p.types.add(Ty::OwnEnum(eid, Vec::new())),
                None => {
                    self.error(
                        span,
                        "a game's lines need Rivet's framework: `use rivet.text`",
                    );
                    ERROR
                }
            },
            [name] if self.type_params.contains_key(*name) => self.type_params[*name],
            [name] => {
                match self.top.get(*name) {
                    Some(Binding::Struct(s)) => {
                        let def = &self.p.structs[*s as usize];
                        return match (def.tag, def.children, def.entity) {
                            (Some(_), _, _) => self.p.types.add(Ty::Tag(*s)),
                            (_, Some(_), _) => self.p.types.add(Ty::Kids(*s)),
                            (_, _, Some(_)) => self.p.types.add(Ty::Entity(*s)),
                            _ if !def.params.is_empty() => {
                                let msg = self.takes_types(name, def.params.len());
                                self.error(span, msg);
                                ERROR
                            }
                            _ => self.p.types.add(Ty::Struct(*s, Vec::new())),
                        };
                    }
                    Some(Binding::Enum(e)) if !self.p.enums[*e as usize].params.is_empty() => {
                        let n = self.p.enums[*e as usize].params.len();
                        let msg = self.takes_types(name, n);
                        self.error(span, msg);
                        return ERROR;
                    }
                    Some(Binding::Enum(e)) => return self.p.types.add(Ty::OwnEnum(*e, Vec::new())),
                    Some(&Binding::Alias(a)) => return self.alias_use(a, name, &[], &[], span),
                    Some(&Binding::Trait(_)) => {
                        self.diags.push(
                            Diagnostic::new(span, format!("`{name}` is a trait, not a type"))
                                .help(format!(
                                    "a type parameter takes any type that is `{name}`: `fn f[T: {name}](value: T)`"
                                )),
                        );
                        return ERROR;
                    }
                    _ => {}
                }
                if *name == "Character" {
                    let sid = self.roblox_kids("Character");
                    return self.p.types.add(Ty::Kids(sid));
                }
                if *name == "Aim" {
                    let sid = self.aim_struct();
                    return self.p.types.add(Ty::Struct(sid, Vec::new()));
                }
                if let Some(c) = api.class(name) {
                    return self.p.types.add(Ty::Class(c as u32));
                }
                if let Some(&d) = api.datatype_index.get(*name) {
                    return self.p.types.add(Ty::Data(d as u32, Vec::new()));
                }
                if self.use_near.contains(&(self.cur, name.to_string())) {
                    return ERROR;
                }
                let near = Self::nearest(
                    name,
                    ["int", "number", "string", "bool", "Set", "Result"]
                        .into_iter()
                        .chain(self.top.keys().map(String::as_str))
                        .chain(api.classes.iter().map(|c| c.name.as_str()))
                        .chain(api.datatypes.iter().map(|d| d.name.as_str())),
                );
                let mut d = Diagnostic::new(span, format!("no type `{name}`"));
                if let Some(help) = self.elsewhere(name) {
                    d = d.help(help);
                } else if let Some(near) = near {
                    d = d.did_you_mean(&near);
                }
                self.diags.push(d);
                ERROR
            }
            [written, name]
                if self.pkg_lib(written).is_some_and(|pkg| {
                    self.pkg_uses[self.cur].contains(&pkg)
                        && api.datatype_index.contains_key(&format!("{pkg}.{name}"))
                }) =>
            {
                let pkg = self.pkg_lib(written).unwrap();
                let d = api.datatype_index[&format!("{pkg}.{name}")];
                self.p.types.add(Ty::Data(d as u32, Vec::new()))
            }
            // A Luau module's type that is no table of its own: `types.Mood`,
            // `export type Mood = "Happy" | "Hungry"`, is a string.
            [written, name]
                if self.pkg_lib(written).is_some_and(|pkg| {
                    self.pkg_uses[self.cur].contains(&pkg)
                        && api
                            .library_index
                            .get(&pkg)
                            .is_some_and(|&l| api.libraries[l].aliases.contains_key(*name))
                }) =>
            {
                let pkg = self.pkg_lib(written).unwrap();
                let lib = &api.libraries[api.library_index[&pkg]];
                self.p.types.from_api(&lib.aliases[*name])
            }
            [pkg, name]
                if self
                    .pkg_lib(pkg)
                    .is_some_and(|lib| self.pkg_uses[self.cur].contains(&lib)) =>
            {
                let prefix = format!("{}.", self.pkg_lib(pkg).unwrap());
                let near = Self::nearest(
                    name,
                    api.datatypes
                        .iter()
                        .filter_map(|d| d.name.strip_prefix(&prefix)),
                );
                let lib = self.pkg_lib(pkg).unwrap();
                let module = api
                    .library_index
                    .get(&lib)
                    .is_some_and(|&l| api.libraries[l].place.is_some());
                let near = near.or_else(|| {
                    let l = *api.library_index.get(&lib)?;
                    Self::nearest(name, api.libraries[l].aliases.keys().map(String::as_str))
                });
                let message = if module {
                    format!("the module `{pkg}` has no type `{name}`")
                } else {
                    format!("the package `{pkg}` has no type `{name}`")
                };
                let mut d = Diagnostic::new(span, message);
                if let Some(near) = near {
                    d = d.did_you_mean(&near);
                }
                self.diags.push(d);
                ERROR
            }
            ["Enum", name] => match api.enum_index.get(*name) {
                Some(&e) => self.p.types.add(Ty::Enum(e as u32)),
                None => {
                    self.error(span, format!("Roblox has no enum `{name}`"));
                    ERROR
                }
            },
            _ => {
                self.error(span, format!("no type `{}`", names.join(".")));
                ERROR
            }
        }
    }

    // ---- The file's functions and structs ----

    /// Names every struct, enum and function of the top level first, so the
    /// code can use them in any order.
    fn declare_top(&mut self) {
        let tree = self.tree;
        // Struct and enum names first, then their fields, which may name each
        // other.
        let mut structs = Vec::new();
        let mut enums = Vec::new();
        let mut kid_types = Vec::new();
        let mut named = Vec::new();
        let mut traits = Vec::new();
        let mut supered = Vec::new();
        let mut enum_methods = Vec::new();
        let mut enum_supers = Vec::new();
        let mut text_methods = Vec::new();
        let mut impls = Vec::new();
        // Where each `text` block names its lines, the enum made of them too.
        let lines: HashSet<u32> = tree
            .top
            .iter()
            .filter_map(|&id| match &tree.stmt(id).kind {
                StmtKind::Decl {
                    decl: DeclKind::Text { name, .. },
                    ..
                } => Some(name.span.start),
                _ => None,
            })
            .collect();
        for &id in &tree.top {
            let StmtKind::Decl { attrs, mods, decl } = &tree.stmt(id).kind else {
                continue;
            };
            // Named as planned or misplaced when the statement is reached.
            if !attrs.is_empty() && !struct_was(attrs, split_pub(mods).0, decl) {
                continue;
            }
            let m = self.module_of(tree.stmt(id).span);
            self.enter(m);
            let (mods, _) = split_pub(mods);
            if let DeclKind::Text {
                name,
                made: Some(made),
                ..
            } = decl
            {
                text_methods.push((name.text.clone(), &**made, m));
                continue;
            }
            match decl {
                DeclKind::Struct {
                    name,
                    generics,
                    supers,
                    members,
                } => {
                    let words: Vec<&str> = mods.iter().map(|m| m.text.as_str()).collect();
                    let per_player = words == ["player"];
                    let asset = words == ["asset"];
                    let value = words == ["value"];
                    let (saved, tagged, entity, input) = match words[..] {
                        [] | ["player"] | ["asset"] | ["value"] => (false, false, None, None),
                        ["saved"] => (true, false, None, None),
                        ["tag"] => (false, true, None, None),
                        ["entity"] => (false, false, Some(Side::Server), None),
                        ["client", "entity"] => (false, false, Some(Side::Client), None),
                        ["input"] => (false, false, None, Some(Side::Server)),
                        ["client", "input"] => (false, false, None, Some(Side::Client)),
                        _ => continue,
                    };
                    if (!generics.is_empty()
                        && (saved
                            || per_player
                            || tagged
                            || entity.is_some()
                            || input.is_some()
                            || asset
                            || value))
                        || (!supers.is_empty() && !tagged && !asset && !value && !words.is_empty())
                    {
                        continue;
                    }
                    let tag = tagged.then(|| self.tag_base(name, supers));
                    // Roblox and saved data know these by their names.
                    let lasts = saved || tagged;
                    let what = match words[..] {
                        ["saved"] => "a saved struct",
                        ["tag"] => "a tag struct",
                        ["asset"] => "an asset struct",
                        _ if input.is_some() => "an input struct",
                        _ => "",
                    };
                    let whole = !what.is_empty();
                    if !self.free_type(name) || whole && !self.game_name(name, what, lasts) {
                        continue;
                    }
                    let params = self.type_params_of(generics);
                    let sid = self.p.structs.len() as StructId;
                    self.p.structs.push(StructDef {
                        name: name.text.clone(),
                        fields: Vec::new(),
                        saved,
                        per_player,
                        fresh: None,
                        tag,
                        children: None,
                        was: Vec::new(),
                        life: Vec::new(),
                        again: Vec::new(),
                        sent: Vec::new(),
                        once: Vec::new(),
                        private: Vec::new(),
                        kept_as: None,
                        entity,
                        params,
                        methods: Vec::new(),
                        input,
                        asset,
                        value,
                    });
                    if let Some(base) = tag {
                        self.p.types.tag_bases.insert(sid, base);
                    }
                    if asset {
                        self.moves_named(sid, supers);
                    }
                    if self.parts[m].name == crate::framework::SENDING {
                        self.p.sending = Some(sid);
                        self.p.made.push(sid);
                    }
                    if self.parts[m].name == crate::framework::WALKS {
                        self.walkers.push(sid);
                    } else if self.parts[m].name == crate::framework::ACT {
                        match name.text.as_str() {
                            "RivetClock" => self.walked = Some(sid),
                            "Rules" => self.rules = Some(sid),
                            "Press" => self.press = Some(sid),
                            _ => {}
                        }
                    }
                    self.p.types.struct_names.push(name.text.clone());
                    self.top.insert(name.text.clone(), Binding::Struct(sid));
                    self.names.defs.push((name.span, Sym::Struct(sid)));
                    named.push((name.text.as_str(), Sym::Struct(sid), whole, m));
                    self.old_struct_name(sid, attrs);
                    structs.push((sid, members, name.span, m));
                    if !tagged && !asset && !supers.is_empty() {
                        supered.push((sid, supers, name.span, m));
                    }
                }
                DeclKind::Trait {
                    name,
                    generics,
                    methods,
                } if mods.is_empty() => {
                    if let Some(tid) = self.declare_trait(name, generics) {
                        traits.push((tid, methods, m));
                    }
                }
                DeclKind::Enum {
                    name,
                    generics,
                    supers,
                    members,
                } if mods.is_empty() => {
                    // A game's lines, whose other languages name them from
                    // any file.
                    let lines = lines.contains(&name.span.start);
                    if !self.free_type(name)
                        || lines && !self.game_name(name, "a set of lines", false)
                    {
                        continue;
                    }
                    let params = self.type_params_of(generics);
                    let eid = self.p.enums.len() as EnumId;
                    self.p.enums.push(EnumDef {
                        name: name.text.clone(),
                        cases: Vec::new(),
                        params,
                        methods: Vec::new(),
                        machine: false,
                    });
                    self.p.types.enum_names.push(name.text.clone());
                    self.top.insert(name.text.clone(), Binding::Enum(eid));
                    self.names.defs.push((name.span, Sym::Enum(eid)));
                    if lines {
                        self.lines.insert(name.text.clone(), eid);
                    }
                    if self.parts[m].name == crate::framework::LANGUAGE && name.text == "Language" {
                        self.language.get_or_insert(eid);
                    }
                    named.push((name.text.as_str(), Sym::Enum(eid), lines, m));
                    enums.push((eid, members, m));
                    if !supers.is_empty() {
                        enum_supers.push((eid, supers, name.span, m));
                    }
                }
                DeclKind::TypeAlias {
                    name,
                    generics,
                    ty,
                    children: Some(kids),
                    ..
                } if mods.is_empty() && generics.is_empty() => {
                    let base = match &tree.ty(*ty).kind {
                        TypeKind::Path(path, args) if path.len() == 1 && args.is_empty() => {
                            api().class(&path[0].text)
                        }
                        _ => None,
                    };
                    let Some(base) = base else {
                        self.diags.push(
                            Diagnostic::new(
                                tree.ty(*ty).span,
                                "a type with children is a Roblox class and what it holds"
                                    .to_string(),
                            )
                            .help("`type Chest = Model { Glow: BasePart? }`"),
                        );
                        continue;
                    };
                    if !self.free_type(name) {
                        continue;
                    }
                    let sid = self.new_kids(&name.text, base as u32);
                    self.top.insert(name.text.clone(), Binding::Struct(sid));
                    self.names.defs.push((name.span, Sym::Struct(sid)));
                    named.push((name.text.as_str(), Sym::Struct(sid), false, m));
                    kid_types.push((sid, kids, m));
                }
                DeclKind::TypeAlias {
                    name,
                    generics,
                    ty,
                    children: None,
                    distinct,
                } if mods.is_empty() => {
                    if self.top.contains_key(&name.text) {
                        self.error(name.span, format!("`{}` is already declared", name.text));
                        continue;
                    }
                    if self.named_type_exists(&name.text) {
                        let msg = format!("`{}` is already a type", name.text);
                        self.error(name.span, msg);
                        continue;
                    }
                    let params = self.type_params_of(generics);
                    let aid = self.aliases.len() as u32;
                    self.aliases.push(AliasDef {
                        name: name.text.clone(),
                        span: name.span,
                        params,
                        written: *ty,
                        module: m,
                        ty: ERROR,
                        state: 0,
                        distinct: *distinct,
                    });
                    self.top.insert(name.text.clone(), Binding::Alias(aid));
                    self.names.defs.push((name.span, Sym::Alias(aid)));
                }
                // `impl BasePart { ... }`: methods of a Roblox class.
                DeclKind::Impl {
                    trait_: None,
                    ty,
                    methods,
                } => impls.push((*ty, methods, m)),
                _ => {}
            }
        }
        self.name_apart(&named);
        self.imports(Stage::Types);
        self.call_types(&named);
        // An asset struct's models first: `Rifle.gun` is a type anywhere.
        for (sid, members, _, m) in &structs {
            if self.p.structs[*sid as usize].asset {
                self.enter(*m);
                self.asset_fields(*sid, members);
            }
        }
        for aid in 0..self.aliases.len() as u32 {
            self.alias_type(aid);
        }
        self.p.aliases = self
            .aliases
            .iter()
            .map(|a| (a.name.clone(), a.ty))
            .collect();
        for (eid, members, m) in enums {
            self.enter(m);
            let module = m;
            self.type_params = self.named_params(&self.p.enums[eid as usize].params.clone());
            let mut cases: Vec<CaseDef> = Vec::new();
            let mut goes_named: Vec<(u32, &Vec<tree::Name>)> = Vec::new();
            for m in members {
                match m {
                    tree::CaseMember::Case { name, fields, goes } => {
                        if cases.iter().any(|c| c.name == name.text) {
                            self.error(name.span, format!("`{}` is already a case", name.text));
                        }
                        let ci = cases.len() as u32;
                        self.names.defs.push((name.span, Sym::Case(eid, ci)));
                        let mut fs: Vec<(String, TypeId)> = Vec::new();
                        for f in fields.iter().flatten() {
                            if let Some(n) = &f.name {
                                self.member(n.span, Recv::CaseValue(eid, ci));
                            }
                            let t = self.ty(f.ty);
                            let n = f.name.as_ref().map_or(String::new(), |n| n.text.clone());
                            if !n.is_empty() && fs.iter().any(|(m, _)| *m == n) {
                                let at = f.name.as_ref().unwrap().span;
                                self.error(at, format!("`{n}` is already a value of this case"));
                            }
                            fs.push((n, t));
                        }
                        if let Some(g) = goes {
                            goes_named.push((ci, g));
                        }
                        cases.push(CaseDef {
                            name: name.text.clone(),
                            fields: fs,
                            goes: Vec::new(),
                        });
                    }
                    tree::CaseMember::Method(f) => enum_methods.push((eid, f, module)),
                }
            }
            // `Patrol -> Listen | Chase`: each name is a case of this enum,
            // once.
            for (ci, names) in &goes_named {
                let mut to: Vec<u32> = Vec::new();
                for n in names.iter() {
                    match cases.iter().position(|c| c.name == n.text) {
                        Some(c) => {
                            self.names.uses.push((n.span, Sym::Case(eid, c as u32)));
                            if to.contains(&(c as u32)) {
                                let msg = format!("`{}` is named twice after `->`", n.text);
                                self.error(n.span, msg);
                            }
                            to.push(c as u32);
                        }
                        None => {
                            let enum_name = self.p.enums[eid as usize].name.clone();
                            let all: Vec<&str> = cases.iter().map(|c| c.name.as_str()).collect();
                            let msg = format!("`{}` is no case of `{enum_name}`", n.text);
                            self.diags.push(
                                Diagnostic::new(n.span, msg)
                                    .help(format!("its cases are {}", all.join(", "))),
                            );
                        }
                    }
                }
                cases[*ci as usize].goes = to;
            }
            self.p.enums[eid as usize].machine = !goes_named.is_empty();
            self.p.enums[eid as usize].cases = cases;
            self.type_params.clear();
        }
        self.kept_names();
        let mut saved = Vec::new();
        let mut renamed = Vec::new();
        let mut methods = Vec::new();
        let mut defaults = Vec::new();
        let mut tags = Vec::new();
        for (sid, members, span, m) in structs {
            self.enter(m);
            let module = m;
            self.type_params = self.named_params(&self.p.structs[sid as usize].params.clone());
            let mut fields = Vec::new();
            let mut was = Vec::new();
            for m in members {
                match m {
                    tree::Member::Field {
                        attrs,
                        name,
                        ty,
                        default,
                        until,
                    } => {
                        // An asset struct's are read already.
                        if self.p.structs[sid as usize].asset {
                            let done = self.p.structs[sid as usize].fields[fields.len()];
                            fields.push(done);
                            was.push(None);
                            continue;
                        }
                        let t = self.ty(*ty);
                        let fi = fields.len() as u32;
                        self.names.defs.push((name.span, Sym::Field(sid, fi)));
                        if fields
                            .iter()
                            .any(|(n, _, _): &(Name, _, _)| *n == name.text)
                        {
                            self.error(name.span, format!("`{}` is already a field", name.text));
                        }
                        if self.p.structs[sid as usize].input.is_some() {
                            // An `Aim`'s state is whether it is held.
                            let t = self.action(sid, attrs, name, t, *default);
                            fields.push((name.text.as_str().into(), t, None));
                            was.push(None);
                            continue;
                        }
                        if self.p.structs[sid as usize].value && !self.fixed_value(t) {
                            let msg = format!(
                                "a value struct holds ints, numbers, strings, bools, enum cases, Vector3s, Instances and value structs, and this is {}",
                                self.name_of(t)
                            );
                            let at = self.tree.ty(*ty).span;
                            self.diags.push(Diagnostic::new(at, msg).help(
                                "a list, map, set or struct whose fields change goes in a plain `struct`",
                            ));
                        }
                        defaults.push(FieldDefault {
                            of: sid,
                            field: fields.len(),
                            name,
                            attrs,
                            value: *default,
                            module,
                        });
                        fields.push((name.text.as_str().into(), t, None));
                        self.leaderboard_attr(sid, attrs, t, Some(*ty), name);
                        self.again_attr(sid, attrs, t, name);
                        self.private_attr(sid, attrs, name);
                        if let Some(u) = until
                            && self.field_until(sid, name, u)
                        {
                            self.p.structs[sid as usize]
                                .life
                                .push(name.text.as_str().into());
                        }
                        let old = self.was(attrs);
                        if let Some((_, at)) = &old {
                            renamed.push((sid, *at));
                        }
                        was.push(old.map(|(n, _)| n));
                    }
                    tree::Member::Method(f) => methods.push((sid, f, module)),
                }
            }
            self.type_params.clear();
            for (i, old) in was.iter().enumerate() {
                let Some(old) = old else { continue };
                if fields.iter().any(|(n, _, _)| n == old)
                    || was
                        .iter()
                        .enumerate()
                        .any(|(j, o)| j != i && o.as_ref() == Some(old))
                {
                    let at = members
                        .iter()
                        .filter_map(|m| match m {
                            tree::Member::Field { attrs, .. } => Some(attrs),
                            _ => None,
                        })
                        .nth(i)
                        .and_then(|a| a.first())
                        .map_or(span, |a| a.span);
                    self.error(
                        at,
                        format!("`{old}` is already a name in this struct, so a load can't tell which it means"),
                    );
                }
            }
            if let Some(base) = self.p.structs[sid as usize].tag {
                tags.push((sid, base, members, m));
            }
            if self.p.structs[sid as usize].saved || self.p.structs[sid as usize].per_player {
                let spans: Vec<Span> = members
                    .iter()
                    .filter_map(|m| match m {
                        tree::Member::Field { name, .. } => Some(name.span),
                        _ => None,
                    })
                    .collect();
                saved.push((sid, spans, span));
            }
            self.p.structs[sid as usize].fields = fields;
            self.p.structs[sid as usize].was = was;
            if self.p.structs[sid as usize].input.is_some() {
                self.aims_of(sid, span);
            }
        }
        self.field_defaults(&defaults);
        for (sid, base, members, m) in tags {
            self.enter(m);
            let fields = self.p.structs[sid as usize].fields.clone();
            self.tag_fields(sid, base, &fields, members);
        }
        for (sid, kids, m) in kid_types {
            self.enter(m);
            self.kid_fields(sid, kids);
        }
        for (tid, ms, m) in traits {
            self.enter(m);
            self.trait_methods(tid, ms);
        }
        for (sid, f, m) in methods {
            self.enter(m);
            self.method_signature(Owner::Struct(sid), f);
        }
        for (eid, f, m) in enum_methods {
            self.enter(m);
            self.method_signature(Owner::Enum(eid), f);
        }
        for (ty, ms, m) in impls {
            self.enter(m);
            if let Some(class) = self.impl_class(ty) {
                for f in ms {
                    self.method_signature(Owner::Class(class), f);
                }
            }
        }
        // Each language's lines, a method of the lines' enum, wherever its
        // block is.
        for (name, f, m) in text_methods {
            let Some(&eid) = self.lines.get(&name) else {
                continue;
            };
            if !self.p.texts.contains(&eid) {
                self.p.texts.push(eid);
            }
            self.enter(m);
            self.method_signature(Owner::Enum(eid), f);
        }
        for (sid, supers, at, m) in supered {
            self.enter(m);
            self.conform(Owner::Struct(sid), supers, at);
        }
        for (eid, supers, at, m) in enum_supers {
            self.enter(m);
            self.conform(Owner::Enum(eid), supers, at);
        }
        self.default_bodies();
        for (sid, spans, span) in saved {
            let fields = self.p.structs[sid as usize].fields.clone();
            self.saved_fields(sid, &fields, &spans, span);
        }
        let kept = self.p.kept();
        for (sid, at) in renamed {
            if !kept[sid as usize] && self.p.structs[sid as usize].tag.is_none() {
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "`@was` names a saved field's old name, and nothing saves this struct"
                            .to_string(),
                    )
                    .help("use it in a `saved struct`, or in a struct a saved field holds"),
                );
            }
        }
        for &id in &tree.top {
            if let StmtKind::Decl {
                attrs,
                mods,
                decl: decl @ DeclKind::Fn(f),
            } = &tree.stmt(id).kind
                && attrs_built(attrs, split_pub(mods).0, decl)
                && let Some((side, remote)) = fn_mods(split_pub(mods).0)
                    .or_else(|| is_event(split_pub(mods).0).then_some((Side::Both, Remote::No)))
                    .or_else(|| is_ruling(split_pub(mods).0).then_some((Side::Server, Remote::No)))
            {
                let event = is_event(split_pub(mods).0);
                let ruling = is_ruling(split_pub(mods).0);
                self.enter(self.module_of(tree.stmt(id).span));
                if !self.not_operator(&f.name) {
                    self.turned_away.push(f.name.span);
                    continue;
                }
                if self.top.contains_key(&f.name.text) {
                    self.error(
                        f.name.span,
                        format!("`{}` is already declared", f.name.text),
                    );
                    continue;
                }
                if (remote != Remote::No || ruling) && !self.game_name(&f.name, "a remote", false) {
                    self.turned_away.push(f.name.span);
                    continue;
                }
                let product = self.product(attrs);
                if let (Some(_), Some(a)) =
                    (&product, attrs.iter().find(|a| a.name.text == "limit"))
                {
                    self.diags.push(
                        Diagnostic::new(a.span, "a product takes no `@limit`".to_string())
                            .help("Roblox's purchase prompt is what the player clicks; nobody calls it more than they pay"),
                    );
                }
                let is_product = attrs.iter().any(|a| a.name.text == "product");
                if event && !self.event_signature(f) {
                    self.turned_away.push(f.name.span);
                    continue;
                }
                let kind = match remote {
                    _ if is_product => "a product",
                    Remote::No if !ruling => "",
                    _ => "a remote",
                };
                if let Some(fid) = self.fn_signature_as(f, side, remote, kind) {
                    self.p.fns[fid as usize].event = event;
                    if ruling {
                        self.ruling(f, fid);
                    }
                    if is_helper(split_pub(mods).0) {
                        self.p.fns[fid as usize].helper = Some(tree.stmt(id).span);
                    }
                    self.limit(attrs, fid);
                    self.latest(attrs, fid);
                    self.p.fns[fid as usize].product = product;
                    self.top.insert(f.name.text.clone(), Binding::Fn(fid));
                }
            }
        }
        self.imports(Stage::Fns);
        self.prelude();
    }

    /// The prelude's `pub` functions, `every`, in every other file that
    /// declares no name of its own the same.
    fn prelude(&mut self) {
        let Some(from) = self
            .parts
            .iter()
            .position(|p| p.name == crate::framework::PRELUDE)
        else {
            return;
        };
        let given: Vec<(String, Binding)> = self.declared[from]
            .iter()
            .filter(|(_, d)| d.1)
            .filter_map(|(n, _)| match self.top_of(from).get(n) {
                Some(b @ Binding::Fn(_)) => Some((n.clone(), *b)),
                _ => None,
            })
            .collect();
        for m in 0..self.parts.len() {
            if m == from {
                continue;
            }
            for (n, b) in &given {
                if self.declared[m].contains_key(n) || self.top_of(m).contains_key(n) {
                    continue;
                }
                if m == self.cur {
                    self.top.insert(n.clone(), *b);
                } else {
                    self.tops[m].insert(n.clone(), *b);
                }
            }
        }
    }

    /// Whether a value struct's field can hold a value of `ty`: one that never
    /// changes, and that its pool can tell apart from every other
    /// (`runtime::VALUE_POOL`).
    fn fixed_value(&self, ty: TypeId) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int | Ty::Number | Ty::String | Ty::Bool | Ty::Error => true,
            Ty::Enum(_) | Ty::Class(_) => true,
            Ty::Data(d, _) => api().datatypes[*d as usize].name == "Vector3",
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            Ty::Struct(s, _) => self.p.structs[*s as usize].value,
            Ty::Optional(t) => {
                !matches!(self.p.types.get(*t), Ty::Optional(_)) && self.fixed_value(*t)
            }
            _ => false,
        }
    }

    /// A new `type` with children, of a Roblox class: its children come
    /// later, from `kid_fields`.
    fn new_kids(&mut self, name: &str, class: u32) -> StructId {
        let sid = self.p.structs.len() as StructId;
        self.p.structs.push(StructDef {
            name: name.to_string(),
            fields: Vec::new(),
            saved: false,
            per_player: false,
            fresh: None,
            tag: None,
            children: Some(class),
            was: Vec::new(),
            life: Vec::new(),
            again: Vec::new(),
            sent: Vec::new(),
            once: Vec::new(),
            private: Vec::new(),
            kept_as: None,
            entity: None,
            params: Vec::new(),
            methods: Vec::new(),
            input: None,
            asset: false,
            value: false,
        });
        self.p.types.tag_bases.insert(sid, class);
        self.p.types.struct_names.push(name.to_string());
        sid
    }

    /// `Aim`: where a player aims as they press an `Aim` action, the point
    /// and the part a ray from the camera meets there, as Roblox's
    /// `Mouse.Hit` and `Mouse.Target` are; the point 1,000 studs away and no
    /// part when it meets nothing.
    fn aim_struct(&mut self) -> StructId {
        if let Some(s) = self.aim {
            return s;
        }
        let api = api();
        let sid = self.p.structs.len() as StructId;
        let at = self
            .p
            .types
            .add(Ty::Data(api.datatype_index["Vector3"] as u32, Vec::new()));
        let part = self
            .p
            .types
            .add(Ty::Class(api.class("BasePart").unwrap() as u32));
        let part = self.p.types.optional(part);
        self.p.structs.push(StructDef {
            name: "Aim".to_string(),
            fields: vec![("at".into(), at, None), ("part".into(), part, None)],
            saved: false,
            per_player: false,
            fresh: None,
            tag: None,
            children: None,
            was: vec![None, None],
            life: Vec::new(),
            again: Vec::new(),
            sent: Vec::new(),
            once: Vec::new(),
            private: Vec::new(),
            kept_as: None,
            entity: None,
            params: Vec::new(),
            methods: Vec::new(),
            input: None,
            asset: false,
            value: false,
        });
        self.p.types.struct_names.push("Aim".to_string());
        self.aim = Some(sid);
        self.p.made.push(sid);
        sid
    }

    /// A type with children Roblox makes itself. `Character` is what a
    /// player's character always holds (Roblox's docs: a Humanoid, the root
    /// part `HumanoidRootPart`, and a `Head`, which a rig may leave out);
    /// `Player` is what Roblox puts in each player: `PlayerGui` when they join,
    /// and a `Backpack`, made again each time their character respawns.
    fn roblox_kids(&mut self, which: &'static str) -> StructId {
        if let Some(&s) = self.roblox_kids.get(which) {
            return s;
        }
        let api = api();
        let class = |n: &str| api.class(n).unwrap() as u32;
        let (base, kids): (&str, &[(&str, &str, bool)]) = match which {
            "Character" => (
                "Model",
                &[
                    ("Humanoid", "Humanoid", false),
                    ("HumanoidRootPart", "BasePart", false),
                    ("Head", "BasePart", true),
                ],
            ),
            _ => (
                "Player",
                &[
                    ("PlayerGui", "PlayerGui", true),
                    ("Backpack", "Backpack", true),
                ],
            ),
        };
        let sid = self.new_kids(which, class(base));
        let mut fields = Vec::new();
        for &(name, c, optional) in kids {
            let t = self.p.types.add(Ty::Class(class(c)));
            let t = if optional {
                self.p.types.optional(t)
            } else {
                t
            };
            fields.push((name.into(), t, None));
        }
        self.p.structs[sid as usize].fields = fields;
        self.roblox_kids.insert(which, sid);
        sid
    }

    /// The children a `type` with children names: each an Instance's type,
    /// by a name its class has no member of. A child with children of its
    /// own is a type of its own, named after the path to it.
    fn kid_fields(&mut self, sid: StructId, kids: &[tree::Child]) {
        let api = api();
        let class = self.p.structs[sid as usize].children.unwrap() as usize;
        let mut fields: Vec<(Name, TypeId, Option<TExprId>)> = Vec::new();
        for (i, kid) in kids.iter().enumerate() {
            self.names
                .defs
                .push((kid.name.span, Sym::Field(sid, i as u32)));
            if fields.iter().any(|(n, _, _)| *n == kid.name.text) {
                self.error(
                    kid.name.span,
                    format!("`{}` is already a child", kid.name.text),
                );
            }
            if api.member(class, &kid.name.text).is_some() {
                self.diags.push(
                    Diagnostic::new(
                        kid.name.span,
                        format!(
                            "{} has its own `{}`, so no child can be reached by that name",
                            api.classes[class].name, kid.name.text
                        ),
                    )
                    .help(format!(
                        "reach it with `x.FindFirstChild(\"{}\")`",
                        kid.name.text
                    )),
                );
            }
            let ty = match &kid.children {
                Some(grandkids) => {
                    let (inner, optional) = match &self.tree.ty(kid.ty).kind {
                        TypeKind::Optional(t) => (*t, true),
                        _ => (kid.ty, false),
                    };
                    let c = match &self.tree.ty(inner).kind {
                        TypeKind::Path(path, args) if path.len() == 1 && args.is_empty() => {
                            api.class(&path[0].text)
                        }
                        _ => None,
                    };
                    let Some(c) = c else {
                        self.diags.push(
                            Diagnostic::new(
                                self.tree.ty(inner).span,
                                "a child with children is a Roblox class and what it holds"
                                    .to_string(),
                            )
                            .help("`Controller: AnimationController { Animator: Animator }`"),
                        );
                        fields.push((kid.name.text.as_str().into(), ERROR, None));
                        continue;
                    };
                    let name = format!("{}.{}", self.p.structs[sid as usize].name, kid.name.text);
                    let inner_sid = self.new_kids(&name, c as u32);
                    if let Some(own) = self.p.struct_again.get(&sid) {
                        let own = format!("{own}.{}", kid.name.text);
                        self.p.struct_again.insert(inner_sid, own);
                    }
                    self.kid_fields(inner_sid, grandkids);
                    let t = self.p.types.add(Ty::Kids(inner_sid));
                    if optional {
                        self.p.types.optional(t)
                    } else {
                        t
                    }
                }
                None => self.ty(kid.ty),
            };
            let bare = self.p.types.strip_optional(ty);
            if !matches!(
                self.p.types.get(bare),
                Ty::Class(_) | Ty::Kids(_) | Ty::Error
            ) {
                let msg = format!(
                    "a child is an Instance: a Roblox class or a type with children, not {}",
                    self.name_of(bare)
                );
                self.error(self.tree.ty(kid.ty).span, msg);
            }
            fields.push((kid.name.text.as_str().into(), ty, None));
        }
        self.p.structs[sid as usize].fields = fields;
    }

    /// A saved struct's fields: each a value a data store keeps, with a
    /// default a new player starts with.
    fn saved_fields(
        &mut self,
        sid: StructId,
        fields: &[(Name, TypeId, Option<TExprId>)],
        spans: &[Span],
        span: Span,
    ) {
        let mut given = Vec::new();
        let saved = self.p.structs[sid as usize].saved;
        for (i, (name, ty, default)) in fields.iter().enumerate() {
            let at = spans.get(i).copied().unwrap_or(span);
            if !saved {
                // A player struct holds anything: it is never saved or sent.
            } else if let Some((what, help)) = self.unsavable(*ty) {
                if let Ty::Struct(s, _) = *self.p.types.get(what)
                    && self.p.structs[s as usize].value
                {
                    self.planned(at, "a saved value struct");
                    continue;
                }
                let msg = if what == *ty {
                    format!(
                        "a data store can't keep `{name}`, which is {}",
                        self.name_of(*ty)
                    )
                } else {
                    format!(
                        "a data store can't keep `{name}`: it holds {}",
                        self.name_of(what)
                    )
                };
                self.diags.push(Diagnostic::new(at, msg).help(help));
            }
            match default {
                Some(d) => given.push((*name, *d)),
                None => {
                    let msg = if saved {
                        format!("`{name}` needs a default: a new player starts with it")
                    } else {
                        format!(
                            "`{name}` needs a default: each player's starts with it as they join"
                        )
                    };
                    self.diags
                        .push(Diagnostic::new(at, msg).help(format!("`{name}: int = 0`")));
                }
            }
        }
        let ty = self.p.types.add(Ty::Struct(sid, Vec::new()));
        let fresh = self.p.add(TExprKind::NewStruct(sid, given), ty, span);
        self.p.structs[sid as usize].fresh = Some(fresh);
    }

    /// A `tag struct`'s base, after the `:`: the Roblox class it tags.
    fn tag_base(&mut self, name: &tree::Name, supers: &[tree::TypeId]) -> u32 {
        let instance = api().class("Instance").unwrap() as u32;
        let [base] = supers else {
            let msg = if supers.is_empty() {
                format!(
                    "a tag struct names the class it tags: `tag struct {}: BasePart`",
                    name.text
                )
            } else {
                "a tag struct tags one class".to_string()
            };
            self.error(name.span, msg);
            return instance;
        };
        let t = self.ty(*base);
        match self.p.types.get(t) {
            Ty::Class(c) => *c,
            Ty::Error => instance,
            _ => {
                let at = self.tree.ty(*base).span;
                let msg = format!(
                    "a tag struct tags a Roblox class, such as `BasePart`, and this is {}",
                    self.name_of(t)
                );
                self.error(at, msg);
                instance
            }
        }
    }

    /// A tag struct's fields are its Instance's attributes: each a value an
    /// attribute holds, with a default for an Instance that lacks it, and
    /// none named as one of the class's own members.
    fn tag_fields(
        &mut self,
        sid: StructId,
        base: u32,
        fields: &[(Name, TypeId, Option<TExprId>)],
        members: &[tree::Member],
    ) {
        let api = api();
        let spans: Vec<Span> = members
            .iter()
            .filter_map(|m| match m {
                tree::Member::Field { name, .. } => Some(name.span),
                _ => None,
            })
            .collect();
        // What an Instance's attributes hold together, once every field is set.
        let (all, _) = attributes::bytes(&self.p, sid, fields.len());
        if fields.len() <= attributes::FIELDS
            && all > attributes::MOST
            && let Some(over) = (1..=fields.len())
                .find(|n| attributes::bytes(&self.p, sid, *n).0 > attributes::MOST)
        {
            let msg = format!(
                "an Instance's attributes hold {} bytes, and every field of `{}` takes {}: `{}` is the first with no room",
                thousands(attributes::MOST as u64),
                self.p.structs[sid as usize].name,
                thousands(all as u64),
                fields[over - 1].0,
            );
            self.diags.push(Diagnostic::new(spans[over - 1], msg).help(
                "a field takes its name's letters, 6 bytes more, and its value: a CFrame 49, a Vector3 12, a number 8, a string its letters and 4",
            ));
        }
        for (n, ((name, ty, default), at)) in fields.iter().zip(spans).enumerate() {
            // With Next Generation Replication, which Server Authority needs,
            // an Instance takes 64 attributes, with names and strings of at
            // most 50 bytes: setting more stops the code (asked of a real
            // server, 0.751, 2026-12-25).
            if n == attributes::FIELDS {
                self.error(
                    at,
                    "an Instance has at most 64 attributes, and this is the 65th field".to_string(),
                );
            }
            let length = name.chars().count();
            if length > 50 {
                self.error(
                    at,
                    format!(
                        "an attribute's name has at most 50 letters, and `{name}` has {length}"
                    ),
                );
            }
            if let Some(d) = default {
                self.attribute_text(*d);
            }
            let instance = self.p.types.class_of(*ty).is_some();
            if instance {
                let msg = format!(
                    "`{name}` holds an Instance, which may be gone or not on this side yet, so it may be nil"
                );
                let help = format!("`{name}: {}?`", self.name_of(*ty));
                self.diags.push(Diagnostic::new(at, msg).help(help));
            } else if !self.attributable(*ty) {
                let msg = format!(
                    "an attribute holds an int, number, string, bool, Vector3, Vector2, CFrame, Color3, UDim, UDim2, an enum whose cases hold nothing, or an Instance that may be nil, and `{name}` is {}",
                    self.name_of(*ty)
                );
                self.diags.push(
                    Diagnostic::new(at, msg)
                        .help("a tag struct's fields are its Instance's attributes"),
                );
            }
            if default.is_none() && !self.p.types.is_optional(*ty) && !instance {
                let msg = format!(
                    "`{name}` needs a default: an Instance tagged in Studio may not have it"
                );
                self.diags.push(
                    Diagnostic::new(at, msg).help(format!("`{name}: int = 0`, or `{name}: int?`")),
                );
            }
            if api.member(base as usize, name).is_some() {
                let class = &api.classes[base as usize].name;
                self.error(
                    at,
                    format!("{class} has its own `{name}`, so a field can't take the name"),
                );
            }
        }
    }

    /// A text written for an attribute that is longer than one holds.
    fn attribute_text(&mut self, v: TExprId) {
        let x = self.p.expr(v);
        if let TExprKind::String(s) = &x.kind
            && s.len() > attributes::LETTERS
        {
            let (bytes, letters, span) = (s.len(), s.chars().count(), x.span);
            let each = if letters < bytes {
                format!(" in its {letters} letters")
            } else {
                String::new()
            };
            self.error(
                span,
                format!("a string attribute holds at most 50 bytes, and this has {bytes}{each}"),
            );
        }
    }

    /// Whether an attribute can hold a value of this type.
    fn attributable(&self, ty: TypeId) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Bool | Ty::Error => true,
            Ty::Data(d, _) => matches!(
                api().datatypes[*d as usize].name.as_str(),
                "Vector3" | "Vector2" | "CFrame" | "Color3" | "UDim" | "UDim2"
            ),
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            // An Instance, which may be nil: Roblox keeps an InstanceHandle.
            Ty::Optional(t) => self.p.types.class_of(*t).is_some() || self.attributable(*t),
            _ => false,
        }
    }

    /// The first type inside `ty` that a data store can't keep, with a line
    /// on what to do. A struct is kept field by field.
    fn unsavable(&self, ty: TypeId) -> Option<(TypeId, String)> {
        self.unkept(ty, &mut Vec::new(), Copied::Saved)
    }

    /// The first type inside `ty` that a data store can't keep, or a client's
    /// `.mine` can't hold, by what the value is `for_`.
    fn unkept(
        &self,
        ty: TypeId,
        seen: &mut Vec<(TypeId, Copied)>,
        for_: Copied,
    ) -> Option<(TypeId, String)> {
        // What is inside one of these goes with a player who has left.
        let inside = match for_ {
            Copied::Saved => for_,
            _ => Copied::Goes,
        };
        let kept = "a saved field holds ints, numbers, strings, bools, moments, enums, Vector3, CFrame, Color3, lists, sets, maps and structs of these";
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Rich | Ty::Bool | Ty::Error => {
                None
            }
            Ty::Data(d, _) => {
                let name = &api().datatypes[*d as usize].name;
                if matches!(name.as_str(), "Vector3" | "CFrame" | "Color3") {
                    None
                } else {
                    Some((ty, kept.to_string()))
                }
            }
            Ty::OwnEnum(e, args) => {
                if !args.is_empty() {
                    return Some((ty, "saving a generic enum is planned, not built yet".into()));
                }
                let whole = (self.p.types.base(ty), for_);
                if seen.contains(&whole) {
                    return None;
                }
                seen.push(whole);
                for case in &self.p.enums[*e as usize].cases {
                    for (_, t) in &case.fields {
                        if let Some(found) = self.unkept(*t, seen, for_) {
                            return Some(found);
                        }
                    }
                }
                None
            }
            Ty::Optional(t) | Ty::List(t) => self.unkept(*t, seen, inside),
            Ty::Map(k, v) => {
                if !self.saved_key(*k, for_) {
                    return Some((
                        ty,
                        "a saved map's keys are ints, strings or an enum's cases".to_string(),
                    ));
                }
                self.unkept(*v, seen, inside)
            }
            // Kept as the map it is in Luau, so it holds what a saved map's
            // keys are.
            Ty::Set(t) => (!self.saved_key(*t, for_)).then(|| {
                (
                    ty,
                    "a saved set holds ints, strings or an enum's cases".to_string(),
                )
            }),
            Ty::Struct(s, _) => {
                if self.p.structs[*s as usize].saved {
                    return Some((
                        ty,
                        "a saved struct is kept on its own, one for each player".to_string(),
                    ));
                }
                if self.p.structs[*s as usize].value {
                    return Some((
                        ty,
                        "saving a value struct is planned, not built yet".to_string(),
                    ));
                }
                let whole = (self.p.types.base(ty), for_);
                if seen.contains(&whole) {
                    return None;
                }
                seen.push(whole);
                for (_, t, _) in &self.p.structs[*s as usize].fields {
                    if let Some(found) = self.unkept(*t, seen, for_) {
                        return Some(found);
                    }
                }
                None
            }
            Ty::Class(c) if for_ != Copied::Saved && is_player(*c) => {
                (for_ == Copied::Stays).then(|| {
                    (
                        ty,
                        "a player may have left: hold a `Player?`, `nil` once they have, or hold them in a list, a set or a map, which they drop out of".to_string(),
                    )
                })
            }
            Ty::Class(_) => Some((
                ty,
                "an Instance can't be saved: save what makes it, such as its position".to_string(),
            )),
            Ty::Entity(_) => Some((
                ty,
                "an entity lives only while the server runs: save what it holds".to_string(),
            )),
            _ => Some((ty, kept.to_string())),
        }
    }

    /// Whether a data store keeps `ty` as a map's key: by its digits, as
    /// the string itself, or by its case's name. A client's `.mine` has a
    /// `Player` too, by their user id.
    fn saved_key(&self, ty: TypeId, for_: Copied) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int | Ty::String | Ty::Error => true,
            Ty::Class(c) => for_ != Copied::Saved && is_player(*c),
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            _ => false,
        }
    }

    /// An `asset struct`'s fields, each with its asset.
    fn asset_fields(&mut self, sid: StructId, members: &[tree::Member]) {
        for m in members {
            let tree::Member::Field {
                attrs,
                name,
                ty,
                default,
                ..
            } = m
            else {
                continue;
            };
            // An `Image` is the image's content id.
            let image = matches!(&self.tree.ty(*ty).kind,
                TypeKind::Path(p, a) if a.is_empty() && p.len() == 1 && p[0].text == "Image");
            let t = if image { STRING } else { self.ty(*ty) };
            let fields = &self.p.structs[sid as usize].fields;
            let fi = fields.len() as u32;
            if fields.iter().any(|(n, _, _)| *n == name.text) {
                self.error(name.span, format!("`{}` is already a field", name.text));
            }
            self.names.defs.push((name.span, Sym::Field(sid, fi)));
            let t = self.asset_item(sid, attrs, name, t, *default);
            self.p.structs[sid as usize]
                .fields
                .push((name.text.as_str().into(), t, None));
        }
    }

    /// `Rifle.gun`, or `Rifle.gun.Body`, as a type: a copy of that model, or
    /// a part of one. `None` when the first name is no asset struct.
    fn asset_type(&mut self, names: &[&str], span: Span) -> Option<TypeId> {
        let (first, rest) = names.split_first()?;
        let Some(&Binding::Struct(mut sid)) = self.top.get(*first) else {
            return None;
        };
        if rest.is_empty() || !self.p.structs[sid as usize].asset {
            return None;
        }
        self.names.uses.push((
            Span::new(span.start as usize, span.start as usize + first.len()),
            Sym::Struct(sid),
        ));
        let mut t = ERROR;
        for (k, name) in rest.iter().enumerate() {
            let def = &self.p.structs[sid as usize];
            let Some(f) = def.fields.iter().find(|f| f.0 == *name) else {
                let d = Diagnostic::new(span, format!("`{}` has no `{name}`", def.name));
                let near = Self::nearest(name, def.fields.iter().map(|f| f.0.as_str()));
                self.diags.push(match near {
                    Some(near) => d.help(format!("did you mean `{}.{near}`?", def.name)),
                    None => d,
                });
                return Some(ERROR);
            };
            t = f.1;
            match self.p.types.get(t) {
                Ty::Kids(s) => sid = *s,
                _ if k + 1 == rest.len() => {}
                _ => return Some(ERROR),
            }
        }
        Some(t)
    }

    /// An `asset struct`'s field: an `Animation` or a `Sound`, whose `@id`
    /// says which asset it is and what to set on each track or sound, or a
    /// `Model` whose `@file` says what it holds. Gives the field's type.
    fn asset_item(
        &mut self,
        sid: StructId,
        attrs: &[tree::Attr],
        name: &tree::Name,
        ty: TypeId,
        default: Option<ExprId>,
    ) -> TypeId {
        let n = &name.text;
        let class = self
            .p
            .types
            .class_of(ty)
            .map(|c| api().classes[c as usize].name.clone());
        let image = matches!(self.p.types.get(ty), Ty::String);
        let sound = match class.as_deref() {
            _ if image => false,
            Some("Animation") if matches!(self.p.types.get(ty), Ty::Class(_)) => false,
            Some("Sound") if matches!(self.p.types.get(ty), Ty::Class(_)) => true,
            Some(c) if SHAPES.contains(&c) && matches!(self.p.types.get(ty), Ty::Class(_)) => false,
            _ => {
                self.diags.push(
                    Diagnostic::new(
                        name.span,
                        format!(
                            "an asset struct holds `Model`s, `MeshPart`s, `Folder`s, `Animation`s, `Sound`s and `Image`s: `{n}` is a `{}`",
                            self.p.types.name(ty)
                        ),
                    )
                    .help("`@id(522635514)` before `chop: Animation`, or `@file(\"art/axe.glb\")` before `axe: Model`"),
                );
                return ty;
            }
        };
        let model = class.as_deref().is_some_and(|c| SHAPES.contains(&c));
        if let Some(d) = default {
            self.diags.push(
                Diagnostic::new(
                    self.tree.expr(d).span,
                    "an asset's id goes in `@id`, not after `=`".to_string(),
                )
                .help(format!("`@id(522635514)` before `{n}`")),
            );
        }
        if n == "of" || n == "animate" || n == "animates" {
            self.error(
                name.span,
                format!("`{n}` is a name an asset struct has already: name the asset otherwise"),
            );
        }
        if self.moves.contains(&sid) {
            let sname = self.p.structs[sid as usize].name.clone();
            if sound || image || model {
                let what = if sound {
                    "a sound"
                } else if model {
                    "a model"
                } else {
                    "an image"
                };
                self.diags.push(
                    Diagnostic::new(
                        name.span,
                        format!("`{sname}` is `Moves`, a character's moves, and `{n}` is {what}"),
                    )
                    .help(format!("put `{n}` in an asset struct of its own")),
                );
            } else if !MOVES.iter().any(|m| m.0 == n.as_str()) {
                self.diags.push(
                    Diagnostic::new(
                        name.span,
                        format!("`{sname}` is `Moves`, and `{n}` isn't one of a character's moves"),
                    )
                    .help(format!(
                        "a character's moves are {}; put `{n}` in an asset struct of its own",
                        MOVES
                            .iter()
                            .map(|m| format!("`{}`", m.0))
                            .collect::<Vec<_>>()
                            .join(", ")
                    )),
                );
            }
        }
        let kind = if sound {
            "a sound"
        } else if image {
            "an image"
        } else if model {
            "a model"
        } else {
            "an animation"
        };
        let options: &[&str] = if sound {
            &["volume", "looped", "speed", "range"]
        } else if image || model {
            &[]
        } else {
            &["priority", "looped", "animation"]
        };
        let mut animation: Option<(String, Span)> = None;
        let mut path_at = name.span;
        let mut id: Option<String> = None;
        let mut file: Option<String> = None;
        let mut at_attr = name.span;
        let mut props: Vec<(String, String)> = Vec::new();
        let mut found = false;
        for a in attrs {
            if a.name.text != "id" && a.name.text != "file" {
                self.diags.push(
                    Diagnostic::new(a.span, format!("an asset has no `@{}`", a.name.text))
                        .help("an asset says which it is: `@id(522635514)`, or `@file(\"sounds/thunk.ogg\")` for a file of the game"),
                );
                continue;
            }
            if found {
                self.error(a.span, "an asset takes one `@id` or `@file`".to_string());
                continue;
            }
            found = true;
            at_attr = a.span;
            let by_file = a.name.text == "file";
            if model && !by_file {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        format!("a model is a file of the game, so its parts have names: `{n}` can't be an `@id`"),
                    )
                    .help("`@file(\"art/axe.glb\")`, or save the model from Studio as an .rbxm in the game's folder: right-click it, Save to File"),
                );
                return ERROR;
            }
            for (k, arg) in a.args.as_deref().unwrap_or(&[]).iter().enumerate() {
                let at = self.tree.expr(arg.value).span;
                let value = self.tree.expr(arg.value).kind.clone();
                let Some(option) = &arg.name else {
                    if k > 0 {
                        self.error(
                            at,
                            format!(
                                "`@{}` takes the {} first, then its settings by name",
                                a.name.text,
                                if by_file { "file" } else { "id" }
                            ),
                        );
                        continue;
                    }
                    if by_file {
                        match asset_file(&value, sound, image, model) {
                            Ok(path) => {
                                path_at = at;
                                id = Some(String::new());
                                file = Some(match crate::assets::found::here() {
                                    Some(f) => f.key(&self.parts[self.cur].name, &path),
                                    None => path,
                                });
                            }
                            Err((message, help)) => {
                                self.diags.push(Diagnostic::new(at, message).help(help))
                            }
                        }
                        continue;
                    }
                    match value {
                        ExprKind::Number(v, true) if (1.0..=9_007_199_254_740_991.0).contains(&v) => {
                            id = Some(format!("rbxassetid://{}", v as u64));
                        }
                        ExprKind::String(text) if text.starts_with("rbxasset://") => {
                            id = Some(text);
                        }
                        ExprKind::String(text) if text.starts_with("rbxassetid://")
                            || text.contains("roblox.com") =>
                        {
                            let digits: String =
                                text.chars().filter(|c| c.is_ascii_digit()).collect();
                            self.diags.push(
                                Diagnostic::new(at, "an asset id is written as its number".to_string())
                                    .help(format!("`@id({digits})`")),
                            );
                        }
                        _ => self.diags.push(
                            Diagnostic::new(
                                at,
                                "an asset id is the whole number Creator Hub shows for it, or a file Roblox ships, `\"rbxasset://sounds/swordslash.wav\"`".to_string(),
                            )
                            .help("`@id(522635514)`"),
                        ),
                    }
                    continue;
                };
                if !options.contains(&option.text.as_str()) {
                    self.diags.push(
                        Diagnostic::new(option.span, format!("{kind} has no `{}:`", option.text))
                            .help(if options.is_empty() {
                                format!("{kind} takes only its file")
                            } else {
                                format!(
                                    "{kind} takes {}",
                                    options
                                        .iter()
                                        .map(|o| format!("`{o}:`"))
                                        .collect::<Vec<_>>()
                                        .join(", ")
                                )
                            }),
                    );
                    continue;
                }
                if option.text == "animation" {
                    match value {
                        ExprKind::String(text) => animation = Some((text, at)),
                        _ => self.error(
                            at,
                            "`animation:` is the animation's name in the file, in quotes"
                                .to_string(),
                        ),
                    }
                    continue;
                }
                let set = match option.text.as_str() {
                    "priority" => {
                        let item = match &value {
                            ExprKind::Case(c) => Some(c.clone()),
                            ExprKind::Field(_, c) => Some(c.clone()),
                            _ => None,
                        };
                        let e = *api().enum_index.get("AnimationPriority").unwrap();
                        match item {
                            Some(c) if api().enums[e].items.iter().any(|(i, _)| *i == c.text) => {
                                self.member(c.span, Recv::RobloxEnum(e));
                                Some(("Priority", format!("Enum.AnimationPriority.{}", c.text)))
                            }
                            _ => {
                                self.diags.push(
                                    Diagnostic::new(
                                        at,
                                        "`priority:` is one of Roblox's animation priorities"
                                            .to_string(),
                                    )
                                    .help(format!(
                                        "{}: an animation of a higher one plays over a lower one",
                                        api().enums[e]
                                            .items
                                            .iter()
                                            .map(|(i, _)| format!("`.{i}`"))
                                            .collect::<Vec<_>>()
                                            .join(", ")
                                    )),
                                );
                                None
                            }
                        }
                    }
                    "looped" => match value {
                        ExprKind::Bool(b) => Some(("Looped", b.to_string())),
                        _ => {
                            self.error(at, "`looped:` is `true` or `false`".to_string());
                            None
                        }
                    },
                    other => {
                        let (prop, low, high) = match other {
                            "volume" => ("Volume", 0.0, 10.0),
                            "speed" => ("PlaybackSpeed", 0.01, 20.0),
                            _ => ("RollOffMaxDistance", 0.0, 1e6),
                        };
                        match value {
                            ExprKind::Number(v, _) if v >= low && v <= high => {
                                Some((prop, crate::luau::number(v)))
                            }
                            _ => {
                                self.error(
                                    at,
                                    format!(
                                        "`{other}:` is a number written out, from {low} to {high}"
                                    ),
                                );
                                None
                            }
                        }
                    }
                };
                if let Some((p, v)) = set {
                    if props.iter().any(|(q, _)| q == p) {
                        self.error(option.span, format!("`{}:` is given twice", option.text));
                    }
                    props.push((p.to_string(), v));
                }
            }
        }
        if !found {
            self.diags.push(
                Diagnostic::new(
                    name.span,
                    format!(
                        "`{n}` doesn't say which {} it is",
                        kind.split_once(' ').unwrap().1
                    ),
                )
                .help(if model {
                    "`@file(\"art/axe.glb\")` before it, a file in the game's folder".to_string()
                } else {
                    format!("`@id(...)` before it, with the id Creator Hub shows for {kind}")
                }),
            );
            return if model { ERROR } else { ty };
        }
        let Some(id) = id else {
            if found
                && attrs.iter().all(|a| {
                    a.args
                        .as_deref()
                        .is_none_or(|a| a.is_empty() || a[0].name.is_some())
                })
            {
                self.diags.push(
                    Diagnostic::new(name.span, format!("`{n}`'s `@id` has no id"))
                        .help("`@id(522635514)`"),
                );
            }
            return if model { ERROR } else { ty };
        };
        // What its file holds, where the game's folder is known; in a file
        // alone, a model holds nothing anybody can name.
        let mut t = ty;
        if model && file.is_some() && crate::assets::found::here().is_none() {
            let name = format!("{}.{n}", self.p.structs[sid as usize].name);
            let class = self.p.types.class_of(ty).unwrap();
            let kids = self.new_kids(&name, class);
            t = self.p.types.add(Ty::Kids(kids));
            self.asset_kids.insert(kids, file.clone().unwrap());
        }
        if let Some(path) = &file
            && let Some(found) = crate::assets::found::here()
        {
            match self.asset_opens(&found, path, path_at) {
                None if model => t = ERROR,
                None => {}
                Some(read) if model => {
                    t = self.asset_model(sid, n, class.as_deref().unwrap(), path, &read, path_at);
                }
                Some(read) if !sound && !image => {
                    let moves = read.moves();
                    if let Some(i) = self.asset_move(n, path, &moves, animation.as_ref(), path_at)
                        && matches!(read.holds, Holds::Glb(..))
                    {
                        file = Some(format!("{path}#{}", moves[i]));
                    }
                }
                Some(_) => {}
            }
        }
        let item = AssetItem {
            name: n.clone(),
            sound,
            image,
            model,
            id,
            file,
            at: at_attr,
            props,
        };
        match self.p.assets.iter_mut().find(|d| d.sid == sid) {
            Some(d) => d.items.push(item),
            None => self.p.assets.push(AssetDef {
                sid,
                items: vec![item],
            }),
        }
        t
    }

    /// The file an `@file` names, read: an error when it isn't there, which
    /// says where it went if the game still has it, or can't be read.
    fn asset_opens(
        &mut self,
        found: &Found,
        path: &str,
        at: Span,
    ) -> Option<std::sync::Arc<crate::assets::found::File>> {
        let Some(read) = found.file(path) else {
            let key = path;
            // As the code writes it: a package's file, from its own folder.
            let kit = found.kit(path);
            let own = |p: String| found.kit(&p).map_or(p.clone(), |(_, p)| p.to_string());
            let (whose, holds) = match kit {
                Some((k, _)) => (
                    format!("the folder of the package `{}`, {}", k.folder, k.at),
                    "lib.rivet",
                ),
                None => ("the game's folder".to_string(), "rivet.toml"),
            };
            let path = kit.map_or(path, |(_, p)| p);
            let beside: Vec<String> = found.beside(key).into_iter().map(own).collect();
            let d = Diagnostic::new(at, format!("there is no file `{path}` in {whose}"));
            let d = if let Some(now) = found.renamed(key).map(own) {
                d.help(format!("the same file is `{now}` now"))
                    .fix(Fix::Replace {
                        title: format!("Change to `{now}`"),
                        span: at,
                        text: format!("\"{now}\""),
                    })
            } else if let Some(near) = nearest_name(path, beside.iter().map(String::as_str)) {
                d.help(format!("did you mean `{near}`?")).fix(Fix::Replace {
                    title: format!("Change to `{near}`"),
                    span: at,
                    text: format!("\"{near}\""),
                })
            } else {
                d.help(format!(
                    "put it there, or write the path it has, from the folder that holds {holds}"
                ))
            };
            self.diags.push(d);
            return None;
        };
        if let Holds::Bad(why) = &read.holds {
            self.diags.push(Diagnostic::new(
                at,
                format!("`{path}` can't be read: {why}"),
            ));
            return None;
        }
        Some(read.clone())
    }

    /// A model's type: its class, and its parts and points by the names the
    /// file gives them.
    fn asset_model(
        &mut self,
        sid: StructId,
        n: &str,
        class: &str,
        path: &str,
        read: &crate::assets::found::File,
        at: Span,
    ) -> TypeId {
        let tree = match &read.holds {
            Holds::Glb(_, m) => &m.root,
            Holds::Roblox(_, tree) => tree,
            _ => return ERROR,
        };
        // `wall: MeshPart` is the one part of a file that holds one.
        let tree = match tree.children.as_slice() {
            [only] if class == "MeshPart" && tree.class == "Model" && only.class == "MeshPart" => {
                only
            }
            _ => tree,
        };
        let api = api();
        let is = api.class(tree.class);
        if !is.is_some_and(|c| api.is_a(c, api.class(class).unwrap())) {
            let mut d = Diagnostic::new(
                at,
                format!(
                    "`{n}` is a `{class}`, and `{path}` holds a `{}`",
                    tree.class
                ),
            );
            if tree.class == "Model" {
                d = d.help(format!("`{n}: Model`, whose parts have the file's names"));
            }
            self.diags.push(d);
            return ERROR;
        }
        let name = format!("{}.{n}", self.p.structs[sid as usize].name);
        self.asset_piece(&name, tree, path)
    }

    fn asset_piece(&mut self, name: &str, p: &model::Piece, path: &str) -> TypeId {
        let api = api();
        let class = api
            .class(p.class)
            .unwrap_or_else(|| api.class("Instance").unwrap());
        let sid = self.new_kids(name, class as u32);
        self.asset_kids.insert(sid, path.to_string());
        let mut fields = Vec::new();
        for c in &p.children {
            // Two of one name, or one its class has a member of, is reached
            // with FindFirstChild, as in any model.
            if !crate::luau::is_name(&c.name)
                || p.children.iter().filter(|o| o.name == c.name).count() > 1
                || api.member(class, &c.name).is_some()
            {
                continue;
            }
            let t = self.asset_piece(&format!("{name}.{}", c.name), c, path);
            fields.push((c.name.as_str().into(), t, None));
        }
        self.p.structs[sid as usize].fields = fields;
        self.p.types.add(Ty::Kids(sid))
    }

    /// Which of a file's animations a field is: the one `animation:` names,
    /// the one of the field's own name, or the only one.
    fn asset_move(
        &mut self,
        n: &str,
        path: &str,
        moves: &[String],
        named: Option<&(String, Span)>,
        at: Span,
    ) -> Option<usize> {
        let plain = |s: &str| s.replace(['_', ' ', '-'], "").to_lowercase();
        let (is, at) = match named {
            Some((name, at)) => (moves.iter().position(|m| m == name), *at),
            None => (
                moves
                    .iter()
                    .position(|m| plain(m) == plain(n))
                    .or((moves.len() == 1).then_some(0)),
                at,
            ),
        };
        if is.is_some() {
            return is;
        }
        let list: Vec<String> = moves.iter().map(|m| format!("`{m}`")).collect();
        let asked = named.map_or(n, |(name, _)| name);
        let d = Diagnostic::new(at, format!("`{path}` has no animation `{asked}`"));
        self.diags.push(match moves {
            [] => d.help("it holds none: in Blender, export with Animation ticked"),
            _ => d.help(format!(
                "it holds {}: name the field so, or write `@file(\"{path}\", animation: \"{}\")`",
                list.join(", "),
                moves[0]
            )),
        });
        None
    }

    /// `Rifle.reload.moments.mag_out`, `Rifle.reload.moments` and
    /// `Rifle.reload.length`: when an animation's moments come and when it
    /// ends, in seconds, as its file says. `None` for any other read.
    fn asset_time(&mut self, obj: ExprId, field: &tree::Name, span: Span) -> Option<TExprId> {
        let is_moments = |c: &Self, e: ExprId| match &c.tree.expr(e).kind {
            ExprKind::Field(of, m) if m.text == "moments" => Some(*of),
            _ => None,
        };
        let (of, one) = match is_moments(self, obj) {
            Some(of) => (of, true),
            None if field.text == "moments" || field.text == "length" => (obj, false),
            None => return None,
        };
        let ExprKind::Field(inner, asset) = self.tree.expr(of).kind.clone() else {
            return None;
        };
        // `Rifle.of(hands).reload.moments.mag_out` is heard, on that track.
        let (named, track) = match &self.tree.expr(inner).kind {
            ExprKind::Name(_) => (inner, false),
            ExprKind::Call(callee, _) => match &self.tree.expr(*callee).kind {
                ExprKind::Field(n, m) if m.text == "of" => (*n, true),
                _ => return None,
            },
            _ => return None,
        };
        let ExprKind::Name(n) = &self.tree.expr(named).kind else {
            return None;
        };
        let Some(Binding::Struct(sid)) = self.lookup(n) else {
            return None;
        };
        let i = self.p.structs[sid as usize]
            .fields
            .iter()
            .position(|f| f.0 == asset.text)?;
        if !self.p.structs[sid as usize].asset
            || self.asset_image(sid, i as u32)
            || self.asset_sound(sid, i as u32)
            || self.asset_shape(sid, i as u32)
            || track && !one
        {
            return None;
        }
        self.saw(named);
        self.member(asset.span, Recv::Struct(sid));
        let item = self
            .p
            .assets
            .iter()
            .find(|d| d.sid == sid)
            .and_then(|d| d.items.iter().find(|a| a.name == asset.text));
        let file = item.and_then(|a| a.file.clone());
        let what = format!("{n}.{}", asset.text);
        let Some(file) = file else {
            self.diags.push(
                Diagnostic::new(
                    field.span,
                    format!(
                        "`{what}` is an `@id`, so when its moments come isn't in the game's folder"
                    ),
                )
                .help("name its file: `@file(\"art/carbine.glb\")`"),
            );
            return Some(self.err_expr(span));
        };
        let (path, name) = file.split_once('#').unwrap_or((&file, ""));
        let found = crate::assets::found::here();
        let Some(read) = found.as_ref().and_then(|f| f.file(path)) else {
            return Some(self.err_expr(span));
        };
        let moves = read.moves();
        let at = moves.iter().position(|m| m == name).unwrap_or(0);
        if moves.is_empty() {
            return Some(self.err_expr(span));
        }
        let timing = read.timing(at);
        if !one {
            if field.text == "length" {
                return Some(self.p.add(TExprKind::Number(timing.length), NUMBER, span));
            }
            let pair = self.p.types.add(Ty::Tuple(vec![STRING, NUMBER]));
            let mut items = Vec::new();
            for (name, time) in timing.moments {
                let name = self.p.add(TExprKind::String(name), STRING, span);
                let time = self.p.add(TExprKind::Number(time), NUMBER, span);
                items.push(self.p.add(TExprKind::Tuple(vec![name, time]), pair, span));
            }
            let ty = self.p.types.add(Ty::List(pair));
            return Some(self.p.add(TExprKind::NewList(items), ty, span));
        }
        let Some((_, time)) = timing.moments.iter().find(|m| m.0 == field.text) else {
            let d = Diagnostic::new(
                field.span,
                format!("`{what}` has no moment `{}`", field.text),
            );
            let near = Self::nearest(&field.text, timing.moments.iter().map(|m| m.0.as_str()));
            let list: Vec<String> = timing
                .moments
                .iter()
                .map(|m| format!("`{}`", m.0))
                .collect();
            self.diags.push(match near {
                Some(near) => d.did_you_mean(&near),
                None if list.is_empty() => d.help(format!(
                    "`{path}` marks none: in Blender, give the action a custom property of that name, whose value is the second it comes at"
                )),
                None => d.help(format!("`{path}` marks {}", list.join(", "))),
            });
            return Some(self.err_expr(span));
        };
        if track {
            let track = self.expr(of, None);
            let ty = self.p.types.add(Ty::Signal(vec![STRING], false));
            let name = self
                .p
                .add(TExprKind::String(field.text.clone()), STRING, span);
            return Some(self.p.add(
                TExprKind::Method(track, "GetMarkerReachedSignal".into(), vec![name]),
                ty,
                span,
            ));
        }
        Some(self.p.add(TExprKind::Number(*time), NUMBER, span))
    }

    /// Whether an asset struct's field is a model of the game's own.
    fn asset_shape(&self, sid: StructId, i: u32) -> bool {
        let t = self.p.structs[sid as usize].fields[i as usize].1;
        match self.p.types.get(t) {
            Ty::Kids(_) => true,
            Ty::Class(c) => SHAPES.contains(&api().classes[*c as usize].name.as_str()),
            _ => false,
        }
    }

    /// The asset a field of an asset struct names, or an error naming them.
    fn asset_index(&mut self, sid: StructId, name: &tree::Name) -> Option<u32> {
        let def = &self.p.structs[sid as usize];
        if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == name.text) {
            return Some(i as u32);
        }
        let names: Vec<String> = def
            .fields
            .iter()
            .map(|(n, _, _)| format!("`{n}`"))
            .collect();
        let near = Self::nearest(&name.text, def.fields.iter().map(|(n, _, _)| n.as_str()));
        let mut d = Diagnostic::new(
            name.span,
            format!("`{}` has no asset `{}`", def.name, name.text),
        );
        d = match near {
            Some(near) => d.did_you_mean(&near),
            None if names.is_empty() => d,
            None => d.help(format!("its assets are {}", names.join(", "))),
        };
        self.diags.push(d);
        None
    }

    /// Whether an asset struct's field is an `Image`, whose value is its id.
    fn asset_image(&self, sid: StructId, i: u32) -> bool {
        let t = self.p.structs[sid as usize].fields[i as usize].1;
        matches!(self.p.types.get(t), Ty::String)
    }

    /// `asset struct Heavy: Moves`: its animations are a character's moves,
    /// each named as Roblox's `Animate` names it, which `Heavy.animate(body)`
    /// gives a character. Nothing else goes after an asset struct's `:`.
    fn moves_named(&mut self, sid: StructId, supers: &[tree::TypeId]) {
        for &t in supers {
            let written = self.tree.ty(t);
            let moves = matches!(&written.kind, TypeKind::Path(p, a)
                if a.is_empty() && p.len() == 1 && p[0].text == "Moves");
            if !moves {
                let span = written.span;
                self.diags.push(
                    Diagnostic::new(span, "an asset struct is `Moves`, or nothing after its `:`".to_string())
                        .help("`asset struct Heavy: Moves` gives a character its walk, run and idle; a trait names what a plain `struct` has"),
                );
            } else if !self.moves.insert(sid) {
                self.error(written.span, "`Moves` is already named here".to_string());
            }
        }
    }

    /// Whether an asset struct's field is a `Sound`, not an `Animation`.
    fn asset_sound(&self, sid: StructId, i: u32) -> bool {
        let t = self.p.structs[sid as usize].fields[i as usize].1;
        self.p
            .types
            .class_of(t)
            .is_some_and(|c| api().classes[c as usize].name == "Sound")
    }

    /// The Instance `Axe.of(x)`, `Heavy.animate(x)` or `Heavy.animates(x)`
    /// is given. `rig`: it must be able to play an animation: a model,
    /// which holds a `Humanoid` or an `AnimationController`, one of those,
    /// or an `Animator`.
    fn asset_target(
        &mut self,
        n: &str,
        verb: &str,
        args: &[Arg],
        rig: bool,
        span: Span,
    ) -> Option<TExprId> {
        if args.len() != 1 || args[0].name.is_some() {
            for a in args {
                self.expr(a.value, None);
            }
            let what = if rig {
                "the character or rig"
            } else {
                "the Instance"
            };
            self.error(span, format!("`{n}.{verb}` takes one value, {what}"));
            return None;
        }
        let x = self.expr(args[0].value, None);
        let ty = self.p.expr(x).ty;
        if matches!(self.p.types.get(ty), Ty::Error) {
            return Some(x);
        }
        let api = api();
        let Some(c) = self.p.types.class_of(ty) else {
            let d = Diagnostic::new(
                self.p.expr(x).span,
                format!(
                    "`{n}.{verb}` takes an Instance, and this is {}",
                    self.name_of(ty)
                ),
            );
            let d = if matches!(self.p.types.get(ty), Ty::Optional(_)) {
                d.help(format!(
                    "it may be nil: name it first, as in `{}`",
                    self.sure_line("body", "player.Character")
                ))
            } else {
                d
            };
            self.diags.push(d);
            return None;
        };
        if rig
            && !["Model", "Humanoid", "AnimationController", "Animator"]
                .iter()
                .any(|k| api.is_a(c as usize, api.class(k).unwrap()))
        {
            self.diags.push(
                Diagnostic::new(
                    self.p.expr(x).span,
                    format!(
                        "a `{}` can't play an animation",
                        api.classes[c as usize].name
                    ),
                )
                .help("give a model with a `Humanoid` or an `AnimationController`, such as a player's `Character`"),
            );
            return None;
        }
        Some(x)
    }

    /// `Axe.of(body).chop`: the asset loaded on that Instance, once.
    fn asset_of(&mut self, sid: StructId, args: &[Arg], field: &tree::Name, span: Span) -> TExprId {
        let n = self.p.structs[sid as usize].name.clone();
        let i = self.asset_index(sid, field);
        if let Some(i) = i
            && self.asset_image(sid, i)
        {
            for a in args {
                self.expr(a.value, None);
            }
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!(
                        "`{n}.{}` is an image's id, the same for every Instance",
                        field.text
                    ),
                )
                .help(format!("`label.Image = {n}.{}`", field.text)),
            );
            return self.err_expr(span);
        }
        if i.is_some_and(|i| self.asset_shape(sid, i)) {
            for a in args {
                self.expr(a.value, None);
            }
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{n}.{}` is a model, which nothing plays", field.text),
                )
                .help(format!("a copy of it is `{n}.{}.Clone()`", field.text)),
            );
            return self.err_expr(span);
        }
        let sound = i.is_some_and(|i| self.asset_sound(sid, i));
        let Some(x) = self.asset_target(&n, "of", args, i.is_some() && !sound, span) else {
            return self.err_expr(span);
        };
        let Some(i) = i else {
            return self.err_expr(span);
        };
        let class = if sound { "Sound" } else { "AnimationTrack" };
        let ty = self
            .p
            .types
            .add(Ty::Class(api().class(class).unwrap() as u32));
        self.p.add(TExprKind::AssetOf(sid, i, x), ty, span)
    }

    /// `Heavy.animate(body)`, with what it lasts until, and
    /// `Heavy.animates(body)`.
    fn asset_call(
        &mut self,
        sid: StructId,
        method: &tree::Name,
        args: &[Arg],
        until: Option<&tree::Until>,
        span: Span,
    ) -> TExprId {
        let n = self.p.structs[sid as usize].name.clone();
        let verb = method.text.as_str();
        if verb != "animate" && verb != "animates" {
            for a in args {
                self.expr(a.value, None);
            }
            let msg = if verb == "of" {
                let first = self.p.structs[sid as usize]
                    .fields
                    .first()
                    .map_or("chop".to_string(), |f| f.0.to_string());
                format!("`{n}.of(x)` reads one asset: `{n}.of(x).{first}`")
            } else if self.p.structs[sid as usize]
                .fields
                .iter()
                .any(|f| f.0 == verb)
            {
                format!("`{n}.{verb}` is an asset; play it with `{n}.of(x).{verb}.Play()`")
            } else {
                format!(
                    "an asset struct has `{n}.of(x).asset`, `{n}.animate(character)` and `{n}.animates(character)`"
                )
            };
            self.error(span, msg);
            return self.err_expr(span);
        }
        let x = self.asset_target(&n, verb, args, true, span);
        let until = until.map(|u| self.until(u));
        // Only a struct that says it is a character's moves gives them.
        if !self.moves.contains(&sid) {
            let mut d = Diagnostic::new(
                method.span,
                format!("`{n}.{verb}` gives a character its moves, and `{n}` isn't `Moves`"),
            );
            // Any asset struct gave its moves, without saying so.
            if let Some(decl) = self.declared(sid) {
                d = d.old_form(Fix::Is {
                    title: format!("Say `asset struct {n}: Moves`"),
                    name: decl,
                    what: "Moves".to_string(),
                });
            }
            self.diags.push(d.help(format!(
                    "`asset struct {n}: Moves`, each of its fields one of {}",
                    MOVES
                        .iter()
                        .map(|m| format!("`{}`", m.0))
                        .collect::<Vec<_>>()
                        .join(", ")
                )));
        } else if self.p.structs[sid as usize].fields.is_empty() {
            self.error(span, format!("`{n}` has no animations to give a character"));
        }
        let Some(x) = x else {
            return self.err_expr(span);
        };
        if verb == "animates" {
            if let Some(u) = until {
                let at = self.p.expr(u).span;
                self.error(
                    at,
                    "`until` goes after `animate`, which starts something".to_string(),
                );
            }
            return self.p.add(TExprKind::Animates(sid, x), BOOL, span);
        }
        self.p.add(TExprKind::Animate(sid, x, until), UNIT, span)
    }

    /// An `input struct`'s field: an action, whose type says what its state
    /// is, and whose `@keys` say what moves it on each device.
    /// Gives the field's type as a value: its state, a `bool` for an `Aim`.
    fn action(
        &mut self,
        sid: StructId,
        attrs: &[tree::Attr],
        name: &tree::Name,
        ty: TypeId,
        default: Option<ExprId>,
    ) -> TypeId {
        let n = &name.text;
        let kind = match self.p.types.get(ty) {
            Ty::Bool => Some(ActionKind::Bool),
            Ty::Number => Some(ActionKind::Direction1D),
            Ty::Data(d, _) if api().datatypes[*d as usize].name == "Vector2" => {
                Some(ActionKind::Direction2D)
            }
            Ty::Struct(s, _) if Some(*s) == self.aim => Some(ActionKind::Aim),
            Ty::Data(d, _) if api().datatypes[*d as usize].name == "CFrame" => {
                Some(ActionKind::Pose)
            }
            _ => None,
        };
        let Some(kind) = kind else {
            // No type at all is told where it is written.
            if ty == ERROR {
                return ty;
            }
            self.diags.push(
                Diagnostic::new(
                    name.span,
                    format!("an action is a `bool`, a `number`, a `Vector2`, an `Aim` or a `CFrame`, which is what its keys give: `{n}` is a `{}`", self.p.types.name(ty)),
                )
                .help("a button is a `bool`, or an `Aim` when it says where the player aims; two keys or a trigger a `number`, from -1 to 1; four keys or a stick a `Vector2`; a head or hand a `CFrame` with `@track(.RightHand)`"),
            );
            return ty;
        };
        if kind == ActionKind::Pose {
            return self.pose(sid, attrs, name, ty, default);
        }
        let state = if kind == ActionKind::Aim { BOOL } else { ty };
        if let Some(d) = default {
            self.diags.push(
                Diagnostic::new(
                    self.tree.expr(d).span,
                    "an action starts at rest: `false`, `0` or `Vector2.zero`".to_string(),
                )
                .help("take the `= ...` away"),
            );
        }
        if api()
            .class("InputContext")
            .is_some_and(|c| api().member(c, n).is_some())
            || n == "of"
        {
            self.error(
                name.span,
                format!(
                    "`{n}` is a name the `InputContext` has already: name the action otherwise"
                ),
            );
        }
        let mut keys: Vec<Keys> = Vec::new();
        let mut touch: Option<Option<String>> = None;
        let mut touch_at: Option<Span> = None;
        let mut found = false;
        let mut limit = None;
        let mut limited = false;
        let mut vr: Option<Option<Keys>> = None;
        for a in attrs {
            if a.name.text == "limit" {
                if limited {
                    self.error(a.span, "an action takes one `@limit`".to_string());
                    continue;
                }
                limited = true;
                limit = self.action_limit(sid, a, kind, n);
                continue;
            }
            if a.name.text != "keys" {
                let help = if matches!(a.name.text.as_str(), "track" | "reach") {
                    format!(
                        "`@{}` goes before a `CFrame`, a head or hand the player moves; `{n}` is pressed or moved by keys",
                        a.name.text
                    )
                } else {
                    "an action says its keys, `@keys(.Space, .ButtonA, touch: \"Jump\")`, and may take `@limit(per_second: 4)`".to_string()
                };
                self.diags.push(
                    Diagnostic::new(a.span, format!("an action has no `@{}`", a.name.text))
                        .help(help),
                );
                continue;
            }
            if found {
                self.error(
                    a.span,
                    "an action takes one `@keys`, with every key in it".to_string(),
                );
                continue;
            }
            found = true;
            for arg in a.args.as_deref().unwrap_or(&[]) {
                let at = self.tree.expr(arg.value).span;
                match &arg.name {
                    Some(t) if t.text == "touch" => {
                        match &self.tree.expr(arg.value).kind {
                            ExprKind::String(text) if !text.is_empty() => {
                                touch = Some(Some(text.clone()))
                            }
                            ExprKind::Nil => touch = Some(None),
                            _ => self.diags.push(
                                Diagnostic::new(
                                    at,
                                    "`touch:` is the text of the button Rivet makes for it, or `nil` for none".to_string(),
                                )
                                .help("`touch: \"Jump\"`"),
                            ),
                        }
                        if kind == ActionKind::Aim {
                            touch_at = Some(at);
                        }
                        if kind == ActionKind::Direction2D
                            && touch.as_ref().is_some_and(|t| t.is_some())
                        {
                            self.diags.push(
                                Diagnostic::new(at, "a `Vector2` has no touch button: a stick on the screen is planned".to_string())
                                    .help("write `touch: nil`; Roblox's own stick still moves the character"),
                            );
                        }
                    }
                    Some(t) if t.text == "vr" => {
                        if vr.is_some() {
                            self.error(t.span, "an action takes one `vr:` button".to_string());
                            continue;
                        }
                        if matches!(self.tree.expr(arg.value).kind, ExprKind::Nil) {
                            vr = Some(None);
                            continue;
                        }
                        let Some(k) = self.keys(arg.value, kind, n) else {
                            continue;
                        };
                        if k.parts()
                            .iter()
                            .any(|(key, _)| device(key) != Device::Gamepad)
                        {
                            self.diags.push(
                                Diagnostic::new(at, "`vr:` is a button of a headset's controllers, which report as a gamepad's".to_string())
                                    .help("`vr: .ButtonR1` for a grip, `.ButtonR2` for a trigger, `.ButtonA`, `.Thumbstick2`, or `vr: nil` for none in a headset"),
                            );
                            continue;
                        }
                        vr = Some(Some(k));
                    }
                    Some(other) => self.diags.push(
                        Diagnostic::new(
                            other.span,
                            format!(
                                "`@keys` takes keys, then `vr:` and `touch:`; it has no `{}:`",
                                other.text
                            ),
                        )
                        .help("`@keys(.Space, .ButtonA, vr: .ButtonB, touch: \"Jump\")`"),
                    ),
                    None => {
                        if let Some(k) = self.keys(arg.value, kind, n) {
                            keys.push(k);
                        }
                    }
                }
            }
        }
        if !found {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` says no keys")).help(
                    if kind == ActionKind::Aim {
                        "`@keys(.MouseLeftButton, .ButtonR2)` before it".to_string()
                    } else {
                        format!(
                            "`@keys(.Space, .ButtonA, touch: \"{}\")` before it",
                            title(n)
                        )
                    },
                ),
            );
            return state;
        }
        let devices: Vec<Device> = keys
            .iter()
            .flat_map(|k| k.parts().into_iter().map(|(key, _)| device(key)))
            .collect();
        if !keys.is_empty() && !devices.contains(&Device::Keyboard) {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` has no key on a keyboard or mouse, so a player at a computer can't use it"))
                    .help("give it one too, such as `.E` or `.MouseLeftButton`"),
            );
        }
        if !keys.is_empty() && !devices.contains(&Device::Gamepad) {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` has no gamepad button, so a player with a gamepad or on a console can't use it"))
                    .help("give it one too, such as `.ButtonX`"),
            );
        }
        // On touch an `Aim` is a tap on the world, so it needs no button.
        let touch = match touch {
            None if kind == ActionKind::Aim => Some(None),
            t => t,
        };
        let Some(touch) = touch else {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` doesn't say what a player on a phone uses"))
                    .help(if kind == ActionKind::Direction2D {
                        "add `touch: nil`: a `Vector2` has no touch button yet".to_string()
                    } else {
                        format!("add `touch: \"{}\"` to `@keys` for a button on the screen, or `touch: nil` for none", title(n))
                    }),
            );
            return state;
        };
        let def = &mut self.p.inputs.iter_mut().find(|d| d.sid == sid);
        let action = ActionDef {
            name: n.clone(),
            kind,
            keys,
            touch,
            hears: Hears::Nothing,
            limit,
            vr,
            track: None,
        };
        match def {
            Some(d) => d.actions.push(action),
            None => self.p.inputs.push(InputDef {
                sid,
                actions: vec![action],
            }),
        }
        if let Some(at) = touch_at {
            self.aim_buttons.push((sid, n.clone(), at));
        }
        state
    }

    /// Whether an input struct's action is a head or hand, a `Pose`.
    fn is_pose(&self, sid: StructId, i: u32) -> bool {
        self.p
            .inputs
            .iter()
            .find(|d| d.sid == sid)
            .and_then(|d| d.actions.get(i as usize))
            .is_some_and(|a| a.kind == ActionKind::Pose)
    }

    /// A `CFrame` action: a head or hand the player moves, `@track(.Head)`,
    /// `.LeftHand` or `.RightHand`, with `@reach(n)`, the studs past which
    /// the server pulls it back. It has no keys: a headset moves it, and
    /// without one the camera and where the player aims.
    fn pose(
        &mut self,
        sid: StructId,
        attrs: &[tree::Attr],
        name: &tree::Name,
        ty: TypeId,
        default: Option<ExprId>,
    ) -> TypeId {
        let n = &name.text;
        if let Some(d) = default {
            self.diags.push(
                Diagnostic::new(
                    self.tree.expr(d).span,
                    "a head or hand is where the player has it: it starts nowhere of the game's"
                        .to_string(),
                )
                .help("take the `= ...` away"),
            );
        }
        let mut track: Option<String> = None;
        let mut reach: Option<f64> = None;
        let mut seen_track = false;
        let mut seen_reach = false;
        for a in attrs {
            let args = a.args.as_deref().unwrap_or(&[]);
            match a.name.text.as_str() {
                "track" => {
                    if seen_track {
                        self.error(a.span, "a pose takes one `@track`".to_string());
                        continue;
                    }
                    seen_track = true;
                    let item = match args {
                        [arg] if arg.name.is_none() => match &self.tree.expr(arg.value).kind {
                            ExprKind::Case(k) => Some(k.clone()),
                            _ => None,
                        },
                        _ => None,
                    };
                    match item {
                        Some(k) if matches!(k.text.as_str(), "Head" | "LeftHand" | "RightHand") => {
                            self.track_member(k.span);
                            track = Some(k.text.clone())
                        }
                        Some(k) if k.text == "Floor" => self.diags.push(
                            Diagnostic::new(k.span, "`.Floor` is where the play area is, not something the player moves".to_string())
                                .help("`@track(.Head)`, `@track(.LeftHand)` or `@track(.RightHand)`"),
                        ),
                        _ => self.diags.push(
                            Diagnostic::new(a.span, "`@track` names what the player moves: `.Head`, `.LeftHand` or `.RightHand`".to_string())
                                .help("`@track(.RightHand)`"),
                        ),
                    }
                }
                "reach" => {
                    if seen_reach {
                        self.error(a.span, "a pose takes one `@reach`".to_string());
                        continue;
                    }
                    seen_reach = true;
                    let value = match args {
                        [arg] if arg.name.is_none() => match self.tree.expr(arg.value).kind {
                            ExprKind::Number(x, _) if x > 0.0 && x.is_finite() => Some(x),
                            _ => None,
                        },
                        _ => None,
                    };
                    match value {
                        Some(x) => reach = Some(x),
                        None => self.diags.push(
                            Diagnostic::new(a.span, "`@reach` is how many studs a hand may be from the head, or the head from the character's root, a number above 0 written out".to_string())
                                .help("`@reach(4)`"),
                        ),
                    }
                }
                "keys" => self.diags.push(
                    Diagnostic::new(a.span, format!("`{n}` is a `CFrame`, a head or hand the player moves: no key moves it"))
                        .help("`@track(.RightHand)` names the hand; without a headset Rivet puts it where the player aims"),
                ),
                "limit" => self.diags.push(
                    Diagnostic::new(a.span, format!("`{n}` is sent at most 20 times a second already, and with each press"))
                        .help("take `@limit` away"),
                ),
                other => self.diags.push(
                    Diagnostic::new(a.span, format!("a pose has no `@{other}`"))
                        .help("`@track(.RightHand)` and `@reach(4)`"),
                ),
            }
        }
        if !seen_track {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` is a `CFrame`, so it is a head or hand the player moves, and says which"))
                    .help("`@track(.RightHand)` before it, with `@reach(4)`"),
            );
            return ty;
        }
        if !seen_reach {
            self.diags.push(
                Diagnostic::new(name.span, format!("`{n}` doesn't say how far it reaches, so the server can't tell a hand from one a client made up"))
                    .help(if track.as_deref() == Some("Head") {
                        "`@reach(3)`: the studs the head may be from the character's root"
                    } else {
                        "`@reach(4)`: the studs the hand may be from the head"
                    }),
            );
            return ty;
        }
        let (Some(track), Some(reach)) = (track, reach) else {
            return ty;
        };
        let twice = self.p.inputs.iter().find(|d| d.sid == sid).and_then(|d| {
            d.actions
                .iter()
                .find(|a| a.track.as_ref().is_some_and(|t| t.0 == track))
                .map(|a| a.name.clone())
        });
        if let Some(other) = twice {
            self.error(name.span, format!("`{other}` tracks `.{track}` already"));
            return ty;
        }
        let action = ActionDef {
            name: n.clone(),
            kind: ActionKind::Pose,
            keys: Vec::new(),
            touch: None,
            hears: Hears::Nothing,
            limit: None,
            vr: None,
            track: Some((track, reach)),
        };
        match self.p.inputs.iter_mut().find(|d| d.sid == sid) {
            Some(d) => d.actions.push(action),
            None => self.p.inputs.push(InputDef {
                sid,
                actions: vec![action],
            }),
        }
        ty
    }

    /// `@limit(per_second: n)` before an action the server hears: how many
    /// times a second each player may press it. A press past that is
    /// dropped, and so its release changes nothing. A stick's or trigger's
    /// changes carry its state, so one dropped would leave the server's
    /// state wrong; a client sends them at most 20 times a second already.
    fn action_limit(
        &mut self,
        sid: StructId,
        a: &tree::Attr,
        kind: ActionKind,
        n: &str,
    ) -> Option<f64> {
        if self.p.structs[sid as usize].input == Some(Side::Client) {
            self.diags.push(
                Diagnostic::new(
                    a.span,
                    "a `client input struct` sends the server nothing, so there is nothing to limit"
                        .to_string(),
                )
                .help("make it an `input struct`, whose presses the server hears, or limit the remote its handler calls"),
            );
            return None;
        }
        if !kind.button() {
            self.diags.push(
                Diagnostic::new(
                    a.span,
                    format!("`{n}` sends each change of its state, and a change dropped would leave the server's state wrong until the next"),
                )
                .help("a client sends a stick or trigger at most 20 times a second already: `@limit` a button or an `Aim`"),
            );
            return None;
        }
        let per_second = match a.args.as_deref() {
            Some([arg]) if arg.name.as_ref().is_some_and(|t| t.text == "per_second") => arg.value,
            _ => {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        "an action's `@limit` says how many times a second each player may press it"
                            .to_string(),
                    )
                    .help("`@limit(per_second: 4)`"),
                );
                return None;
            }
        };
        let e = self.tree.expr(per_second);
        match e.kind {
            ExprKind::Number(x, _) if x > 0.0 && x.is_finite() => Some(x),
            _ => {
                self.diags.push(
                    Diagnostic::new(
                        e.span,
                        "`per_second` is how many presses a second, a number above 0, written out"
                            .to_string(),
                    )
                    .help("`@limit(per_second: 4)`, or `0.5` for one press every two seconds"),
                );
                None
            }
        }
    }

    /// An input struct's `Aim`s, once all its actions are read. On touch, a
    /// tap on the world presses one: with one, that one, so a button would
    /// pick nothing; with several, the one picked last with its button, so
    /// each needs one.
    fn aims_of(&mut self, sid: StructId, at: Span) {
        let buttons: Vec<(String, Span)> = self
            .aim_buttons
            .iter()
            .filter(|(s, _, _)| *s == sid)
            .map(|(_, n, at)| (n.clone(), *at))
            .collect();
        let Some(def) = self.p.inputs.iter().find(|d| d.sid == sid) else {
            return;
        };
        let aims: Vec<(String, bool)> = def
            .actions
            .iter()
            .filter(|a| a.kind == ActionKind::Aim)
            .map(|a| (a.name.clone(), a.touch.is_some()))
            .collect();
        let name = self.p.structs[sid as usize].name.clone();
        if aims.len() == 1 {
            if let (true, Some((n, at))) = (aims[0].1, buttons.first()) {
                self.diags.push(
                    Diagnostic::new(*at, format!("`{n}` is the only `Aim` in `{name}`: on touch a tap on the world presses it, so a button would pick nothing"))
                        .help("take `touch:` away"),
                );
            }
            return;
        }
        let without: Vec<String> = aims
            .iter()
            .filter(|(_, b)| !b)
            .map(|(n, _)| format!("`{n}`"))
            .collect();
        if aims.len() > 1 && !without.is_empty() {
            let these = match without.as_slice() {
                [one] => format!("{one} has"),
                [rest @ .., last] => format!("{} and {last} have", rest.join(", ")),
                [] => unreachable!(),
            };
            self.diags.push(
                Diagnostic::new(at, format!("`{name}` has {} `Aim`s, and on touch a tap on the world presses the one picked with its button: {these} none", aims.len()))
                    .help(format!("give each a button that picks it: `touch: \"{}\"`", title(aims.iter().find(|(_, b)| !b).map(|(n, _)| n.as_str()).unwrap_or("Aim")))),
            );
        }
    }

    /// One binding in `@keys`: a key, `(.Q, .E)` or `(.W, .A, .S, .D)`, as
    /// the action's type takes it.
    /// For the editor: a key, `.ButtonR2`, names a `KeyCode`.
    fn key_member(&mut self, span: Span) {
        if let Some(&e) = api().enum_index.get("KeyCode") {
            self.member(span, Recv::RobloxEnum(e));
        }
    }

    /// For the editor: `.RightHand` in `@track` or `pose` is a `UserCFrame`.
    fn track_member(&mut self, span: Span) {
        if let Some(&e) = api().enum_index.get("UserCFrame") {
            self.member(span, Recv::RobloxEnum(e));
        }
    }

    /// For the editor: `Pressed` or `GetState` names an InputAction's member.
    fn action_member(&mut self, span: Span) {
        let ty = self
            .p
            .types
            .add(Ty::Class(api().class("InputAction").unwrap() as u32));
        self.member(span, Recv::Ty(ty));
    }

    fn keys(&mut self, e: ExprId, kind: ActionKind, action: &str) -> Option<Keys> {
        let at = self.tree.expr(e).span;
        let one = |c: &mut Self, e: ExprId| -> Option<String> {
            let x = c.tree.expr(e);
            let ExprKind::Case(k) = &x.kind else {
                c.diags.push(
                    Diagnostic::new(x.span, "a key is a `KeyCode`, written `.Space`".to_string())
                        .help("`.E`, `.ButtonX`, `.MouseLeftButton`, `.Thumbstick1`"),
                );
                return None;
            };
            let known = api()
                .enum_index
                .get("KeyCode")
                .is_some_and(|&en| api().enums[en].items.iter().any(|(i, _)| *i == k.text));
            if !known {
                c.error(k.span, format!("`KeyCode` has no `{}`", k.text));
                return None;
            }
            c.key_member(k.span);
            if device(&k.text) == Device::Other {
                c.diags.push(
                    Diagnostic::new(
                        k.span,
                        format!("`.{}` is not a key, a button, a trigger or a stick", k.text),
                    )
                    .help("a pointer, a wheel, a pinch or a sensor as a key is planned"),
                );
                return None;
            }
            if let Some(does) = roblox_keeps(&k.text) {
                c.diags.push(
                    Diagnostic::new(
                        k.span,
                        format!(
                            "`.{}` is Roblox's own: it {does}, whatever a game binds",
                            k.text
                        ),
                    )
                    .help(if device(&k.text) == Device::Gamepad {
                        "bind another button, such as `.ButtonY` or `.DPadUp`"
                    } else {
                        "bind another key, such as `.M`"
                    }),
                );
            }
            Some(k.text.clone())
        };
        let items: Vec<ExprId> = match &self.tree.expr(e).kind {
            ExprKind::Tuple(items) => items.clone(),
            _ => vec![e],
        };
        let keys: Vec<String> = items.iter().filter_map(|&i| one(self, i)).collect();
        if keys.len() != items.len() {
            return None;
        }
        let stick = |k: &str| k == "Thumbstick1" || k == "Thumbstick2";
        let trigger = |k: &str| k == "ButtonL2" || k == "ButtonR2";
        let wrong = |c: &mut Self, msg: String, help: &str| {
            c.diags
                .push(Diagnostic::new(at, msg).help(help.to_string()));
            None
        };
        let what = if kind == ActionKind::Aim {
            "an `Aim`"
        } else {
            "a `bool`"
        };
        match (kind, keys.as_slice()) {
            (ActionKind::Bool | ActionKind::Aim, [k]) if stick(k) => wrong(
                self,
                format!("`.{k}` is a stick, and `{action}` {what}"),
                "a stick gives a `Vector2`",
            ),
            (ActionKind::Bool | ActionKind::Aim, [k]) => Some(Keys::One(k.clone())),
            (ActionKind::Bool | ActionKind::Aim, _) => wrong(
                self,
                format!("`{action}` is {what}: each key presses it alone"),
                "write each key on its own: `@keys(.E, .F, .ButtonX, touch: nil)`",
            ),
            (ActionKind::Direction1D, [k]) if trigger(k) => Some(Keys::One(k.clone())),
            (ActionKind::Direction1D, [_]) => wrong(
                self,
                format!("`{action}` is a `number`, from -1 to 1: one key alone only gives one end"),
                "two keys, the one for -1 first, `(.Q, .E)`, or a trigger, `.ButtonR2`",
            ),
            (ActionKind::Direction1D, [a, b]) if !stick(a) && !stick(b) => {
                Some(Keys::Two(a.clone(), b.clone()))
            }
            (ActionKind::Direction1D, _) => wrong(
                self,
                format!("`{action}` is a `number`, from -1 to 1"),
                "two keys, the one for -1 first, `(.Q, .E)`, or a trigger, `.ButtonR2`",
            ),
            (ActionKind::Direction2D, [k]) if stick(k) => Some(Keys::One(k.clone())),
            (ActionKind::Direction2D, [u, l, d, r])
                if !stick(u) && !stick(l) && !stick(d) && !stick(r) =>
            {
                Some(Keys::Four(u.clone(), l.clone(), d.clone(), r.clone()))
            }
            (ActionKind::Pose, _) => None,
            (ActionKind::Direction2D, _) => wrong(
                self,
                format!("`{action}` is a `Vector2`"),
                "a stick, `.Thumbstick1`, or four keys in the order of W, A, S and D: up, left, down, right, `(.W, .A, .S, .D)`",
            ),
        }
    }

    /// The action of an input struct a name says, or an error naming them.
    fn action_index(&mut self, sid: StructId, name: &tree::Name) -> Option<u32> {
        let def = &self.p.structs[sid as usize];
        if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == name.text) {
            return Some(i as u32);
        }
        let names: Vec<String> = def
            .fields
            .iter()
            .map(|(n, _, _)| format!("`{n}`"))
            .collect();
        let near = Self::nearest(&name.text, def.fields.iter().map(|(n, _, _)| n.as_str()));
        let mut d = Diagnostic::new(
            name.span,
            format!("`{}` has no action `{}`", def.name, name.text),
        );
        d = match near {
            Some(near) => d.did_you_mean(&near),
            None => d.help(format!("its actions are {}", names.join(", "))),
        };
        self.diags.push(d);
        None
    }

    /// `Net.swing.Pressed`, `Released` or `StateChanged`, and `Net.of(player).swing`:
    /// what an input struct's actions do and hold.
    fn input_field(&mut self, obj: ExprId, field: &tree::Name, span: Span) -> Option<TExprId> {
        let api = api();
        match self.tree.expr(obj).kind.clone() {
            ExprKind::Field(inner, action) => {
                let ExprKind::Name(n) = &self.tree.expr(inner).kind else {
                    return None;
                };
                let Some(Binding::Struct(sid)) = self.lookup(n) else {
                    return None;
                };
                let side = self.p.structs[sid as usize].input?;
                let which = match field.text.as_str() {
                    "Pressed" => 0,
                    "Released" => 1,
                    "StateChanged" => 2,
                    _ => return None,
                };
                self.saw(inner);
                self.member(action.span, Recv::Struct(sid));
                self.action_member(field.span);
                let i = match self.action_index(sid, &action) {
                    Some(i) => i,
                    None => return Some(self.err_expr(span)),
                };
                let state = self.p.structs[sid as usize].fields[i as usize].1;
                if which < 2 && !matches!(self.p.types.get(state), Ty::Bool) {
                    self.diags.push(
                        Diagnostic::new(
                            field.span,
                            format!(
                                "`{}` is a `{}`: only a `bool` is pressed and released",
                                action.text,
                                self.p.types.name(state)
                            ),
                        )
                        .help(format!(
                            "`on {n}.{}.StateChanged` runs on each change",
                            action.text
                        )),
                    );
                    return Some(self.err_expr(span));
                }
                let player = self
                    .p
                    .types
                    .add(Ty::Class(api.class("Player").unwrap() as u32));
                let mut params = Vec::new();
                if side == Side::Server {
                    params.push(player);
                }
                if which == 2 {
                    params.push(state);
                }
                // An `Aim`'s press says where.
                let aims = self.p.inputs.iter().any(|d| {
                    d.sid == sid
                        && d.actions
                            .iter()
                            .any(|a| a.name == action.text && a.kind == ActionKind::Aim)
                });
                if which == 0 && aims {
                    let aim = self.aim_struct();
                    params.push(self.p.types.add(Ty::Struct(aim, Vec::new())));
                }
                let ty = self.p.types.add(Ty::Signal(params, false));
                Some(self.p.add(TExprKind::InputSignal(sid, i, which), ty, span))
            }
            ExprKind::Call(callee, args) => {
                let ExprKind::Field(inner, of) = &self.tree.expr(callee).kind else {
                    return None;
                };
                let ExprKind::Name(n) = &self.tree.expr(*inner).kind else {
                    return None;
                };
                let Some(Binding::Struct(sid)) = self.lookup(n) else {
                    return None;
                };
                self.p.structs[sid as usize].input?;
                if of.text != "of" {
                    return None;
                }
                self.saw(*inner);
                self.member(of.span, Recv::Struct(sid));
                self.member(field.span, Recv::Struct(sid));
                if self.p.structs[sid as usize].input == Some(Side::Client) {
                    for a in &args {
                        self.expr(a.value, None);
                    }
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!("`{n}` is a `client input struct`: only each client hears it"),
                        )
                        .help(format!("on the client, `{n}.{}.GetState()`; for the server to hear it, take `client` away", field.text)),
                    );
                    return Some(self.err_expr(span));
                }
                if args.len() != 1 || args[0].name.is_some() {
                    self.error(span, format!("`{n}.of` takes one value, the player"));
                    return Some(self.err_expr(span));
                }
                let player = self
                    .p
                    .types
                    .add(Ty::Class(api.class("Player").unwrap() as u32));
                let p = self.expr_to(args[0].value, player);
                let i = match self.action_index(sid, field) {
                    Some(i) => i,
                    None => return Some(self.err_expr(span)),
                };
                let ty = self.p.structs[sid as usize].fields[i as usize].1;
                Some(self.p.add(TExprKind::InputOf(sid, i, p), ty, span))
            }
            _ => None,
        }
    }

    /// `@was(Garden)` before a `saved struct` or a `tag struct`: the old
    /// name, which stays its data store's or its tag's.
    fn old_struct_name(&mut self, sid: StructId, attrs: &[tree::Attr]) {
        let def = &self.p.structs[sid as usize];
        let (what, kept) = if def.saved {
            ("saved struct", "its players' saves")
        } else {
            ("tag struct", "the Instances tagged with it")
        };
        let own = def.name.clone();
        for a in attrs {
            if self.p.structs[sid as usize].kept_as.is_some() {
                self.error(a.span, format!("a {what} takes one `@was`"));
                continue;
            }
            let name = match a.args.as_deref() {
                Some(
                    [
                        tree::Arg {
                            name: None,
                            value,
                            spread: false,
                        },
                    ],
                ) => match &self.tree.expr(*value).kind {
                    tree::ExprKind::Name(n) => Some(n.clone()),
                    _ => None,
                },
                _ => None,
            };
            match name {
                Some(n) if n == own => self.diags.push(
                    Diagnostic::new(
                        a.span,
                        format!("`@was` names `{own}`'s old name, and `{own}` is its name now"),
                    )
                    .help(format!(
                        "without `@was`, `{own}` keeps {kept} by its own name"
                    )),
                ),
                Some(n) => self.p.structs[sid as usize].kept_as = Some((n, a.span)),
                None => self.diags.push(
                    Diagnostic::new(a.span, format!("`@was` takes the {what}'s old name")).help(
                        format!("`@was(Garden)` before `{what} {own}` keeps {kept} under `Garden`"),
                    ),
                ),
            }
        }
    }

    /// No two saved structs keep their saves in one data store, and no two
    /// tag structs one tag: a renamed one's old name is no other's.
    fn kept_names(&mut self) {
        let mut seen: HashMap<(bool, String), StructId> = HashMap::default();
        for sid in 0..self.p.structs.len() as StructId {
            let def = &self.p.structs[sid as usize];
            if (def.saved || def.tag.is_some()) && def.kept_as.is_none() {
                seen.insert((def.saved, def.name.clone()), sid);
            }
        }
        let mut by_old: HashMap<(bool, String), StructId> = HashMap::default();
        for sid in 0..self.p.structs.len() as StructId {
            let def = &self.p.structs[sid as usize];
            let Some((old, at)) = def.kept_as.clone() else {
                continue;
            };
            let key = (def.saved, old.clone());
            let other = seen.get(&key).or(by_old.get(&key)).copied();
            if let Some(o) = other {
                let (this, other) = (&def.name, &self.p.structs[o as usize].name);
                let (msg, help) = if def.saved {
                    (
                        format!(
                            "`{old}` is the data store of `{other}`, so `{this}` and `{other}` would share each player's save"
                        ),
                        "a saved struct's old name is one no other saved struct keeps its saves under",
                    )
                } else {
                    (
                        format!(
                            "`{old}` is the tag of `{other}`, so `{this}` and `{other}` would be the same Instances"
                        ),
                        "a tag struct's old name is one no other tag struct is tagged with",
                    )
                };
                self.diags.push(Diagnostic::new(at, msg).help(help));
                continue;
            }
            by_old.insert(key, sid);
        }
    }

    fn was(&mut self, attrs: &[tree::Attr]) -> Option<(String, Span)> {
        let mut found = None;
        for a in attrs {
            if matches!(
                a.name.text.as_str(),
                "leaderboard" | "again" | "once" | "sent" | "private"
            ) {
                continue;
            }
            if a.name.text != "was" {
                self.diags.push(
                    Diagnostic::new(a.span, format!("a field has no `@{}`", a.name.text))
                        .help("a saved field can say its old name, `@was(coins)`, a player's field can be on the leaderboard, `@leaderboard`, and a sent one can say how fine it goes, `@sent(nearest: 1 / 256)`"),
                );
                continue;
            }
            let name = match a.args.as_deref() {
                Some(
                    [
                        tree::Arg {
                            name: None,
                            value,
                            spread: false,
                        },
                    ],
                ) => match &self.tree.expr(*value).kind {
                    tree::ExprKind::Name(n) => Some(n.clone()),
                    _ => None,
                },
                _ => None,
            };
            match name {
                Some(n) if found.is_none() => found = Some((n, a.span)),
                Some(_) => self.error(a.span, "a field takes one `@was`".to_string()),
                None if a.args.as_ref().is_some_and(|args| args.len() == 2) => {
                    self.planned(a.span, "a saved field's old value read through a function")
                }
                None => self.diags.push(
                    Diagnostic::new(a.span, "`@was` takes the field's old name".to_string())
                        .help("`@was(coins)`"),
                ),
            }
        }
        found
    }

    /// The type parameters a function, struct or enum declares, `[T, U]`:
    /// each a new `Ty::Param`.
    fn type_params_of(&mut self, generics: &[tree::Generic]) -> Vec<TypeId> {
        let mut out: Vec<TypeId> = Vec::new();
        for g in generics {
            if let Some(b) = g.bounds.first() {
                let s = self.tree.ty(*b).span;
                self.planned(s, "a bound on a type parameter, `T: Priced`");
            }
            if out.iter().any(|&t| self.p.types.name(t) == g.name.text) {
                let msg = format!("`{}` is already a type parameter here", g.name.text);
                self.error(g.name.span, msg);
                continue;
            }
            if self.named_type_exists(&g.name.text) {
                let msg = format!(
                    "`{}` is already a type; a type parameter takes a name of its own",
                    g.name.text
                );
                self.error(g.name.span, msg);
            }
            let t = self.p.types.param(&g.name.text);
            self.names.defs.push((g.name.span, Sym::TypeParam(t)));
            out.push(t);
        }
        out
    }

    /// Type parameters by name, as the code inside their owner reads them.
    fn named_params(&self, params: &[TypeId]) -> HashMap<String, TypeId> {
        params.iter().map(|&t| (self.p.types.name(t), t)).collect()
    }

    /// `fn fire(self, value: T)` inside `struct Signal[T]`: a function whose
    /// first value is the struct, called `signal.fire(1)`. Its body is
    /// checked where the struct is declared.
    fn method_signature(&mut self, owner: Owner, m: &tree::Method) {
        let f = &m.f;
        let (sname, sparams) = self.owner_name(owner);
        let sid = match owner {
            Owner::Struct(sid) => Some(sid),
            Owner::Enum(_) | Owner::Class(_) => None,
        };
        let board = m
            .attrs
            .iter()
            .find(|a| a.name.text == "leaderboard" && sid.is_some());
        if let Some(a) = m.attrs.iter().find(|a| Some(*a) != board) {
            self.planned(a.span, "an attribute on a method");
            return;
        }
        if let Some(d) = self.other_word(&m.mods) {
            self.diags.push(d);
            return;
        }
        if let Some(w) = m.mods.first() {
            self.planned(w.span, "a word before a method's `fn`");
            return;
        }
        if let Some(sid) = sid {
            let def = &self.p.structs[sid as usize];
            if def.tag.is_some() || def.entity.is_some() {
                self.planned(f.name.span, "a method of a tag or entity struct");
                return;
            }
        }
        if !f.generics.is_empty() {
            self.planned(f.name.span, "a generic method");
            return;
        }
        // With no `self`, it is called on the struct's name: `Coin.gold(5)`.
        let has_self = f.params.first().is_some_and(|p| p.is_self);
        if f.name.text == "<" {
            self.planned(f.name.span, "comparing a struct or enum with `<`");
            return;
        }
        let op = is_operator(&f.name.text);
        if op && !self.operator_signature(&sname, f, has_self) {
            return;
        }
        // `fn -(self)` and `fn -(self, other: T)` are two: `-a` and `a - b`.
        if self.owner_methods(owner).iter().any(|(n, g)| {
            *n == f.name.text && (!op || self.p.fns[*g as usize].params.len() == f.params.len())
        }) {
            let msg = format!("`{}` is already a method of `{sname}`", f.name.text);
            self.error(f.name.span, msg);
            return;
        }
        if f.name.text == "cases" && matches!(owner, Owner::Enum(_)) {
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    format!("`{sname}.cases` is Rivet's own: every case of an enum whose cases hold nothing, in order"),
                )
                .help("name this function another way"),
            );
            return;
        }
        let clash = match owner {
            Owner::Struct(sid) => self.p.structs[sid as usize]
                .fields
                .iter()
                .any(|(n, _, _)| *n == f.name.text)
                .then_some("field"),
            Owner::Enum(eid) => self.p.enums[eid as usize]
                .cases
                .iter()
                .any(|c| c.name == f.name.text)
                .then_some("case"),
            Owner::Class(_) => None,
        };
        if let Owner::Class(class) = owner
            && !self.class_method_name(class, f)
        {
            return;
        }
        if let Some(what) = clash {
            let msg = format!("`{}` is already a {what} of `{sname}`", f.name.text);
            self.error(f.name.span, msg);
            return;
        }
        if has_self && f.name.text == "copy" && sid.is_some() {
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    format!(
                        "every struct has `copy()`, a new `{sname}` with the same field values"
                    ),
                )
                .help("name this method another way"),
            );
            return;
        }
        self.type_params = self.named_params(&sparams);
        let me = self.owner_type(owner);
        let mut params = Vec::new();
        let mut defaults = Vec::new();
        for (i, p) in f.params.iter().enumerate() {
            if p.is_self && i > 0 {
                self.error(p.name.span, "`self` is a method's first value");
                continue;
            }
            let ty = if i == 0 && has_self {
                if let Some(t) = p.ty {
                    let at = self.tree.ty(t).span;
                    self.error(
                        at,
                        format!("`self` is the `{sname}` itself: leave out its type"),
                    );
                }
                me
            } else {
                match p.ty {
                    Some(t) => self.ty(t),
                    None => {
                        self.error(
                            p.name.span,
                            format!("`{}` needs a type: `{}: int`", p.name.text, p.name.text),
                        );
                        ERROR
                    }
                }
            };
            let ty = self.many_param(f, i, ty, None);
            defaults.push(self.param_default(p, ty));
            let id = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
                side: Side::Both,
                made: Made::No,
            });
            params.push(id);
        }
        let ret = f.ret.map_or(UNIT, |r| self.ty(r));
        let until = self.lasts_until(f, &mut params, &mut defaults, false);
        self.type_params.clear();
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: format!("{sname}.{}", f.name.text),
            generics: sparams,
            params,
            many: f.params.last().is_some_and(|p| p.many),
            defaults,
            ret,
            until,
            body: Block::default(),
            span: f.name.span,
            side: Side::Both,
            remote: Remote::No,
            limit: None,
            caps: Vec::new(),
            product: None,
            test: None,
            helper: None,
            empty: false,
            latest: false,
            event: false,
            ruling: None,
        });
        self.names.defs.push((f.name.span, Sym::Fn(fid)));
        self.owner_methods_mut(owner)
            .push((f.name.text.clone(), fid));
        // `fn all() -> [Ore] { [.Stone, .Copper] }`, every case written
        // again, is `Ore.cases`.
        if let Owner::Enum(e) = owner
            && !has_self
            && self.every_case_list(e, f, ret)
        {
            self.every_case_fns.insert(fid);
            let mut d = Diagnostic::new(
                f.name.span,
                format!(
                    "`{sname}.{}` writes every case of `{sname}` again: `{sname}.cases` is that list",
                    f.name.text
                ),
            );
            if let Some(body) = &f.body {
                d = d.old_form(Fix::RemoveLines {
                    title: format!("Take out `{}`, which `{sname}.cases` says", f.name.text),
                    span: Span {
                        start: f.name.span.start,
                        end: body.span.end,
                    },
                });
            }
            self.diags.push(d.help(format!(
                "`{sname}.cases` gives every case in order, and a case added later too"
            )));
        }
        if let (Some(a), Some(sid)) = (board, sid) {
            let alone = has_self && self.p.fns[fid as usize].params.len() == 1;
            if !alone {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        "a method on the leaderboard takes `self` alone: the leaderboard shows what it gives".to_string(),
                    )
                    .help(format!("`fn {}(self) -> int`", f.name.text)),
                );
            }
            self.leaderboard_attr(sid, &m.attrs, ret, f.ret, &f.name);
        }
    }

    /// For each player struct with `@life` fields, the handler that sets
    /// them back as each life ends, as if the game had written
    /// `on Guise.life |player, guise| { ... }` at its top.
    fn life_handlers(&mut self) -> Vec<TStmt> {
        let mut out = Vec::new();
        for sid in 0..self.p.structs.len() as StructId {
            let def = &self.p.structs[sid as usize];
            if !def.per_player || def.life.is_empty() {
                continue;
            }
            let Some(fresh) = def.fresh else { continue };
            let span = self.p.expr(fresh).span;
            let record = def.name.to_lowercase();
            let player = self
                .p
                .types
                .add(Ty::Class(api().class("Player").unwrap() as u32));
            let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
            let signal = self.p.types.add(Ty::Signal(vec![player, me], false));
            let mut params = Vec::new();
            for (name, ty) in [("player".to_string(), player), (record, me)] {
                params.push(self.p.locals.len() as LocalId);
                self.p.locals.push(Local {
                    name,
                    ty,
                    mutable: false,
                    span,
                    side: Side::Both,
                    made: Made::No,
                });
            }
            let signal = self.p.add(TExprKind::PlayerLife(sid), signal, span);
            let x = self.p.add(TExprKind::Local(params[1]), me, span);
            let reset = self.p.add(TExprKind::PlayerLifeReset(sid, x), UNIT, span);
            out.push(TStmt::On {
                signal,
                until: None,
                params,
                body: Block {
                    stmts: vec![TStmt::Expr { expr: reset, span }],
                    tail: None,
                },
                span,
            });
        }
        out
    }

    /// `= false until life` after a field of a player struct: the field
    /// goes back to its default when each of the player's lives ends.
    /// Whether it is one.
    fn field_until(&mut self, sid: StructId, name: &tree::Name, u: &tree::Until) -> bool {
        let def = &self.p.structs[sid as usize];
        let at = u.word.span.to(self.tree.expr(u.owner).span);
        if def.saved {
            self.diags.push(
                Diagnostic::new(
                    at,
                    format!("a saved field is kept between visits, so `{}` can't go back each life", name.text),
                )
                .help("what lasts one life goes in a `player struct`, as `disguised: bool = false until life`"),
            );
            return false;
        }
        if !def.per_player {
            self.diags.push(
                Diagnostic::new(
                    at,
                    "a field that lasts `until life` is a player's: it goes in a `player struct`"
                        .to_string(),
                )
                .help(format!("`player struct {} {{ ... }}`", def.name)),
            );
            return false;
        }
        if !matches!(&self.tree.expr(u.owner).kind, tree::ExprKind::Name(n) if n == "life") {
            let name = def.name.clone();
            self.diags.push(
                Diagnostic::new(
                    at,
                    "a player's field lasts `until life`, one of their lives; nothing else ends it yet".to_string(),
                )
                .help(format!("a round's fields go back when the round ends with `{name}.reset()`, which sets every field back")),
            );
            return false;
        }
        true
    }

    /// `@again` before a field that holds a function the struct's owner runs
    /// again after going back, and `@once` before a bool that is true on
    /// the server alone, where it never runs again (`crate::again`,
    /// `crate::on_client`).
    fn again_attr(&mut self, sid: StructId, attrs: &[tree::Attr], ty: TypeId, name: &tree::Name) {
        for a in attrs {
            let again = match a.name.text.as_str() {
                "again" => true,
                "once" => false,
                _ => continue,
            };
            let held = self.p.types.strip_optional(ty);
            let (fits, msg, help) = if again {
                (
                    matches!(self.p.types.get(held), Ty::Fn(..) | Ty::Error),
                    "`@again` goes before a field that holds a function",
                    "`@again step: fn(Car)`: what is given to it may change only what it is given, since it runs again after going back",
                )
            } else {
                (
                    held == ty && matches!(self.p.types.get(ty), Ty::Bool | Ty::Error),
                    "`@once` goes before a bool",
                    "`@once server: bool`: true on the server alone, where a function that `@again` marks never runs again",
                )
            };
            if !fits {
                self.diags
                    .push(Diagnostic::new(a.span, msg.to_string()).help(help));
                continue;
            }
            if a.args.is_some() {
                let msg = format!("`@{}` takes no values", a.name.text);
                self.error(a.span, msg);
                continue;
            }
            let def = &mut self.p.structs[sid as usize];
            let list = if again { &mut def.again } else { &mut def.once };
            list.push(name.text.as_str().into());
        }
    }

    /// `@private` before a field: only the file it is written in, or the
    /// library that file is of, reads and sets it.
    fn private_attr(&mut self, sid: StructId, attrs: &[tree::Attr], name: &tree::Name) {
        for a in attrs.iter().filter(|a| a.name.text == "private") {
            if a.args.is_some() {
                self.error(a.span, "`@private` takes no values".to_string());
            }
            if self.p.structs[sid as usize].tag.is_some() {
                self.error(
                    a.span,
                    "a tag struct's field is its Instance's attribute, which anything in the place can set, so it can't be `@private`".to_string(),
                );
                continue;
            }
            self.p.structs[sid as usize]
                .private
                .push((name.text.clone(), name.span));
        }
    }

    /// Whether a field may be named here; says so when it is another file's
    /// own.
    fn open_field(&mut self, sid: StructId, field: &tree::Name) -> bool {
        let def = &self.p.structs[sid as usize];
        let Some(&(_, at)) = def.private.iter().find(|(n, _)| *n == field.text) else {
            return true;
        };
        let home = &self.parts[self.module_of(at)];
        let here = &self.parts[self.module_of(field.span)];
        if crate::source::together(&home.name, &here.name) {
            return true;
        }

        let whose = if crate::framework::owns(&home.name) {
            format!("`{}`", home.module)
        } else if let Some(p) = crate::source::package_of(&home.name) {
            format!("the package `{p}`")
        } else {
            format!("`{}`", home.name)
        };
        let msg = format!(
            "`{}` of `{}` is private: only {whose} reads and sets it",
            field.text, def.name
        );

        // What it gives everyone: the fields left, and its methods.
        let gives: Vec<String> = def
            .fields
            .iter()
            .map(|(n, _, _)| n)
            .filter(|n| !def.private.iter().any(|(p, _)| p == *n))
            .map(|n| format!("`{n}`"))
            .chain(def.methods.iter().map(|(n, _)| format!("`{n}()`")))
            .collect();
        let mut d = Diagnostic::new(field.span, msg);
        if !gives.is_empty() {
            d = d.help(format!("it has {}", gives.join(", ")));
        }
        self.diags.push(d);
        false
    }

    /// `@sent(nearest: 1 / 256)` before a number or a Roblox value made of
    /// numbers, which says how fine a remote sends it, and `@sent(never)`
    /// before a field the other side has the default of.
    fn sent_attr(
        &mut self,
        sid: StructId,
        attrs: &[tree::Attr],
        ty: TypeId,
        default: Option<TExprId>,
        name: &tree::Name,
    ) {
        let mut seen = false;
        for a in attrs.iter().filter(|a| a.name.text == "sent") {
            if seen {
                self.error(a.span, "a field takes one `@sent`".to_string());
                continue;
            }
            seen = true;
            let def = &self.p.structs[sid as usize];
            let kind = if def.saved {
                "`saved struct`"
            } else if def.per_player {
                "`player struct`"
            } else if def.tag.is_some() {
                "`tag struct`"
            } else if def.entity.is_some() {
                "`entity struct`"
            } else if def.value {
                "`value struct`"
            } else {
                ""
            };
            if !kind.is_empty() {
                let msg = format!(
                    "`@sent` says how a remote sends a field of a plain struct, and `{}` is a {kind}",
                    def.name
                );
                self.error(a.span, msg);
                continue;
            }
            let Some(sent) = self.sent_said(a, ty, default, name) else {
                continue;
            };
            let sent = (name.text.clone(), sent);
            self.p.structs[sid as usize].sent.push(sent);
        }
    }

    fn sent_said(
        &mut self,
        a: &tree::Attr,
        ty: TypeId,
        default: Option<TExprId>,
        name: &tree::Name,
    ) -> Option<Sent> {
        let args = a.args.as_deref().unwrap_or(&[]);
        let is_never = |x: &tree::Arg| {
            x.name.is_none()
                && matches!(&self.tree.expr(x.value).kind, ExprKind::Name(n) if n == "never")
        };
        if let [one] = args
            && is_never(one)
        {
            let left_out = match default {
                Some(d) => self.p.written_out(d) || self.p.expr(d).ty == ERROR,
                None => self.p.types.is_optional(ty) || ty == ERROR,
            };
            if left_out {
                return Some(Sent::Never);
            }
            let msg = match default {
                Some(_) => format!(
                    "the other side fills in `{}` with its default, which has to be written out, and this one is worked out",
                    name.text
                ),
                None => format!(
                    "`{}` is never sent, so the other side needs a default for it",
                    name.text
                ),
            };
            let ty = self.name_of(ty);
            self.diags.push(Diagnostic::new(a.span, msg).help(format!(
                "`{}: {ty} = ...`, with a number, a text, `Vector3(0, 0, 0)` or an empty list",
                name.text
            )));
            return None;
        }
        // How fine each part is, by its name.
        let (mut nearest, mut turn) = (None, None);
        for x in args {
            let said = match x.name.as_ref().map(|n| n.text.as_str()) {
                Some("nearest") => &mut nearest,
                Some("turn") => &mut turn,
                _ => {
                    self.not_sent_so(a.span);
                    return None;
                }
            };
            if x.spread || said.is_some() {
                self.not_sent_so(a.span);
                return None;
            }
            let Some(step) = self.worked_out(x.value, 0) else {
                let at = self.tree.expr(x.value).span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "how fine a field is sent is a number written out".to_string(),
                    )
                    .help("`@sent(nearest: 1 / 256)`, or `@sent(nearest: FINE)` below `let FINE = 1 / 256`"),
                );
                return None;
            };
            // The names in it are read, for the editor and the lints.
            self.in_defaults = true;
            self.expr_to(x.value, NUMBER);
            self.in_defaults = false;
            // Finer than this, a double can't count a place's studs in steps.
            if !(1e-9..=1e9).contains(&step) {
                let at = self.tree.expr(x.value).span;
                self.error(
                    at,
                    "how fine a field is sent is above 0: from a billionth to a billion"
                        .to_string(),
                );
                return None;
            }
            *said = Some(step);
        }
        let Some(step) = nearest else {
            self.not_sent_so(a.span);
            return None;
        };
        let inner = self.each_of(ty);
        let base = self.p.types.base(inner);
        let kind = match self.p.types.get(base) {
            Ty::Number => "number",
            Ty::Data(d, _) => api().datatypes[*d as usize].name.as_str(),
            Ty::Error => return None,
            _ => "",
        };
        if !matches!(kind, "number" | "Vector3" | "Vector2" | "CFrame") {
            let msg = format!(
                "`@sent(nearest: ...)` rounds a number, a Vector3, a Vector2 or a CFrame, and `{}` is {}",
                name.text,
                self.name_of(ty)
            );
            let help = match self.p.types.get(base) {
                Ty::Int => {
                    "an int is sent whole, in the fewest bytes that hold it: leave `@sent` out"
                }
                Ty::Struct(..) | Ty::OwnEnum(..) => {
                    "`@sent` goes before the fields that hold the numbers, where they are declared"
                }
                _ => "without `@sent` it is sent as it is",
            };
            self.diags.push(Diagnostic::new(a.span, msg).help(help));
            return None;
        }
        if turn.is_some() && kind != "CFrame" {
            let msg = format!(
                "`turn` is how fine a CFrame's turn is sent, and `{}` is {}",
                name.text,
                self.name_of(ty)
            );
            self.error(a.span, msg);
            return None;
        }
        Some(Sent::Nearest { step, turn })
    }

    fn not_sent_so(&mut self, at: Span) {
        self.diags.push(
            Diagnostic::new(
                at,
                "`@sent` says how fine a field is sent, or that it never is".to_string(),
            )
            .help("`@sent(nearest: 1 / 256)`, `@sent(nearest: 1 / 256, turn: 1 / 1000)` for a CFrame, or `@sent(never)`"),
        );
    }

    /// What a list, a map or an optional holds in the end: `Vector3` for
    /// `[Vector3?]`.
    fn each_of(&self, ty: TypeId) -> TypeId {
        match self.p.types.get(ty) {
            Ty::Optional(t) | Ty::List(t) | Ty::Map(_, t) => self.each_of(*t),
            _ => ty,
        }
    }

    /// The number that numbers written out, and constant `let`s, come to:
    /// `1 / 256`.
    fn worked_out(&self, e: ExprId, depth: u32) -> Option<f64> {
        match &self.tree.expr(e).kind {
            ExprKind::Number(n, _) => Some(*n),
            ExprKind::Binary(op, a, b) => {
                let (a, b) = (self.worked_out(*a, depth)?, self.worked_out(*b, depth)?);
                match op {
                    tree::BinOp::Add => Some(a + b),
                    tree::BinOp::Sub => Some(a - b),
                    tree::BinOp::Mul => Some(a * b),
                    tree::BinOp::Div => Some(a / b),
                    _ => None,
                }
            }
            ExprKind::Name(n) => {
                let m = self.module_of(self.tree.expr(e).span);
                let (value, _, _) = self.constant_let(m, n, depth + 1)?;
                self.worked_out(value, depth + 1)
            }
            _ => None,
        }
    }

    /// `@leaderboard` before a field or a method of a saved or player
    /// struct: the field, or what the method gives, is shown on Roblox's
    /// leaderboard (`crate::board` writes the handler that shows it).
    fn leaderboard_attr(
        &mut self,
        sid: StructId,
        attrs: &[tree::Attr],
        ty: TypeId,
        written: Option<tree::TypeId>,
        name: &tree::Name,
    ) {
        let mut seen = false;
        for a in attrs.iter().filter(|a| a.name.text == "leaderboard") {
            if seen {
                self.error(a.span, "a field takes one `@leaderboard`".to_string());
                continue;
            }
            seen = true;
            let def = &self.p.structs[sid as usize];
            if !def.saved && !def.per_player {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        "`@leaderboard` shows a player's own value: it goes in a `saved struct` or a `player struct`".to_string(),
                    )
                    .help(format!("`player struct {} {{ ... }}`", def.name)),
                );
                continue;
            }
            match a.args.as_deref() {
                None => {}
                Some([tree::Arg {
                    name: None,
                    value,
                    spread: false,
                }])
                    if matches!(self.tree.expr(*value).kind, tree::ExprKind::String(_)) => {}
                Some(_) => self.diags.push(
                    Diagnostic::new(
                        a.span,
                        "`@leaderboard` takes the column's name, or none to name it after the field".to_string(),
                    )
                    .help("`@leaderboard(\"Fish\")`"),
                ),
            }
            if !matches!(
                self.p.types.get(self.p.types.base(ty)),
                Ty::Int | Ty::Number | Ty::String | Ty::Bool | Ty::Error
            ) {
                self.diags.push(
                    Diagnostic::new(
                        name.span,
                        format!(
                            "the leaderboard shows ints, numbers, strings and bools, and `{}` is {}",
                            name.text,
                            self.name_of(ty)
                        ),
                    )
                    .help("show a number worked out from it, with a method: `@leaderboard fn worth(self) -> int`"),
                );
            } else if !matches!(self.p.types.get(ty), Ty::Error)
                && crate::board::class_of(self.tree, written).is_none()
            {
                self.diags.push(
                    Diagnostic::new(
                        name.span,
                        format!("write `{}`'s type as int, number, string or bool, so the leaderboard knows the column's kind", name.text),
                    ),
                );
            }
        }
    }

    /// A parameter's default, `radius: number = 10`: worked out before any
    /// `let`, as a field's is, and anew at each call that leaves it out.
    fn param_default(&mut self, p: &tree::Param, ty: TypeId) -> Option<TExprId> {
        let d = p.default?;
        self.in_defaults = true;
        let v = self.expr_to(d, ty);
        self.in_defaults = false;
        Some(v)
    }

    /// A function's parameters and result, before its body is checked.
    /// What an `event fn` may be: no body, since its handlers are `on`
    /// blocks; no value given back, since none of them gives one; not generic,
    /// and no defaults. Whether it is one.
    fn event_signature(&mut self, f: &tree::FnDecl) -> bool {
        let name = &f.name.text;
        if let Some(b) = &f.body {
            self.diags.push(
                Diagnostic::new(
                    b.span,
                    format!("an event has no body: what `{name}` does is each `on {name}` block"),
                )
                .help(format!("`on {name} |...| {{ }}` in any file that uses it")),
            );
            return false;
        }
        if f.ret.is_some() {
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    "an event gives nothing back: any number of blocks hear it",
                )
                .help("a function that gives a value is a `fn` with a body"),
            );
            return false;
        }
        if !f.generics.is_empty() {
            self.error(
                f.name.span,
                "an event can't be generic: each `on` names its values' types",
            );
            return false;
        }
        if let Some(p) = f.params.iter().find(|p| p.default.is_some()) {
            self.planned(p.name.span, "a default value for an event's parameter");
            return false;
        }
        if let Some(p) = f.params.iter().find(|p| p.many) {
            self.planned(p.name.span, "an event that takes any number of values");
            return false;
        }
        true
    }

    /// The type of parameter `i` of `f` inside it: `prices: int...` is a
    /// list, `[int]`, of any number of values given. Only the last takes
    /// them, and not where `refuse` names what can't.
    fn many_param(
        &mut self,
        f: &tree::FnDecl,
        i: usize,
        ty: TypeId,
        refuse: Option<&str>,
    ) -> TypeId {
        let p = &f.params[i];
        if !p.many {
            return ty;
        }
        let at = p.name.span;
        if i + 1 < f.params.len() {
            let msg = format!(
                "`{}` takes any number of values, so it goes last",
                p.name.text
            );
            self.error(at, msg);
        } else if let Some(what) = refuse {
            self.planned(at, &format!("{what} that takes any number of values"));
        } else if !self.list_item_ok(ty, at) {
            return ERROR;
        }
        self.p.types.add(Ty::List(ty))
    }

    /// A function's `until life`, after its values: a `Lifetime` its call
    /// gives as its last parameter, which it may tie to and never end. A
    /// `block` parameter is the last of its values. Says whether it has one.
    fn lasts_until(
        &mut self,
        f: &tree::FnDecl,
        params: &mut Vec<LocalId>,
        defaults: &mut Vec<Option<TExprId>>,
        remote: bool,
    ) -> bool {
        let n = params.len();
        for (i, &l) in params.iter().enumerate() {
            if matches!(self.p.types.get(self.p.locals[l as usize].ty), Ty::Block(_)) && i + 1 < n {
                let at = self.p.locals[l as usize].span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        format!(
                            "`{}` is a block, given after the call, so it is the last value",
                            self.p.locals[l as usize].name
                        ),
                    )
                    .help("move it to the end: `fn every(seconds: number, turn: block)`"),
                );
            }
        }
        let Some(name) = &f.until else {
            return false;
        };
        if remote {
            self.diags.push(
                Diagnostic::new(
                    name.span,
                    "a remote or a product runs where it is sent, so nothing in it lasts `until` its caller says",
                )
                .help("tie what it starts to something of the server's own: `spawn until arena { }`"),
            );
            return false;
        }
        if params
            .iter()
            .any(|&l| self.p.locals[l as usize].name == name.text)
        {
            self.error(
                name.span,
                format!("`{}` is already a value of `{}`", name.text, f.name.text),
            );
            return false;
        }
        let id = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: name.text.clone(),
            ty: LIFETIME,
            mutable: false,
            span: name.span,
            side: Side::Both,
            made: Made::No,
        });
        params.push(id);
        defaults.push(None);
        self.callers_lives.insert(id);
        true
    }

    fn fn_signature_as(
        &mut self,
        f: &tree::FnDecl,
        side: Side,
        remote: Remote,
        kind: &str,
    ) -> Option<FnId> {
        let generics = self.fn_type_params(&f.generics);
        self.type_params = self.named_params(&generics);
        // What crosses to another server or side, whose values are all given.
        let crosses = kind == "a remote";
        if !generics.is_empty() && crosses {
            self.error(
                f.name.span,
                "a remote can't be generic: Roblox sends it values of types named in full",
            );
        }
        let mut params = Vec::new();
        let mut defaults = Vec::new();
        let refuse = (!kind.is_empty()).then_some(kind);
        for (i, p) in f.params.iter().enumerate() {
            if p.is_self {
                self.diags.push(
                    Diagnostic::new(p.name.span, "`self` is for a function inside a struct")
                        .coded("no-member")
                        .help(format!(
                            "write it between the struct's `{{ }}`, or name what it takes: `fn {}(dog: Dog)`",
                            f.name.text
                        )),
                );
                self.turned_away.push(f.name.span);
                return None;
            }
            if p.default.is_some() && crosses {
                self.planned(p.name.span, "a default value for a remote's parameter");
            }
            let ty = match p.ty {
                Some(t) => self.ty(t),
                None => {
                    self.error(
                        p.name.span,
                        format!("`{}` needs a type: `{}: int`", p.name.text, p.name.text),
                    );
                    ERROR
                }
            };
            let ty = self.many_param(f, i, ty, refuse);
            let id = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
                side: Side::Both,
                made: Made::No,
            });
            params.push(id);
            if !crosses && remote == Remote::No {
                defaults.push(self.param_default(p, ty));
            }
        }
        let ret = f.ret.map_or(UNIT, |r| self.ty(r));
        let until = self.lasts_until(f, &mut params, &mut defaults, !kind.is_empty());
        if until && !generics.is_empty() {
            self.planned(f.name.span, "a generic function that lasts `until`");
        }
        if defaults.iter().all(Option::is_none) {
            defaults.clear();
        }
        self.type_params.clear();
        if kind == "a product" {
            self.product_signature(f, &params, ret);
        } else if remote != Remote::No {
            self.remote_signature(f, remote, &params, ret);
        }
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: f.name.text.clone(),
            generics,
            params,
            many: f.params.last().is_some_and(|p| p.many),
            defaults,
            ret,
            until,
            body: Block::default(),
            span: f.name.span,
            side,
            remote,
            limit: None,
            caps: Vec::new(),
            product: None,
            latest: false,
            event: false,
            ruling: None,
            test: None,
            helper: None,
            empty: false,
        });
        Some(fid)
    }

    /// A `saved remote fn`, `fid`: it changes the save it is given first, by
    /// a player's name for it, and what else goes to it and comes back goes
    /// through a data store. Makes the event `on` hears, which gives the
    /// player, where they are here, the save and those values.
    fn ruling(&mut self, f: &tree::FnDecl, fid: FnId) {
        let name = &f.name.text;
        let func = &self.p.fns[fid as usize];
        let (params, ret) = (func.params.clone(), func.ret);
        let of =
            params
                .first()
                .and_then(|&l| match self.p.types.get(self.p.locals[l as usize].ty) {
                    Ty::Struct(s, _) if self.p.structs[*s as usize].saved => Some(*s),
                    _ => None,
                });
        let Some(of) = of else {
            let save = self
                .p
                .structs
                .iter()
                .find(|s| s.saved)
                .map_or("Person".to_string(), |s| s.name.clone());
            self.diags.push(
                Diagnostic::new(
                    params.first().map_or(f.name.span, |&l| self.p.locals[l as usize].span),
                    "a `saved remote fn` changes a player's save, wherever that is, so its first value is the save",
                )
                .help(format!(
                    "`saved remote fn {name}({}: {save}, ...)`, called as `await {name}(player, ...)`",
                    save.to_lowercase()
                )),
            );
            return;
        };
        for &l in &params[1..] {
            let local = &self.p.locals[l as usize];
            let Some((what, help)) = self.unsavable(local.ty) else {
                continue;
            };
            let player = self
                .p
                .types
                .class_of(local.ty)
                .is_some_and(|c| api().classes[c as usize].name == "Player");
            let msg = format!(
                "`{}` goes to the server that has the save through a data store, which keeps no {}",
                local.name,
                self.name_of(what)
            );
            let help = if player {
                format!("give their user id: `{}: int`", local.name)
            } else {
                help
            };
            self.diags.push(Diagnostic::new(local.span, msg).help(help));
        }
        if ret != UNIT {
            let at = f.ret.map_or(f.name.span, |r| self.tree.ty(r).span);
            if matches!(self.p.types.get(ret), Ty::Optional(_)) {
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "a `saved remote fn` gives back no `?`: nil says that no server did it",
                    )
                    .help("give a bool or an enum's case that says so"),
                );
            } else if let Some((what, help)) = self.unsavable(ret) {
                let msg = format!(
                    "what `{name}` gives back comes from the server that has the save through a data store, which keeps no {}",
                    self.name_of(what)
                );
                self.diags.push(Diagnostic::new(at, msg).help(help));
            }
        }
        // `on strike |player, person, ...|`.
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let player = self.p.types.optional(player);
        let mut heard = vec![self.p.locals.len() as LocalId];
        self.p.locals.push(Local {
            name: "player".to_string(),
            ty: player,
            mutable: false,
            span: f.name.span,
            side: Side::Both,
            made: Made::No,
        });
        heard.extend(&params);
        let done = self.p.fns.len() as FnId;
        let mut event = self.p.fns[fid as usize].clone();
        event.params = heard;
        event.ret = UNIT;
        event.event = true;
        self.p.fns.push(event);
        self.p.fns[fid as usize].ruling = Some(Ruling { of, done });
    }

    /// `@latest` on a client remote, which takes nothing, and whose values
    /// must fit an unreliable message.
    fn latest(&mut self, attrs: &[tree::Attr], fid: FnId) {
        let mut seen = false;
        for a in attrs.iter().filter(|a| a.name.text == "latest") {
            if seen {
                self.error(a.span, "a remote takes one `@latest`".to_string());
                continue;
            }
            seen = true;
            if a.args.is_some() {
                self.diags.push(
                    Diagnostic::new(a.span, "`@latest` takes nothing".to_string())
                        .help("write `@latest` alone before the `client remote fn`"),
                );
            }
            // Two bytes number each call, so the client keeps the newest.
            let f = &self.p.fns[fid as usize];
            let fewest = 2 + f
                .params
                .iter()
                .map(|&l| fewest_bytes(&self.p, self.p.locals[l as usize].ty))
                .sum::<u32>();
            if fewest > LATEST_MOST {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        format!(
                            "`{}` packs into at least {} bytes a call, past the {LATEST_MOST} an unreliable message holds",
                            f.name,
                            if fewest >= 1000 {
                                format!("{},{:03}", fewest / 1000, fewest % 1000)
                            } else {
                                fewest.to_string()
                            }
                        ),
                    )
                    .help("send fewer values, or leave out `@latest` to send it reliably"),
                );
            }
        }
        if let Some(a) = attrs.iter().find(|a| a.name.text == "latest")
            && self.p.fns[fid as usize].ret != UNIT
        {
            self.error(a.span, "a remote that gives back a value can't be `@latest`: its answer would come from a call that may be lost");
        }
        self.p.fns[fid as usize].latest = seen;
    }

    /// `@product("250 coins", robux: 25)`: the developer product's name,
    /// which players see, its price, and its `description:` if it has one,
    /// each written out. `rivet products` makes it on Roblox; its id comes
    /// from products.lock (`checked`).
    fn product(&mut self, attrs: &[tree::Attr]) -> Option<Product> {
        const FORM: &str =
            "`@product(\"250 coins\", robux: 25)`: the name players see, and its price";
        let mut product = None;
        for a in attrs.iter().filter(|a| a.name.text == "product") {
            if product.is_some() {
                self.error(a.span, "a remote takes one `@product`".to_string());
                continue;
            }
            let args = a.args.as_deref().unwrap_or(&[]);
            let mut name = None;
            let mut robux = None;
            let mut description = None;
            let mut ok = true;
            for (i, arg) in args.iter().enumerate() {
                let e = self.tree.expr(arg.value);
                let text = match &e.kind {
                    ExprKind::String(t) => Some(t.clone()),
                    _ => None,
                };
                match arg.name.as_ref().map(|n| n.text.as_str()) {
                    None if i == 0 => match text {
                        Some(t) if !t.trim().is_empty() => name = Some(t),
                        None if matches!(e.kind, ExprKind::Number(..)) => {
                            self.diags.push(
                                Diagnostic::new(
                                    e.span,
                                    "a product is named here, not numbered: `rivet products` makes it on Roblox and keeps its id in products.lock"
                                        .to_string(),
                                )
                                .help(FORM),
                            );
                            ok = false;
                        }
                        _ => {
                            self.diags.push(
                                Diagnostic::new(
                                    e.span,
                                    "a product's name is the text players see, written out"
                                        .to_string(),
                                )
                                .help(FORM),
                            );
                            ok = false;
                        }
                    },
                    Some("robux") => match e.kind {
                        ExprKind::Number(n, _) if n >= 1.0 && n.fract() == 0.0 && n < 1e9 => {
                            robux = Some(n as u64)
                        }
                        _ => {
                            self.diags.push(
                                Diagnostic::new(
                                    e.span,
                                    "a product's price is a whole number of Robux, 1 or more, written out"
                                        .to_string(),
                                )
                                .help(FORM),
                            );
                            ok = false;
                        }
                    },
                    Some("description") => match text {
                        Some(t) => description = Some(t),
                        None => {
                            self.diags.push(
                                Diagnostic::new(
                                    e.span,
                                    "a product's description is text, written out".to_string(),
                                )
                                .help("`description: \"Coins to spend in the shop\"`"),
                            );
                            ok = false;
                        }
                    },
                    _ => {
                        let span = arg.name.as_ref().map_or(e.span, |n| n.span);
                        self.diags.push(
                            Diagnostic::new(
                                span,
                                "`@product` takes the name players see, `robux:` and `description:`"
                                    .to_string(),
                            )
                            .help(FORM),
                        );
                        ok = false;
                    }
                }
            }
            if !ok {
                continue;
            }
            let (Some(name), Some(robux)) = (name, robux) else {
                let missing = if args.is_empty() || args[0].name.is_some() {
                    "`@product` takes the name players see, and its price in Robux"
                } else {
                    "a product takes its price: `robux:`"
                };
                self.diags
                    .push(Diagnostic::new(a.span, missing.to_string()).help(FORM));
                continue;
            };
            if self.product_names.contains_key(&name) {
                self.diags.push(
                    Diagnostic::new(a.span, format!("two products are named \"{name}\""))
                        .help("players tell products apart by their names, and products.lock keeps each one's id by its name"),
                );
                continue;
            }
            self.product_names.insert(name.clone(), a.span);
            product = Some(Product {
                name,
                robux,
                description: description.unwrap_or_default(),
                id: None,
            });
        }
        product
    }

    /// `@limit(per_second: n, text: chars)` before a server remote: how many
    /// calls a second each player may make, a number written out above 0,
    /// and how many characters a string value may hold, a whole number
    /// written out above 0, in place of the default.
    fn limit(&mut self, attrs: &[tree::Attr], fid: FnId) {
        let mut seen = false;
        for a in attrs.iter().filter(|a| a.name.text == "limit") {
            if seen {
                self.error(a.span, "a remote takes one `@limit`".to_string());
                continue;
            }
            seen = true;
            let args = match a.args.as_deref() {
                Some(args) if !args.is_empty() && args.iter().all(|x| x.name.is_some()) => args,
                _ => {
                    self.diags.push(
                        Diagnostic::new(
                            a.span,
                            "`@limit` takes how many calls a second, or a string's most characters"
                                .to_string(),
                        )
                        .help("`@limit(per_second: 4)`, or `@limit(text: 500)` for a value `text`"),
                    );
                    continue;
                }
            };
            let mut named: Vec<&str> = Vec::new();
            for arg in args {
                let n = arg.name.as_ref().unwrap();
                let e = self.tree.expr(arg.value);
                if named.contains(&n.text.as_str()) {
                    self.error(n.span, format!("`@limit` names `{}` once", n.text));
                    continue;
                }
                named.push(&n.text);
                if n.text == "per_second" {
                    match e.kind {
                        ExprKind::Number(x, _) if x > 0.0 && x.is_finite() => {
                            self.p.fns[fid as usize].limit = Some(x)
                        }
                        _ => {
                            self.diags.push(
                                Diagnostic::new(
                                    e.span,
                                    "`per_second` is a number above 0, written out".to_string(),
                                )
                                .help(
                                    "`@limit(per_second: 4)`, or `0.5` for one call every two seconds",
                                ),
                            );
                        }
                    }
                    continue;
                }
                let params = self.p.fns[fid as usize].params.clone();
                let Some(&l) = params
                    .iter()
                    .skip(1)
                    .find(|&&l| self.p.locals[l as usize].name == n.text)
                else {
                    let f = &self.p.fns[fid as usize];
                    let msg = format!("`{}` has no value named `{}`", f.name, n.text);
                    self.diags.push(Diagnostic::new(n.span, msg).help(
                        "`@limit` takes `per_second`, and the most characters of a string or items of a list the remote is sent",
                    ));
                    continue;
                };
                let ty = self.p.locals[l as usize].ty;
                let inner = self.p.types.strip_optional(ty);
                let counted = matches!(self.p.types.get(inner), Ty::List(_) | Ty::Map(..));
                if inner != STRING && !counted {
                    let msg = format!(
                        "`@limit({}: n)` is the most characters a string may hold, or items a list or map; `{}` is {}",
                        n.text,
                        n.text,
                        self.name_of(ty)
                    );
                    self.diags.push(Diagnostic::new(n.span, msg));
                    continue;
                }
                let what = if counted { "items" } else { "characters" };
                match e.kind {
                    ExprKind::Number(x, true) if (1.0..=1e6).contains(&x) => {
                        self.p.fns[fid as usize].caps.push((l, x as u32));
                    }
                    _ => {
                        self.diags.push(
                            Diagnostic::new(
                                e.span,
                                format!(
                                    "`{}` takes a whole number of {what}, from 1 to 1,000,000, written out",
                                    n.text
                                ),
                            )
                            .help(format!("`@limit({}: 500)`", n.text)),
                        );
                    }
                }
            }
        }
    }

    /// A product's values are the player who paid and their saved struct,
    /// which records the purchase.
    fn product_signature(&mut self, f: &tree::FnDecl, params: &[LocalId], ret: TypeId) {
        if ret != UNIT {
            let at = f.ret.map_or(f.name.span, |r| self.tree.ty(r).span);
            self.error(
                at,
                "a product gives back nothing: it gives the player what they paid for".to_string(),
            );
        }
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let saved = |c: &Self, l: LocalId| matches!(c.p.types.get(c.p.locals[l as usize].ty), Ty::Struct(s, _) if c.p.structs[*s as usize].saved);
        let fits = params.len() == 2
            && self.p.locals[params[0] as usize].ty == player
            && saved(self, params[1]);
        if !fits {
            let name = &f.name.text;
            let kind = self
                .p
                .structs
                .iter()
                .find(|s| s.saved)
                .map_or("Progress".to_string(), |s| s.name.clone());
            let value = kind.to_lowercase();
            let m = self.cur;
            self.promised.insert((m, name.clone(), value.clone()));
            self.diags.push(
                Diagnostic::new(
                    f.name.span,
                    "a product's values are the player who paid, and their saved struct, which records the purchase".to_string(),
                )
                .help(format!("`server remote fn {name}(player: Player, {value}: {kind})`")),
            );
        }
    }

    /// A remote's values cross the network, so each must be one the side
    /// that runs it can check: a server remote checks every value a client
    /// sends against its type before its body runs.
    fn remote_signature(
        &mut self,
        f: &tree::FnDecl,
        remote: Remote,
        params: &[LocalId],
        ret: TypeId,
    ) {
        if ret != UNIT {
            let at = f.ret.map_or(f.name.span, |r| self.tree.ty(r).span);
            // What a client remote gives back only a test may wait for
            // (`remote_call`): the test server brings it as it is.
            let to_test = remote == Remote::Client;
            if !self.answer_parts(ret).iter().all(|&t| {
                !matches!(self.p.types.get(t), Ty::Tuple(_))
                    && self.sendable_to_client(t, &mut Vec::new())
            }) {
                let msg = format!(
                    "a remote gives back what the server can send a client: ints, numbers, strings, bools, Roblox values and Instances, enums, and lists, structs and maps keyed by strings or enums of these, or several of them, `(bool, string)`; this is {}",
                    self.name_of(ret)
                );
                self.diags.push(Diagnostic::new(at, msg));
            } else if let Ty::Tuple(ts) = self.p.types.get(ret)
                && let Some(&part) = ts
                    .iter()
                    .find(|&&t| matches!(self.p.types.get(t), Ty::Optional(_)))
            {
                let msg = format!(
                    "a remote that gives back several values can't give one that may be `nil`, as `{}`: they go as a list, which a `nil` cuts short",
                    self.name_of(part)
                );
                self.diags
                    .push(Diagnostic::new(at, msg).help("give back a struct, whose fields may be"));
            } else if let Some(case) = self
                .answer_parts(ret)
                .into_iter()
                .find_map(|t| self.cut_reply(t, &mut Vec::new()))
            {
                let msg = format!(
                    "a remote can't give back a case with a value that may be `nil`, as `{case}`: an answer goes as Roblox copies it, and a case's values go as a list, which a `nil` cuts short"
                );
                self.diags.push(
                    Diagnostic::new(at, msg)
                        .help("give the case a value that is never `nil`, or give back a struct, whose fields may be"),
                );
            } else if !to_test
                && let Some(field) = self
                    .answer_parts(ret)
                    .into_iter()
                    .find_map(|t| self.never_sent(t, &mut Vec::new()))
            {
                let msg = format!(
                    "`{field}` is never sent, and what a remote gives back goes with every field"
                );
                self.diags.push(Diagnostic::new(at, msg).help(
                    "give back a struct without it, or send this one with a client remote, which leaves it out",
                ));
            } else if !to_test
                && !self.is_instance(ret)
                && let Some(ty) = self.needs_instance(ret, &mut Vec::new())
            {
                let msg = format!(
                    "this holds a {ty}, which the player may not have yet, and only one given back alone is waited for"
                );
                self.diags.push(Diagnostic::new(at, msg).help(format!(
                    "give it back alone, `-> {ty}`, or send it with a client remote, which waits for it too"
                )));
            }
        }
        let mut given = params;
        if remote == Remote::Server {
            let player = self
                .p
                .types
                .add(Ty::Class(api().class("Player").unwrap() as u32));
            match params.first() {
                Some(&l) if self.p.locals[l as usize].ty == player => given = &params[1..],
                _ => {
                    let name = &f.name.text;
                    self.diags.push(
                        Diagnostic::new(
                            f.name.span,
                            "a server remote's first value is the player who called it".to_string(),
                        )
                        .help(format!("`server remote fn {name}(player: Player, ...)`")),
                    );
                    return;
                }
            }
        }
        for &l in given {
            let ty = self.p.locals[l as usize].ty;
            if remote == Remote::Client {
                // The server sends, and a client takes it as sent: lists,
                // maps and structs too.
                if !self.sendable_to_client(ty, &mut Vec::new()) {
                    let local = &self.p.locals[l as usize];
                    let msg = format!(
                        "a client remote sends ints, numbers, strings, bools, Roblox values and Instances, enums, and lists, structs and maps keyed by strings or enums of these; `{}` is {}",
                        local.name,
                        self.name_of(ty)
                    );
                    let mut d = Diagnostic::new(local.span, msg);
                    if self.has_entity(ty) {
                        d = d.help("an entity's handle means nothing on the other side: send what it holds");
                    }
                    self.diags.push(d);
                }
                continue;
            }
            if let Some(why) = self.unsendable_from_client(ty, &mut Vec::new()) {
                let local = &self.p.locals[l as usize];
                let msg = format!(
                    "a client sends ints, numbers, strings, bools, Roblox values and Instances, enums, and lists, structs and maps keyed by strings or enums of these; `{}` is {}",
                    local.name,
                    self.name_of(ty)
                );
                self.diags.push(Diagnostic::new(local.span, msg).help(why));
            }
        }
    }

    /// What a remote gives back, value by value: a tuple's parts, which go
    /// as one list, or the one value.
    fn answer_parts(&self, ret: TypeId) -> Vec<TypeId> {
        match self.p.types.get(ret) {
            Ty::Tuple(ts) => ts.clone(),
            _ => vec![ret],
        }
    }

    /// Whether a value of the type is an Instance.
    fn is_instance(&self, ty: TypeId) -> bool {
        matches!(
            self.p.types.get(self.p.types.base(ty)),
            Ty::Class(_) | Ty::Tag(_)
        )
    }

    /// The type of the first Instance in a type that is not optional, which a
    /// client may not have.
    fn needs_instance(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> Option<String> {
        if self.is_instance(ty) {
            return Some(self.name_of(ty));
        }
        match self.p.types.get(self.p.types.base(ty)).clone() {
            Ty::Optional(t) if self.is_instance(t) => None,
            Ty::Optional(t) | Ty::List(t) => self.needs_instance(t, seen),
            Ty::Map(k, v) => self
                .needs_instance(k, seen)
                .or_else(|| self.needs_instance(v, seen)),
            Ty::Tuple(ts) => ts.iter().find_map(|&t| self.needs_instance(t, seen)),
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => None,
            Ty::Struct(..) | Ty::OwnEnum(..) => {
                seen.push(ty);
                let held = self.p.held_sent(ty);
                let found = held.iter().find_map(|&t| self.needs_instance(t, seen));
                seen.pop();
                found
            }
            _ => None,
        }
    }

    /// The first field a type holds that a remote never sends, as
    /// `Car.shoved`: what isn't packed, an answer or a player's own values,
    /// goes with every field.
    fn never_sent(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> Option<String> {
        match *self.p.types.get(self.p.types.base(ty)) {
            Ty::Optional(t) | Ty::List(t) | Ty::Map(_, t) => self.never_sent(t, seen),
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => None,
            Ty::Struct(..) | Ty::OwnEnum(..) => {
                if let &Ty::Struct(s, _) = self.p.types.get(ty) {
                    let def = &self.p.structs[s as usize];
                    if let Some((field, _)) = def.sent.iter().find(|(_, x)| *x == Sent::Never) {
                        return Some(format!("{}.{field}", def.name));
                    }
                }
                seen.push(ty);
                let held = self.p.held(ty);
                let found = held.iter().find_map(|&t| self.never_sent(t, seen));
                seen.pop();
                found
            }
            _ => None,
        }
    }

    /// Whether a type holds an entity's handle.
    fn has_entity(&self, ty: TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::Entity(_) => true,
            Ty::Optional(t) | Ty::List(t) | Ty::Set(t) => self.has_entity(*t),
            Ty::Map(k, v) => self.has_entity(*k) || self.has_entity(*v),
            _ => false,
        }
    }

    /// Whether the server can send a value of this type to a client, which
    /// takes it as the server's: Roblox copies lists and string-keyed tables.
    fn sendable_to_client(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> bool {
        match *self.p.types.get(self.p.types.base(ty)) {
            Ty::List(t) | Ty::Optional(t) => self.sendable_to_client(t, seen),
            Ty::Map(k, v) => {
                let key = match self.p.types.get(k) {
                    Ty::String => true,
                    Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
                    _ => false,
                };
                key && self.sendable_to_client(v, seen)
            }
            Ty::Struct(s, _)
                if self.p.structs[s as usize].per_player || self.p.structs[s as usize].value =>
            {
                false
            }
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => false,
            Ty::Struct(..) | Ty::OwnEnum(..) => {
                seen.push(ty);
                let held = self.p.held_sent(ty);
                let ok = held.iter().all(|&t| self.sendable_to_client(t, seen));
                seen.pop();
                ok
            }
            _ => self.sendable(ty),
        }
    }

    /// A case in a remote's answer with a value that may be `nil`, which
    /// Roblox's copy of the case's list would cut short: the answer goes as
    /// it is, not packed as a remote's values are.
    fn cut_reply(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> Option<String> {
        match *self.p.types.get(ty) {
            Ty::List(t) | Ty::Optional(t) => self.cut_reply(t, seen),
            Ty::Map(k, v) => self.cut_reply(k, seen).or_else(|| self.cut_reply(v, seen)),
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => None,
            Ty::Struct(..) => {
                seen.push(ty);
                let held = self.p.held(ty);
                let found = held.iter().find_map(|&t| self.cut_reply(t, seen));
                seen.pop();
                found
            }
            Ty::OwnEnum(e, _) => {
                seen.push(ty);
                let held = self.p.held(ty);
                let def = &self.p.enums[e as usize];
                let mut values = held.iter();
                let cut = def.cases.iter().find(|c| {
                    // All of the case's values are passed over, found or not.
                    let own = values.by_ref().take(c.fields.len());
                    own.filter(|&&t| self.p.types.is_optional(t)).count() > 0
                });
                let found = match cut {
                    Some(c) => Some(format!("{}.{}", def.name, c.name)),
                    None => held.iter().find_map(|&t| self.cut_reply(t, seen)),
                };
                seen.pop();
                found
            }
            _ => None,
        }
    }

    /// Why a client can't send a value of this type to the server, which
    /// checks all of it by its type before the remote runs; `None` if it can.
    fn unsendable_from_client(&mut self, ty: TypeId, seen: &mut Vec<TypeId>) -> Option<String> {
        let other = || "a client sends values the server can check by their type".to_string();
        match *self.p.types.get(self.p.types.base(ty)) {
            Ty::Entity(_) => Some(
                "an entity's handle means nothing on the other side: send what it holds".into(),
            ),
            Ty::Rich => Some(
                "a player's text is a `string`: the server can't trust a client's tags, so it puts the text into a `Rich` where it is shown, `\"<b>{name}</b>\"`".into(),
            ),
            Ty::List(t) | Ty::Optional(t) => self.unsendable_from_client(t, seen),
            Ty::Map(k, v) => {
                let key = match self.p.types.get(k) {
                    Ty::String => true,
                    Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
                    _ => false,
                };
                if !key {
                    return Some("a map a client sends is keyed by strings, or by an enum whose cases hold nothing".into());
                }
                self.unsendable_from_client(v, seen)
            }
            Ty::Struct(s, _) if self.p.structs[s as usize].saved || self.p.structs[s as usize].per_player => {
                let def = &self.p.structs[s as usize];
                let what = if def.saved { "saved" } else { "a player's own" };
                Some(format!(
                    "`{}` is {what}, so only the server makes one: send the values it should change",
                    def.name
                ))
            }
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => Some(other()),
            Ty::Struct(..) | Ty::OwnEnum(..) => {
                seen.push(ty);
                let held = self.p.held_sent(ty);
                let why = held.iter().find_map(|&t| self.unsendable_from_client(t, seen));
                seen.pop();
                why
            }
            _ => (!self.sendable(ty)).then(other),
        }
    }

    /// Whether a value of this type can cross a remote and be checked there.
    fn sendable(&self, ty: TypeId) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Rich | Ty::Bool | Ty::Error => {
                true
            }
            Ty::Data(..) | Ty::Enum(_) | Ty::Class(_) | Ty::Tag(_) => true,
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            Ty::Optional(t) => self.sendable(*t),
            _ => false,
        }
    }

    fn fn_body(&mut self, fid: FnId, body: &tree::Block) {
        let f = &self.p.fns[fid as usize];
        let (params, ret) = (f.params.clone(), f.ret);
        self.type_params = f
            .generics
            .iter()
            .map(|&t| (self.p.types.name(t), t))
            .collect();
        self.scopes.push(HashMap::default());
        for &l in &params {
            let name = self.p.locals[l as usize].name.clone();
            self.scopes.last_mut().unwrap().insert(name, l);
        }
        self.fns.push(FnCtx {
            ret: Some(ret),
            loops: 0,
            once: false,
            defer: false,
            scopes_at: self.scopes.len(),
            id: Some(fid),
        });
        let want = if ret == UNIT {
            Want::Nothing
        } else {
            Want::Value(Some(ret))
        };
        let owner = self.owner.take();
        let mut b = self.untold(|c| c.block_stmts(&body.stmts, want, body.span));
        self.owner = owner;
        b.tail = b.tail.map(|t| self.rich_tail(t, ret));
        if ret != UNIT && ret != ERROR {
            match b.tail {
                Some(t) if self.p.expr(t).ty == UNIT => {
                    let name = self.p.fns[fid as usize].name.clone();
                    let span = self.p.expr(t).span;
                    let msg = format!(
                        "`{name}` gives back {}, but its last line gives no value",
                        self.name_of(ret)
                    );
                    let d = self.last_line(Diagnostic::new(span, msg), &body.stmts);
                    self.diags.push(d);
                }
                Some(t) => self.expect(t, ret),
                None if !self.ends_in_jump(&b) => {
                    let name = self.p.fns[fid as usize].name.clone();
                    let msg = format!(
                        "`{name}` gives back {}, but its last line gives no value",
                        self.name_of(ret)
                    );
                    let d = self.last_line(Diagnostic::new(body.span, msg), &body.stmts);
                    self.diags.push(d);
                }
                None => {}
            }
        }
        self.fns.pop();
        self.scopes.pop();
        self.type_params.clear();
        self.p.fns[fid as usize].body = b;
    }

    /// Whether a block always leaves by `return`, `break` or `continue`.
    fn ends_in_jump(&self, b: &Block) -> bool {
        b.stmts.last().is_some_and(|s| match s {
            TStmt::Expr { expr, .. } => self.p.expr(*expr).ty == NEVER,
            _ => false,
        })
    }

    // ---- Blocks and statements ----

    fn block(&mut self, b: &tree::Block, want: Want) -> Block {
        self.scopes.push(HashMap::default());
        let out = self.block_stmts(&b.stmts, want, b.span);
        self.scopes.pop();
        out
    }

    fn block_stmts(&mut self, stmts: &[StmtId], want: Want, _span: Span) -> Block {
        let mut out = Block::default();
        let mark = self.below.len();
        if !self.at_top() {
            for &id in stmts {
                if let StmtKind::Decl {
                    decl: DeclKind::Fn(f),
                    ..
                } = &self.tree.stmt(id).kind
                {
                    self.below.push(f.name.text.clone());
                }
            }
        }
        let told = self.told.len();
        let gone = std::mem::replace(&mut self.gone, false);
        for (i, &id) in stmts.iter().enumerate() {
            let last = i + 1 == stmts.len();
            self.gone |= self.ends_in_jump(&out);
            if last
                && let Want::Value(hint) = want
                && let StmtKind::Expr(e) = &self.tree.stmt(id).kind
            {
                // The caller checks the value against what it wants, and can
                // name what wanted it.
                out.tail = Some(self.expr(*e, hint));
                continue;
            }
            // `Frame(...) { ... }` last gives the Frame, so a function can
            // make a piece of a screen and give it back.
            if last
                && matches!(want, Want::Value(_))
                && let StmtKind::Passed {
                    callee,
                    until: None,
                    params: None,
                    block,
                } = &self.tree.stmt(id).kind
                && self.makes_instance(*callee)
            {
                let span = self.tree.stmt(id).span;
                if let Some(l) = self.with_children(*callee, block, None, false, span, &mut out) {
                    let ty = self.p.locals[l as usize].ty;
                    out.tail = Some(self.p.add(TExprKind::Local(l), ty, span));
                }
                continue;
            }
            if self.at_top() && self.owner.is_none() && self.parts.len() > 1 {
                self.enter(self.module_of(self.tree.stmt(id).span));
            }
            if self.at_top() && self.runs_apart(id) {
                self.untold(|c| c.stmt(id, &mut out));
            } else {
                self.stmt(id, &mut out);
            }
        }
        self.below.truncate(mark);
        let gone = std::mem::replace(&mut self.gone, gone) || self.block_type(&out) == NEVER;
        let learned = self.told.split_off(told);
        self.left = (!gone).then_some(learned);
        out
    }

    fn stmt(&mut self, id: StmtId, out: &mut Block) {
        let stmt = self.tree.stmt(id);
        let span = stmt.span;
        if matches!(
            stmt.kind,
            StmtKind::While(..) | StmtKind::For(..) | StmtKind::Loop(_)
        ) && self.looping.take() != Some(id)
        {
            self.a_loop(None, id, out);
            return;
        }
        if let StmtKind::Decl { mods, decl, .. } = &stmt.kind {
            if matches!(
                decl,
                DeclKind::Use { .. } | DeclKind::UseLuau { .. } | DeclKind::RunLuau { .. }
            ) {
                if !self.at_top() || self.owner.is_some() {
                    self.error(span, "`use` goes at the top of a file");
                } else {
                    self.import(id, Stage::Values);
                }
                return;
            }
            if let (rest, Some(at)) = split_pub(mods) {
                if !self.at_top() || self.owner.is_some() {
                    self.error(
                        at,
                        "`pub` goes before a declaration at the top level of a file",
                    );
                    return;
                }
                if rest.first().is_some_and(|m| m.text == "pub") {
                    self.error(rest[0].span, "`pub` is already there");
                    return;
                }
                if !matches!(
                    decl,
                    DeclKind::Fn(_)
                        | DeclKind::Struct { .. }
                        | DeclKind::Enum { .. }
                        | DeclKind::Let { .. }
                        | DeclKind::Var { .. }
                        | DeclKind::TypeAlias { .. }
                        | DeclKind::Trait { .. }
                        | DeclKind::Text { .. }
                ) {
                    self.planned(at, &format!("`pub` before {}", decl_name(decl)));
                    return;
                }
            }
        }
        match &stmt.kind {
            StmtKind::Decl { attrs, mods, decl }
                if attrs_built(attrs, split_pub(mods).0, decl)
                    && mods_built(split_pub(mods).0, decl) =>
            {
                self.decl(decl, split_pub(mods).0, span, out)
            }
            // `@limit` or `@product` on anything but a server remote, or
            // `@latest` on anything but a client remote.
            StmtKind::Decl { attrs, mods, decl }
                if mods_built(split_pub(mods).0, decl)
                    && attrs.iter().all(|a| remote_attr(a) || client_attr(a)) =>
            {
                let kind = match decl {
                    DeclKind::Fn(_) => fn_mods(split_pub(mods).0),
                    _ => None,
                };
                let a = attrs
                    .iter()
                    .find(|a| match kind {
                        Some((_, Remote::Server)) => !remote_attr(a),
                        Some((_, Remote::Client)) => !client_attr(a),
                        _ => true,
                    })
                    .unwrap_or(&attrs[0]);
                let (before, help) = match a.name.text.as_str() {
                    "limit" => (
                        "server",
                        "it limits what each player sends it: how often, and how long its strings are",
                    ),
                    "product" => (
                        "server",
                        "a client's `.buy()` opens Roblox's purchase prompt, and the server runs it once the player pays",
                    ),
                    _ => (
                        "client",
                        "the server sends it unreliably, for state where only the newest value matters",
                    ),
                };
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        format!("`@{}` goes before a `{before} remote fn`", a.name.text),
                    )
                    .help(help),
                );
            }
            // `@was` before anything but a saved or tag struct.
            StmtKind::Decl { attrs, mods, decl }
                if mods_built(split_pub(mods).0, decl)
                    && !struct_was(&[], split_pub(mods).0, decl)
                    && let Some(a) = attrs.iter().find(|a| a.name.text == "was") =>
            {
                self.diags.push(
                    Diagnostic::new(
                        a.span,
                        "`@was` goes before a `saved struct` or a `tag struct`, or a field of one"
                            .to_string(),
                    )
                    .help("it names an old name, which saves or tags still use"),
                );
            }
            StmtKind::Decl { attrs, mods, .. } => {
                let at = attrs
                    .first()
                    .map(|a| a.span)
                    .or(mods.first().map(|m| m.span))
                    .unwrap_or(span);
                if let Some(d) = Self::saved_player(mods).or_else(|| self.other_word(mods)) {
                    self.diags.push(d);
                    return;
                }
                self.planned(at, "a game form or `@` option before a declaration");
            }
            StmtKind::Expr(e) if self.owner.is_some() => self.child_line(*e, span, out),
            StmtKind::For(pat, iter, body) if let Some(owner) = self.owner => {
                let (pat, iter) = (*pat, *iter);
                self.remake(owner, span, out, |c, b| c.for_(pat, iter, body, span, b));
            }
            StmtKind::Expr(e) => {
                let expr = match &self.tree.expr(*e).kind {
                    // An `if` on its own line: its branches give no value.
                    ExprKind::If { cond, then, els } => {
                        let s = self.tree.expr(*e).span;
                        self.if_(cond, then, els.as_ref(), None, false, s)
                    }
                    ExprKind::Match { scrutinee, arms } => {
                        let s = self.tree.expr(*e).span;
                        self.match_(*scrutinee, arms, None, false, s)
                    }
                    _ => {
                        let was = self.may_be_nil.replace(self.tree.expr(*e).span);
                        let expr = self.expr(*e, None);
                        self.may_be_nil = was;
                        expr
                    }
                };
                self.unused(expr);
                out.stmts.push(TStmt::Expr { expr, span });
            }
            StmtKind::Block(_) => self.planned(span, "a block on its own"),
            StmtKind::Assign(op, target, value) => self.assign(*op, *target, *value, span, out),
            StmtKind::Passed {
                callee,
                until,
                params,
                block,
            } => self.passed(*callee, until.as_ref(), params.as_deref(), block, span, out),
            StmtKind::On {
                signal,
                until,
                params,
                block,
            } => {
                if params.is_none() && self.names_inside(*signal, block) {
                    return;
                }
                self.on(*signal, until.as_ref(), params.as_deref(), block, span, out)
            }
            StmtKind::Lasts(call, u) => {
                if let ExprKind::Call(callee, args) = &self.tree.expr(*call).kind
                    && let ExprKind::Field(obj, method) = &self.tree.expr(*callee).kind
                    && method.text == "animate"
                    && let ExprKind::Name(n) = &self.tree.expr(*obj).kind
                    && let Some(Binding::Struct(sid)) = self.lookup(n)
                    && self.p.structs[sid as usize].asset
                {
                    let (obj, callee, method, args) = (*obj, *callee, method.clone(), args.clone());
                    self.saw(callee);
                    self.saw(obj);
                    self.member(method.span, Recv::Struct(sid));
                    let at = self.tree.expr(*call).span;
                    let expr = self.asset_call(sid, &method, &args, Some(u), at);
                    out.stmts.push(TStmt::Expr { expr, span });
                } else if !self.lasts_call(*call)
                    && (self.makes_instance(*call) || self.clones(*call))
                {
                    self.made_until(*call, u, span, out);
                } else if let Some(expr) = self.call_passing(*call, Some(u), None, span) {
                    out.stmts.push(TStmt::Expr { expr, span });
                } else {
                    self.not_made(u);
                    let expr = self.expr(*call, None);
                    out.stmts.push(TStmt::Expr { expr, span });
                }
            }
            StmtKind::While(cond, body) => {
                let c = match cond {
                    Cond::Expr(c) => c,
                    Cond::Let(pat, value) => {
                        let v = self.expr(*value, None);
                        self.while_let(*pat, (v, Some(*value)), body, span, out);
                        return;
                    }
                };
                let cond = self.expr_to(*c, BOOL);
                let (told, _) = self.told_by(*c);
                self.fns.last_mut().unwrap().loops += 1;
                let body = self.where_told(told, |c| c.block(body, Want::Nothing));
                self.fns.last_mut().unwrap().loops -= 1;
                out.stmts.push(TStmt::While { cond, body, span });
            }
            StmtKind::For(pat, iter, body) => self.for_(*pat, *iter, body, span, out),
            StmtKind::Loop(body) => {
                let cond = self.p.add(TExprKind::Bool(true), BOOL, span);
                self.fns.last_mut().unwrap().loops += 1;
                let body = self.block(body, Want::Nothing);
                self.fns.last_mut().unwrap().loops -= 1;
                out.stmts.push(TStmt::While { cond, body, span });
            }
            StmtKind::Label(name, inner) => self.a_loop(Some(name), *inner, out),
        }
    }

    /// A loop, named or not. A `break outer` or `continue outer` from a loop
    /// inside `outer` is Luau's `break` with a flag set, and after each loop
    /// it leaves, a line reads the flag: `if flag { break }`, or `continue`
    /// once in `outer` itself. Luau has no `goto` and no named loops.
    fn a_loop(&mut self, name: Option<&tree::Name>, id: StmtId, out: &mut Block) {
        let fn_at = self.fns.len();
        let depth = self.fns.last().unwrap().loops + 1;
        if let Some(n) = name {
            if self
                .loop_names
                .iter()
                .any(|l| l.fn_at == fn_at && l.name == n.text)
            {
                self.diags.push(
                    Diagnostic::new(
                        n.span,
                        format!("a loop around this one is named `{}` already", n.text),
                    )
                    .help("give this loop a name of its own"),
                );
            }
            self.loop_names.push(LoopName {
                name: n.text.clone(),
                fn_at,
                depth,
                leave: None,
                next: None,
            });
        }
        let mut lines = Block::default();
        self.looping = Some(id);
        self.stmt(id, &mut lines);
        self.looping = None;
        if let Some(n) = name {
            let named = self.loop_names.pop().unwrap();
            let flags: Vec<LocalId> = [named.leave, named.next].into_iter().flatten().collect();
            if !flags.is_empty() {
                let body = lines.stmts.iter_mut().rev().find_map(|s| match s {
                    TStmt::While { body, .. }
                    | TStmt::Range { body, .. }
                    | TStmt::Each { body, .. } => Some(body),
                    _ => None,
                });
                let Some(body) = body else {
                    self.planned(n.span, "a name on this loop");
                    return;
                };
                let lets: Vec<TStmt> = flags
                    .into_iter()
                    .map(|flag| {
                        let no = self.p.add(TExprKind::Bool(false), BOOL, n.span);
                        TStmt::Let {
                            local: flag,
                            value: no,
                            span: n.span,
                        }
                    })
                    .collect();
                body.stmts.splice(0..0, lets);
            }
        }
        out.stmts.extend(lines.stmts);
        // The lines after this loop for each `break outer` or `continue
        // outer` that left it.
        let mut i = 0;
        let mut done: Vec<(LocalId, bool)> = Vec::new();
        while i < self.escapes.len() {
            let e = &self.escapes[i];
            if e.fn_at != fn_at || e.depth != depth {
                i += 1;
                continue;
            }
            let e = self.escapes.remove(i);
            if done.contains(&(e.flag, e.next)) {
                continue;
            }
            done.push((e.flag, e.next));
            let span = self.tree.stmt(id).span;
            let flag = self.p.add(TExprKind::Local(e.flag), BOOL, span);
            let jump = if e.next {
                TExprKind::Continue
            } else {
                TExprKind::Break(None)
            };
            let jump = self.p.add(jump, NEVER, span);
            let test = self.p.add(
                TExprKind::If {
                    cond: flag,
                    bind: None,
                    then: Block {
                        stmts: vec![TStmt::Expr { expr: jump, span }],
                        tail: None,
                    },
                    els: None,
                },
                UNIT,
                span,
            );
            out.stmts.push(TStmt::Expr { expr: test, span });
        }
    }

    /// Whether a `break` or `continue` leaves a loop of the function or
    /// `defer` it is in: the one named, or with no name any.
    fn own_loop(&self, label: Option<&tree::Name>) -> bool {
        self.fns.last().unwrap().loops > 0
            && label.is_none_or(|l| {
                let named = |here: bool| {
                    self.loop_names
                        .iter()
                        .any(|x| x.name == l.text && here == (x.fn_at == self.fns.len()))
                };
                named(true) || !named(false)
            })
    }

    /// `break outer` or `continue outer`: plain when `outer` is the loop
    /// it is in, else a `break` that sets `outer`'s flag on the way out.
    fn jump_to(&mut self, label: &tree::Name, next: bool, word: &str) -> Option<TExprKind> {
        let fn_at = self.fns.len();
        let here = self.fns.last().unwrap().loops;
        let Some(at) = self
            .loop_names
            .iter()
            .rposition(|l| l.fn_at == fn_at && l.name == label.text)
        else {
            if self.loop_names.iter().any(|l| l.name == label.text) {
                let d = Diagnostic::new(
                    label.span,
                    format!("`{}` is a loop outside this function, and a `{word}` stays in its own function", label.text),
                )
                .help("give back what the loop needs to know, and leave it there");
                self.diags.push(d);
                return None;
            }
            let names: Vec<&str> = self
                .loop_names
                .iter()
                .filter(|l| l.fn_at == fn_at)
                .map(|l| l.name.as_str())
                .collect();
            let d = Diagnostic::new(
                label.span,
                format!("no loop named `{}` around this `{word}`", label.text),
            );
            let d = match Self::nearest(&label.text, names.iter().copied()) {
                Some(near) => d.help(format!("did you mean `{near}`?")),
                None => d.help(format!(
                    "name the loop it leaves: `{}: for ...`",
                    label.text
                )),
            };
            self.diags.push(d);
            return None;
        };
        let depth = self.loop_names[at].depth;
        if depth == here {
            return Some(if next {
                TExprKind::Continue
            } else {
                TExprKind::Break(None)
            });
        }
        let made = if next {
            self.loop_names[at].next
        } else {
            self.loop_names[at].leave
        };
        let flag = match made {
            Some(f) => f,
            None => {
                let what = if next { "next" } else { "done" };
                let flag = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: format!("{}_{what}", label.text),
                    ty: BOOL,
                    mutable: true,
                    span: label.span,
                    side: Side::Both,
                    made: Made::Read,
                });
                if next {
                    self.loop_names[at].next = Some(flag);
                } else {
                    self.loop_names[at].leave = Some(flag);
                }
                flag
            }
        };
        for d in depth + 1..=here {
            self.escapes.push(Escape {
                fn_at,
                depth: d,
                flag,
                next: next && d == depth + 1,
            });
        }
        Some(TExprKind::Break(Some(flag)))
    }

    /// An expression on its own line must do something.
    fn unused(&mut self, e: TExprId) {
        if let TExprKind::Await(a) = self.p.expr(e).kind {
            return self.unused(a);
        }
        let x = self.p.expr(e);
        if matches!(self.p.types.get(x.ty), Ty::Result(..))
            && matches!(
                x.kind,
                TExprKind::Call(..)
                    | TExprKind::Method(..)
                    | TExprKind::Static(..)
                    | TExprKind::Catch(_)
            )
        {
            let span = x.span;
            self.diags.push(
                Diagnostic::new(span, "this gives back a Result, and nothing looks at it: what went wrong would be lost")
                    .help("`try` it, `match` it, or `?? fallback`; `let _ = ...` drops it on purpose"),
            );
            return;
        }
        let used = match &x.kind {
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::Static(..)
            | TExprKind::Builtin(..)
            | TExprKind::Remove(..)
            | TExprKind::SetAdd(..)
            | TExprKind::NewInstance(..)
            | TExprKind::Return(_)
            | TExprKind::Break(_)
            | TExprKind::Continue
            | TExprKind::If { .. }
            | TExprKind::Match { .. }
            | TExprKind::Push(..)
            | TExprKind::Clear(_)
            | TExprKind::Retain(..)
            | TExprKind::Sort(..)
            | TExprKind::ListRemove(..)
            | TExprKind::Pop(_)
            | TExprKind::Animate(..)
            | TExprKind::FireAll(..)
            | TExprKind::TagAdd(..)
            | TExprKind::TagRemove(..)
            | TExprKind::SetAttr(..)
            | TExprKind::EntityAdd(..)
            | TExprKind::EntityRemove(..)
            | TExprKind::PlayerReset(_)
            | TExprKind::PlayerLifeReset(..)
            | TExprKind::Play(
                Play::Join
                | Play::Leave
                | Play::Call(_)
                | Play::Ask(_)
                | Play::Input(..)
                | Play::Screen
                | Play::Crash
                | Play::Outage,
                _,
            )
            | TExprKind::Try(_)
            | TExprKind::TryCall(_)
            | TExprKind::Catch(_)
            | TExprKind::EventWait(_)
            | TExprKind::Error => true,
            TExprKind::Coalesce(_, b) | TExprKind::OrElse(_, b) => self.p.expr(*b).ty == NEVER,
            _ => x.ty == ERROR,
        };
        if !used {
            let span = x.span;
            let help = match &x.kind {
                TExprKind::ListFn(ListFn::Filter, ..) => {
                    Some("`list.retain(|item| keep)` keeps them in the list itself")
                }
                TExprKind::ListFn(ListFn::Map, ..) => {
                    Some("`for item in list { ... }` runs something on each")
                }
                TExprKind::SavedTrade(..) => Some(
                    "a trade gives whether it was kept: `if not await ... { tell(player, \"...\") }`",
                ),
                TExprKind::SavedSave(..) => Some(
                    "it gives whether the store has it: `if await ... { ... }`, or `let _ = await ...` when nothing waits for it",
                ),
                TExprKind::SavedHold(..) => Some(
                    "it gives the save, or nil where this server can't have it: `let person = await ... ?? return`, or `let _ = await ...` where it is here already",
                ),
                TExprKind::SavedAsk(f, ..) if self.p.fns[*f as usize].ret == UNIT => Some(
                    "it gives whether it was done: `if not await ... { tell(player, \"...\") }`",
                ),
                TExprKind::SavedAsk(..) => Some(
                    "it gives nil when no server did it, and then nothing was changed: `let done = await ... ?? return`",
                ),
                _ => None,
            };
            let mut d = Diagnostic::new(span, "this value is not used");
            if let Some(h) = help {
                d = d.help(h);
            }
            self.diags.push(d);
        }
    }

    fn at_top(&self) -> bool {
        self.scopes.len() == 1 && self.fns.len() == 1
    }

    fn decl(&mut self, decl: &DeclKind, mods: &[tree::Name], span: Span, out: &mut Block) {
        if !mods.is_empty() && !self.at_top() {
            let words: Vec<&str> = mods.iter().map(|m| m.text.as_str()).collect();
            self.error(
                mods[0].span,
                format!("`{}` goes at the top level of the file", words.join(" ")),
            );
            return;
        }
        let client = !mods.is_empty() && mods[0].text == "client";
        let synced = !mods.is_empty() && mods[0].text == "synced";
        match decl {
            DeclKind::Let { .. } if synced => {
                self.error(
                    mods[0].span,
                    "a synced name is the server's, sent to every client each time it changes, so it is a `var`",
                );
            }
            DeclKind::Let {
                pat,
                ty,
                value,
                children,
                until,
                mutable,
            } => {
                let pat_id = *pat;
                let pat = self.tree.pat(*pat);
                let until = match until {
                    Some(u) if self.takes_apart(pat_id) => {
                        self.error(
                            u.word.span,
                            "`until` after a value goes with an Instance made there, named whole: `let glow = Highlight(...) until round`",
                        );
                        None
                    }
                    Some(u) if !self.makes_instance(*value) && !self.clones(*value) => {
                        self.not_made(u);
                        None
                    }
                    u => u.as_ref(),
                };
                if self.takes_apart(pat_id) && children.is_none() {
                    let from = out.stmts.len();
                    self.let_parts(pat_id, *ty, *value, client, span, out);
                    // `var (a, b) = f()`: each name it gives can change.
                    if *mutable {
                        for s in &out.stmts[from..] {
                            if let TStmt::Let { local, .. } = s
                                && self.p.locals[*local as usize].made == Made::No
                            {
                                self.p.locals[*local as usize].mutable = true;
                            }
                        }
                    }
                    return;
                }
                let PatKind::Name(name) = &pat.kind else {
                    self.planned(pat.span, "a pattern after `let`");
                    return;
                };
                let (name, name_span) = (name.clone(), pat.span);
                if children.is_none() && until.is_none() && self.named_again(&name, *value, span) {
                    return;
                }
                if let Some(block) = children {
                    if !self.makes_instance(*value) {
                        let at = self.tree.expr(*value).span;
                        if !self.not_component(*value, at) {
                            self.error(
                                at,
                                "a block after `let x = ...` holds the children of an Instance made there: `let panel = Frame(...) { ... }`, or a function's that gives one",
                            );
                        }
                        return;
                    }
                    if let Some(t) = ty {
                        let at = self.tree.ty(*t).span;
                        self.error(
                            at,
                            "an Instance made here has the type of its class: leave out the type",
                        );
                    }
                    let made = self.with_children(
                        *value,
                        block,
                        Some((&name, name_span)),
                        client,
                        span,
                        out,
                    );
                    if let (Some(u), Some(local)) = (until, made) {
                        self.lasts(local, u, client, span, out);
                    }
                    return;
                }
                let before = out.stmts.len();
                self.binding(
                    &name,
                    name_span,
                    *ty,
                    Some(*value),
                    false,
                    client,
                    span,
                    out,
                );
                // Among an Instance's children, an Instance made here goes in it.
                if let Some(owner) = self.owner
                    && out.stmts.len() == before + 1
                    && let Some(TStmt::Let { local, value, .. }) = out.stmts.last()
                {
                    let (local, value) = (*local, *value);
                    if self.made_here(value) {
                        let l = self.p.add(
                            TExprKind::Local(local),
                            self.p.locals[local as usize].ty,
                            span,
                        );
                        self.set_parent(l, value, owner, span, out);
                    }
                }
                if let Some(u) = until {
                    let made = out.stmts[before..].iter().find_map(|s| match s {
                        TStmt::Let { local, value, .. } => Some((*local, *value)),
                        _ => None,
                    });
                    match made {
                        Some((local, value)) if self.made_here(value) || self.cloned(value) => {
                            self.lasts(local, u, client, span, out)
                        }
                        Some(_) => self.not_made(u),
                        None => {}
                    }
                }
            }
            DeclKind::Var {
                name,
                ty,
                value: Some(value),
            } => {
                self.binding(
                    &name.text,
                    name.span,
                    *ty,
                    Some(*value),
                    true,
                    client,
                    span,
                    out,
                );
                if synced {
                    self.synced(name, span, out);
                }
            }
            DeclKind::Enum { name, members, .. } => {
                if !self.at_top() {
                    self.planned(name.span, "an enum inside a block");
                } else if let Some(&Binding::Enum(eid)) = self.top.get(&name.text) {
                    // Each method's body, checked where its enum is declared.
                    for m in members {
                        let tree::CaseMember::Method(m) = m else {
                            continue;
                        };
                        let found = self.p.enums[eid as usize]
                            .methods
                            .iter()
                            .find(|(_, f)| self.p.fns[*f as usize].span == m.f.name.span)
                            .map(|&(_, f)| f);
                        let Some(fid) = found else {
                            continue;
                        };
                        let Some(body) = &m.f.body else {
                            self.error(m.f.name.span, format!("`{}` needs a body", m.f.name.text));
                            continue;
                        };
                        self.fn_body(fid, body);
                        out.stmts.push(TStmt::Fn { f: fid, span });
                    }
                    for &(o, _, _, f) in &self.defaulted {
                        if o == Owner::Enum(eid) {
                            out.stmts.push(TStmt::Fn { f, span });
                        }
                    }
                }
            }
            DeclKind::Text {
                name,
                language,
                made: Some(made),
                ..
            } => {
                let Some(&eid) = self.lines.get(&name.text) else {
                    return;
                };
                // Another language's block names the lines its first block
                // declares.
                if !self.names.defs.iter().any(|(s, _)| *s == name.span) {
                    self.names.uses.push((name.span, Sym::Enum(eid)));
                }
                if let Some(lines::Reader::In(l, case)) = self.language_case(&language.text) {
                    self.names.uses.push((language.span, Sym::Case(l, case)));
                }
                let found = self.p.enums[eid as usize]
                    .methods
                    .iter()
                    .find(|(_, f)| self.p.fns[*f as usize].span == made.f.name.span)
                    .map(|&(_, f)| f);
                if let (Some(fid), Some(body)) = (found, &made.f.body) {
                    // A line shown in another is in the same language.
                    let was = self.line_reader;
                    self.line_reader = self.language_case(&language.text).or(was);
                    self.fn_body(fid, body);
                    self.line_reader = was;
                    out.stmts.push(TStmt::Fn { f: fid, span });
                }
            }
            DeclKind::Text { name, .. } => {
                if !self.at_top() {
                    self.error(
                        name.span,
                        "a `text` block of a game's lines goes at the top level of a file",
                    );
                }
            }
            DeclKind::Fn(f) if is_event(mods) => match self.top.get(&f.name.text) {
                Some(Binding::Fn(fid)) if self.p.fns[*fid as usize].span == f.name.span => {
                    out.stmts.push(TStmt::Fn { f: *fid, span })
                }
                _ if self.turned_away.contains(&f.name.span) => {}
                _ => self.diags.push(
                    Diagnostic::new(f.name.span, "an event is declared at the top of a file")
                        .help("every file that `use`s it can call it and listen with `on`"),
                ),
            },
            DeclKind::Fn(f) => {
                let Some(body) = &f.body else {
                    self.error(f.name.span, format!("`{}` needs a body", f.name.text));
                    return;
                };
                let fid = match self.top.get(&f.name.text) {
                    Some(Binding::Fn(fid)) if self.p.fns[*fid as usize].span == f.name.span => *fid,
                    _ if self.turned_away.contains(&f.name.span) => return,
                    _ if !self.at_top() => {
                        self.inner_fn(f, body, span, out);
                        return;
                    }
                    _ => {
                        self.planned(f.name.span, "a function inside a block");
                        return;
                    }
                };
                self.in_test = self.p.fns[fid as usize].helper.is_some();
                self.fn_body(fid, body);
                self.in_test = false;
                if let Some(r) = self.p.fns[fid as usize].ruling {
                    out.stmts.push(TStmt::Fn { f: r.done, span });
                }
                out.stmts.push(TStmt::Fn { f: fid, span });
            }
            DeclKind::Struct {
                name,
                generics,
                supers,
                members,
            } => {
                let special = mods
                    .iter()
                    .any(|m| matches!(m.text.as_str(), "saved" | "tag" | "entity" | "value"));
                if !generics.is_empty() && mods.iter().any(|m| m.text == "player") {
                    self.error(
                        name.span,
                        format!("`{}` is each player's own, made as they join, so it has no types to be given", name.text),
                    );
                } else if !generics.is_empty() && special {
                    let word = &mods.last().unwrap().text;
                    self.planned(name.span, &format!("a generic {word} struct"));
                } else if !supers.is_empty()
                    && !mods
                        .iter()
                        .any(|m| m.text == "tag" || m.text == "asset" || m.text == "value")
                    && !mods.is_empty()
                {
                    let word = &mods.last().unwrap().text;
                    self.planned(name.span, &format!("a trait on a {word} struct"));
                } else if self.scopes.len() > 1
                    && !matches!(self.top.get(&name.text), Some(Binding::Struct(_)))
                {
                    self.planned(name.span, "a struct inside a block");
                } else if let Some(&Binding::Struct(sid)) = self.top.get(&name.text) {
                    // Each method's body, checked where its struct is declared.
                    for m in members {
                        let tree::Member::Method(m) = m else {
                            continue;
                        };
                        let found = self.p.structs[sid as usize]
                            .methods
                            .iter()
                            .find(|(_, f)| self.p.fns[*f as usize].span == m.f.name.span)
                            .map(|&(_, f)| f);
                        let Some(fid) = found else {
                            continue;
                        };
                        let Some(body) = &m.f.body else {
                            self.error(m.f.name.span, format!("`{}` needs a body", m.f.name.text));
                            continue;
                        };
                        self.fn_body(fid, body);
                        out.stmts.push(TStmt::Fn { f: fid, span });
                    }
                    for &(o, _, _, f) in &self.defaulted {
                        if o == Owner::Struct(sid) {
                            out.stmts.push(TStmt::Fn { f, span });
                        }
                    }
                }
            }
            DeclKind::Impl {
                trait_: None,
                ty,
                methods,
            } => {
                if self.scopes.len() > 1 {
                    let at = self.tree.ty(*ty).span;
                    self.planned(at, "an `impl` inside a block");
                    return;
                }
                let t = self.ty(*ty);
                let Ty::Class(class) = *self.p.types.get(t) else {
                    return;
                };
                // Each method's body, checked where its `impl` is.
                for m in methods {
                    let found = self
                        .p
                        .class_methods
                        .get(&class)
                        .and_then(|ms| {
                            ms.iter()
                                .find(|(_, f)| self.p.fns[*f as usize].span == m.f.name.span)
                        })
                        .map(|&(_, f)| f);
                    let Some(fid) = found else {
                        continue;
                    };
                    let Some(body) = &m.f.body else {
                        self.error(m.f.name.span, format!("`{}` needs a body", m.f.name.text));
                        continue;
                    };
                    self.fn_body(fid, body);
                    out.stmts.push(TStmt::Fn { f: fid, span });
                }
            }
            DeclKind::Trait { name, methods, .. } => {
                if self.scopes.len() > 1 {
                    self.planned(name.span, "a trait inside a block");
                } else if let Some(&Binding::Trait(tid)) = self.top.get(&name.text) {
                    for m in methods {
                        let Some(body) = &m.f.body else { continue };
                        let found = self.traits[tid as usize]
                            .methods
                            .iter()
                            .find(|t| t.span == m.f.name.span)
                            .and_then(|t| t.default);
                        if let Some(fid) = found {
                            self.fn_body(fid, body);
                            out.stmts.push(TStmt::Fn { f: fid, span });
                        }
                    }
                }
            }
            DeclKind::TypeAlias {
                name,
                generics,
                children: Some(_),
                ..
            } => {
                if !generics.is_empty() {
                    self.planned(name.span, "a generic type with children");
                } else if self.scopes.len() > 1
                    && !matches!(self.top.get(&name.text), Some(Binding::Struct(_)))
                {
                    self.planned(name.span, "a type inside a block");
                }
            }
            DeclKind::TypeAlias {
                name,
                children: None,
                ..
            } => {
                if self.scopes.len() > 1 {
                    self.planned(name.span, "a type inside a block");
                }
            }
            other => self.planned(span, decl_name(other)),
        }
    }

    /// `let (a, b) = f()`: the tuple in a name of its own, then a `let` for
    /// each part, which the Luau writes as `local a, b = f()`.
    #[allow(clippy::too_many_arguments)]
    fn let_parts(
        &mut self,
        pat: tree::PatId,
        ty: Option<tree::TypeId>,
        value: ExprId,
        client: bool,
        span: Span,
        out: &mut Block,
    ) {
        let declared = ty.map(|t| self.ty(t));
        let v = match declared {
            Some(t) => self.expr_to(value, t),
            None => self.expr(value, None),
        };
        let vty = declared.unwrap_or(self.p.expr(v).ty);
        let side = if !self.at_top() {
            Side::Both
        } else if client {
            Side::Client
        } else if self.shareable(v) {
            Side::Both
        } else {
            Side::Server
        };
        // `let Tile(x, y) = tile` reads `tile` itself; anything else is held
        // in a name first, so it runs once. A tuple's parts are written as
        // one Luau line from a name of their own (`luau.rs`, `parts_let`).
        let whole = match self.p.expr(v).kind {
            TExprKind::Local(l) if declared.is_none() && self.struct_pat(pat).is_some() => l,
            _ => {
                let whole = self.parts_local(pat, vty);
                self.p.locals[whole as usize].side = side;
                out.stmts.push(TStmt::Let {
                    local: whole,
                    value: v,
                    span,
                });
                whole
            }
        };
        let from = out.stmts.len();
        self.take_apart(pat, whole, side, span, out);
        for s in &out.stmts[from..] {
            if let TStmt::Let { local, .. } = s {
                self.from_tuple.insert(*local, pat);
            }
        }
    }

    /// A name for a whole tuple or struct a pattern takes apart, named for
    /// its parts.
    fn parts_local(&mut self, pat: tree::PatId, ty: TypeId) -> LocalId {
        let part_name = |this: &Self, q: tree::PatId| match &this.tree.pat(q).kind {
            PatKind::Name(n) if n != "_" => n.clone(),
            PatKind::Named(_, r) => match &this.tree.pat(*r).kind {
                PatKind::Name(n) if n != "_" => n.clone(),
                _ => "x".to_string(),
            },
            _ => "x".to_string(),
        };
        let name = match &self.tree.pat(pat).kind {
            PatKind::Tuple(ps) | PatKind::Case { args: Some(ps), .. } => ps
                .iter()
                .map(|&q| part_name(self, q))
                .collect::<Vec<_>>()
                .join("_"),
            _ => "parts".to_string(),
        };
        let id = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name,
            ty,
            mutable: false,
            span: self.tree.pat(pat).span,
            side: Side::Both,
            made: Made::Parts,
        });
        id
    }

    /// The struct a pattern takes apart, `Tile(x, y)`: a case's pattern whose
    /// name is a struct's.
    fn struct_pat(&self, pat: tree::PatId) -> Option<StructId> {
        match &self.tree.pat(pat).kind {
            PatKind::Case {
                path,
                args: Some(_),
            } if path.len() == 1 => match self.lookup(&path[0].text) {
                Some(Binding::Struct(sid)) => Some(sid),
                _ => None,
            },
            _ => None,
        }
    }

    /// Whether a pattern takes a tuple or a struct apart into names.
    fn takes_apart(&self, pat: tree::PatId) -> bool {
        matches!(self.tree.pat(pat).kind, PatKind::Tuple(_)) || self.struct_pat(pat).is_some()
    }

    /// A `let` for each name of a tuple or struct pattern, reading its part
    /// of `whole`, which holds the tuple or the struct.
    fn take_apart(
        &mut self,
        pat: tree::PatId,
        whole: LocalId,
        side: Side,
        span: Span,
        out: &mut Block,
    ) {
        if let Some(sid) = self.struct_pat(pat) {
            return self.take_struct_apart(pat, sid, whole, side, span, out);
        }
        let p = self.tree.pat(pat);
        let ty = self.p.locals[whole as usize].ty;
        let PatKind::Tuple(ps) = &p.kind else {
            return;
        };
        let ts = match self.p.types.get(ty).clone() {
            Ty::Tuple(ts) => ts,
            Ty::Error => vec![ERROR; ps.len()],
            _ => {
                let msg = format!(
                    "this is {}, and `(a, b)` takes a tuple apart",
                    self.name_of(ty)
                );
                self.error(p.span, msg);
                vec![ERROR; ps.len()]
            }
        };
        if ts.len() != ps.len() {
            let msg = format!(
                "this tuple holds {} values, and the pattern names {}",
                ts.len(),
                ps.len()
            );
            self.error(p.span, msg);
        }
        for (i, (&q, &t)) in ps
            .iter()
            .zip(ts.iter().chain(std::iter::repeat(&ERROR)))
            .enumerate()
        {
            let qspan = self.tree.pat(q).span;
            let held = self.p.add(TExprKind::Local(whole), ty, qspan);
            let part = self.p.add(TExprKind::TupleGet(held, i as u32), t, qspan);
            self.bind_part(q, part, side, span, out, "a tuple");
        }
    }

    /// `Tile(x, y: row)`: a `let` for each field the pattern names, by the
    /// field's own name or the pattern after `:`.
    fn take_struct_apart(
        &mut self,
        pat: tree::PatId,
        sid: StructId,
        whole: LocalId,
        side: Side,
        span: Span,
        out: &mut Block,
    ) {
        let ty = self.p.locals[whole as usize].ty;
        let PatKind::Case {
            path,
            args: Some(args),
        } = &self.tree.pat(pat).kind
        else {
            return;
        };
        let (path, args) = (path.clone(), args.clone());
        self.names.uses.push((path[0].span, Sym::Struct(sid)));
        let sname = self.p.structs[sid as usize].name.clone();
        match self.p.types.get(ty) {
            Ty::Struct(s, _) if *s == sid => {}
            Ty::Error => return,
            _ => {
                let msg = format!(
                    "this is {}, and `{sname}(...)` takes a {sname} apart",
                    self.name_of(ty)
                );
                self.error(path[0].span, msg);
                return;
            }
        }
        let mut seen: Vec<String> = Vec::new();
        for q in args {
            let qp = self.tree.pat(q);
            let qspan = qp.span;
            let (field, sub) = match &qp.kind {
                PatKind::Named(n, r) => (n.clone(), *r),
                PatKind::Name(n) if n != "_" => (
                    tree::Name {
                        text: n.clone(),
                        span: qspan,
                    },
                    q,
                ),
                _ => {
                    self.diags.push(
                        Diagnostic::new(
                            qspan,
                            format!("a struct's pattern names its fields: this names none of `{sname}`'s"),
                        )
                        .help(format!("`{sname}(x, y: row)` takes `x` into `x` and `y` into `row`; leave out a field it doesn't take")),
                    );
                    continue;
                }
            };
            if !self.open_field(sid, &field) {
                // Its name is there, so what reads it says nothing more.
                let part = self.err_expr(qspan);
                self.bind_part(sub, part, side, span, out, "a struct's pattern");
                continue;
            }
            let def = &self.p.structs[sid as usize];
            let Some(&(_, fty, _)) = def.fields.iter().find(|(n, _, _)| *n == field.text) else {
                let near =
                    Self::nearest(&field.text, def.fields.iter().map(|(n, _, _)| n.as_str()));
                let mut d = Diagnostic::new(
                    field.span,
                    format!("`{sname}` has no field `{}`", field.text),
                );
                if let Some(near) = near {
                    d = d.did_you_mean(&near);
                }
                self.diags.push(d);
                continue;
            };
            if seen.contains(&field.text) {
                self.error(field.span, format!("`{}` is given twice", field.text));
                continue;
            }
            seen.push(field.text.clone());
            let t = self.of_args(ty, fty);
            let held = self.p.add(TExprKind::Local(whole), ty, qspan);
            let part = self
                .p
                .add(TExprKind::Field(held, field.text.as_str().into()), t, qspan);
            self.bind_part(sub, part, side, span, out, "a struct's pattern");
        }
    }

    /// One part of a tuple or a struct, `part`, into the names pattern `q`
    /// gives it: a name, nothing for `_`, or a tuple or struct taken apart
    /// again.
    fn bind_part(
        &mut self,
        q: tree::PatId,
        part: TExprId,
        side: Side,
        span: Span,
        out: &mut Block,
        of: &str,
    ) {
        let t = self.p.expr(part).ty;
        let qp = self.tree.pat(q);
        let qspan = qp.span;
        match &qp.kind {
            PatKind::Name(n) if n == "_" => {}
            PatKind::Name(n) => {
                let n = n.clone();
                let l = self.new_local(&n, t, false, qspan);
                self.p.locals[l as usize].side = side;
                out.stmts.push(TStmt::Let {
                    local: l,
                    value: part,
                    span,
                });
            }
            _ if self.takes_apart(q) => {
                let inner = self.parts_local(q, t);
                self.p.locals[inner as usize].side = side;
                out.stmts.push(TStmt::Let {
                    local: inner,
                    value: part,
                    span,
                });
                self.take_apart(q, inner, side, span, out);
            }
            _ => self.planned(qspan, &format!("this pattern inside {of}")),
        }
    }

    /// A tuple pattern among a case's values, `Ok((value, info))`: a name
    /// for the whole, and its parts taken apart at the start of the arm.
    fn tuple_in_pattern(&mut self, q: tree::PatId, ty: TypeId) -> LocalId {
        let whole = self.parts_local(q, ty);
        self.p.locals[whole as usize].made = Made::Read;
        let span = self.tree.pat(q).span;
        let mut pre = Block::default();
        self.take_apart(q, whole, Side::Both, span, &mut pre);
        self.prelude.extend(pre.stmts);
        whole
    }

    #[allow(clippy::too_many_arguments)]
    fn binding(
        &mut self,
        name: &str,
        name_span: Span,
        ty: Option<tree::TypeId>,
        value: Option<ExprId>,
        mutable: bool,
        client: bool,
        span: Span,
        out: &mut Block,
    ) {
        let top = self.at_top();
        let declared = ty.map(|t| self.ty(t));
        let Some(value) = value else { return };
        let v = match declared {
            Some(t) => self.expr_to(value, t),
            None => {
                let at = self.tree.expr(value).span;
                let was = self.may_be_nil.replace(at);
                let word = if mutable { "var" } else { "let" };
                let named = self.naming.replace((at, format!("{word} {name}")));
                let v = self.expr(value, None);
                self.may_be_nil = was;
                self.naming = named;
                v
            }
        };
        let vty = self.p.expr(v).ty;
        let ty = match declared {
            Some(t) => t,
            None => {
                match self.p.types.get(vty) {
                    Ty::Unit => {
                        let s = self.p.expr(v).span;
                        self.error(
                            s,
                            format!("`{name}` would hold nothing: this gives no value"),
                        );
                    }
                    Ty::Nil => {
                        let s = self.p.expr(v).span;
                        self.error(
                            s,
                            format!("`{name}` needs a type to hold nil: `{name}: Part? = nil`"),
                        );
                    }
                    Ty::Never => {
                        let s = self.p.expr(v).span;
                        self.error(s, format!("`{name}` would never get a value"));
                    }
                    _ => {}
                }
                vty
            }
        };
        if matches!(self.p.expr(v).kind, TExprKind::Fn(_)) {
            let s = self.p.expr(v).span;
            self.planned(s, "a function held in a name");
        }
        let local = self.new_local(name, ty, mutable, name_span);
        if declared.is_none() {
            let leave = self.leave_here();
            self.made_by.insert(local, (value, leave));
        }
        if top && mutable {
            self.top_vars.insert(local);
        }
        if top {
            // A name at the top level lives on the server, unless it is a
            // client's; a `let` of a plain value is copied to both sides.
            // The framework's own `var`s, as the hearers of `entered`, are
            // each side's own, as a module's locals are in Luau.
            let framework = crate::framework::owns(&self.parts[self.cur].name);
            self.p.locals[local as usize].side = if client {
                Side::Client
            } else if (!mutable && self.shareable(v)) || (framework && self.pure(v)) {
                Side::Both
            } else {
                Side::Server
            };
        }
        out.stmts.push(TStmt::Let {
            local,
            value: v,
            span,
        });
    }

    /// `synced var round = ...`: the server's name, which every client reads
    /// as the server last sent it. The client starts with the value as
    /// declared, worked out on its own side; then a client remote the
    /// checker makes here, `synced_round`, sets its copy each time the server
    /// sends one (`crate::follow` marks each change on the server).
    fn synced(&mut self, name: &tree::Name, span: Span, out: &mut Block) {
        let Some(&TStmt::Let { local, value, .. }) = out.stmts.last() else {
            return;
        };
        if self.p.locals[local as usize].name != name.text {
            return;
        }
        let ty = self.p.locals[local as usize].ty;
        self.p.locals[local as usize].side = Side::Both;
        if !self.sendable_to_client(ty, &mut Vec::new()) {
            let msg = format!(
                "a synced name holds what the server can send a client: ints, numbers, strings, bools, Roblox values and Instances, enums, and lists, structs and maps keyed by strings or enums of these; `{}` is {}",
                name.text,
                self.name_of(ty)
            );
            let mut d = Diagnostic::new(name.span, msg);
            if self.has_entity(ty) {
                d = d
                    .help("an entity's handle means nothing on the other side: sync what it holds");
            }
            self.diags.push(d);
            return;
        }
        if let Some(ty) = self.needs_instance(ty, &mut Vec::new()) {
            let msg = format!(
                "`{}` holds a {ty}, which a player may not have: it comes later, or is too far away to be streamed in",
                name.text
            );
            self.diags.push(Diagnostic::new(name.span, msg).help(format!(
                "hold a `{ty}?`, in a struct when it is a list's, which is `nil` for a player without it"
            )));
            return;
        }
        if self.p.expr(value).ty == ERROR {
            return;
        }
        if let Some(at) = self.not_both(value, &mut Vec::new()) {
            self.diags.push(
                Diagnostic::new(
                    at,
                    format!("every client starts with `{}` as it is declared, until the server first sends it, so its value can use only what both sides have", name.text),
                )
                .help("start it with numbers, strings, enums, structs, lists and maps written here, and set it on the server"),
            );
            return;
        }
        if !self.game_name(name, "a synced name", false) {
            return;
        }
        let remote = format!("synced_{}", name.text);
        let rivets = self.rivets(self.cur);
        let clash = |f: &&Function| {
            f.remote != Remote::No
                && f.name == remote
                && self.rivets(self.module_of(f.span)) == rivets
        };
        if let Some(f) = self.p.fns.iter().find(clash) {
            let at = f.span;
            self.diags.push(Diagnostic::new(
                at,
                format!(
                    "`{remote}` is the remote that sends `{}`: give this one another name",
                    name.text
                ),
            ));
            return;
        }
        // The client's copy is set by the remote's one line, `round = value`.
        let param = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: "value".to_string(),
            ty,
            mutable: false,
            span: name.span,
            side: Side::Both,
            made: Made::No,
        });
        let given = self.p.add(TExprKind::Local(param), ty, name.span);
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: remote,
            generics: Vec::new(),
            params: vec![param],
            many: false,
            defaults: Vec::new(),
            ret: UNIT,
            until: false,
            body: Block {
                stmts: vec![TStmt::Assign {
                    place: Place::Local(local),
                    value: given,
                    span: name.span,
                }],
                tail: None,
            },
            span: name.span,
            side: Side::Client,
            remote: Remote::Client,
            limit: None,
            caps: Vec::new(),
            product: None,
            latest: false,
            event: false,
            ruling: None,
            test: None,
            helper: None,
            empty: false,
        });
        self.p.synced.push((local, fid));
        out.stmts.push(TStmt::Fn { f: fid, span });
    }

    /// Where a synced name's first value reads what only one side has:
    /// anything but plain values, `nil`, and structs, lists and maps made of
    /// them, with each struct's defaults.
    fn not_both(&self, v: TExprId, seen: &mut Vec<StructId>) -> Option<Span> {
        let x = self.p.expr(v);
        let ok = match &x.kind {
            TExprKind::Nil | TExprKind::NewList(_) | TExprKind::NewMap(_) => true,
            // Every side reads the same clock: a client starts with its
            // own now, the server's arrives as it joins.
            TExprKind::Static(path, _) if path == "rivet_now" => true,
            TExprKind::NewStruct(sid, _) => {
                if !seen.contains(sid) {
                    seen.push(*sid);
                    let defaults: Vec<TExprId> = self.p.structs[*sid as usize]
                        .fields
                        .iter()
                        .filter_map(|(_, _, d)| *d)
                        .collect();
                    for d in defaults {
                        if let Some(at) = self.not_both(d, seen) {
                            return Some(at);
                        }
                    }
                }
                true
            }
            _ => self.pure_here(v),
        };
        if !ok {
            return Some(x.span);
        }
        for c in self.p.children(v) {
            if let Some(at) = self.not_both(c, seen) {
                return Some(at);
            }
        }
        None
    }

    /// `x as? T`: the Instance as the class, tag struct or type with
    /// children, or `nil`.
    fn as_opt(&mut self, value: ExprId, ty: tree::TypeId, word: &str, span: Span) -> TExprId {
        // `player.Character as? Model`, or `cy?.Character as? Model`, asks
        // the character as it is, not as Roblox's rig: a game's own
        // characters may have no `Humanoid`.
        let was = self.as_is;
        self.as_is = match &self.tree.expr(value).kind {
            ExprKind::Field(_, f) | ExprKind::OptField(_, f) if f.text == "Character" => {
                Some(f.span)
            }
            _ => None,
        };
        let v = self.expr(value, None);
        self.as_is = was;
        let to = self.ty(ty);
        let vty = self.p.expr(v).ty;
        let from = self.p.types.strip_optional(vty);
        let from_class = match self.p.types.class_of(from) {
            Some(c) => Ty::Class(c),
            None => self.p.types.get(from).clone(),
        };
        // A value of Roblox's, a data store's or Luau's, `any`, is asked
        // what it holds: a Luau type, an Instance of a class, or one of
        // Roblox's data types, as `typeof` names it.
        if from == ANY {
            let test = match self.p.types.get(to).clone() {
                _ if to == INT => Some("type:int".to_string()),
                _ if to == NUMBER => Some("type:number".to_string()),
                _ if to == STRING => Some("type:string".to_string()),
                _ if to == BOOL => Some("type:boolean".to_string()),
                Ty::Map(k, v) if k == STRING && v == ANY => Some("type:table".to_string()),
                Ty::List(v) if v == ANY => Some("type:table".to_string()),
                // An attribute can hold an item of one of Roblox's enums.
                Ty::Enum(e) => Some(format!("type:enum:{}", api().enums[e as usize].name)),
                Ty::Class(c) => Some(format!("any:{}", api().classes[c as usize].name)),
                Ty::Data(d, _) => Some(format!("data:{}", api().datatypes[d as usize].name)),
                Ty::Error => return self.err_expr(span),
                _ => None,
            };
            let Some(test) = test else {
                let msg = format!(
                    "{word} from `any` gives an int, a number, a string, a bool, an item of a Roblox enum, an `[any]`, a `[string: any]`, an Instance of a class or one of Roblox's data types, not {}",
                    self.name_of(to)
                );
                self.error(span, msg);
                return self.err_expr(span);
            };
            let ty = self.p.types.optional(to);
            return self.p.add(TExprKind::AsClass(v, test), ty, span);
        }
        match (from_class, self.p.types.get(to).clone()) {
            (Ty::Class(a), Ty::Tag(sid)) => {
                let b = self.p.types.tag_bases[&sid];
                let api = api();
                if !api.is_a(b as usize, a as usize) && !api.is_a(a as usize, b as usize) {
                    let msg = format!("{} is never {}", self.name_of(from), self.name_of(to));
                    self.error(span, msg);
                }
                let ty = self.p.types.optional(to);
                self.p.add(TExprKind::AsTag(v, sid), ty, span)
            }
            (Ty::Class(a), Ty::Kids(sid)) => {
                let b = self.p.types.tag_bases[&sid];
                let api = api();
                if !api.is_a(b as usize, a as usize) && !api.is_a(a as usize, b as usize) {
                    let msg = format!("{} is never {}", self.name_of(from), self.name_of(to));
                    self.error(span, msg);
                }
                let ty = self.p.types.optional(to);
                self.p.add(TExprKind::AsKids(v, sid), ty, span)
            }
            (Ty::Class(a), Ty::Class(b)) => {
                let api = api();
                if !api.is_a(b as usize, a as usize) && !api.is_a(a as usize, b as usize) {
                    let msg = format!("{} is never {}", self.name_of(from), self.name_of(to));
                    self.error(span, msg);
                }
                let name = api.classes[b as usize].name.clone();
                let ty = self.p.types.optional(to);
                self.p.add(TExprKind::AsClass(v, name), ty, span)
            }
            (Ty::Error, _) | (_, Ty::Error) => self.err_expr(span),
            _ => {
                self.planned(
                    span,
                    &format!("{word} other than from one Roblox class to another"),
                );
                self.err_expr(span)
            }
        }
    }

    /// `fn name(...) { }` inside a block: a function value in a local, which
    /// the code after it and its own body can call, as Luau's `local function`.
    fn inner_fn(&mut self, f: &tree::FnDecl, body: &tree::Block, span: Span, out: &mut Block) {
        if !self.not_operator(&f.name) {
            return;
        }
        if !f.generics.is_empty() {
            self.planned(f.name.span, "a generic function inside a block");
            return;
        }
        if let Some(p) = f.params.iter().find(|p| p.default.is_some()) {
            self.planned(p.name.span, "a default value in a function inside a block");
            return;
        }
        let mut types = Vec::new();
        for p in &f.params {
            if p.is_self {
                self.error(
                    p.name.span,
                    "`self` is a method's first value, inside a struct",
                );
                return;
            }
            types.push(match p.ty {
                Some(t) => self.ty(t),
                None => {
                    let n = &p.name.text;
                    self.error(p.name.span, format!("`{n}` needs a type: `{n}: int`"));
                    ERROR
                }
            });
        }
        let ret = f.ret.map_or(UNIT, |r| self.ty(r));
        let fty = self.p.types.add(Ty::Fn(types, ret));
        let local = self.new_local(&f.name.text, fty, false, f.name.span);
        // Its types are worked out once, above, and given as the place's.
        let params: Vec<tree::Param> = f
            .params
            .iter()
            .map(|p| tree::Param {
                ty: None,
                ..p.clone()
            })
            .collect();
        let body = tree::ClosureBody::Block(body.clone());
        let value = self.closure(&params, None, &body, Some(fty), f.name.span);
        self.p.inner_fns.insert(local);
        out.stmts.push(TStmt::Let { local, value, span });
    }

    /// `rock.hits = v` and `rock.hits -= 1`: the attribute is set. For a
    /// change, an Instance that is not already in a name is held in one, so
    /// it is worked out once.
    #[allow(clippy::too_many_arguments)]
    fn set_attr(
        &mut self,
        op: AssignOp,
        (target, o): (ExprId, TExprId),
        sid: StructId,
        i: u32,
        value: ExprId,
        span: Span,
        out: &mut Block,
    ) {
        let ty = self.p.structs[sid as usize].fields[i as usize].1;
        let oty = self.p.expr(o).ty;
        let ospan = self.p.expr(o).span;
        if op == AssignOp::Set {
            let v = self.expr_to(value, ty);
            self.attribute_text(v);
            self.read_across(Set::Attr(o, sid, i), v, (target, value), span);
            let e = self.p.add(TExprKind::SetAttr(o, sid, i, v), UNIT, span);
            out.stmts.push(TStmt::Expr { expr: e, span });
            return;
        }
        let local = match self.p.expr(o).kind {
            TExprKind::Local(l) => l,
            _ => {
                let l = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: self.p.structs[sid as usize].name.to_lowercase(),
                    ty: oty,
                    mutable: false,
                    span: ospan,
                    side: Side::Both,
                    made: Made::Read,
                });
                out.stmts.push(TStmt::Let {
                    local: l,
                    value: o,
                    span,
                });
                l
            }
        };
        let target = self.p.add(TExprKind::Local(local), oty, ospan);
        let held = self.p.add(TExprKind::Local(local), oty, ospan);
        let current = self.p.add(TExprKind::Attr(held, sid, i), ty, ospan);
        let bop = match op {
            AssignOp::Add => tree::BinOp::Add,
            AssignOp::Sub => tree::BinOp::Sub,
            AssignOp::Mul => tree::BinOp::Mul,
            AssignOp::Div => tree::BinOp::Div,
            AssignOp::FloorDiv => tree::BinOp::FloorDiv,
            AssignOp::Mod => tree::BinOp::Mod,
            AssignOp::Pow => tree::BinOp::Pow,
            AssignOp::Set => unreachable!(),
        };
        let rhs = self.expr(value, Some(ty));
        let v = self.arith(bop, current, rhs, span);
        self.p.changes.insert(v, rhs);
        let got = self.p.expr(v).ty;
        if !self.p.types.fits(got, ty) {
            let (holds, gives) = (self.name_of(ty), self.name_of(got));
            self.error(
                span,
                format!("this holds {holds}, and this change gives {gives}"),
            );
        }
        let e = self
            .p
            .add(TExprKind::SetAttr(target, sid, i, v), UNIT, span);
        out.stmts.push(TStmt::Expr { expr: e, span });
    }

    fn assign(&mut self, op: AssignOp, target: ExprId, value: ExprId, span: Span, out: &mut Block) {
        self.saw(target);
        let t = self.tree.expr(target);
        let tspan = t.span;
        let (place, ty) = match &t.kind {
            ExprKind::Name(name) => match self.lookup(name) {
                Some(Binding::Local(l)) => {
                    let local = &self.p.locals[l as usize];
                    // `xs += 2` is told for what `+` can't do.
                    let holds = matches!(
                        self.p.types.get(local.ty),
                        Ty::List(_) | Ty::Map(..) | Ty::Set(_)
                    );
                    if !local.mutable && !(holds && op != AssignOp::Set) {
                        let msg = format!("`{name}` is a `let`, which never changes");
                        let help = match self.from_tuple.get(&l) {
                            Some(&pat) => format!(
                                "declare them with `var` to change them: `var {} = ...`",
                                crate::syntax::print::print_pat(self.tree, pat)
                            ),
                            None => format!("declare it with `var {name}` to change it"),
                        };
                        self.diags.push(Diagnostic::new(tspan, msg).help(help));
                    }
                    (Place::Local(l), local.ty)
                }
                Some(_) => {
                    self.error(tspan, format!("`{name}` cannot be changed"));
                    return;
                }
                None => {
                    let before = self.diags.len();
                    self.unknown_name(name, tspan);
                    if self.diags.len() > before
                        && let Some(d) = self.diags.pop()
                    {
                        let d = self.never_made(d, name, op, value, tspan);
                        self.diags.push(d);
                    }
                    self.expr(value, None);
                    // What reads it further down says nothing more.
                    if !self.scopes.is_empty() {
                        self.new_local(name, ERROR, true, tspan);
                    }
                    return;
                }
            },
            ExprKind::Field(obj, field) => {
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                self.member(field.span, Recv::Ty(oty));
                let mut found = self.p.types.get(oty).clone();
                if let Ty::Tag(sid) = found {
                    let def = &self.p.structs[sid as usize];
                    if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == field.text) {
                        self.set_attr(op, (target, o), sid, i as u32, value, span, out);
                        return;
                    }
                    let base = def.tag.unwrap();
                    if api().member(base as usize, &field.text).is_none() {
                        self.no_tag_member(sid, field);
                        return;
                    }
                    found = Ty::Class(base);
                }
                if let Ty::Kids(sid) = found {
                    let def = &self.p.structs[sid as usize];
                    if def.fields.iter().any(|(n, _, _)| *n == field.text) {
                        self.diags.push(
                            Diagnostic::new(
                                field.span,
                                format!("`{}` is a child, reached by its name", field.text),
                            )
                            .help("to move an Instance, set its `Parent`"),
                        );
                        return;
                    }
                    let base = def.children.unwrap();
                    if api().member(base as usize, &field.text).is_none() {
                        self.no_tag_member(sid, field);
                        return;
                    }
                    found = Ty::Class(base);
                }
                match found {
                    Ty::Class(c) => match api().member(c as usize, &field.text) {
                        Some((_, Member::Prop { ty, readonly })) => {
                            if *readonly {
                                self.error(
                                    field.span,
                                    format!("`{}` can be read but not set", field.text),
                                );
                            }
                            let ty = self.p.types.from_api(ty);
                            (Place::Field(o, field.text.as_str().into()), ty)
                        }
                        Some((_, Member::Callback(_))) => {
                            self.callback(field.span, &field.text);
                            return;
                        }
                        Some(_) => {
                            let d = self.event_as_property(
                                c as usize,
                                field,
                                Some(value),
                                Some(self.text_of(*obj)),
                            );
                            self.diags.push(d);
                            return;
                        }
                        None if self.class_method(c, &field.text).is_some()
                            || method_old(c, &field.text) =>
                        {
                            self.error(
                                field.span,
                                format!("`{}` is a method, and can't be set", field.text),
                            );
                            return;
                        }
                        None => {
                            self.no_member(c as usize, field, Some(*obj));
                            return;
                        }
                    },
                    Ty::Struct(sid, _) | Ty::Entity(sid) => {
                        if !self.open_field(sid, field) {
                            return;
                        }
                        let def = &self.p.structs[sid as usize];
                        match def.fields.iter().find(|(n, _, _)| *n == field.text) {
                            Some(_) if def.value => {
                                let msg = format!(
                                    "`{}` is a value struct, so its fields are fixed once it is made",
                                    def.name
                                );
                                let help = format!(
                                    "make a new one with the field changed: `{}({}: ...)`",
                                    def.name, field.text
                                );
                                self.diags.push(Diagnostic::new(tspan, msg).help(help));
                                return;
                            }
                            Some(&(_, ty, _)) => {
                                let ty = self.of_args(oty, ty);
                                (Place::Field(o, field.text.as_str().into()), ty)
                            }
                            None => {
                                let near = Self::nearest(
                                    &field.text,
                                    def.fields.iter().map(|(n, _, _)| n.as_str()),
                                );
                                let mut d = Diagnostic::new(
                                    field.span,
                                    format!(
                                        "`{}` has no field `{}`",
                                        self.struct_called(sid),
                                        field.text
                                    ),
                                );
                                if let Some(near) = near {
                                    d = d.did_you_mean(&near);
                                }
                                self.diags.push(d);
                                return;
                            }
                        }
                    }
                    Ty::Data(d, args)
                        if api().datatypes[d as usize].settable.contains(&field.text) =>
                    {
                        let env = data_env(d, &args);
                        let ty = self
                            .p
                            .types
                            .from_api_in(&api().datatypes[d as usize].fields[&field.text], &env);
                        (Place::Field(o, field.text.as_str().into()), ty)
                    }
                    Ty::Optional(_) => {
                        if let Some((what, help)) =
                            self.nil_note(o, Some(*obj), Some(&field.text), false)
                        {
                            let msg = format!(
                                "{what} may be nil ({}), so it has no `{}` to set",
                                self.name_of(oty),
                                field.text
                            );
                            let at = self.p.expr(o).span;
                            self.diags.push(Diagnostic::new(at, msg).help(help));
                        }
                        return;
                    }
                    Ty::Error => return,
                    _ => {
                        let msg =
                            format!("{} has no field `{}` to set", self.name_of(oty), field.text);
                        self.error(field.span, msg);
                        return;
                    }
                }
            }
            ExprKind::Index(obj, keys) if keys.len() == 1 => {
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                match self.p.types.get(oty).clone() {
                    Ty::Map(k, v) => {
                        let key = self.expr_to(keys[0], k);
                        (Place::Index(o, key), v)
                    }
                    Ty::List(_)
                        if matches!(
                            self.tree.expr(keys[0]).kind,
                            ExprKind::Binary(tree::BinOp::Range, ..)
                        ) =>
                    {
                        self.diags.push(
                            Diagnostic::new(
                                tspan,
                                "`list[a..b]` is a new list, so it can't be set",
                            )
                            .help("set each place: `for i in a..b { list[i] = ... }`"),
                        );
                        return;
                    }
                    Ty::List(v) => {
                        let key = self.expr_to(keys[0], INT);
                        if matches!(self.tree.expr(value).kind, ExprKind::Nil)
                            && !self.p.types.is_optional(v)
                        {
                            let now =
                                format!("{}.remove({})", self.text_of(*obj), self.text_of(keys[0]));
                            self.diags.push(
                                Diagnostic::new(span, "a list has no empty places in Rivet")
                                    .coded("wrong-type")
                                    .help(format!(
                                        "`{now}` takes the item out, and those after it move up"
                                    ))
                                    .fix(Fix::Several {
                                        title: format!("Write `{now}`"),
                                        edits: vec![(span, now)],
                                    }),
                            );
                            return;
                        }
                        if self.before_first(*obj, keys[0], tspan, true) {
                            return;
                        }
                        (Place::ListIndex(o, key), v)
                    }
                    Ty::Error => return,
                    Ty::Set(_) => {
                        self.diags.push(
                            Diagnostic::new(tspan, "a set's values are put in with `add`")
                                .help("`set.add(value)`, and `set.remove(value)` takes one out"),
                        );
                        return;
                    }
                    _ => {
                        let msg = format!("{} cannot be indexed", self.name_of(oty));
                        self.error(tspan, msg);
                        return;
                    }
                }
            }
            ExprKind::OptField(obj, field) => {
                let o = self.expr(*obj, None);
                let name = match self.p.expr(o).kind {
                    TExprKind::Local(l) => self.p.locals[l as usize].name.clone(),
                    _ => self.name_for(*obj),
                };
                let fix = format!(
                    "if let {name} = {} {{ {name}.{} = ... }}",
                    self.text_of(*obj),
                    field.text
                );
                self.diags.push(
                    Diagnostic::new(
                        tspan,
                        "a field read through `?.` can't be set: there may be nothing to set it on",
                    )
                    .help(format!("set it where it is there: `{fix}`")),
                );
                return;
            }
            _ => {
                self.error(tspan, "this cannot be changed");
                return;
            }
        };
        // A label's text set to a `Rich`: `RichText` is turned on first.
        let rich_label = match &place {
            Place::Field(o, f) if f == "Text" && op == AssignOp::Set => self
                .p
                .types
                .class_of(self.p.expr(*o).ty)
                .filter(|&c| {
                    matches!(
                        api().member(c as usize, "RichText"),
                        Some((_, Member::Prop { .. }))
                    )
                })
                .map(|_| *o),
            _ => None,
        };
        if let Some(o) = rich_label {
            let v = self.expr(value, Some(ty));
            let v = self.shown_line(v).unwrap_or(v);
            if self.p.expr(v).ty != RICH {
                self.expect_from(v, ty, Some(value));
                out.stmts.push(TStmt::Assign {
                    place,
                    value: v,
                    span,
                });
                return;
            }
            let o = if matches!(self.p.expr(o).kind, TExprKind::Local(_)) {
                o
            } else {
                let (ety, espan) = (self.p.expr(o).ty, self.p.expr(o).span);
                let l = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: "rivet label".to_string(),
                    ty: ety,
                    mutable: false,
                    span: espan,
                    side: Side::Both,
                    made: Made::Read,
                });
                out.stmts.push(TStmt::Let {
                    local: l,
                    value: o,
                    span: espan,
                });
                self.p.add(TExprKind::Local(l), ety, espan)
            };
            let on = self.p.add(TExprKind::Bool(true), BOOL, span);
            out.stmts.push(TStmt::Assign {
                place: Place::Field(o, "RichText".into()),
                value: on,
                span,
            });
            let off = self.p.add(TExprKind::Bool(false), BOOL, span);
            let o2 = self.p.add(
                self.p.expr(o).kind.clone(),
                self.p.expr(o).ty,
                self.p.expr(o).span,
            );
            out.stmts.push(TStmt::Assign {
                place: Place::Field(o2, "AutoLocalize".into()),
                value: off,
                span,
            });
            out.stmts.push(TStmt::Assign {
                place: Place::Field(o, "Text".into()),
                value: v,
                span,
            });
            return;
        }
        let assigned = if op == AssignOp::Set {
            self.expr_to(value, ty)
        } else {
            let bop = match op {
                AssignOp::Add => tree::BinOp::Add,
                AssignOp::Sub => tree::BinOp::Sub,
                AssignOp::Mul => tree::BinOp::Mul,
                AssignOp::Div => tree::BinOp::Div,
                AssignOp::FloorDiv => tree::BinOp::FloorDiv,
                AssignOp::Mod => tree::BinOp::Mod,
                AssignOp::Pow => tree::BinOp::Pow,
                AssignOp::Set => unreachable!(),
            };
            let current = match &place {
                Place::Local(l) => self.p.add(TExprKind::Local(*l), ty, tspan),
                Place::Field(o, f) => self.p.add(TExprKind::Field(*o, *f), ty, tspan),
                // A count or a sum kept per key: a missing entry is 0.
                Place::Index(o, k) => {
                    if ty == ERROR {
                        return;
                    }
                    let (what, v) = (self.text_of(target), self.text_of(value));
                    let sign = op.symbol();
                    let bare = &sign[..sign.len() - 1];
                    let wrong = if !matches!(op, AssignOp::Add | AssignOp::Sub) {
                        Some((
                            "a map's entry may be missing, so only `+=` and `-=` change it, from 0"
                                .to_string(),
                            "1",
                        ))
                    } else if ty != INT && ty != NUMBER {
                        Some((
                            format!(
                                "`{sign}` starts a missing entry at 0, so it changes a map of ints or numbers, and this one holds {}",
                                self.name_of(ty)
                            ),
                            "...",
                        ))
                    } else {
                        None
                    };
                    if let Some((msg, start)) = wrong {
                        let help = format!(
                            "say what a missing one is: `{what} = ({what} ?? {start}) {bare} {v}`"
                        );
                        self.diags.push(Diagnostic::new(span, msg).help(help));
                        return;
                    }
                    let maybe = self.p.types.optional(ty);
                    let read = self.p.add(TExprKind::Index(*o, *k), maybe, tspan);
                    let zero = self.p.add(TExprKind::Number(0.0), ty, tspan);
                    self.p.add(TExprKind::Coalesce(read, zero), ty, tspan)
                }
                Place::ListIndex(o, k) => self.p.add(TExprKind::ListIndex(*o, *k), ty, tspan),
            };
            let rhs = self.expr(value, Some(ty));
            let e = self.arith(bop, current, rhs, span);
            self.p.changes.insert(e, rhs);
            let got = self.p.expr(e).ty;
            if !self.p.types.fits(got, ty) {
                let (holds, gives) = (self.name_of(ty), self.name_of(got));
                let what = self.text_of(target);
                let d = if ty == INT && got == NUMBER {
                    let d = Diagnostic::new(
                        span,
                        format!("`{what}` is an int, and this change makes it a number"),
                    );
                    let first = match place {
                        Place::Local(l) => self.made_by.get(&l).map(|&(v, _)| self.text_of(v)),
                        _ => None,
                    };
                    let sign = match op {
                        AssignOp::Add => "+=",
                        AssignOp::Sub => "-=",
                        AssignOp::Mul => "*=",
                        AssignOp::Div => "/=",
                        AssignOp::FloorDiv => "//=",
                        AssignOp::Mod => "%=",
                        AssignOp::Pow => "^=",
                        AssignOp::Set => "=",
                    };
                    match first {
                        Some(v) => d.help(format!(
                            "`{what}` holds ints, since it starts as `{v}`, written whole: `var {what}: number = {v}` holds any number"
                        )),
                        None if op == AssignOp::Div => d.help(format!(
                            "`/` always gives a number; `//=` divides it into an int: `{what} //= {}`",
                            self.text_of(value)
                        )),
                        None => d.help(format!(
                            "make the change whole: `{what} {sign} math.round({})`",
                            self.text_of(value)
                        )),
                    }
                } else {
                    Diagnostic::new(
                        span,
                        format!("`{what}` holds {holds}, and this change gives {gives}"),
                    )
                };
                self.diags.push(d);
            }
            e
        };
        if op == AssignOp::Set {
            self.read_across(Set::Place(&place), assigned, (target, value), span);
        }
        let value = assigned;
        if let Ty::OwnEnum(eid, _) = *self.p.types.get(ty)
            && self.p.enums[eid as usize].machine
            && !matches!(place, Place::Index(..))
        {
            let text = self.text_of(target);
            self.machine_assign(place, value, ty, eid, &text, span, out);
            return;
        }
        out.stmts.push(TStmt::Assign { place, value, span });
    }

    /// `coins = coins - await price_of(20)`: what the line sets is read
    /// before the wait, so what changed it meanwhile would be lost.
    fn read_across(
        &mut self,
        set: Set,
        value: TExprId,
        (target, written): (ExprId, ExprId),
        span: Span,
    ) {
        let Some((read, wait)) = crate::changes::read_across(&self.p, set, value) else {
            return;
        };
        let what = self.text_of(target);
        let d = Diagnostic::new(
            self.p.expr(read).span,
            format!(
                "`{what}` is read here, then the line waits, so whatever changes it meanwhile is lost"
            ),
        );
        let d = match self.in_one_go(target, written) {
            // An `if` or a `match` of several lines, which keep their layout.
            Some((new, sign)) if new.contains('\n') => d.help(format!(
                "`{what} {sign} ...` waits first, and then changes it"
            )),
            Some((new, _)) => d
                .help(format!("`{new}` waits first, and then changes it"))
                .sure(Fix::Replace {
                    title: format!("Write `{new}`"),
                    span,
                    text: new,
                }),
            None => self.waited_first(d, (target, written), value, wait),
        };
        let private = match set {
            Set::Place(Place::Local(l)) => Some(*l),
            _ => None,
        };
        self.across.push((private, d));
    }

    /// `x += v` for `x = x + v`, and for a map's `m[k] = (m[k] ?? 0) + v`,
    /// with its sign.
    fn in_one_go(&self, target: ExprId, value: ExprId) -> Option<(String, &'static str)> {
        let ExprKind::Binary(op, a, b) = &self.tree.expr(value).kind else {
            return None;
        };
        let entry = matches!(self.tree.expr(target).kind, ExprKind::Index(..));
        let place = self.tree.sexp_expr(target);
        let read = match &self.tree.expr(*a).kind {
            ExprKind::Binary(tree::BinOp::Coalesce, read, zero)
                if entry
                    && matches!(op, tree::BinOp::Add | tree::BinOp::Sub)
                    && matches!(self.tree.expr(*zero).kind, ExprKind::Number(n, _) if n == 0.0) =>
            {
                *read
            }
            _ => *a,
        };
        let sign = match op {
            tree::BinOp::Add => "+=",
            tree::BinOp::Sub => "-=",
            tree::BinOp::Mul => "*=",
            tree::BinOp::Div => "/=",
            tree::BinOp::FloorDiv => "//=",
            tree::BinOp::Mod => "%=",
            tree::BinOp::Pow => "^=",
            _ => return None,
        };
        (self.tree.sexp_expr(read) == place).then(|| {
            let new = format!("{} {sign} {}", self.text_of(target), self.text_of(*b));
            (new, sign)
        })
    }

    /// The help of a line that no `x += v` says: its wait on a line of its
    /// own, before it.
    fn waited_first(
        &self,
        d: Diagnostic,
        (target, written): (ExprId, ExprId),
        value: TExprId,
        wait: TExprId,
    ) -> Diagnostic {
        let what = self.text_of(target);
        let line = self.text_of(written);
        let first = self
            .written_at(self.p.expr(wait).span)
            .filter(|_| crate::changes::always_run(&self.p, value, wait))
            .map(|e| self.text_of(e))
            .filter(|wait| line.matches(wait.as_str()).count() == 1);
        let Some(first) = first else {
            return d.help(format!(
                "wait on a line of its own before this one, and read `{what}` after it"
            ));
        };
        let name = ["got", "came", "waited_for"]
            .into_iter()
            .find(|n| self.lookup(n).is_none())
            .unwrap_or("the_value");
        let bare = line.replacen(&first, name, 1);
        let then = bare.replacen(&format!("({name})"), name, 1);
        // `f(got)` keeps its brackets.
        let called = bare
            .find(&format!("({name})"))
            .is_some_and(|i| bare[..i].ends_with(|c: char| c.is_alphanumeric() || c == '_'));
        let then = if called { bare } else { then };
        d.help(format!(
            "wait on the line before: `let {name} = {first}`, then `{what} = {then}`"
        ))
    }

    /// A state machine's place set: `guard.watch = .Chase(thief)`. What the
    /// place is read through and the value are worked out first, as for any
    /// place set; then the change is checked, `Builtin::Go`, against the case
    /// the place holds and the one it is given; then set; then what was tied
    /// to the case it held ends, `Builtin::Went`.
    #[allow(clippy::too_many_arguments)]
    fn machine_assign(
        &mut self,
        place: Place,
        value: TExprId,
        ty: TypeId,
        eid: EnumId,
        text: &str,
        span: Span,
        out: &mut Block,
    ) {
        let held = |c: &mut Self, e: TExprId, out: &mut Block| -> TExprId {
            if matches!(
                c.p.expr(e).kind,
                TExprKind::Local(_) | TExprKind::Number(_) | TExprKind::Nil
            ) {
                return e;
            }
            let (ety, espan) = (c.p.expr(e).ty, c.p.expr(e).span);
            let l = c.p.locals.len() as LocalId;
            c.p.locals.push(Local {
                name: "rivet held".to_string(),
                ty: ety,
                mutable: false,
                span: espan,
                side: Side::Both,
                made: Made::Read,
            });
            out.stmts.push(TStmt::Let {
                local: l,
                value: e,
                span: espan,
            });
            c.p.add(TExprKind::Local(l), ety, espan)
        };
        let place = match place {
            Place::Field(o, f) => Place::Field(held(self, o, out), f),
            Place::ListIndex(o, k) => {
                let o = held(self, o, out);
                Place::ListIndex(o, held(self, k, out))
            }
            p => p,
        };
        let (value, new) = match self.p.expr(value).kind.clone() {
            TExprKind::NewCase(en, ci, vs) => {
                // A case made here is made where it is set; only what it
                // holds may do something before the check.
                let acts = vs.iter().any(|&v| crate::effects::acts(&self.p, v));
                let value = if acts {
                    let vs = vs.into_iter().map(|v| held(self, v, out)).collect();
                    let vspan = self.p.expr(value).span;
                    self.p.add(TExprKind::NewCase(en, ci, vs), ty, vspan)
                } else {
                    value
                };
                let new = TExprKind::Number(ci as f64 + 1.0);
                (value, Some(self.p.add(new, INT, span)))
            }
            _ => (held(self, value, out), None),
        };
        let read = match &place {
            Place::Local(l) => self.p.add(TExprKind::Local(*l), ty, span),
            Place::Field(o, f) => self.p.add(TExprKind::Field(*o, *f), ty, span),
            Place::ListIndex(o, k) => self.p.add(TExprKind::ListIndex(*o, *k), ty, span),
            Place::Index(..) => unreachable!(),
        };
        let old = self.case_number(read, eid, span);
        let new = new.unwrap_or_else(|| self.case_number(value, eid, span));
        let enum_no = self.p.add(TExprKind::Number(eid as f64), INT, span);
        let where_ = self
            .p
            .add(TExprKind::String(text.to_string()), STRING, span);
        let go = self.p.add(
            TExprKind::Builtin(Builtin::Go, vec![enum_no, old, new, where_]),
            UNIT,
            span,
        );
        out.stmts.push(TStmt::Expr { expr: go, span });
        let went = match &place {
            Place::Field(o, f) => Some(vec![
                enum_no,
                *o,
                self.p.add(TExprKind::String(f.to_string()), STRING, span),
            ]),
            Place::Local(l) if self.top_vars.contains(l) => Some(vec![
                enum_no,
                self.p.add(TExprKind::Nil, NIL, span),
                self.p.add(TExprKind::Number(*l as f64), INT, span),
            ]),
            _ => None,
        };
        out.stmts.push(TStmt::Assign { place, value, span });
        if let Some(args) = went {
            let w = self
                .p
                .add(TExprKind::Builtin(Builtin::Went, args), UNIT, span);
            out.stmts.push(TStmt::Expr { expr: w, span });
        }
    }

    /// The case a value of enum `eid` holds, counted from 1: a `match` with
    /// an arm for each case.
    fn case_number(&mut self, value: TExprId, eid: EnumId, span: Span) -> TExprId {
        let arms = self.p.enums[eid as usize]
            .cases
            .iter()
            .enumerate()
            .map(|(ci, c)| (ci as u32, c.fields.len()))
            .collect::<Vec<_>>();
        let arms = arms
            .into_iter()
            .map(|(ci, n)| Arm {
                pats: vec![Pattern::Case(ci, vec![None; n])],
                guard: None,
                body: Block {
                    stmts: Vec::new(),
                    tail: Some(self.p.add(TExprKind::Number(ci as f64 + 1.0), INT, span)),
                },
                within: None,
            })
            .collect();
        self.p.add(
            TExprKind::Match {
                scrutinee: value,
                arms,
            },
            INT,
            span,
        )
    }

    /// `after(5) { ... }`, `spawn { ... }`, `client { ... }`.
    fn passed(
        &mut self,
        callee: ExprId,
        until: Option<&tree::Until>,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let c = self.tree.expr(callee);
        if let ExprKind::Name(name) = &c.kind
            && name == "client"
            && self.lookup(name).is_none()
        {
            if !self.at_top() {
                self.error(c.span, "a `client` block goes at the top level of the file");
                return;
            }
            if params.is_some() {
                self.error(span, "a `client` block is given no values");
            }
            if let Some(u) = until {
                self.error(
                    u.word.span,
                    "a `client` block runs once on each client: it takes no `until`",
                );
            }
            let body = self.handler(&[], block, true);
            out.stmts.push(TStmt::Client { body, span });
            return;
        }
        if let ExprKind::Name(name) = &c.kind
            && name == "defer"
            && self.lookup(name).is_none()
        {
            self.defer(params, until, block, span, out);
            return;
        }
        if let ExprKind::Name(name) = &c.kind
            && name == "spawn"
            && self.lookup(name).is_none()
        {
            if params.is_some() {
                self.error(span, "`spawn` gives its block no values");
            }
            let until = until.map(|u| self.until(u));
            let body = self.handler(&[], block, false);
            out.stmts.push(TStmt::Spawn { until, body, span });
            return;
        }
        if let ExprKind::Call(f, args) = &c.kind
            && let ExprKind::Name(name) = &self.tree.expr(*f).kind
            && name == "after"
            && self.lookup(name).is_none()
        {
            if params.is_some() {
                self.error(span, "`after` gives its block no values");
            }
            if args.len() != 1 || args[0].name.is_some() {
                self.error(
                    c.span,
                    "`after` takes one value, the seconds to wait: `after(5)`",
                );
                return;
            }
            let delay = self.expr_to(args[0].value, NUMBER);
            let until = until.map(|u| self.until(u));
            let body = self.handler(&[], block, false);
            out.stmts.push(TStmt::After {
                delay,
                until,
                body,
                span,
            });
            return;
        }
        if let ExprKind::Call(f, args) = &c.kind
            && let ExprKind::Name(name) = &self.tree.expr(*f).kind
            && (name == "test" || name == "bench" || name == "story")
            && self.lookup(name).is_none()
        {
            let bench = name == "bench";
            if name == "story" {
                self.story(args, params, until, block, span, out);
            } else {
                self.test(args, params, until, block, bench, span, out);
            }
            return;
        }
        if let ExprKind::Name(name) = &c.kind
            && name == "measure"
            && self.lookup(name).is_none()
            && self.in_bench.is_some()
        {
            self.measure(params, until, block, span, out);
            return;
        }
        if let ExprKind::Name(name) = &c.kind
            && name == "measure"
            && self.lookup(name).is_none()
        {
            self.diags.push(
                Diagnostic::new(span, "a `measure` block goes in a `bench`")
                    .help("`bench(\"a step of 1,000 enemies\") { ... measure { step() } }`"),
            );
            return;
        }
        if self.makes_instance(callee) {
            if params.is_some() {
                self.error(
                    span,
                    "an Instance's block holds its children, and is given no values",
                );
            }
            let made = self.with_children(callee, block, None, false, span, out);
            if let (Some(u), Some(local)) = (until, made) {
                self.lasts(local, u, false, span, out);
            }
            return;
        }
        if let Some(d) = self.task_block(callee, block) {
            self.diags.push(d);
            return;
        }
        if let Some(e) = self.call_passing(callee, until, Some((params, block)), span) {
            out.stmts.push(TStmt::Expr { expr: e, span });
            return;
        }
        let at = self.tree.expr(callee).span;
        // `describe("sums") { ... }`: what is wrong is the name.
        let called = match &self.tree.expr(callee).kind {
            ExprKind::Call(f, _) => *f,
            _ => callee,
        };
        if let ExprKind::Name(n) = &self.tree.expr(called).kind
            && self.lookup(n).is_none()
            && !self.not_component(callee, at)
        {
            self.unknown_name(n, self.tree.expr(called).span);
        } else if !self.not_component(callee, at) {
            self.planned(span, "this call followed by a block");
        }
    }

    /// `every(5) until arena { ... }`, `wait_turn { ... }` or
    /// `animate(body) until log`: a call of a Rivet function given what its
    /// line says after it. `None` when the callee is no Rivet function.
    fn call_passing(
        &mut self,
        callee: ExprId,
        until: Option<&tree::Until>,
        block: Option<(Option<&[tree::Param]>, &tree::Block)>,
        span: Span,
    ) -> Option<TExprId> {
        let c = self.tree.expr(callee).clone();
        // `await twice() |n| { }`: the call, waited for.
        if let ExprKind::Prefix(PrefixOp::Await, inner) = c.kind {
            let e = self.call_passing(inner, until, block, span)?;
            let ty = self.p.expr(e).ty;
            return Some(self.p.add(TExprKind::Await(e), ty, c.span));
        }
        let (f, args): (ExprId, Vec<Arg>) = match &c.kind {
            ExprKind::Call(f, args) => (*f, args.clone()),
            ExprKind::Name(n) if matches!(self.lookup(n), Some(Binding::Fn(_))) => {
                (callee, Vec::new())
            }
            ExprKind::Field(..) => (callee, Vec::new()),
            _ => return None,
        };
        let word = match &self.tree.expr(f).kind {
            ExprKind::Name(n) => n.clone(),
            ExprKind::Field(_, m) => m.text.clone(),
            _ => return None,
        };
        let is_fn = match &self.tree.expr(f).kind {
            ExprKind::Name(n) => matches!(self.lookup(n), Some(Binding::Fn(_))),
            ExprKind::Field(..) => true,
            _ => false,
        };
        if !is_fn {
            return None;
        }
        // A block after a function that gives a value and takes none holds
        // the children of what it gives (`not_component`).
        if block.is_some()
            && let ExprKind::Name(n) = &self.tree.expr(f).kind
            && let Some(Binding::Fn(fid)) = self.lookup(n)
        {
            let func = &self.p.fns[fid as usize];
            let last = func.params.len().checked_sub(1 + usize::from(func.until));
            let takes = last.is_some_and(|i| {
                let l = func.params[i];
                matches!(self.p.types.get(self.p.locals[l as usize].ty), Ty::Block(_))
            });
            if !takes && func.ret != UNIT {
                return None;
            }
        }
        self.passing = Some(Passing {
            call: c.span,
            until: until.cloned(),
            block: block.map(|(ps, b)| (ps.map(<[tree::Param]>::to_vec), b.clone())),
            word,
            written: crate::syntax::print::print_expr(self.tree, callee),
        });
        let e = self.call(f, &args, None, c.span);
        if self.passing.take().is_some() {
            // The callee took neither: no Rivet function was called there.
            if let Some(u) = until {
                self.not_made(u);
            } else if let Some((_, b)) = block {
                self.diags.push(
                    Diagnostic::new(b.span, "this call takes no block after it")
                        .help("a function given lines after its call names them last: `fn every(seconds: number, turn: block)`"),
                );
            }
        }
        let _ = span;
        Some(e)
    }

    /// `defer { ... }`: lines that run when the block it is in ends, however
    /// it ends: at its last line, at a `return`, `break` or `continue` that
    /// leaves it, at a stop, or when `until` ends its thread.
    fn defer(
        &mut self,
        params: Option<&[tree::Param]>,
        until: Option<&tree::Until>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        if params.is_some() {
            self.error(span, "`defer` gives its block no values");
        }
        if let Some(u) = until {
            self.error(
                u.word.span,
                "a `defer` runs when the block it is in ends: it takes no `until`",
            );
        }
        if self.owner.is_some() {
            self.diags.push(
                Diagnostic::new(
                    span,
                    "a `defer` goes among lines that run, not an Instance's children",
                )
                .help("put it in the function or handler that makes the Instance"),
            );
            return;
        }
        let ctx = self.fns.last().unwrap();
        if ctx.once && self.scopes.len() == ctx.scopes_at {
            let place = if self.fns.len() == 1 {
                "the file's top level"
            } else {
                "a `client` block"
            };
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("a `defer` here runs as soon as {place} has run, while the game goes on"),
                )
                .help("put it in the block whose end it cleans up after: a function, a handler, a timer or a `spawn` block"),
            );
            return;
        }
        let (once, at) = (ctx.once, self.scopes.len() + 1);
        self.scopes.push(HashMap::default());
        self.fns.push(FnCtx {
            ret: None,
            loops: 0,
            once,
            defer: true,
            scopes_at: at,
            id: None,
        });
        let body = self.block_stmts(&block.stmts, Want::Nothing, block.span);
        self.fns.pop();
        self.scopes.pop();
        out.stmts.push(TStmt::Defer { body, span });
    }

    /// A `return`, `break`, `continue` or `try` in a `defer`'s block.
    fn leaves_defer(&mut self, span: Span, word: &str) {
        let help = if word == "`try`" {
            "`match` the Result here, or work it out before the `defer`"
        } else {
            "put the lines to skip inside an `if`"
        };
        self.diags.push(
            Diagnostic::new(
                span,
                format!("{word} can't leave a `defer`: it runs every line, so all of it cleans up"),
            )
            .help(help),
        );
    }

    /// `test("name") { ... }`: a function `rivet test` runs off Roblox, and
    /// the game never does. `bench("name") { ... }` is one too, which `rivet
    /// bench` times: its `measure` block, or with none its whole block, runs
    /// as often as the runner asks.
    #[allow(clippy::too_many_arguments)]
    fn test(
        &mut self,
        args: &[Arg],
        params: Option<&[tree::Param]>,
        until: Option<&tree::Until>,
        block: &tree::Block,
        bench: bool,
        span: Span,
        out: &mut Block,
    ) {
        let word = if bench { "bench" } else { "test" };
        if !self.at_top() || self.owner.is_some() {
            self.error(span, format!("a `{word}` goes at the top level of a file"));
            return;
        }
        if params.is_some() {
            self.error(span, format!("a `{word}` is given no values"));
        }
        if let Some(u) = until {
            let msg = if bench {
                "a `bench` runs until it is timed, off Roblox: it takes no `until`"
            } else {
                "a `test` runs once, off Roblox: it takes no `until`"
            };
            self.error(u.word.span, msg);
        }
        // `empty: true`: none of the game's own top lines have run.
        let mut args = args;
        let mut empty = false;
        if let [first, second] = args
            && let Some(n) = &second.name
            && n.text == "empty"
        {
            empty = matches!(self.tree.expr(second.value).kind, ExprKind::Bool(true));
            if !empty {
                self.diags.push(
                    Diagnostic::new(
                        n.span.to(self.tree.expr(second.value).span),
                        format!("a `{word}` begins with an empty game by `empty: true`, and in the game as it is without it"),
                    ),
                );
            }
            args = std::slice::from_ref(first);
        }
        let name = match args {
            [
                Arg {
                    name: None,
                    value,
                    spread: false,
                },
            ] => match &self.tree.expr(*value).kind {
                ExprKind::String(t) => Some(t.clone()),
                _ => None,
            },
            _ => None,
        };
        let Some(name) = name else {
            let help = if bench {
                "`bench(\"a step of 1,000 enemies\") { ... }`"
            } else {
                "`test(\"a kill gives one point\") { ... }`"
            };
            self.diags.push(
                Diagnostic::new(span, format!("a `{word}` takes its name, written out")).help(help),
            );
            return;
        };
        if name.trim().is_empty() {
            let what = if bench {
                "what it times"
            } else {
                "what it checks"
            };
            self.error(span, format!("a `{word}` needs a name that says {what}"));
            return;
        }
        if let Some(other) = self
            .p
            .fns
            .iter()
            .enumerate()
            .find(|(_, f)| f.test.as_deref() == Some(&name))
            .map(|(i, _)| i as FnId)
        {
            let kind = if self.p.benches.contains(&other) {
                "bench"
            } else {
                "test"
            };
            self.error(
                span,
                format!("the game already has a {kind} named \"{name}\""),
            );
            return;
        }
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: word.to_string(),
            generics: Vec::new(),
            params: Vec::new(),
            many: false,
            defaults: Vec::new(),
            ret: UNIT,
            until: false,
            body: Block::default(),
            span,
            side: Side::Server,
            remote: Remote::No,
            limit: None,
            caps: Vec::new(),
            product: None,
            latest: false,
            event: false,
            ruling: None,
            test: Some(name),
            helper: None,
            empty,
        });
        if bench {
            self.p.benches.push(fid);
            // The bench's own scope is the one `handler` opens.
            self.in_bench = Some((self.scopes.len() + 1, false));
        }
        self.in_test = true;
        let mut body = self.handler(&[], block, false);
        self.in_test = false;
        if let Some((_, measured)) = self.in_bench.take()
            && !measured
        {
            // With no `measure`, the whole block is what is timed.
            let cond = self.p.add(
                TExprKind::Builtin(Builtin::Measuring, Vec::new()),
                BOOL,
                span,
            );
            body = Block {
                stmts: vec![TStmt::While { cond, body, span }],
                tail: None,
            };
        }
        self.p.fns[fid as usize].body = body;
        out.stmts.push(TStmt::Fn { f: fid, span });
    }

    /// `story("name") { ... }`: a screen shown on its own, with values made
    /// up for it, which the game never runs. It runs on the client, and its
    /// last line gives what it shows: a ScreenGui, or a Frame or any other
    /// GUI object, which `rivet story` puts in one. Before that line it may
    /// set anything the screen reads, a `synced var` and `.mine` included.
    fn story(
        &mut self,
        args: &[Arg],
        params: Option<&[tree::Param]>,
        until: Option<&tree::Until>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        if !self.at_top() || self.owner.is_some() {
            self.error(span, "a `story` goes at the top level of a file");
            return;
        }
        if params.is_some() {
            self.error(span, "a `story` is given no values");
        }
        if let Some(u) = until {
            self.error(
                u.word.span,
                "a `story` shows its screen once: it takes no `until`",
            );
        }
        let name = match args {
            [
                Arg {
                    name: None,
                    value,
                    spread: false,
                },
            ] => match &self.tree.expr(*value).kind {
                ExprKind::String(t) => Some(t.clone()),
                _ => None,
            },
            _ => None,
        };
        let Some(name) = name else {
            self.diags.push(
                Diagnostic::new(span, "a `story` takes its name, written out")
                    .help("`story(\"the shop, with three items\") { ... }`"),
            );
            return;
        };
        if name.trim().is_empty() {
            self.error(span, "a `story` needs a name that says what it shows");
            return;
        }
        if self
            .p
            .stories
            .iter()
            .any(|&f| self.p.fns[f as usize].test.as_deref() == Some(&name))
        {
            self.error(
                span,
                format!("the game already has a story named \"{name}\""),
            );
            return;
        }
        let api = crate::roblox::api();
        let gui = self
            .p
            .types
            .add(Ty::Class(api.class_index["GuiBase2d"] as u32));
        let fid = self.p.fns.len() as FnId;
        self.p.fns.push(Function {
            name: "story".to_string(),
            generics: Vec::new(),
            params: Vec::new(),
            many: false,
            defaults: Vec::new(),
            ret: gui,
            until: false,
            body: Block::default(),
            span,
            side: Side::Client,
            remote: Remote::No,
            limit: None,
            caps: Vec::new(),
            product: None,
            latest: false,
            test: Some(name),
            helper: None,
            empty: false,
            event: false,
            ruling: None,
        });
        self.p.stories.push(fid);
        self.fn_body(fid, block);
        out.stmts.push(TStmt::Fn { f: fid, span });
    }

    /// `measure { ... }` in a `bench`: the lines timed, run as often as the
    /// runner asks; the bench's lines before it run once, to set up, and
    /// those after once, when the timing is done.
    fn measure(
        &mut self,
        params: Option<&[tree::Param]>,
        until: Option<&tree::Until>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let (depth, measured) = self.in_bench.unwrap();
        if params.is_some() {
            self.error(span, "`measure` gives its block no values");
        }
        if let Some(u) = until {
            self.error(
                u.word.span,
                "a `measure` block runs as often as the bench asks: it takes no `until`",
            );
        }
        if self.scopes.len() != depth || self.owner.is_some() {
            self.diags.push(
                Diagnostic::new(span, "a `measure` block goes among the bench's own lines")
                    .help("put the `if` or loop inside the `measure` block"),
            );
            return;
        }
        if measured {
            self.diags.push(
                Diagnostic::new(span, "a bench has one `measure` block")
                    .help("put both in one `measure`, or write a second `bench`"),
            );
            return;
        }
        self.in_bench = Some((depth, true));
        let body = self.block(block, Want::Nothing);
        let cond = self.p.add(
            TExprKind::Builtin(Builtin::Measuring, Vec::new()),
            BOOL,
            span,
        );
        out.stmts.push(TStmt::While { cond, body, span });
    }

    // ---- Screens: Instances with their children ----

    /// The Roblox class `callee` makes, if it is `Frame(...)`.
    fn instance_class(&self, callee: ExprId) -> Option<usize> {
        let ExprKind::Call(f, _) = &self.tree.expr(callee).kind else {
            return None;
        };
        let ExprKind::Name(name) = &self.tree.expr(*f).kind else {
            return None;
        };
        if self.lookup(name).is_some()
            || Builtin::ALL.into_iter().any(|b| b.name() == name)
            || name == "assert"
            || api().datatype_index.contains_key(name.as_str())
        {
            return None;
        }
        api().class(name)
    }

    /// Whether a call makes an Instance that a block after it can hold
    /// children of: `Frame(...)`, or a call of a Rivet function that gives
    /// one back, `scroll_area(...)`.
    fn makes_instance(&self, callee: ExprId) -> bool {
        if self.instance_class(callee).is_some() {
            return true;
        }
        let ExprKind::Call(f, _) = &self.tree.expr(callee).kind else {
            return false;
        };
        let ExprKind::Name(name) = &self.tree.expr(*f).kind else {
            return false;
        };
        match self.lookup(name) {
            Some(Binding::Fn(fid)) => {
                let func = &self.p.fns[fid as usize];
                func.generics.is_empty() && matches!(self.p.types.get(func.ret), Ty::Class(_))
            }
            _ => false,
        }
    }

    /// A block after a call of a Rivet function that gives no Instance, or
    /// one that may be nil: says so, and whether it did.
    fn not_component(&mut self, callee: ExprId, at: Span) -> bool {
        let ExprKind::Call(f, _) = &self.tree.expr(callee).kind else {
            return false;
        };
        let ExprKind::Name(name) = &self.tree.expr(*f).kind else {
            return false;
        };
        let Some(Binding::Fn(fid)) = self.lookup(name) else {
            return false;
        };
        let ret = self.p.fns[fid as usize].ret;
        if ret == UNIT {
            return false;
        }
        let name = name.clone();
        let inner = self.p.types.strip_optional(ret);
        let d = if ret != inner && matches!(self.p.types.get(inner), Ty::Class(_)) {
            Diagnostic::new(
                at,
                format!("`{name}` may give nil ({}), so a block after it has nothing to hold its children", self.name_of(ret)),
            )
            .help(format!("give back the Instance itself: `-> {}`", self.name_of(inner)))
        } else {
            Diagnostic::new(
                at,
                format!(
                    "a block after a call holds the children of the Instance it gives, and `{name}` gives {}",
                    self.name_of(ret)
                ),
            )
        };
        self.diags.push(d);
        true
    }

    /// Whether a value is an Instance made where it is written: `Frame(...)`,
    /// or a call of a Rivet function, or of a function value, that gives
    /// one back.
    fn made_here(&self, v: TExprId) -> bool {
        let x = self.p.expr(v);
        match &x.kind {
            TExprKind::NewInstance(..) => true,
            TExprKind::Call(..) => matches!(self.p.types.get(x.ty), Ty::Class(_)),
            _ => false,
        }
    }

    /// Puts the Instance `made`, held by `held`, in `owner`: as its last
    /// property when it is made here, else by setting its `Parent` after.
    fn set_parent(
        &mut self,
        held: TExprId,
        made: TExprId,
        owner: LocalId,
        span: Span,
        out: &mut Block,
    ) {
        let oty = self.p.locals[owner as usize].ty;
        let o = self.p.add(TExprKind::Local(owner), oty, span);
        if let TExprKind::NewInstance(_, props) = &self.p.expr(made).kind {
            if let Some((_, v)) = props.iter().find(|(n, _)| n == "Parent") {
                let at = self.p.expr(*v).span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "this goes in the Instance whose block it is in, so it takes no `Parent`",
                    )
                    .help("leave out `Parent`, or make it outside the block"),
                );
                return;
            }
            if let TExprKind::NewInstance(_, props) = &mut self.p.exprs[made as usize].kind {
                props.push(("Parent".into(), o));
            }
            return;
        }
        out.stmts.push(TStmt::Assign {
            place: Place::Field(held, "Parent".into()),
            value: o,
            span,
        });
    }

    /// A line among an Instance's children: an Instance made on it goes in
    /// the owner; an `if` or `match` is remade when what it reads changes.
    fn child_line(&mut self, e: ExprId, span: Span, out: &mut Block) {
        let owner = self.owner.unwrap();
        match &self.tree.expr(e).kind {
            ExprKind::If { cond, then, els } => {
                let s = self.tree.expr(e).span;
                self.remake(owner, span, out, |c, b| {
                    let expr = c.if_(cond, then, els.as_ref(), None, false, s);
                    b.stmts.push(TStmt::Expr { expr, span });
                });
            }
            ExprKind::Match { scrutinee, arms } => {
                let s = self.tree.expr(e).span;
                let scrutinee = *scrutinee;
                self.remake(owner, span, out, |c, b| {
                    let expr = c.match_(scrutinee, arms, None, false, s);
                    b.stmts.push(TStmt::Expr { expr, span });
                });
            }
            _ => {
                let expr = self.expr(e, None);
                if self.made_here(expr) {
                    out.stmts.push(TStmt::Expr { expr, span });
                    // `set_parent` adds the property in place, or a line after.
                    let mut after = Block::default();
                    self.set_parent(expr, expr, owner, span, &mut after);
                    if let Some(TStmt::Assign { value, .. }) = after.stmts.pop() {
                        out.stmts.pop();
                        out.stmts.push(TStmt::Assign {
                            place: Place::Field(expr, "Parent".into()),
                            value,
                            span,
                        });
                    }
                    return;
                }
                self.unused(expr);
                out.stmts.push(TStmt::Expr { expr, span });
            }
        }
    }

    /// Lines among an Instance's children that `crate::follow` may make
    /// again: `fill` writes them into a block of their own.
    fn remake(
        &mut self,
        owner: LocalId,
        span: Span,
        out: &mut Block,
        fill: impl FnOnce(&mut Self, &mut Block),
    ) {
        let mut body = Block::default();
        self.scopes.push(HashMap::default());
        fill(self, &mut body);
        self.scopes.pop();
        self.remade(owner, span, out, body);
    }

    /// `body`, checked, as lines among `owner`'s children that
    /// `crate::follow` may make again.
    fn remade(&mut self, owner: LocalId, span: Span, out: &mut Block, body: Block) {
        let fty = self.p.types.add(Ty::Fn(Vec::new(), UNIT));
        let body = self.p.add(
            TExprKind::Closure {
                params: Vec::new(),
                body,
            },
            fty,
            span,
        );
        let oty = self.p.locals[owner as usize].ty;
        let owner = self.p.add(TExprKind::Local(owner), oty, span);
        let expr = self.p.add(
            TExprKind::Remake {
                owner,
                shows: Vec::new(),
                body,
                part: None,
                keyed: false,
                itself: false,
                anew: false,
                fields: Vec::new(),
                order: None,
            },
            UNIT,
            span,
        );
        out.stmts.push(TStmt::Expr { expr, span });
    }

    /// `Frame(...) { ... }`: the Instance, then its children, each put in it,
    /// then its own `Parent`, so the whole tree goes into the game at once.
    /// The local that holds it: `name`'s, or one of its own.
    fn with_children(
        &mut self,
        callee: ExprId,
        block: &tree::Block,
        name: Option<(&str, Span)>,
        client: bool,
        span: Span,
        out: &mut Block,
    ) -> Option<LocalId> {
        let v = self.expr(callee, None);
        let ty = self.p.expr(v).ty;
        let mut parent = None;
        if let TExprKind::NewInstance(_, props) = &mut self.p.exprs[v as usize].kind
            && let Some(i) = props.iter().position(|(n, _)| n == "Parent")
        {
            parent = Some(props.remove(i).1);
        }
        let top = self.at_top();
        if let Some(owner) = self.owner {
            if let Some(pv) = parent {
                let at = self.p.expr(pv).span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "this goes in the Instance whose block it is in, so it takes no `Parent`",
                    )
                    .help("leave out `Parent`, or make it outside the block"),
                );
            }
            let oty = self.p.locals[owner as usize].ty;
            parent = Some(self.p.add(TExprKind::Local(owner), oty, span));
        }
        let local = match name {
            Some((n, s)) => {
                let l = self.new_local(n, ty, false, s);
                if top {
                    self.p.locals[l as usize].side =
                        if client { Side::Client } else { Side::Server };
                }
                l
            }
            None => {
                let api = api();
                let class = match self.p.types.get(ty) {
                    Ty::Class(c) => api.classes[*c as usize].name.to_lowercase(),
                    _ => "instance".into(),
                };
                let id = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: class,
                    ty,
                    mutable: false,
                    span,
                    side: if top { Side::Server } else { Side::Both },
                    made: Made::Read,
                });
                id
            }
        };
        out.stmts.push(TStmt::Let {
            local,
            value: v,
            span,
        });
        if ty == ERROR {
            return None;
        }
        // The children and the `Parent` run on the side the Instance is made:
        // a top-level `client let`'s on each client.
        let mut rest = Block::default();
        let saved = self.owner.replace(local);
        self.scopes.push(HashMap::default());
        let body = self.block_stmts(&block.stmts, Want::Nothing, block.span);
        let named = self.scopes.pop().unwrap_or_default();
        self.owner = saved;
        let flat = !named.is_empty();
        if flat {
            // A block that names what it makes is never made again: its lines
            // run here, once, and each name it made is seen after it, as a
            // `let` written here is (`model.PrimaryPart = root` inside, then
            // `root` kept after).
            self.p.named_blocks.push(block.span);
            rest.stmts.extend(body.stmts);
            for (n, l) in named {
                if top {
                    self.p.locals[l as usize].side =
                        if client { Side::Client } else { Side::Server };
                }
                self.scopes.last_mut().unwrap().insert(n, l);
            }
        } else {
            self.remade(local, block.span, &mut rest, body);
        }
        if let Some(pv) = parent {
            let lv = self.p.add(TExprKind::Local(local), ty, span);
            rest.stmts.push(TStmt::Assign {
                place: Place::Field(lv, "Parent".into()),
                value: pv,
                span,
            });
        }
        if top && client && flat {
            // Its names are the client's top-level names; the lines between
            // them run on each client, in order.
            let mut lines = Block::default();
            for s in rest.stmts {
                if let TStmt::Let { local, .. } = &s {
                    self.p.locals[*local as usize].side = Side::Client;
                    if !lines.stmts.is_empty() {
                        let body = std::mem::take(&mut lines);
                        out.stmts.push(TStmt::Client { body, span });
                    }
                    out.stmts.push(s);
                } else {
                    lines.stmts.push(s);
                }
            }
            if !lines.stmts.is_empty() {
                out.stmts.push(TStmt::Client { body: lines, span });
            }
        } else if top && client {
            out.stmts.push(TStmt::Client { body: rest, span });
        } else {
            out.stmts.extend(rest.stmts);
        }
        Some(local)
    }

    /// `let glow = Highlight(...) until round`: the Instance `local` holds
    /// is tied to the owner, which destroys it when it ends: in a table whose
    /// `Disconnect` destroys it (`rivet_made` in luau.rs), held by a `Lifetime`
    /// through `rivet_tie` and by an Instance through `rivet_until`, as a
    /// handler is. One tied to what has ended already is destroyed at once.
    fn lasts(
        &mut self,
        local: LocalId,
        u: &tree::Until,
        client: bool,
        span: Span,
        out: &mut Block,
    ) {
        let owner = self.until(u);
        let ty = self.p.locals[local as usize].ty;
        if ty == ERROR || self.p.expr(owner).ty == ERROR {
            return;
        }
        let tie = if self.p.expr(owner).ty == LIFETIME {
            "rivet_tie"
        } else {
            "rivet_until"
        };
        let item = self.p.add(TExprKind::Local(local), ty, span);
        let inner = self.p.types.strip_optional(ty);
        let expr = if inner == ty {
            let made = self.p.add(
                TExprKind::Static("rivet_made".into(), vec![item]),
                ANY,
                span,
            );
            self.p
                .add(TExprKind::Static(tie.into(), vec![made, owner]), UNIT, span)
        } else {
            // A copy, `part.Clone()`, which may be nil: tied when it is there.
            let there = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: self.p.locals[local as usize].name.clone(),
                ty: inner,
                mutable: false,
                span,
                side: Side::Both,
                made: Made::Read,
            });
            let read = self.p.add(TExprKind::Local(there), inner, span);
            let made = self.p.add(
                TExprKind::Static("rivet_made".into(), vec![read]),
                ANY,
                span,
            );
            let then = self
                .p
                .add(TExprKind::Static(tie.into(), vec![made, owner]), UNIT, span);
            self.opt_wrap(item, there, then, span)
        };
        if client && self.at_top() {
            let body = Block {
                stmts: vec![TStmt::Expr { expr, span }],
                tail: None,
            };
            out.stmts.push(TStmt::Client { body, span });
        } else {
            out.stmts.push(TStmt::Expr { expr, span });
        }
    }

    /// `Highlight(Parent: body) until round` on a line of its own: the
    /// Instance, held by a local of its own, then tied.
    fn made_until(&mut self, call: ExprId, u: &tree::Until, span: Span, out: &mut Block) {
        let v = self.expr(call, None);
        if !self.made_here(v) && !self.cloned(v) {
            self.not_made(u);
            out.stmts.push(TStmt::Expr { expr: v, span });
            return;
        }
        let ty = self.p.expr(v).ty;
        let name = match self.p.types.get(self.p.types.strip_optional(ty)) {
            Ty::Class(c) => api().classes[*c as usize].name.to_lowercase(),
            _ => "instance".into(),
        };
        let local = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name,
            ty,
            mutable: false,
            span,
            side: if self.at_top() {
                Side::Server
            } else {
                Side::Both
            },
            made: Made::Read,
        });
        out.stmts.push(TStmt::Let {
            local,
            value: v,
            span,
        });
        if let Some(owner) = self.owner {
            let l = self.p.add(TExprKind::Local(local), ty, span);
            self.set_parent(l, v, owner, span, out);
        }
        self.lasts(local, u, false, span, out);
    }

    /// `part.Clone()`, written: a copy of an Instance, made there.
    fn clones(&self, value: ExprId) -> bool {
        matches!(&self.tree.expr(value).kind, ExprKind::Call(f, args)
            if args.is_empty()
                && matches!(&self.tree.expr(*f).kind, ExprKind::Field(_, m) if m.text == "Clone"))
    }

    /// A copy of an Instance, `part.Clone()`, as checked: its class,
    /// optional.
    fn cloned(&self, v: TExprId) -> bool {
        let x = self.p.expr(v);
        matches!(&x.kind, TExprKind::Method(_, m, _) if m == "Clone")
            && matches!(
                self.p.types.get(self.p.types.strip_optional(x.ty)),
                Ty::Class(_) | Ty::Kids(_)
            )
    }

    /// `until` after a value that is no Instance made there.
    /// `on pad.entered until arena |player, stay| { ... }`: a method an
    /// `impl` adds to a Roblox class, given the block, as
    /// `pad.entered() until arena |player, stay| { ... }` is. `None` when the
    /// member is no such method, which `on` then reads as an event.
    fn on_method(
        &mut self,
        signal: ExprId,
        until: Option<&tree::Until>,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
    ) -> Option<TExprId> {
        let ExprKind::Field(obj, name) = &self.tree.expr(signal).kind else {
            return None;
        };
        let named = self
            .p
            .class_methods
            .values()
            .any(|ms| ms.iter().any(|(n, _)| *n == name.text));
        if !named {
            return None;
        }
        // The value is read once: if the member is no method of its class,
        // what it said is taken back, and `on` reads it again.
        let (diags, uses) = (self.diags.len(), self.names.uses.len());
        let o = self.expr(*obj, None);
        let oty = self.p.expr(o).ty;
        let class = match self.p.types.get(oty) {
            Ty::Class(c) => Some(*c),
            Ty::Tag(s) => self.p.structs[*s as usize].tag,
            Ty::Kids(s) => self.p.structs[*s as usize].children,
            _ => None,
        };
        let Some(fid) = class.and_then(|c| self.class_method(c, &name.text)) else {
            self.diags.truncate(diags);
            self.names.uses.truncate(uses);
            return None;
        };
        self.names.uses.push((name.span, Sym::Fn(fid)));
        let at = self.tree.expr(signal).span;
        self.passing = Some(Passing {
            call: at,
            until: until.cloned(),
            block: Some((params.map(<[tree::Param]>::to_vec), block.clone())),
            word: name.text.clone(),
            written: format!("on {}", crate::syntax::print::print_expr(self.tree, signal)),
        });
        let e = self.fn_call(fid, Some(o), name.span, &[], None, at);
        self.passing = None;
        Some(e)
    }

    /// Whether a call is of a Rivet function that lasts `until` its caller
    /// says: `patrol(stops) until arena`, whatever it gives.
    fn lasts_call(&self, call: ExprId) -> bool {
        let ExprKind::Call(f, _) = &self.tree.expr(call).kind else {
            return false;
        };
        let ExprKind::Name(n) = &self.tree.expr(*f).kind else {
            return false;
        };
        matches!(self.lookup(n), Some(Binding::Fn(fid)) if self.p.fns[fid as usize].until)
    }

    fn not_made(&mut self, u: &tree::Until) {
        self.diags.push(
            Diagnostic::new(
                u.word.span,
                "`until` after a value goes with an Instance made there, which it destroys when the owner ends, a call of a function that lasts `until` one, or an asset struct's `animate`",
            )
            .help("`let glow = Highlight(Parent: body) until round`; a handler, timer or `spawn` block takes `until` before its block: `after(5) until arena { ... }`"),
        );
    }

    /// `until owner`: an Instance, whose destruction ends the handler, timer
    /// or thread.
    fn until(&mut self, u: &tree::Until) -> TExprId {
        self.until_owner(u.owner)
    }

    /// What something lasts until: an Instance or a `Lifetime`.
    fn until_owner(&mut self, owner: ExprId) -> TExprId {
        let o = self.expr(owner, None);
        let ty = self.p.expr(o).ty;
        if let Ty::OwnEnum(eid, _) = *self.p.types.get(ty)
            && self.p.enums[eid as usize].machine
        {
            return self.state_life(o, eid);
        }
        if !matches!(
            self.p.types.get(ty),
            Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) | Ty::Lifetime | Ty::Error
        ) {
            let msg = format!(
                "`until` needs an Instance, which ends it when destroyed, or a `Lifetime`, and this is {}",
                self.name_of(ty)
            );
            let at = self.p.expr(o).span;
            let d = Diagnostic::new(at, msg);
            let d = if matches!(self.p.types.get(ty), Ty::Optional(_)) {
                d.help(format!(
                    "it may be nil: name it first, as in `{}`",
                    self.sure_line("arena", "x")
                ))
            } else {
                self.until_event(d, owner, ty)
            };
            self.diags.push(d);
        }
        o
    }

    /// `until guard.watch`: the `Lifetime` of the case a state machine's
    /// place holds now. The place is a struct's field, or a `var` at the top
    /// level of a file.
    fn state_life(&mut self, o: TExprId, eid: EnumId) -> TExprId {
        let span = self.p.expr(o).span;
        let args = match self.p.expr(o).kind.clone() {
            TExprKind::Field(holder, f)
                if matches!(self.p.types.get(self.p.expr(holder).ty),
                    Ty::Struct(sid, _) if !self.p.structs[*sid as usize].value) =>
            {
                Some(vec![
                    holder,
                    self.p.add(TExprKind::String(f.into()), STRING, span),
                ])
            }
            TExprKind::Local(l) if self.top_vars.contains(&l) => Some(vec![
                self.p.add(TExprKind::Nil, NIL, span),
                self.p.add(TExprKind::Number(l as f64), INT, span),
            ]),
            _ => None,
        };
        let Some(args) = args else {
            let name = self.p.enums[eid as usize].name.clone();
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`until` ends with the case a struct's field or a top-level `var` holds, and this {name} is neither"),
                )
                .help("keep the state in a field, `guard.watch`, or a `var` at the top of the file"),
            );
            return o;
        };
        self.p.lived.insert(eid);
        self.p
            .add(TExprKind::Builtin(Builtin::StateLife, args), LIFETIME, span)
    }

    /// The body of a handler, which runs later: its own function, where
    /// `return` leaves the handler.
    fn handler(&mut self, params: &[(LocalId, String)], block: &tree::Block, once: bool) -> Block {
        self.scopes.push(HashMap::default());
        for (l, name) in params {
            if name != "_" {
                self.scopes.last_mut().unwrap().insert(name.clone(), *l);
            }
        }
        self.fns.push(FnCtx {
            ret: Some(UNIT),
            loops: 0,
            once,
            defer: false,
            scopes_at: self.scopes.len(),
            id: None,
        });
        let owner = self.owner.take();
        let b = self.block_stmts(&block.stmts, Want::Nothing, block.span);
        self.owner = owner;
        self.fns.pop();
        self.scopes.pop();
        b
    }

    /// `on signal |a, b| { ... }`.
    fn on(
        &mut self,
        signal: ExprId,
        until: Option<&tree::Until>,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        if let Some(e) = self.on_method(signal, until, params, block) {
            out.stmts.push(TStmt::Expr { expr: e, span });
            return;
        }
        if let Some(d) = self.bare_event(signal) {
            self.diags.push(d);
            return;
        }
        let s = self.expr(signal, None);
        let sty = self.p.expr(s).ty;
        let (mut given, many) = match self.p.types.get(sty).clone() {
            Ty::Signal(ps, many) => (ps, many),
            Ty::Error => return,
            _ => {
                let msg = format!(
                    "`on` needs an event, such as `part.Touched`, and this is {}",
                    self.name_of(sty)
                );
                let at = self.p.expr(s).span;
                self.error(at, msg);
                return;
            }
        };
        let params = params.unwrap_or(&[]);
        // An event that gives any count of values, as a BindableEvent's
        // does, gives each name after its own an `any`.
        while many && given.len() < params.len() {
            given.push(ANY);
        }
        if params.len() > given.len() {
            let at = params[given.len()].name.span;
            let msg = format!(
                "this event gives {} value{}",
                given.len(),
                if given.len() == 1 { "" } else { "s" }
            );
            self.error(at, msg);
        }
        let mut locals = Vec::new();
        for (p, &ty) in params.iter().zip(&given) {
            if let Some(t) = p.ty {
                let written = self.ty(t);
                if !self.p.types.fits(ty, written) {
                    let msg = format!(
                        "this event gives {}, not {}",
                        self.name_of(ty),
                        self.name_of(written)
                    );
                    self.error(p.name.span, msg);
                }
            }
            let id = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
                side: Side::Both,
                made: Made::No,
            });
            locals.push((id, p.name.text.clone()));
        }
        let lasting = match &self.p.expr(s).kind {
            TExprKind::Field(o, _) => matches!(
                self.p.expr(*o).kind,
                TExprKind::Service(_) | TExprKind::Global(_)
            ),
            TExprKind::SavedLoaded(_)
            | TExprKind::SavedNotLoaded(_)
            | TExprKind::PlayerAdded(_)
            | TExprKind::PlayerLife(_)
            | TExprKind::TagSignal(..) => true,
            TExprKind::Fn(f) => self.p.fns[*f as usize].event,
            TExprKind::Static(path, _) => {
                path == "rivet_game_entered" || path == "rivet_live.spawned"
            }
            _ => false,
        };
        if lasting && until.is_none() && !self.fns.last().unwrap().once {
            let example = match self.p.expr(s).kind {
                TExprKind::Fn(f) => {
                    format!("on {} until arena |...| {{ }}", self.p.fns[f as usize].name)
                }
                _ => "on RunService.Heartbeat until arena |dt| { }".to_string(),
            };
            let d = Diagnostic::new(
                self.p.expr(s).span,
                "this event never ends, and these lines can run more than once: each run adds a handler, and none is ever removed",
            )
            .help(format!("say when it ends, as in `{example}`, or move it to the top level"));
            self.diags.push(d);
        }
        let until = until.map(|u| self.until(u));
        let body = self.handler(&locals, block, false);
        out.stmts.push(TStmt::On {
            signal: s,
            until,
            params: locals.into_iter().map(|(l, _)| l).collect(),
            body,
            span,
        });
    }

    /// `for (name, age) in ages`: each key and its value, in no set order,
    /// over the map as it was when the loop began.
    #[allow(clippy::too_many_arguments)]
    fn for_map(
        &mut self,
        pat: tree::PatId,
        map: TExprId,
        k: TypeId,
        v: TypeId,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let p = self.tree.pat(pat);
        let names = match &p.kind {
            PatKind::Tuple(ps) if ps.len() == 2 => {
                let mut names = Vec::new();
                for &q in ps {
                    let q = self.tree.pat(q);
                    match &q.kind {
                        PatKind::Name(n) => names.push((n.clone(), q.span)),
                        _ => {
                            self.planned(q.span, "this pattern after `for`");
                            return;
                        }
                    }
                }
                names
            }
            _ => {
                self.diags.push(
                    Diagnostic::new(p.span, "`for` over a map names each key and its value")
                        .help("`for (name, age) in ages`, or `(_, age)` for the values alone"),
                );
                return;
            }
        };
        self.scopes.push(HashMap::default());
        let (kn, ks) = &names[0];
        let key = (kn != "_").then(|| self.new_local(kn, k, false, *ks));
        let (vn, vs) = &names[1];
        let var = (vn != "_").then(|| self.new_local(vn, v, false, *vs));
        self.fns.last_mut().unwrap().loops += 1;
        let body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
        self.fns.last_mut().unwrap().loops -= 1;
        self.scopes.pop();
        out.stmts.push(TStmt::Each {
            key,
            var,
            list: map,
            body,
            span,
        });
    }

    /// `for x in set`: each value once, in no set order.
    fn for_set(
        &mut self,
        pat: tree::PatId,
        set: TExprId,
        t: TypeId,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let p = self.tree.pat(pat);
        let PatKind::Name(name) = &p.kind else {
            self.diags.push(
                Diagnostic::new(p.span, "`for` over a set names each value")
                    .help("`for part in parts`"),
            );
            return;
        };
        let name = name.clone();
        self.scopes.push(HashMap::default());
        let key = (name != "_").then(|| self.new_local(&name, t, false, p.span));
        self.fns.last_mut().unwrap().loops += 1;
        let body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
        self.fns.last_mut().unwrap().loops -= 1;
        self.scopes.pop();
        out.stmts.push(TStmt::Each {
            key,
            var: None,
            list: set,
            body,
            span,
        });
    }

    /// `for (e, p) in query`: a struct with `fn next(self) -> T?` gives
    /// each value until `next` gives nil, as `while let (e, p) =
    /// query.next() { ... }` does on what the expression gave when the loop
    /// began.
    /// A struct's `fn next(self) -> T?`, which `for` calls for each value.
    fn walk_next(&self, sid: StructId) -> Option<FnId> {
        self.p.structs[sid as usize]
            .methods
            .iter()
            .find(|(n, _)| n == "next")
            .map(|&(_, f)| f)
            .filter(|&f| {
                let func = &self.p.fns[f as usize];
                func.params.len() == 1
                    && self.p.locals[func.params[0] as usize].name == "self"
                    && self.p.types.is_optional(func.ret)
            })
    }

    /// Where a struct's name is declared.
    fn declared(&self, sid: StructId) -> Option<Span> {
        self.names
            .defs
            .iter()
            .find(|(_, s)| matches!(s, Sym::Struct(x) if *x == sid))
            .map(|(span, _)| *span)
    }

    fn for_next(
        &mut self,
        pat: tree::PatId,
        held: TExprId,
        sid: StructId,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let hty = self.p.expr(held).ty;
        let name = self.p.structs[sid as usize].name.clone();
        let next = self.walk_next(sid);
        if !self.iterators.contains(&sid) {
            let at = self.p.expr(held).span;
            let help = match next {
                Some(f) => format!(
                    "`struct {name}: Iterator`, and `for` walks it through its `fn next(self) -> {}`",
                    self.p.types.name(self.p.fns[f as usize].ret)
                ),
                None => format!(
                    "`struct {name}: Iterator`, with `fn next(self) -> T?` giving each value, then nil when there are no more"
                ),
            };
            let mut d = Diagnostic::new(
                at,
                format!("`for` walks a struct that is an `Iterator`, and `{name}` isn't one"),
            );
            // A struct with a `next` was walked without saying so.
            if next.is_some()
                && let Some(decl) = self.declared(sid)
            {
                d = d.old_form(Fix::Is {
                    title: format!("Say `struct {name}: Iterator`"),
                    name: decl,
                    what: "Iterator".to_string(),
                });
            }
            self.diags.push(d.help(help));
            return;
        }
        // A struct that says it is an `Iterator` has its `next`, or an
        // error at its own line already.
        let Some(next) = next else {
            return;
        };
        // The walk reads its own name for the struct, unless it is a `let`.
        let it = match self.p.expr(held).kind {
            TExprKind::Local(l) if !self.p.locals[l as usize].mutable => l,
            _ => {
                let it = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: "walk".to_string(),
                    ty: hty,
                    mutable: false,
                    span: self.p.expr(held).span,
                    side: Side::Both,
                    made: Made::Read,
                });
                out.stmts.push(TStmt::Let {
                    local: it,
                    value: held,
                    span,
                });
                it
            }
        };
        let hspan = self.p.expr(held).span;
        let recv = self.p.add(TExprKind::Local(it), hty, hspan);
        let call = self.fn_call(next, Some(recv), hspan, &[], None, hspan);
        if self.is_case_pat(pat, self.p.expr(call).ty) {
            self.planned(self.tree.pat(pat).span, "a case after `for`");
            return;
        }
        self.while_let(pat, (call, None), body, span, out);
    }

    /// `while let x = v { ... }`, `loop { if let x = v { ... } else { break } }`.
    fn while_let(
        &mut self,
        pat: tree::PatId,
        value: (TExprId, Option<ExprId>),
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        self.fns.last_mut().unwrap().loops += 1;
        let test = self.if_let(pat, value, Vec::new(), body, None, None, false, span);
        self.fns.last_mut().unwrap().loops -= 1;
        let line = |expr| Block {
            stmts: vec![TStmt::Expr { expr, span }],
            tail: None,
        };
        let stop = line(self.p.add(TExprKind::Break(None), NEVER, span));
        match &mut self.p.exprs[test as usize].kind {
            TExprKind::If { els, .. } => *els = Some(stop),
            TExprKind::Match { arms, .. } => arms[1].body = stop,
            _ => {}
        }
        let always = self.p.add(TExprKind::Bool(true), BOOL, span);
        out.stmts.push(TStmt::While {
            cond: always,
            body: line(test),
            span,
        });
    }

    /// `for (i, item) in list.enumerate()`: each item of the list with its
    /// place, counted from 1, walked as `for item in list` walks it.
    #[allow(clippy::too_many_arguments)]
    fn for_enumerate(
        &mut self,
        pat: tree::PatId,
        obj: ExprId,
        m: &tree::Name,
        given: usize,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        let list = self.expr(obj, None);
        let lty = self.p.expr(list).ty;
        self.member(m.span, Recv::Ty(lty));
        let item = match self.p.types.get(lty).clone() {
            Ty::List(t) => t,
            Ty::Error => ERROR,
            Ty::Map(..) => {
                self.diags.push(
                    Diagnostic::new(
                        m.span,
                        "a map has no places: `enumerate()` walks a list, each item with its place",
                    )
                    .help("`for (name, age) in ages` walks each key and its value"),
                );
                return;
            }
            _ => {
                let msg = format!(
                    "`enumerate()` walks a list, each item with its place, and this is {}",
                    self.name_of(lty)
                );
                self.error(m.span, msg);
                return;
            }
        };
        if given != 0 {
            self.error(
                m.span,
                "`enumerate` takes no values: `for (i, item) in list.enumerate()`",
            );
            return;
        }
        let p = self.tree.pat(pat);
        let parts = match &p.kind {
            PatKind::Tuple(ps) if ps.len() == 2 => (ps[0], ps[1]),
            _ => {
                self.diags.push(
                    Diagnostic::new(
                        p.span,
                        "`for` over `enumerate()` names each place and its item",
                    )
                    .help("`for (i, item) in list.enumerate()`; `for item in list` walks the items alone"),
                );
                return;
            }
        };
        let place = self.tree.pat(parts.0);
        let PatKind::Name(place_name) = &place.kind else {
            self.diags.push(
                Diagnostic::new(place.span, "a place is an int: name it, as in `(i, item)`")
                    .help("`for (i, item) in list.enumerate()`"),
            );
            return;
        };
        let (place_name, place_span) = (place_name.clone(), place.span);
        self.scopes.push(HashMap::default());
        let key = (place_name != "_").then(|| self.new_local(&place_name, INT, false, place_span));
        let mut pre = Block::default();
        let q = self.tree.pat(parts.1);
        let var = match &q.kind {
            PatKind::Name(name) => (name != "_").then(|| self.new_local(name, item, false, q.span)),
            // `for (i, (name, score)) in scores.enumerate()`.
            PatKind::Tuple(_) => {
                let whole = self.parts_local(parts.1, item);
                self.p.locals[whole as usize].made = Made::Read;
                self.take_apart(parts.1, whole, Side::Both, span, &mut pre);
                Some(whole)
            }
            _ => {
                self.planned(q.span, "this pattern after `for`");
                self.scopes.pop();
                return;
            }
        };
        self.fns.last_mut().unwrap().loops += 1;
        let mut body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
        body.stmts.splice(0..0, pre.stmts);
        self.fns.last_mut().unwrap().loops -= 1;
        self.scopes.pop();
        out.stmts.push(TStmt::Each {
            key,
            var,
            list,
            body,
            span,
        });
    }

    fn for_(
        &mut self,
        pat: tree::PatId,
        iter: ExprId,
        body: &tree::Block,
        span: Span,
        out: &mut Block,
    ) {
        self.saw(iter);
        let it = self.tree.expr(iter);
        if let ExprKind::Call(callee, args) = &it.kind
            && let ExprKind::Field(obj, m) = &self.tree.expr(*callee).kind
            && m.text == "enumerate"
        {
            let (obj, m, given) = (*obj, m.clone(), args.len());
            self.for_enumerate(pat, obj, &m, given, body, span, out);
            return;
        }
        let ExprKind::Binary(tree::BinOp::Range, from, to) = &it.kind else {
            let list = match &it.kind {
                ExprKind::Name(n)
                    if let Some(Binding::Struct(sid)) = self.lookup(n)
                        && self.p.structs[sid as usize].tag.is_some() =>
                {
                    let me = self.p.types.add(Ty::Tag(sid));
                    let ty = self.p.types.add(Ty::List(me));
                    self.p.add(TExprKind::Tagged(sid), ty, it.span)
                }
                ExprKind::Name(n)
                    if let Some(Binding::Struct(sid)) = self.lookup(n)
                        && self.p.structs[sid as usize].entity.is_some() =>
                {
                    let me = self.p.types.add(Ty::Entity(sid));
                    let ty = self.p.types.add(Ty::List(me));
                    self.p.add(TExprKind::Entities(sid), ty, it.span)
                }
                // `for ore in Ore` is `for ore in Ore.cases`.
                ExprKind::Name(n)
                    if let Some(Binding::Enum(e)) = self.lookup(n)
                        && !self.p.enums[e as usize].has_data() =>
                {
                    let whole = format!("{n}.cases");
                    self.diags.push(
                        Diagnostic::new(
                            it.span,
                            format!("`{n}` is an enum; name one of its cases, or every one with `{whole}`"),
                        )
                        .help(format!("write `{whole}`, its cases in order"))
                        .fix(Fix::Replace {
                            title: format!("Write `{whole}`"),
                            span: it.span,
                            text: whole.clone(),
                        }),
                    );
                    return;
                }
                _ => {
                    self.looped = Some(it.span);
                    self.expr(iter, None)
                }
            };
            // Each match in turn, as over a list of them, which Luau never makes.
            if let Some(item) = self.each_match(list) {
                let item = if self.names_captures(pat, list) {
                    item
                } else {
                    ERROR
                };
                self.p.exprs[list as usize].ty = self.p.types.add(Ty::List(item));
            }
            let lty = self.p.expr(list).ty;
            let item = match self.p.types.get(lty).clone() {
                Ty::List(t) => t,
                Ty::Error => ERROR,
                Ty::Map(k, v) => {
                    self.for_map(pat, list, k, v, body, span, out);
                    return;
                }
                Ty::Set(t) => {
                    self.for_set(pat, list, t, body, span, out);
                    return;
                }
                Ty::Struct(sid, _) => {
                    self.for_next(pat, list, sid, body, span, out);
                    return;
                }
                _ => {
                    let msg = format!(
                        "`for` goes over a range, `1..10`, a list, a map, a set or an `Iterator`, and this is {}",
                        self.name_of(lty)
                    );
                    let d = self.walks_text(Diagnostic::new(it.span, msg), iter, lty);
                    self.diags.push(d);
                    return;
                }
            };
            let p = self.tree.pat(pat);
            self.scopes.push(HashMap::default());
            let mut pre = Block::default();
            let var = match &p.kind {
                PatKind::Name(name) => {
                    (name != "_").then(|| self.new_local(name, item, false, p.span))
                }
                // `for (name, score) in scores`, over a list of tuples, or
                // `for Tile(x, y) in tiles`.
                _ if self.takes_apart(pat) => {
                    let whole = self.parts_local(pat, item);
                    self.p.locals[whole as usize].made = Made::Read;
                    if !self.wants_places(pat, item, iter) {
                        self.take_apart(pat, whole, Side::Both, span, &mut pre);
                    }
                    Some(whole)
                }
                _ => {
                    self.planned(p.span, "this pattern after `for`");
                    self.scopes.pop();
                    return;
                }
            };
            self.fns.last_mut().unwrap().loops += 1;
            let mut body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
            body.stmts.splice(0..0, pre.stmts);
            self.fns.last_mut().unwrap().loops -= 1;
            self.scopes.pop();
            out.stmts.push(TStmt::Each {
                key: None,
                var,
                list,
                body,
                span,
            });
            return;
        };
        let from = self.expr_to(*from, INT);
        let to = self.expr_to(*to, INT);
        let p = self.tree.pat(pat);
        let PatKind::Name(name) = &p.kind else {
            self.planned(p.span, "this pattern after `for`");
            return;
        };
        self.scopes.push(HashMap::default());
        let var = (name != "_").then(|| self.new_local(name, INT, false, p.span));
        self.fns.last_mut().unwrap().loops += 1;
        let body = self.block_stmts(&body.stmts, Want::Nothing, body.span);
        self.fns.last_mut().unwrap().loops -= 1;
        self.scopes.pop();
        out.stmts.push(TStmt::Range {
            var,
            from,
            to,
            body,
            span,
        });
    }

    // ---- Expressions ----

    fn expr(&mut self, id: ExprId, hint: Option<TypeId>) -> TExprId {
        if let Some(&t) = self.pinned.get(&id) {
            let x = self.p.expr(t).clone();
            return self.p.add(x.kind, x.ty, x.span);
        }
        self.saw(id);
        self.names.wanted(self.tree.expr(id).span, hint);
        if let Some(q) = self.opt_below(id) {
            let span = self.tree.expr(id).span;
            return self.opt_chain(id, q, hint, span);
        }
        let e = self.tree.expr(id);
        let span = e.span;
        match &e.kind {
            ExprKind::Number(n, whole) => {
                let ty = if *whole { INT } else { NUMBER };
                // A number written out is whatever kind of number is wanted:
                // `let price: Coins = 25`.
                let ty = self.written_as(ty, hint);
                self.p.add(TExprKind::Number(*n), ty, span)
            }
            ExprKind::String(s) if self.wants_rich(hint) => {
                self.rich_text(&[tree::Piece::Text(s.clone())], span)
            }
            ExprKind::String(s) => {
                let ty = self.written_as(STRING, hint);
                self.p.add(TExprKind::String(s.clone()), ty, span)
            }
            ExprKind::Bool(b) => self.p.add(TExprKind::Bool(*b), BOOL, span),
            ExprKind::Nil => {
                let ty = match hint {
                    Some(t) if self.p.types.is_optional(t) => t,
                    _ => NIL,
                };
                self.p.add(TExprKind::Nil, ty, span)
            }
            ExprKind::Name(name) => self.name(name, span),
            ExprKind::Map(entries) if !entries.is_empty() => self.map(entries, hint, span),
            ExprKind::Map(entries) if entries.is_empty() => match hint.map(|t| self.p.types.get(t))
            {
                Some(Ty::Map(..)) => self
                    .p
                    .add(TExprKind::NewMap(Vec::new()), hint.unwrap(), span),
                _ => {
                    self.error(span, self.empty_needs(span, "[Player: int]", "[:]"));
                    self.err_expr(span)
                }
            },
            ExprKind::Case(name) => self.case(name, hint, span),
            ExprKind::List(items) => self.list(items, hint, span),
            ExprKind::Interp(pieces) if self.wants_rich(hint) => self.rich_text(pieces, span),
            ExprKind::Interp(pieces) => {
                let mut out = Vec::new();
                for piece in pieces {
                    match piece {
                        tree::Piece::Text(t) => out.push(Piece::Text(t.clone())),
                        tree::Piece::Expr(e) => {
                            let mut v = self.interp_value(*e, false);
                            let ty = self.p.expr(v).ty;
                            if !self.plain_shown(ty) {
                                v = self.shown_text(v);
                            }
                            out.push(Piece::Value(v));
                        }
                    }
                }
                self.p.add(TExprKind::Interp(out), STRING, span)
            }
            ExprKind::Match { scrutinee, arms } => self.match_(*scrutinee, arms, hint, true, span),
            ExprKind::Closure { params, ret, body } => self.closure(params, *ret, body, hint, span),
            ExprKind::If { cond, then, els } => {
                self.if_(cond, then, els.as_ref(), hint, true, span)
            }
            ExprKind::Return(_) if self.fns.last().unwrap().defer => {
                self.leaves_defer(span, "`return`");
                self.err_expr(span)
            }
            ExprKind::Break(label) | ExprKind::Continue(label)
                if self.fns.last().unwrap().defer && !self.own_loop(label.as_ref()) =>
            {
                let word = if matches!(e.kind, ExprKind::Break(_)) {
                    "`break`"
                } else {
                    "`continue`"
                };
                self.leaves_defer(span, word);
                self.err_expr(span)
            }
            ExprKind::Return(value) => {
                let Some(ret) = self.fns.last().unwrap().ret else {
                    self.error(
                        span,
                        "`return` is for functions and handlers; this is the top level",
                    );
                    return self.err_expr(span);
                };
                let v = match value {
                    Some(v) => {
                        if ret == UNIT {
                            let s = self.tree.expr(*v).span;
                            self.error(s, "this function gives no value back");
                        }
                        Some(self.expr_to(*v, ret))
                    }
                    None => {
                        if ret != UNIT && ret != ERROR {
                            let msg = format!("`return` needs a value: {}", self.name_of(ret));
                            self.error(span, msg);
                        }
                        None
                    }
                };
                self.p.add(TExprKind::Return(v), NEVER, span)
            }
            ExprKind::Break(label) | ExprKind::Continue(label) => {
                let next = matches!(e.kind, ExprKind::Continue(_));
                let word = if next { "continue" } else { "break" };
                if self.fns.last().unwrap().loops == 0 {
                    self.error(span, format!("`{word}` needs a loop around it"));
                    return self.err_expr(span);
                }
                let kind = match label {
                    Some(l) => match self.jump_to(l, next, word) {
                        Some(kind) => kind,
                        None => return self.err_expr(span),
                    },
                    None if next => TExprKind::Continue,
                    None => TExprKind::Break(None),
                };
                self.p.add(kind, NEVER, span)
            }
            ExprKind::Binary(op, a, b) => self.binary(*op, *a, *b, hint, span),
            ExprKind::Prefix(PrefixOp::Neg, a) => {
                let a = self.expr(*a, hint);
                let ty = self.p.expr(a).ty;
                if let Some(f) = self.op_method(ty, "-", 1) {
                    return self.op_call(f, vec![a], span);
                }
                match self.p.types.get(ty) {
                    Ty::Int | Ty::Number | Ty::Error => self.p.add(TExprKind::Neg(a), ty, span),
                    Ty::Data(..) => self.p.add(TExprKind::Neg(a), ty, span),
                    Ty::Distinct(_) if self.p.types.base(ty) != STRING => {
                        self.p.add(TExprKind::Neg(a), ty, span)
                    }
                    _ => {
                        let msg = format!("`-` needs a number, and this is {}", self.name_of(ty));
                        let s = self.p.expr(a).span;
                        let mut d = Diagnostic::new(s, msg);
                        if let Some(owner) = self.owner_of(ty) {
                            let name = self.owner_name(owner).0;
                            d = d.help(format!(
                                "a struct or enum names its `-x`: `fn -(self) -> {name}` inside `{name}`"
                            ));
                        }
                        self.diags.push(d);
                        self.err_expr(span)
                    }
                }
            }
            ExprKind::Prefix(PrefixOp::Not, a) => {
                let a = self.expr_to(*a, BOOL);
                self.p.add(TExprKind::Not(a), BOOL, span)
            }
            ExprKind::Prefix(PrefixOp::Try, a) => self.try_(*a, span),
            ExprKind::Prefix(PrefixOp::Catch, a) => self.catch_(*a, span),
            ExprKind::OptField(obj, field) => self.opt_field(*obj, field, None, span),
            ExprKind::Unwrap(a) => {
                let h = hint.map(|t| self.p.types.optional(t));
                let v = self.expr(*a, h);
                let ty = self.p.expr(v).ty;
                if !self.p.types.is_optional(ty) {
                    if ty != ERROR {
                        let text = self.text_of(*a);
                        self.never_nil("!", v, *a, span, text);
                    }
                    return v;
                }
                let inner = self.p.types.strip_optional(ty);
                let what = crate::syntax::print::print_expr(self.tree, *a);
                // `(found as? Chest)!` stops naming the child it missed.
                if let TExprKind::AsKids(x, sid) = self.p.expr(v).kind {
                    let name = self.name_of(inner);
                    return self
                        .p
                        .add(TExprKind::AsKidsSure(x, sid, what, name), inner, span);
                }
                let msg = self
                    .p
                    .add(TExprKind::String(format!("`{what}` is nil")), STRING, span);
                // Typed as the value it stands for, so `x or error(...)` can
                // write it: `error` never comes back.
                let stop = self
                    .p
                    .add(TExprKind::Builtin(Builtin::Error, vec![msg]), inner, span);
                self.p.add(TExprKind::Coalesce(v, stop), inner, span)
            }
            ExprKind::Prefix(PrefixOp::Await, a) => {
                let from = *a;
                let a = self.expr(from, hint);
                let ty = self.p.expr(a).ty;
                // `await rock.target`: an Instance field's read that waits
                // until the Instance is on this side.
                if let TExprKind::Attr(o, sid, i) = self.p.expr(a).kind
                    && self
                        .p
                        .types
                        .class_of(self.p.types.strip_optional(ty))
                        .is_some()
                {
                    self.p.exprs[a as usize].kind = TExprKind::AttrWait(o, sid, i);
                }
                // `await scored`: the event's next call, and its values.
                if let TExprKind::Fn(f) = self.p.expr(a).kind
                    && self.p.fns[f as usize].event
                {
                    let ts: Vec<TypeId> = self.p.fns[f as usize]
                        .params
                        .iter()
                        .map(|&l| self.p.locals[l as usize].ty)
                        .collect();
                    let ty = match ts.len() {
                        0 => UNIT,
                        1 => ts[0],
                        _ => self.p.types.add(Ty::Tuple(ts)),
                    };
                    let w = self.p.add(TExprKind::EventWait(a), ty, span);
                    return self.p.add(TExprKind::Await(w), ty, span);
                }
                if matches!(self.p.types.get(ty), Ty::Signal(..)) {
                    let event = self.text_of(from);
                    let d = self.waits_for(self.p.expr(a).span, &event);
                    self.diags.push(d);
                    return self.err_expr(span);
                }
                // `await player.Backpack`: a child marked `?`, waited for.
                if let TExprKind::Child(o, sid, i) = self.p.expr(a).kind {
                    let (name, fty, _) = &self.p.structs[sid as usize].fields[i as usize];
                    if self.p.types.is_optional(*fty) {
                        self.p.exprs[a as usize].kind = TExprKind::ChildWait(o, sid, i);
                    } else {
                        let msg = format!(
                            "`{name}` is there already: `as?` found it, so nothing waits for it"
                        );
                        self.diags.push(Diagnostic::new(span, msg).help(
                            "`await x as? T` waits for every child of `T`; `await` before a child marked `?` waits for that one",
                        ));
                        return self.err_expr(span);
                    }
                }
                self.p.add(TExprKind::Await(a), ty, span)
            }
            ExprKind::AsOpt(value, ty)
                if matches!(
                    &self.tree.expr(*value).kind,
                    ExprKind::Prefix(PrefixOp::Await, inner)
                        if !matches!(self.tree.expr(*inner).kind, ExprKind::Call(..))
                ) =>
            {
                // `await body as? Character`: wait until it is one.
                let ExprKind::Prefix(_, inner) = &self.tree.expr(*value).kind else {
                    unreachable!()
                };
                let v = self.expr(*inner, None);
                let to = self.ty(*ty);
                let vty = self.p.expr(v).ty;
                let from = self.p.types.strip_optional(vty);
                match (self.p.types.class_of(from), self.p.types.get(to).clone()) {
                    (Some(a), Ty::Kids(sid)) => {
                        let b = self.p.types.tag_bases[&sid];
                        let api = api();
                        if !api.is_a(b as usize, a as usize) && !api.is_a(a as usize, b as usize) {
                            let msg =
                                format!("{} is never {}", self.name_of(from), self.name_of(to));
                            self.error(span, msg);
                        }
                        let ty = self.p.types.optional(to);
                        let w = self.p.add(TExprKind::AsKidsWait(v, sid), ty, span);
                        self.p.add(TExprKind::Await(w), ty, span)
                    }
                    (_, Ty::Error) => self.err_expr(span),
                    _ if matches!(self.p.types.get(from), Ty::Error) => self.err_expr(span),
                    _ => {
                        let msg = format!(
                            "`await x as? {}` waits for children, and {} names none",
                            self.name_of(to),
                            self.name_of(to)
                        );
                        self.diags.push(
                            Diagnostic::new(span, msg).help(
                                "a class or a tag never comes later: check it with `as?` alone",
                            ),
                        );
                        self.err_expr(span)
                    }
                }
            }
            ExprKind::As(value, ty) => self.as_kind(*value, *ty, span),
            ExprKind::AsOpt(value, ty) => self.as_opt(*value, *ty, "`as?`", span),
            ExprKind::IsCase(value, not, case) => self.is_case(*value, *not, case, span),
            ExprKind::Is(value, not, ty) => {
                // `x is T` is `(x as? T) != nil`, which Luau tests in place.
                let v = self.as_opt(*value, *ty, "`is`", span);
                if self.p.expr(v).ty == ERROR {
                    return v;
                }
                let nil = self.p.add(TExprKind::Nil, NIL, span);
                let op = if *not { BinOp::Eq } else { BinOp::Ne };
                self.p.add(TExprKind::Binary(op, v, nil), BOOL, span)
            }
            ExprKind::Tuple(items) => {
                let want = hint.map(|h| self.p.types.strip_optional(h));
                let hints: Vec<Option<TypeId>> = match want.map(|h| self.p.types.get(h).clone()) {
                    Some(Ty::Tuple(ts)) if ts.len() == items.len() => {
                        ts.into_iter().map(Some).collect()
                    }
                    _ => vec![None; items.len()],
                };
                let mut vs = Vec::new();
                let mut ts = Vec::new();
                for (&it, h) in items.iter().zip(hints) {
                    let v = match h {
                        Some(h) => self.expr_to(it, h),
                        None => self.expr(it, None),
                    };
                    let t = match h {
                        Some(h) => h,
                        None => self.p.expr(v).ty,
                    };
                    if t == UNIT {
                        let at = self.p.expr(v).span;
                        self.error(at, "this gives no value, so a tuple can't hold it");
                    } else if t == NIL {
                        let at = self.p.expr(v).span;
                        self.error(
                            at,
                            "a `nil` in a tuple needs its type: `let p: (int, Part?) = (1, nil)`",
                        );
                    }
                    vs.push(v);
                    ts.push(t);
                }
                let ty = self.p.types.add(Ty::Tuple(ts));
                self.p.add(TExprKind::Tuple(vs), ty, span)
            }
            ExprKind::SelfValue => {
                if let Some(Binding::Local(_)) = self.lookup("self") {
                    self.name("self", span)
                } else {
                    let d = self.no_self(Diagnostic::new(
                        span,
                        "`self` is the struct a method is called on, so it is only inside a method",
                    ));
                    self.diags.push(d);
                    self.err_expr(span)
                }
            }
            ExprKind::Call(callee, args) => self.call(*callee, args, hint, span),
            ExprKind::Field(obj, field) => self.field(*obj, field, hint, span),
            ExprKind::Index(obj, keys) => {
                if let ExprKind::Name(n) = &self.tree.expr(*obj).kind
                    && let Some(Binding::Fn(f)) = self.lookup(n)
                    && !self.p.fns[f as usize].generics.is_empty()
                {
                    self.planned(span, "writing a generic function's types at its call");
                    return self.err_expr(span);
                }
                let o = self.expr(*obj, None);
                let oty = self.p.expr(o).ty;
                match self.p.types.get(oty).clone() {
                    Ty::Map(k, v) if keys.len() == 1 => {
                        let key = self.expr_to(keys[0], k);
                        let ty = self.p.types.optional(v);
                        self.p.add(TExprKind::Index(o, key), ty, span)
                    }
                    Ty::List(_)
                        if keys.len() == 1
                            && let ExprKind::Binary(tree::BinOp::Range, a, b) =
                                self.tree.expr(keys[0]).kind =>
                    {
                        // `list[a..b]`: a new list of the items at `a` to `b`.
                        let a = self.expr_to(a, INT);
                        let b = self.expr_to(b, INT);
                        self.p.add(
                            TExprKind::Builtin(Builtin::SubList, vec![o, a, b]),
                            oty,
                            span,
                        )
                    }
                    Ty::List(v) if keys.len() == 1 => {
                        let key = self.expr_to(keys[0], INT);
                        if self.before_first(*obj, keys[0], span, false) {
                            return self.err_expr(span);
                        }
                        self.p.add(TExprKind::ListIndex(o, key), v, span)
                    }
                    Ty::Error => self.err_expr(span),
                    Ty::Set(_) => {
                        for &k in keys {
                            self.expr(k, None);
                        }
                        let msg = format!("{} cannot be indexed", self.name_of(oty));
                        self.diags.push(
                            Diagnostic::new(span, msg)
                                .help("`set.has(value)` asks whether it holds a value"),
                        );
                        self.err_expr(span)
                    }
                    _ => {
                        let msg = format!("{} cannot be indexed", self.name_of(oty));
                        let d = Diagnostic::new(span, msg);
                        let d = self.by_place_in(d, *obj, keys, oty, span);
                        self.diags.push(d);
                        self.err_expr(span)
                    }
                }
            }
            other => {
                self.planned(span, expr_name(other));
                self.err_expr(span)
            }
        }
    }

    fn name(&mut self, name: &str, span: Span) -> TExprId {
        // A default reads a constant `let` as its value, which is the same
        // wherever and whenever the struct is made.
        if self.in_defaults
            && self.lookup(name).is_none()
            && let Some((value, ty, at)) = self.constant_let(self.cur, name, 0)
        {
            self.const_reads.push((span, at));
            return self.in_file(self.module_of(at), |c| match ty.map(|t| c.ty(t)) {
                Some(t) => c.expr_to(value, t),
                None => c.expr(value, None),
            });
        }
        match self.lookup(name) {
            Some(Binding::Local(l)) => {
                let mut ty = self.p.locals[l as usize].ty;
                if self.is_sure(l) {
                    ty = self.p.types.strip_optional(ty);
                }
                return self.p.add(TExprKind::Local(l), ty, span);
            }
            Some(Binding::Fn(f)) if !self.p.fns[f as usize].generics.is_empty() => {
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{name}` is generic, so it is called, not held"),
                    )
                    .help(format!("`|x| {name}(x)` holds a call of it")),
                );
                return self.err_expr(span);
            }
            Some(Binding::Fn(f)) if self.p.fns[f as usize].many => {
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{name}` takes any number of values, so it is called, not held"),
                    )
                    .help(format!(
                        "`|xs| {name}(xs...)` holds a call of it, given a list"
                    )),
                );
                return self.err_expr(span);
            }
            Some(Binding::Fn(f)) => {
                // `on strike` and `await strike` hear that it was done.
                let f = self.p.fns[f as usize].ruling.map_or(f, |r| r.done);
                let f_ = &self.p.fns[f as usize];
                let params = f_
                    .params
                    .iter()
                    .map(|&l| self.p.locals[l as usize].ty)
                    .collect();
                // An event named alone is the event: `on scored`, `await scored`.
                let ty = if f_.event {
                    self.p.types.add(Ty::Signal(params, false))
                } else {
                    self.p.types.add(Ty::Fn(params, f_.ret))
                };
                return self.p.add(TExprKind::Fn(f), ty, span);
            }
            Some(Binding::Struct(s)) if self.p.structs[s as usize].tag.is_some() => {
                self.error(
                    span,
                    format!("`{name}` is a tag struct: `for x in {name}` goes over every one, and `{name}.add(part)` tags one"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Struct(s)) if self.p.structs[s as usize].entity.is_some() => {
                self.error(
                    span,
                    format!("`{name}` is an entity struct: `for x in {name}` goes over every one, and `{name}.add(...)` makes one"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Struct(s)) if self.p.structs[s as usize].asset => {
                let first = self.p.structs[s as usize]
                    .fields
                    .first()
                    .map_or("chop".to_string(), |f| f.0.to_string());
                self.error(
                    span,
                    format!("`{name}` is an asset struct: `{name}.of(x).{first}` is its `{first}` loaded on x"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Struct(s)) if self.p.structs[s as usize].input.is_some() => {
                let ty = self
                    .p
                    .types
                    .add(Ty::Class(api().class("InputContext").unwrap() as u32));
                return self.p.add(TExprKind::InputContext(s), ty, span);
            }
            Some(Binding::Struct(_)) => {
                self.error(
                    span,
                    format!("`{name}` is a struct; make one with `{name}(field: value)`"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Enum(e)) => {
                let case = self.p.enums[e as usize]
                    .cases
                    .first()
                    .map_or("Case".to_string(), |c| c.name.clone());
                self.error(
                    span,
                    format!("`{name}` is an enum; name one of its cases: `{name}.{case}`"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Alias(a)) => {
                let named = self.name_of(self.aliases[a as usize].ty);
                self.error(
                    span,
                    format!("`{name}` is another name for the type {named}, not a value"),
                );
                return self.err_expr(span);
            }
            Some(Binding::Trait(_)) => {
                self.diags.push(
                    Diagnostic::new(span, format!("`{name}` is a trait, not a value")).help(
                        format!("its methods are called on a value of a type that is `{name}`"),
                    ),
                );
                return self.err_expr(span);
            }
            None => {}
        }
        let api = api();
        if Builtin::ALL.iter().any(|b| b.name() == name) || name == "assert" {
            self.error(span, format!("`{name}` is a built-in function: call it"));
            return self.err_expr(span);
        }
        if let Some(c) = api.class(name)
            && api.classes[c].service
        {
            let ty = self.p.types.add(Ty::Class(c as u32));
            return self.p.add(TExprKind::Service(name.to_string()), ty, span);
        }
        if let Some(roblox::Global::Value(t)) = api.globals.get(name)
            && !matches!(t, roblox::ApiType::Any)
            && matches!(name, "workspace" | "game" | "script" | "plugin")
        {
            let ty = self.p.types.from_api(t);
            return self.p.add(TExprKind::Global(name.to_string()), ty, span);
        }
        if let Some(lib) = self.pkg_lib(name)
            && api.library_index.get(lib.as_str()).is_some_and(|&l| {
                api.libraries[l].package && !self.pkg_uses[self.cur].contains(&lib)
            })
        {
            return self.unknown_name(name, span);
        }
        if api
            .library_index
            .get(name)
            .is_some_and(|&l| !api.libraries[l].package)
            || api.datatype_index.contains_key(name)
            || name == "Enum"
        {
            self.error(
                span,
                format!("`{name}` holds functions and values; use one: `{name}.…`"),
            );
            return self.err_expr(span);
        }
        if api.class(name).is_some_and(|c| api.classes[c].creatable) {
            self.error(
                span,
                format!("`{name}` is a class; make one with `{name}(Name: \"x\")`"),
            );
            return self.err_expr(span);
        }
        self.unknown_name(name, span)
    }

    /// What a name that is not a value holds: `math`, `Vector3`, `Enum`.
    fn space(&self, id: ExprId) -> Option<Space> {
        let api = api();
        match &self.tree.expr(id).kind {
            ExprKind::Name(n) if self.lookup(n).is_none() => {
                if n == "Enum" {
                    Some(Space::Enums)
                } else if let Some(&l) = api
                    .library_index
                    .get(n.as_str())
                    .filter(|&&l| !api.libraries[l].package)
                {
                    Some(Space::Library(l))
                } else if let Some(lib) = self.pkg_lib(n)
                    && let Some(&l) = api.library_index.get(lib.as_str())
                {
                    // A package's library is the file's only after `use`.
                    self.pkg_uses[self.cur]
                        .contains(&lib)
                        .then_some(Space::Library(l))
                } else if api.library_index.contains_key(n.as_str()) {
                    // Another file's name for a package.
                    None
                } else {
                    api.datatype_index
                        .get(n.as_str())
                        .map(|&d| Space::DataType(d))
                }
            }
            ExprKind::Field(obj, f) => match self.space(*obj)? {
                Space::Enums => api.enum_index.get(&f.text).map(|&e| Space::Enum(e)),
                _ => None,
            },
            _ => None,
        }
    }

    fn case(&mut self, name: &tree::Name, hint: Option<TypeId>, span: Span) -> TExprId {
        let want = hint.map(|t| self.p.types.strip_optional(t));
        match want.map(|t| self.p.types.get(t).clone()) {
            Some(Ty::Enum(e)) => self.enum_item(e as usize, name, want.unwrap(), span),
            Some(Ty::OwnEnum(e, _)) => self.new_case(e, name, None, want, span),
            Some(Ty::Error) => self.err_expr(span),
            _ => {
                let msg = format!(
                    "`.{}` needs to know its enum here: {}",
                    name.text,
                    self.whole_case(&name.text, "")
                );
                self.error(span, msg);
                self.err_expr(span)
            }
        }
    }

    /// `x is .Down` and `x is not .Down`: which case it is, whatever that
    /// case holds. An enum whose cases hold nothing is compared with `==`,
    /// as a number is.
    fn is_case(&mut self, value: ExprId, not: bool, case: &tree::Name, span: Span) -> TExprId {
        let v = self.expr(value, None);
        let ty = self.p.expr(v).ty;
        let own = self.p.types.strip_optional(ty);
        let (word, sym) = if not { ("is not", "!=") } else { ("is", "==") };
        let (en, said) = match self.p.types.get(own) {
            Ty::OwnEnum(e, _) => (Some(*e), self.p.enums[*e as usize].has_data()),
            Ty::Enum(_) => (None, false),
            Ty::Error => return self.err_expr(span),
            Ty::Result(..) => {
                let of = self.text_of(value);
                self.diags.push(
                    Diagnostic::new(span, "a Result is `Ok` or `Err`, each with what it holds")
                        .help(format!(
                            "take it out: `if let Err(why) = {of} {{ ... }}`, or `match` for both"
                        )),
                );
                return self.err_expr(span);
            }
            _ => {
                let msg = format!(
                    "`{word} .{}` asks which case an enum's value is, and this is {}",
                    case.text,
                    self.name_of(ty)
                );
                self.error(self.p.expr(v).span, msg);
                return self.err_expr(span);
            }
        };
        if !said {
            let at = self.tree.expr(value).span;
            let name = self.name_of(own);
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("the cases of `{name}` hold nothing, so `{sym}` compares them"),
                )
                .old_form(Fix::Replace {
                    title: format!("Write `{sym}`"),
                    span: Span {
                        start: at.end,
                        end: case.span.start,
                    },
                    text: format!(" {sym} ."),
                }),
            );
            return self.err_expr(span);
        }
        let e = en.unwrap();
        let Some(c) = self.case_index(e, &case.text, case.span) else {
            return self.err_expr(span);
        };
        let empty = self.p.enums[e as usize].cases[c as usize].fields.is_empty();
        let at = case.span;
        self.ask_inside(v, not, |s, v| {
            if empty {
                let it = s.p.add(TExprKind::NewCase(e, c, Vec::new()), own, at);
                let op = if not { BinOp::Ne } else { BinOp::Eq };
                return s.compare(op, v, it, span);
            }
            s.case_test(v, c, Vec::new(), not, span)
        })
    }

    fn case_test(
        &mut self,
        v: TExprId,
        c: u32,
        holds: Vec<TExprId>,
        not: bool,
        span: Span,
    ) -> TExprId {
        let is = self.p.add(TExprKind::IsCase(v, c, holds), BOOL, span);
        match not {
            true => self.p.add(TExprKind::Not(is), BOOL, span),
            false => is,
        }
    }

    /// A test of a value read through `?.`, asked where that value is: a
    /// missing one answers `missing` and is never made for the test.
    fn ask_inside(
        &mut self,
        v: TExprId,
        missing: bool,
        ask: impl FnOnce(&mut Self, TExprId) -> TExprId,
    ) -> TExprId {
        let x = self.p.expr(v);
        let (ty, span) = (BOOL, x.span);
        if let TExprKind::If {
            cond,
            bind: Some(l),
            then,
            els: Some(els),
        } = &x.kind
            && let (Some(t), Some(e)) = (then.tail, els.tail)
            && then.stmts.is_empty()
            && els.stmts.is_empty()
            && self.is_nil(e)
        {
            let (cond, l) = (*cond, *l);
            let asked = ask(self, t);
            let missing = self.p.add(TExprKind::Bool(missing), ty, span);
            let only = |t| Block {
                stmts: Vec::new(),
                tail: Some(t),
            };
            return self.p.add(
                TExprKind::If {
                    cond,
                    bind: Some(l),
                    then: only(asked),
                    els: Some(only(missing)),
                },
                ty,
                span,
            );
        }
        ask(self, v)
    }

    /// `x == .Down` asks which case `x` is, which `is` does when the cases of
    /// its enum hold values: `==` compares whole values. Reported, with the
    /// fix that writes `is`.
    fn asks_case(&mut self, ne: bool, x: ExprId, ty: TypeId, case: ExprId, span: Span) -> bool {
        let Ty::OwnEnum(e, _) = *self.p.types.get(self.p.types.strip_optional(ty)) else {
            return false;
        };
        let def = &self.p.enums[e as usize];
        let case = match &self.tree.expr(case).kind {
            ExprKind::Case(n) => n,
            ExprKind::Field(of, n)
                if matches!(&self.tree.expr(*of).kind, ExprKind::Name(o)
                    if matches!(self.lookup(o), Some(Binding::Enum(o)) if o == e)) =>
            {
                n
            }
            _ => return false,
        };
        if !def.has_data() || !def.cases.iter().any(|c| c.name == case.text) {
            return false;
        }
        let word = if ne { "is not" } else { "is" };
        let new = format!("{} {word} .{}", self.text_of(x), case.text);
        self.diags.push(
            Diagnostic::new(
                span,
                format!("`{word}` asks which case a `{}` is: `{new}`", def.name),
            )
            .old_form(Fix::Replace {
                title: format!("Write `{word}`"),
                span,
                text: new,
            }),
        );
        true
    }

    /// `tool == .Put(which)`: whether `tool` is that case with just those
    /// values in it, each compared as `==` compares two of its kind.
    fn same_case(
        &mut self,
        ne: bool,
        (x, tree): (TExprId, ExprId),
        made: TExprId,
        span: Span,
    ) -> Option<TExprId> {
        let TExprKind::NewCase(e, c, holds) = &self.p.expr(made).kind else {
            return None;
        };
        let (e, c, holds) = (*e, *c, holds.clone());
        let t = &self.p.types;
        let same =
            matches!(t.get(t.strip_optional(self.p.expr(x).ty)), Ty::OwnEnum(o, _) if *o == e);
        if holds.is_empty() || !same || matches!(self.p.expr(x).kind, TExprKind::NewCase(..)) {
            return None;
        }
        let case = self.p.enums[e as usize].cases[c as usize].clone();
        let ExprKind::Call(_, args) = &self.tree.expr(tree).kind else {
            return None;
        };
        let trees: Vec<ExprId> = args.iter().map(|a| a.value).collect();
        for (i, &h) in holds.iter().enumerate() {
            let at = self.p.expr(h).span;
            let ty = self.p.types.strip_optional(self.p.expr(h).ty);
            let what = match self.p.types.get(ty) {
                Ty::Tuple(_) => "a tuple, which is taken apart",
                Ty::Result(..) => "a Result, which is `Ok` or `Err`",
                Ty::OwnEnum(o, _)
                    if self.p.enums[*o as usize].has_data()
                        && !matches!(&self.p.expr(h).kind, TExprKind::NewCase(_, _, vs) if vs.is_empty()) =>
                {
                    "an enum's value, which holds values of its own"
                }
                _ => {
                    if let Some(&t) = trees.get(i)
                        && let Some((made, _)) = self.new_table(h, t)
                    {
                        let gives = if ne { "true" } else { "false" };
                        self.error(
                            at,
                            format!("this is always {gives}: {made}, so no other value is it"),
                        );
                    }
                    continue;
                }
            };
            let names: Vec<String> = case
                .fields
                .iter()
                .enumerate()
                .map(|(i, (n, _))| {
                    if n.is_empty() {
                        format!("v{}", i + 1)
                    } else {
                        n.clone()
                    }
                })
                .collect();
            let taken = format!("{}({})", case.name, names.join(", "));
            let msg = format!("this is {what}, so `==` can't compare it here");
            self.diags.push(Diagnostic::new(at, msg).help(format!(
                "take the values out and compare them: `if let {taken} = ...`"
            )));
        }
        Some(self.ask_inside(x, ne, |s, x| s.case_test(x, c, holds, ne, span)))
    }

    /// The enums a bare `.Weapon` could mean: this program's that have the
    /// case, else Roblox's (`roblox` false leaves those out, for a case
    /// given values).
    fn case_enums(&self, case: &str, roblox: bool) -> Vec<String> {
        let own: Vec<String> = self
            .p
            .enums
            .iter()
            .filter(|d| d.cases.iter().any(|c| c.name == case))
            .map(|d| d.name.clone())
            .collect();
        if !own.is_empty() || !roblox {
            return own;
        }
        api()
            .enums
            .iter()
            .filter(|e| e.items.iter().any(|(n, _)| n == case))
            .map(|e| format!("Enum.{}", e.name))
            .collect()
    }

    /// How to write `.Weapon` whole where nothing says its enum. `call`
    /// follows the case, `(...)` for one given values.
    fn whole_case(&self, case: &str, call: &str) -> String {
        let names = self.case_enums(case, call.is_empty());
        match names.as_slice() {
            [one] => format!("write it whole, `{one}.{case}{call}`"),
            [] => format!("write its enum's name before it, as in `Goal.{case}{call}`"),
            [first, ..] => {
                format!("write it whole with the enum you mean, such as `{first}.{case}{call}`")
            }
        }
    }

    /// `Goal.Walking`, `.Hitting(building, next_swing: 3)`: a case of a Rivet
    /// enum, with its values in order. A value may be named, and the name must
    /// be the case's own.
    fn new_case(
        &mut self,
        e: EnumId,
        name: &tree::Name,
        args: Option<&[Arg]>,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        self.member(name.span, Recv::OwnEnum(e));
        let def = self.p.enums[e as usize].clone();
        let Some(ci) = def.cases.iter().position(|c| c.name == name.text) else {
            let near = Self::nearest(&name.text, def.cases.iter().map(|c| c.name.as_str()));
            let mut d = Diagnostic::new(
                name.span,
                format!("`{}` has no case `{}`", self.enum_called(e), name.text),
            );
            if matches!(
                name.text.as_str(),
                "all" | "values" | "list" | "items" | "every"
            ) {
                d = d.help(format!("`{}.cases` is a list of every case", def.name));
            } else if let Some(near) = near {
                d = d.did_you_mean(&near);
            }
            self.diags.push(d);
            if let Some(args) = args {
                for a in args {
                    self.expr(a.value, None);
                }
            }
            return self.err_expr(span);
        };
        let case = &def.cases[ci];
        // A generic enum's types come from where the case is made, or from
        // its values: `let o: Outcome[int] = .Waiting`, `Outcome.Done(5)`.
        let mut found: HashMap<TypeId, TypeId> = HashMap::default();
        if let Some(h) = hint
            && let Ty::OwnEnum(he, hargs) = self.p.types.get(self.p.types.strip_optional(h)).clone()
            && he == e
        {
            found.extend(def.params.iter().copied().zip(hargs));
        }
        let shape = || {
            let names: Vec<&str> = case
                .fields
                .iter()
                .enumerate()
                .map(|(i, (n, _))| {
                    if n.is_empty() {
                        ["a", "b", "c", "d"][i.min(3)]
                    } else {
                        n.as_str()
                    }
                })
                .collect();
            format!("{}.{}({})", def.name, case.name, names.join(", "))
        };
        let Some(args) = args else {
            if !case.fields.is_empty() {
                let msg = format!("`{}` holds values: `{}`", case.name, shape());
                self.error(span, msg);
                return self.err_expr(span);
            }
            if hint == Some(ERROR) {
                return self.err_expr(span);
            }
            let Some(ty) = self.enum_of(e, &found, span) else {
                return self.err_expr(span);
            };
            return self
                .p
                .add(TExprKind::NewCase(e, ci as u32, Vec::new()), ty, span);
        };
        if case.fields.is_empty() {
            let msg = format!(
                "`{}` holds no values: `{}.{}`",
                case.name, def.name, case.name
            );
            self.error(span, msg);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        if args.len() != case.fields.len() {
            let msg = format!(
                "`{}` holds {} value{}, and is given {}: `{}`",
                case.name,
                case.fields.len(),
                if case.fields.len() == 1 { "" } else { "s" },
                args.len(),
                shape()
            );
            self.error(span, msg);
        }
        let mut values = Vec::new();
        let (mut told, mut later) = (hint == Some(ERROR), Vec::new());
        for (i, a) in args.iter().enumerate() {
            if let Some(n) = &a.name {
                self.member(n.span, Recv::CaseValue(e, ci as u32));
            }
            let want = case.fields.get(i).map_or(ERROR, |(_, t)| *t);
            if let (Some(n), Some((field, _))) = (&a.name, case.fields.get(i))
                && n.text != *field
            {
                let msg = if field.is_empty() {
                    format!("this value of `{}` has no name", case.name)
                } else {
                    format!(
                        "this value of `{}` is `{field}`, not `{}`",
                        case.name, n.text
                    )
                };
                self.diags
                    .push(Diagnostic::new(n.span, msg).help(format!("`{}`", shape())));
            }
            let known = self.p.types.subst(want, &found);
            if !self.p.types.has_param(known) {
                values.push(self.expr_to(a.value, known));
                continue;
            }
            let closure = matches!(self.tree.expr(a.value).kind, ExprKind::Closure { .. });
            let v = self.expr(a.value, closure.then_some(known));
            let have = self.p.expr(v).ty;
            if have == ERROR {
                told = true;
            } else if let Err((t, before, now)) = self.p.types.learn(want, have, &mut found) {
                let msg = format!(
                    "`{}` is {} from an earlier value, and this is {}",
                    self.name_of(t),
                    self.name_of(before),
                    self.name_of(now)
                );
                self.error(self.p.expr(v).span, msg);
                told = true;
            }
            later.push((v, want));
            values.push(v);
        }
        if told {
            return self.err_expr(span);
        }
        let Some(ty) = self.enum_of(e, &found, span) else {
            return self.err_expr(span);
        };
        for (v, want) in later {
            let want = self.p.types.subst(want, &found);
            self.expect(v, want);
        }
        self.p
            .add(TExprKind::NewCase(e, ci as u32, values), ty, span)
    }

    /// The type of a case of enum `e`, once each of its type parameters is
    /// known; an error names the first that isn't.
    fn enum_of(
        &mut self,
        e: EnumId,
        found: &HashMap<TypeId, TypeId>,
        span: Span,
    ) -> Option<TypeId> {
        let def = &self.p.enums[e as usize];
        let (params, name) = (def.params.clone(), def.name.clone());
        let mut args = Vec::new();
        for t in params {
            match found.get(&t).copied() {
                Some(u) if self.param_fits(t, u, span) => args.push(u),
                Some(_) => return None,
                None => {
                    let msg = format!("`{name}` can't tell what `{}` is here", self.name_of(t));
                    let ts = vec!["int"; self.p.enums[e as usize].params.len()].join(", ");
                    self.diags.push(Diagnostic::new(span, msg).help(format!(
                        "put it where its type is known: `let x: {name}[{ts}] = ...`"
                    )));
                    return None;
                }
            }
        }
        Some(self.p.types.add(Ty::OwnEnum(e, args)))
    }

    /// `Ore.cases`: every case of an enum whose cases hold nothing, in the
    /// order written, as a new list each read, as a list written out is.
    fn enum_cases(
        &mut self,
        e: EnumId,
        field: &tree::Name,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        self.member(field.span, Recv::OwnEnum(e));
        let def = self.p.enums[e as usize].clone();
        if let Some(c) = def.cases.iter().find(|c| !c.fields.is_empty()) {
            let msg = format!("`{}` has no `cases`: `{}` holds values", def.name, c.name);
            self.diags.push(
                Diagnostic::new(field.span, msg)
                    .help("`.cases` lists the cases of an enum whose cases hold nothing"),
            );
            return self.err_expr(span);
        }
        self.every_case_value(e, hint, span)
    }

    /// The list `Ore.cases` gives: each case, made where it is read.
    pub(super) fn every_case_value(
        &mut self,
        e: EnumId,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let def = self.p.enums[e as usize].clone();
        let mut found: HashMap<TypeId, TypeId> = HashMap::default();
        if let Some(h) = hint
            && let Ty::List(item) = self.p.types.get(self.p.types.strip_optional(h)).clone()
            && let Ty::OwnEnum(he, hargs) = self.p.types.get(item).clone()
            && he == e
        {
            found.extend(def.params.iter().copied().zip(hargs));
        }
        let Some(ty) = self.enum_of(e, &found, span) else {
            return self.err_expr(span);
        };
        let items = (0..def.cases.len())
            .map(|c| {
                self.p
                    .add(TExprKind::NewCase(e, c as u32, Vec::new()), ty, span)
            })
            .collect();
        let list = self.p.types.add(Ty::List(ty));
        self.p.add(TExprKind::NewList(items), list, span)
    }

    /// Whether a function of an enum gives every case of it in order, written
    /// out by hand: `fn all() -> [Ore] { [.Stone, .Copper] }`, which
    /// `Ore.cases` says.
    fn every_case_list(&self, e: EnumId, f: &tree::FnDecl, ret: TypeId) -> bool {
        let def = &self.p.enums[e as usize];
        if !def.params.is_empty() || !f.params.is_empty() || def.cases.is_empty() || def.has_data()
        {
            return false;
        }
        let Ty::List(item) = self.p.types.get(ret) else {
            return false;
        };
        if !matches!(self.p.types.get(*item), Ty::OwnEnum(i, args) if *i == e && args.is_empty()) {
            return false;
        }
        let Some(body) = &f.body else {
            return false;
        };
        let [only] = body.stmts.as_slice() else {
            return false;
        };
        let StmtKind::Expr(x) = &self.tree.stmt(*only).kind else {
            return false;
        };
        let x = match &self.tree.expr(*x).kind {
            ExprKind::Return(Some(r)) => *r,
            _ => *x,
        };
        let ExprKind::List(items) = &self.tree.expr(x).kind else {
            return false;
        };
        items.len() == def.cases.len() && items.iter().zip(&def.cases).all(|(&i, c)| {
            match &self.tree.expr(i).kind {
                ExprKind::Case(n) => n.text == c.name,
                ExprKind::Field(o, n) => {
                    n.text == c.name
                        && matches!(&self.tree.expr(*o).kind, ExprKind::Name(en) if self.names_enum(en, e))
                }
                _ => false,
            }
        })
    }

    fn enum_item(&mut self, e: usize, item: &tree::Name, ty: TypeId, span: Span) -> TExprId {
        self.member(item.span, Recv::RobloxEnum(e));
        let en = &api().enums[e];
        if !en.items.iter().any(|(n, _)| *n == item.text) {
            let near = Self::nearest(&item.text, en.items.iter().map(|(n, _)| n.as_str()));
            let mut d = Diagnostic::new(
                item.span,
                format!("`Enum.{}` has no `{}`", en.name, item.text),
            );
            if let Some(near) = near {
                d = d.did_you_mean(&near);
            }
            self.diags.push(d);
            return self.err_expr(span);
        }
        self.p.add(
            TExprKind::EnumItem(en.name.clone(), item.text.clone()),
            ty,
            span,
        )
    }

    fn no_member(&mut self, class: usize, field: &tree::Name, of: Option<ExprId>) {
        let api = api();
        if let Some(d) = self.by_its_name(class, field, of) {
            self.diags.push(d);
            return;
        }
        let names = api.member_names(class);
        // Roblox's newer names for what waits end so: `LoadCharacterAsync`.
        let waits = format!("{}Async", field.text);
        let near = if names.contains(&waits.as_str()) {
            Some(waits.clone())
        } else {
            Self::nearest(&field.text, names.into_iter())
        };
        let mut d = Diagnostic::new(
            field.span,
            format!("{} has no `{}`", api.classes[class].name, field.text),
        );
        let plugin = roblox::plugin_base();
        let in_plugin = plugin
            .class(&api.classes[class].name)
            .is_some_and(|c| plugin.member(c, &field.text).is_some());
        if in_plugin {
            d = Diagnostic::new(
                field.span,
                format!(
                    "only a Studio plugin may use `{}.{}`",
                    api.classes[class].name, field.text
                ),
            )
            .help(PLUGIN_HELP);
        } else if let Some(owner) = self.method_owner(&field.text) {
            d = d.help(format!(
                "`{}` is a method an `impl` adds to `{owner}`, and a `{}` is none",
                field.text, api.classes[class].name
            ));
        } else if matches!(field.text.as_str(), "entered" | "players") {
            d = d.help("a part holds players: `entered` and `players` are a `BasePart`'s");
        } else if let Some(near) = near {
            let awaited = |of: ExprId| {
                let of = self.tree.expr(of).span;
                self.tree.exprs.iter().any(|e| {
                    matches!(e.kind, ExprKind::Prefix(PrefixOp::Await, _))
                        && e.span.start <= of.start
                        && field.span.end <= e.span.end
                })
            };
            d = match of.filter(|&of| near == waits && !awaited(of)) {
                // It waits, which the old name didn't say.
                Some(of) => {
                    let new = format!("await {}.{near}", self.text_of(of));
                    d.help(format!("it is `{new}(...)` now, which waits"))
                        .fix(Fix::Replace {
                            title: format!("Write `{new}`"),
                            span: self.tree.expr(of).span.to(field.span),
                            text: new,
                        })
                }
                None => d.did_you_mean(&near),
            };
        } else if let Some(help) = self.does_in_test(&field.text) {
            d = d.help(help);
        } else if let Some(help) = self.narrower(class, &field.text, of) {
            d = d.help(help);
        } else if api.classes[class].name == "PlayerGui" && self.in_test {
            d = d.help("a test sees the server's side alone, and a player's screen is their client's: test the function that gives what it shows");
        } else if let Some(help) = of.and_then(|of| self.a_child(of, &field.text)) {
            d = d.help(help);
        }
        self.diags.push(d);
    }

    /// `no_member`, for `of.field`: what `of` is, is told once.
    fn no_member_of(&mut self, class: usize, field: &tree::Name, of: ExprId) {
        let f = self.fns.iter().rev().find_map(|c| c.id);
        let key = (f, self.text_of(of));
        if self.too_wide.contains(&key) {
            return;
        }
        if matches!(self.tree.expr(of).kind, ExprKind::Name(_))
            && self.narrower(class, &field.text, None).is_some()
        {
            self.too_wide.insert(key);
        }
        self.no_member(class, field, Some(of));
    }

    /// `Mote.add(at: p)`, `Mote.remove(mote)`, `Mote.has(mote)` and
    /// `Mote.len()`.
    fn entity_call(
        &mut self,
        sid: StructId,
        method: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        let def = self.p.structs[sid as usize].clone();
        let n = def.name.clone();
        let me = self.p.types.add(Ty::Entity(sid));
        match method.text.as_str() {
            "add" => {
                let mut values: Vec<(u32, TExprId)> = Vec::new();
                let mut meant: Vec<String> = Vec::new();
                for a in args {
                    let Some(name) = &a.name else {
                        let at = self.tree.expr(a.value).span;
                        self.error(at, format!("name the field: `{n}.add(field: value)`"));
                        self.expr(a.value, None);
                        continue;
                    };
                    if !self.open_field(sid, name) {
                        self.expr(a.value, None);
                        meant.push(name.text.clone());
                        continue;
                    }
                    let Some(i) = def.fields.iter().position(|(f, _, _)| *f == name.text) else {
                        let near = Self::nearest(
                            &name.text,
                            def.fields.iter().map(|(f, _, _)| f.as_str()),
                        );
                        let mut d = Diagnostic::new(
                            name.span,
                            format!("`{n}` has no field `{}`", name.text),
                        );
                        if let Some(near) = near {
                            d = d.did_you_mean(&near);
                            meant.push(near);
                        }
                        self.diags.push(d);
                        self.expr(a.value, None);
                        continue;
                    };
                    self.member(name.span, Recv::Ty(me));
                    if values.iter().any(|(j, _)| *j == i as u32) {
                        self.error(name.span, format!("`{}` is given twice", name.text));
                    }
                    let v = self.expr_to(a.value, def.fields[i].1);
                    values.push((i as u32, v));
                }
                let missing: Vec<&str> = def
                    .fields
                    .iter()
                    .enumerate()
                    .filter(|(i, (f, _, d))| {
                        d.is_none()
                            && !values.iter().any(|(j, _)| *j == *i as u32)
                            && !meant.iter().any(|m| f == m)
                    })
                    .map(|(_, (f, _, _))| f.as_str())
                    .collect();
                if !missing.is_empty() {
                    let list: Vec<String> = missing.iter().map(|f| format!("`{f}`")).collect();
                    let have = if missing.len() == 1 { "has" } else { "have" };
                    self.error(
                        span,
                        format!(
                            "`{n}.add` needs {}, which {have} no default",
                            list.join(", ")
                        ),
                    );
                }
                for (i, (_, _, d)) in def.fields.iter().enumerate() {
                    if let Some(d) = d
                        && !values.iter().any(|(j, _)| *j == i as u32)
                    {
                        values.push((i as u32, *d));
                    }
                }
                self.p.add(TExprKind::EntityAdd(sid, values), me, span)
            }
            "remove" | "has" => {
                let [a] = args else {
                    self.error(span, format!("`{n}.{}` takes one `{n}`", method.text));
                    return self.err_expr(span);
                };
                if a.name.is_some() {
                    self.error(span, format!("`{n}.{}` takes one `{n}`", method.text));
                }
                let v = self.expr_to(a.value, me);
                if method.text == "remove" {
                    self.p.add(TExprKind::EntityRemove(sid, v), UNIT, span)
                } else {
                    self.p.add(TExprKind::EntityHas(sid, v), BOOL, span)
                }
            }
            "len" => {
                if !args.is_empty() {
                    self.error(span, format!("`{n}.len()` takes no values"));
                }
                self.p.add(TExprKind::EntityLen(sid), INT, span)
            }
            _ => {
                self.no_entity_member(sid, method);
                for a in args {
                    self.expr(a.value, None);
                }
                self.err_expr(span)
            }
        }
    }

    fn no_entity_member(&mut self, sid: StructId, field: &tree::Name) {
        let n = self.p.structs[sid as usize].name.clone();
        let mut d = Diagnostic::new(
            field.span,
            format!(
                "an entity struct has `{n}.add(...)`, `{n}.remove(x)`, `{n}.has(x)` and `{n}.len()`, and `for x in {n}` goes over every one"
            ),
        );
        if let Some(near) = Self::nearest(&field.text, ["add", "remove", "has", "len"].into_iter())
        {
            d = d
                .help(format!("did you mean `{n}.{near}`?"))
                .fix(Fix::Replace {
                    title: format!("Change to `{near}`"),
                    span: field.span,
                    text: near.to_string(),
                });
        }
        self.diags.push(d);
    }

    /// `Rock.add(part, hits: 3)` and `Rock.remove(rock)`.
    fn tag_call(
        &mut self,
        sid: StructId,
        method: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        let def = &self.p.structs[sid as usize];
        let n = def.name.clone();
        let base = self.p.types.add(Ty::Class(def.tag.unwrap()));
        let me = self.p.types.add(Ty::Tag(sid));
        let first = match args.first() {
            Some(a) if a.name.is_none() => Some(a.value),
            _ => None,
        };
        match method.text.as_str() {
            "add" => {
                let Some(first) = first else {
                    self.error(
                        span,
                        format!(
                            "`{n}.add` takes the Instance first: `{n}.add(part, field: value)`"
                        ),
                    );
                    return self.err_expr(span);
                };
                let o = self.expr_to(first, base);
                let mut values: Vec<(u32, TExprId)> = Vec::new();
                for a in &args[1..] {
                    if let Some(name) = &a.name {
                        self.member(name.span, Recv::Ty(me));
                    }
                    let Some(name) = &a.name else {
                        self.error(
                            self.tree.expr(a.value).span,
                            format!(
                                "after the Instance, `{n}.add` takes fields by name: `field: value`"
                            ),
                        );
                        continue;
                    };
                    let fields = &self.p.structs[sid as usize].fields;
                    let Some(i) = fields.iter().position(|(f, _, _)| *f == name.text) else {
                        let near =
                            Self::nearest(&name.text, fields.iter().map(|(f, _, _)| f.as_str()));
                        let mut d = Diagnostic::new(
                            name.span,
                            format!("`{n}` has no field `{}`", name.text),
                        );
                        if let Some(near) = near {
                            d = d.did_you_mean(&near);
                        }
                        self.diags.push(d);
                        continue;
                    };
                    if values.iter().any(|(j, _)| *j == i as u32) {
                        self.error(name.span, format!("`{}` is given twice", name.text));
                        continue;
                    }
                    let ty = fields[i].1;
                    let v = self.expr_to(a.value, ty);
                    self.attribute_text(v);
                    values.push((i as u32, v));
                }
                self.p.add(TExprKind::TagAdd(sid, o, values), me, span)
            }
            "remove" => {
                if args.len() != 1 || first.is_none() {
                    self.error(span, format!("`{n}.remove` takes one value, the Instance"));
                    return self.err_expr(span);
                }
                let o = self.expr_to(first.unwrap(), base);
                self.p.add(TExprKind::TagRemove(sid, o), UNIT, span)
            }
            _ => {
                self.error(
                    method.span,
                    format!("a tag struct has `{n}.add(part, ...)`, `{n}.remove(x)`, `{n}.added` and `{n}.removed`, and `for x in {n}` goes over every one"),
                );
                self.err_expr(span)
            }
        }
    }

    /// A name that is neither a tag struct's field nor its class's member.
    fn no_tag_member(&mut self, sid: StructId, field: &tree::Name) {
        let api = api();
        let def = &self.p.structs[sid as usize];
        let base = def.tag.or(def.children).unwrap() as usize;
        let names = def.fields.iter().map(|(n, _, _)| n.as_str());
        let names = names.chain(api.member_names(base));
        let near = Self::nearest(&field.text, names);
        let what = if def.children.is_some() {
            "child"
        } else {
            "field"
        };
        let mut d = Diagnostic::new(
            field.span,
            match self.asset_kids.get(&sid) {
                Some(path) if crate::assets::found::here().is_none() => format!(
                    "what `{}` holds is in `{path}`, which is read with the whole game, and this is one file of it",
                    def.name
                ),
                Some(path) => format!("`{}` has no `{}` in `{path}`", def.name, field.text),
                None => format!(
                    "`{}` has no {what} `{}`, and {} has no `{}`",
                    def.name, field.text, api.classes[base].name, field.text
                ),
            },
        );
        // A point of a model that is in another of its parts.
        let elsewhere = self.asset_kids.get(&sid).and_then(|path| {
            let model: Vec<&str> = def.name.splitn(3, '.').take(2).collect();
            let inside = format!("{}.", model.join("."));
            self.p.structs.iter().zip(0..).find_map(|(s, id)| {
                (self.asset_kids.get(&id) == Some(path)
                    && format!("{}.", s.name).starts_with(&inside)
                    && s.fields.iter().any(|f| f.0 == field.text))
                .then(|| s.name.clone())
            })
        });
        if let Some(within) = elsewhere {
            d = d.help(format!(
                "`{}` is in `{within}`: `{within}.{}`",
                field.text, field.text
            ));
        } else if let Some(near) = near {
            d = d.did_you_mean(&near);
        } else if def.children.is_some() && !def.fields.is_empty() {
            let kids: Vec<String> = def
                .fields
                .iter()
                .map(|(n, _, _)| format!("`{n}`"))
                .collect();
            let (last, rest) = kids.split_last().unwrap();
            let list = if rest.is_empty() {
                last.clone()
            } else {
                format!("{} and {last}", rest.join(", "))
            };
            d = d.help(format!("`{}` holds {list}", def.name));
        }
        self.diags.push(d);
    }

    fn field(
        &mut self,
        obj: ExprId,
        field: &tree::Name,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let api = api();
        self.saw(obj);
        if let Some(e) = self.asset_time(obj, field, span) {
            return e;
        }
        if let ExprKind::Name(n) = &self.tree.expr(obj).kind {
            if let Some(Binding::Struct(sid)) = self.lookup(n) {
                self.member(field.span, Recv::Struct(sid));
            }
            match self.lookup(n) {
                Some(Binding::Enum(e)) if field.text == "cases" => {
                    return self.enum_cases(e, field, hint, span);
                }
                Some(Binding::Enum(e)) => return self.new_case(e, field, None, hint, span),
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].tag.is_some() => {
                    let added = match field.text.as_str() {
                        "added" => true,
                        "removed" => false,
                        _ => {
                            self.error(
                                field.span,
                                format!("a tag struct has `{n}.added`, `{n}.removed`, `{n}.add(part, ...)` and `{n}.remove(x)`, and `for x in {n}` goes over every one"),
                            );
                            return self.err_expr(span);
                        }
                    };
                    let me = self.p.types.add(Ty::Tag(sid));
                    let ty = self.p.types.add(Ty::Signal(vec![me], false));
                    return self.p.add(TExprKind::TagSignal(sid, added), ty, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].entity.is_some() => {
                    self.no_entity_member(sid, field);
                    return self.err_expr(span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].asset => {
                    let Some(i) = self.asset_index(sid, field) else {
                        return self.err_expr(span);
                    };
                    if self.asset_image(sid, i) {
                        let ty = self.p.types.add(Ty::String);
                        return self.p.add(TExprKind::AssetTemplate(sid, i), ty, span);
                    }
                    if self.asset_shape(sid, i)
                        || self.p.structs[sid as usize].fields[i as usize].1 == ERROR
                    {
                        let ty = self.p.structs[sid as usize].fields[i as usize].1;
                        return self.p.add(TExprKind::AssetTemplate(sid, i), ty, span);
                    }
                    let class = if self.asset_sound(sid, i) {
                        "Sound"
                    } else {
                        "Animation"
                    };
                    let ty = self
                        .p
                        .types
                        .add(Ty::Class(api.class(class).unwrap() as u32));
                    return self.p.add(TExprKind::AssetTemplate(sid, i), ty, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].input.is_some() => {
                    let Some(i) = self.action_index(sid, field) else {
                        return self.err_expr(span);
                    };
                    if self.is_pose(sid, i) {
                        self.diags.push(
                            Diagnostic::new(span, format!("`{n}.{}` is a head or hand, Rivet's own and not an `InputAction`", field.text))
                                .help(format!("read where it is with `{n}.{}.GetState()` on a client, `{n}.of(player).{}` on the server", field.text, field.text)),
                        );
                        return self.err_expr(span);
                    }
                    let ty = self
                        .p
                        .types
                        .add(Ty::Class(api.class("InputAction").unwrap() as u32));
                    return self.p.add(TExprKind::InputAction(sid, i), ty, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].per_player => {
                    if field.text == "added" {
                        let player = self
                            .p
                            .types
                            .add(Ty::Class(api.class("Player").unwrap() as u32));
                        let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
                        let ty = self.p.types.add(Ty::Signal(vec![player, me], false));
                        return self.p.add(TExprKind::PlayerAdded(sid), ty, span);
                    }
                    if field.text == "mine" {
                        let ty = self.p.types.add(Ty::Struct(sid, Vec::new()));
                        return self.p.add(TExprKind::SavedMine(sid), ty, span);
                    }
                    self.error(
                        field.span,
                        format!(
                            "a player struct has `{n}.of(player)`, `{n}.added`, `{n}.reset()` and, on a client, `{n}.mine`"
                        ),
                    );
                    return self.err_expr(span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].saved => {
                    if field.text == "mine" {
                        let ty = self.p.types.add(Ty::Struct(sid, Vec::new()));
                        return self.p.add(TExprKind::SavedMine(sid), ty, span);
                    }
                    if field.text == "added" {
                        let player = self
                            .p
                            .types
                            .add(Ty::Class(api.class("Player").unwrap() as u32));
                        let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
                        let ty = self.p.types.add(Ty::Signal(vec![player, me], false));
                        return self.p.add(TExprKind::SavedLoaded(sid), ty, span);
                    }
                    if field.text == "not_loaded" {
                        let player = self
                            .p
                            .types
                            .add(Ty::Class(api.class("Player").unwrap() as u32));
                        let ty = self.p.types.add(Ty::Signal(vec![player, STRING], false));
                        return self.p.add(TExprKind::SavedNotLoaded(sid), ty, span);
                    }
                    if field.text == "loaded" {
                        self.diags.push(
                            Diagnostic::new(
                                field.span,
                                format!("a saved struct's handler is `on {n}.added`, as a player or tag struct's is"),
                            )
                            .old_form(Fix::Replace {
                                title: format!("Write `on {n}.added`"),
                                span: field.span,
                                text: "added".to_string(),
                            })
                            .help(format!(
                                "`on {n}.added |player, {}|` runs once each player's save has loaded",
                                n.chars()
                                    .enumerate()
                                    .flat_map(|(i, c)| {
                                        let low = c.to_ascii_lowercase();
                                        if i > 0 && c.is_ascii_uppercase() {
                                            vec!['_', low]
                                        } else {
                                            vec![low]
                                        }
                                    })
                                    .collect::<String>()
                            )),
                        );
                        return self.err_expr(span);
                    }
                    self.error(
                        field.span,
                        format!("a saved struct has `{n}.of(player)`, `{n}.save(player)`, `{n}.hold(player, until: body)`, `{n}.trade(a, b, |x, y| ...)`, `{n}.added`, `{n}.not_loaded` and, on a client, `{n}.mine`"),
                    );
                    return self.err_expr(span);
                }
                _ => {}
            }
        }
        if let ExprKind::Call(callee, args) = &self.tree.expr(obj).kind
            && let ExprKind::Field(inner, of) = &self.tree.expr(*callee).kind
            && of.text == "of"
            && let ExprKind::Name(n) = &self.tree.expr(*inner).kind
            && let Some(Binding::Struct(sid)) = self.lookup(n)
            && self.p.structs[sid as usize].asset
        {
            let (inner, of, args) = (*inner, of.clone(), args.clone());
            self.saw(inner);
            self.member(of.span, Recv::Struct(sid));
            self.member(field.span, Recv::Struct(sid));
            return self.asset_of(sid, &args, field, span);
        }
        if let Some(e) = self.input_field(obj, field, span) {
            return e;
        }
        let space = self.space(obj);
        match space {
            Some(Space::Library(l)) => self.member(field.span, Recv::Library(l)),
            Some(Space::DataType(d)) => self.member(field.span, Recv::DataType(d)),
            Some(Space::Enums) => self.member(field.span, Recv::Enums),
            Some(Space::Enum(_)) => {
                if let ExprKind::Field(_, name) = &self.tree.expr(obj).kind {
                    self.member(name.span, Recv::Enums);
                }
            }
            _ => {}
        }
        match space {
            Some(Space::Library(l)) => {
                let lib = &api.libraries[l];
                if let Some(t) = lib.consts.get(&field.text) {
                    let ty = self.p.types.from_api(t);
                    return self.p.add(
                        TExprKind::Global(format!("{}.{}", lib.name, field.text)),
                        ty,
                        span,
                    );
                }
                if lib.functions.iter().any(|(n, _)| *n == field.text) {
                    self.error(
                        span,
                        format!("`{}.{}` is a function: call it", lib.name, field.text),
                    );
                } else {
                    let near = Self::nearest(
                        &field.text,
                        lib.functions
                            .iter()
                            .map(|(n, _)| n.as_str())
                            .chain(lib.consts.keys().map(String::as_str)),
                    );
                    let mut d = match lib.left_out.get(&field.text) {
                        // A Luau module's name Rivet can't read the type of.
                        Some(why) => Diagnostic::new(
                            field.span,
                            format!("`{}.{}` is not read: {why}", lib.name, field.text),
                        )
                        .help("give it its type in the Luau: `function M.f(x: number): string`, or `M.x = value :: Part`"),
                        None => Diagnostic::new(
                            field.span,
                            format!("`{}` has no `{}`", lib.name, field.text),
                        ),
                    };
                    if let Some(near) = near
                        && !lib.left_out.contains_key(&field.text)
                    {
                        d = d.did_you_mean(&near);
                    }
                    self.diags.push(d);
                }
                return self.err_expr(span);
            }
            Some(Space::DataType(d)) => {
                let dt = &api.datatypes[d];
                if let Some(t) = dt.consts.get(&field.text) {
                    let ty = self.p.types.from_api(t);
                    return self.p.add(
                        TExprKind::Global(format!("{}.{}", dt.name, field.text)),
                        ty,
                        span,
                    );
                }
                self.error(
                    field.span,
                    format!("`{}` has no value `{}`", dt.name, field.text),
                );
                return self.err_expr(span);
            }
            Some(Space::Enums) => {
                if api.enum_index.contains_key(&field.text) {
                    self.error(
                        span,
                        format!("`Enum.{}` is an enum; name one of its items", field.text),
                    );
                } else {
                    let near =
                        Self::nearest(&field.text, api.enums.iter().map(|e| e.name.as_str()));
                    let mut d =
                        Diagnostic::new(field.span, format!("Roblox has no enum `{}`", field.text));
                    if let Some(near) = near {
                        d = d.did_you_mean(&near);
                    }
                    self.diags.push(d);
                }
                return self.err_expr(span);
            }
            Some(Space::Enum(e)) => {
                let ty = self.p.types.add(Ty::Enum(e as u32));
                return self.enum_item(e, field, ty, span);
            }
            None => {}
        }
        if let ExprKind::Name(n) = &self.tree.expr(obj).kind
            && n == "Enum"
            && self.lookup(n).is_none()
        {
            self.error(field.span, format!("Roblox has no enum `{}`", field.text));
            return self.err_expr(span);
        }
        let o = self.expr(obj, None);
        let oty = self.p.expr(o).ty;
        self.member(field.span, Recv::Ty(oty));
        if oty == LIFETIME {
            return self.life_field(o, field, span);
        }
        let mut found = self.p.types.get(oty).clone();
        if let Ty::Tag(sid) = found {
            let def = &self.p.structs[sid as usize];
            if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == field.text) {
                let ty = def.fields[i].1;
                return self.p.add(TExprKind::Attr(o, sid, i as u32), ty, span);
            }
            let base = def.tag.unwrap();
            if api.member(base as usize, &field.text).is_none()
                && self.class_method(base, &field.text).is_none()
                && !method_old(base, &field.text)
            {
                self.no_tag_member(sid, field);
                return self.err_expr(span);
            }
            found = Ty::Class(base);
        }
        if let Ty::Kids(sid) = found {
            let def = &self.p.structs[sid as usize];
            if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == field.text) {
                let ty = def.fields[i].1;
                return self.p.add(TExprKind::Child(o, sid, i as u32), ty, span);
            }
            let base = def.children.unwrap();
            if api.member(base as usize, &field.text).is_none()
                && self.class_method(base, &field.text).is_none()
                && !method_old(base, &field.text)
            {
                self.no_tag_member(sid, field);
                return self.err_expr(span);
            }
            found = Ty::Class(base);
        }
        if let Ty::Class(c) = found
            && api.is_a(c as usize, api.class("Player").unwrap())
        {
            // `player.Character` is a `Character`: Roblox's own children are
            // looked at as `as?` does, so it is nil while one is missing.
            if field.text == "Character" && self.as_is != Some(field.span) {
                let model = self
                    .p
                    .types
                    .add(Ty::Class(api.class("Model").unwrap() as u32));
                let model = self.p.types.optional(model);
                let f = self
                    .p
                    .add(TExprKind::Field(o, field.text.as_str().into()), model, span);
                let sid = self.roblox_kids("Character");
                let ty = self.p.types.add(Ty::Kids(sid));
                let ty = self.p.types.optional(ty);
                return self.p.add(TExprKind::AsKids(f, sid), ty, span);
            }
            if api.member(c as usize, &field.text).is_none() {
                let sid = self.roblox_kids("Player");
                let def = &self.p.structs[sid as usize];
                if let Some(i) = def.fields.iter().position(|(n, _, _)| *n == field.text) {
                    let ty = def.fields[i].1;
                    return self.p.add(TExprKind::Child(o, sid, i as u32), ty, span);
                }
            }
        }
        if let Ty::Class(c) = found
            && api.member(c as usize, &field.text).is_none()
            && (self.class_method(c, &field.text).is_some() || method_old(c, &field.text))
        {
            self.method_read(obj, field);
            return self.err_expr(span);
        }
        match found {
            Ty::Class(c) => match api.member(c as usize, &field.text) {
                Some((_, Member::Prop { ty, .. })) => {
                    let ty = self.p.types.from_api(ty);
                    self.p
                        .add(TExprKind::Field(o, field.text.as_str().into()), ty, span)
                }
                Some((_, Member::Event(params))) => {
                    let many = params.last().is_some_and(|p| p.name == "...");
                    let ps = params[..params.len() - many as usize]
                        .iter()
                        .map(|p| self.p.types.from_api(&p.ty))
                        .collect();
                    let ty = self.p.types.add(Ty::Signal(ps, many));
                    self.p
                        .add(TExprKind::Field(o, field.text.as_str().into()), ty, span)
                }
                Some((_, Member::Method(_))) => {
                    self.error(
                        field.span,
                        format!(
                            "`{}` is a method: call it, `{}(...)`",
                            field.text, field.text
                        ),
                    );
                    self.err_expr(span)
                }
                Some((_, Member::Callback(_))) => {
                    self.callback(field.span, &field.text);
                    self.err_expr(span)
                }
                None => {
                    self.no_member_of(c as usize, field, obj);
                    self.err_expr(span)
                }
            },
            Ty::Data(d, args) => match api.datatypes[d as usize].fields.get(&field.text) {
                Some(t) => {
                    let env = data_env(d, &args);
                    let ty = self.p.types.from_api_in(t, &env);
                    self.p
                        .add(TExprKind::Field(o, field.text.as_str().into()), ty, span)
                }
                None => {
                    let dt = &api.datatypes[d as usize];
                    if dt.methods.contains_key(&field.text) {
                        self.error(
                            field.span,
                            format!("`{}` of {} is a method: call it", field.text, dt.name),
                        );
                        return self.err_expr(span);
                    }
                    let near = Self::nearest(&field.text, dt.fields.keys().map(String::as_str));
                    let mut diag =
                        Diagnostic::new(field.span, format!("{} has no `{}`", dt.name, field.text));
                    if let Some(near) = near {
                        diag = diag.did_you_mean(&near);
                    } else if let Some(luau) = &dt.luau {
                        diag = diag.help(format!("{} is {luau}", dt.name));
                    }
                    self.diags.push(diag);
                    self.err_expr(span)
                }
            },
            Ty::Struct(s, _) | Ty::Entity(s) => {
                if !self.open_field(s, field) {
                    return self.err_expr(span);
                }
                let def = &self.p.structs[s as usize];
                match def.fields.iter().find(|(n, _, _)| *n == field.text) {
                    Some(&(_, ty, _)) => {
                        let ty = self.of_args(oty, ty);
                        self.p
                            .add(TExprKind::Field(o, field.text.as_str().into()), ty, span)
                    }
                    None => {
                        let near = Self::nearest(
                            &field.text,
                            def.fields.iter().map(|(n, _, _)| n.as_str()),
                        );
                        let mut d = Diagnostic::new(
                            field.span,
                            format!("`{}` has no field `{}`", self.struct_called(s), field.text),
                        );
                        if let Some(near) = near {
                            d = d.did_you_mean(&near);
                        }
                        self.diags.push(d);
                        self.err_expr(span)
                    }
                }
            }
            Ty::List(_)
                if matches!(
                    field.text.as_str(),
                    "len"
                        | "push"
                        | "pop"
                        | "clear"
                        | "retain"
                        | "remove"
                        | "join"
                        | "first"
                        | "last"
                        | "contains"
                        | "any"
                        | "all"
                        | "count"
                        | "find"
                        | "least"
                        | "filter"
                        | "map"
                        | "enumerate"
                ) =>
            {
                self.error(
                    field.span,
                    format!(
                        "`{}` is a method of a list: call it, `{}(...)`",
                        field.text, field.text
                    ),
                );
                self.err_expr(span)
            }
            Ty::Optional(_) => {
                let through = self.may_be_nil == Some(span);
                let read = Some(field.text.as_str());
                if let Some((what, help)) = self.nil_note(o, Some(obj), read, through) {
                    let msg = format!(
                        "{what} may be nil ({}), so it has no `{}`",
                        self.name_of(oty),
                        field.text
                    );
                    let at = self.p.expr(o).span;
                    self.diags.push(Diagnostic::new(at, msg).help(help));
                }
                self.err_expr(span)
            }
            Ty::Error => self.err_expr(span),
            _ => {
                if let Some(d) = self.went_on(obj, field) {
                    self.diags.push(d);
                    return self.err_expr(span);
                }
                let msg = format!("{} has no field `{}`", self.name_of(oty), field.text);
                let d = Diagnostic::new(field.span, msg);
                let d = self.no_such_field(d, obj, oty, field, span);
                self.diags.push(d);
                self.err_expr(span)
            }
        }
    }

    fn if_(
        &mut self,
        cond: &Cond,
        then: &tree::Block,
        els: Option<&Else>,
        hint: Option<TypeId>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        // As a statement, the branches give no value; as a value, both must
        // give one.
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        match cond {
            Cond::Expr(c) => {
                let test = self.expr_to(*c, BOOL);
                let (yes, no) = self.told_by(*c);
                let (then_b, then_end) = self.one_way(yes, |c| c.block(then, want));
                let (els_b, els_end) = self.one_way(no, |c| c.else_block(els, hint, as_value));
                self.ways_met(vec![then_end, els_end]);
                self.finish_if(test, None, then_b, els_b, as_value, span)
            }
            Cond::Let(pat, value) => {
                let v = self.expr(*value, None);
                // `if let near = near`: where it isn't there, the `else`
                // runs, so past an `else` that leaves, the name is sure.
                let mut told = self.there(*value);
                told.retain(|t| matches!(t, sure::Told::Sure(_)));
                let e = self.if_let(
                    *pat,
                    (v, Some(*value)),
                    told,
                    then,
                    els,
                    hint,
                    as_value,
                    span,
                );
                if els.is_none() {
                    self.case_inside(e);
                }
                e
            }
        }
    }

    /// `if let x = v { ... }`, with `v` already checked: the block runs with
    /// its value when there is one. `for` over a struct with `next` is a
    /// loop of these.
    #[allow(clippy::too_many_arguments)]
    fn if_let(
        &mut self,
        pat_id: tree::PatId,
        (v, from): (TExprId, Option<ExprId>),
        told: Vec<sure::Told>,
        then: &tree::Block,
        els: Option<&Else>,
        hint: Option<TypeId>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        let vty = self.p.expr(v).ty;
        if self.is_case_pat(pat_id, vty) {
            return self.if_case(pat_id, (v, from), told, then, els, hint, as_value, span);
        }
        if !self.p.types.is_optional(vty) && vty != ERROR {
            let msg = format!(
                "`if let` needs a value that may be nil, and this is {}",
                self.name_of(vty)
            );
            let at = self.p.expr(v).span;
            let sure = matches!(self.p.expr(v).kind, TExprKind::Local(l) if self.is_sure(l));
            self.diags.push(if let (true, Some(from)) = (sure, from) {
                let name = self.text_of(from);
                Diagnostic::new(
                    at,
                    format!("`{name}` is there already: it was tested before this"),
                )
                .help(format!(
                    "take the `if let` away, and read `{name}` as it is"
                ))
            } else {
                Diagnostic::new(at, msg).help("use `let` and `if`")
            });
        }
        let inner = self.p.types.strip_optional(vty);
        let pat = self.tree.pat(pat_id);
        let name = match &pat.kind {
            PatKind::Name(n) if n != "_" => n.clone(),
            // `if let (a, b) = f()`: the tuple in a name of its own,
            // taken apart at the start of the block; a struct's the same.
            _ if self.takes_apart(pat_id) => {
                self.scopes.push(HashMap::default());
                let whole = self.parts_local(pat_id, inner);
                let mut parts = Block {
                    stmts: Vec::new(),
                    tail: None,
                };
                let pspan = pat.span;
                self.take_apart(pat_id, whole, Side::Both, pspan, &mut parts);
                let (mut b, then_end) = self.one_way(told, |c| c.block(then, want));
                self.scopes.pop();
                parts.stmts.append(&mut b.stmts);
                b.stmts = parts.stmts;
                let (els_b, els_end) =
                    self.one_way(Vec::new(), |c| c.else_block(els, hint, as_value));
                self.ways_met(vec![then_end, els_end]);
                return self.finish_if(v, Some(whole), b, els_b, as_value, span);
            }
            _ => {
                self.planned(pat.span, "this pattern after `if let`");
                return self.err_expr(span);
            }
        };
        self.scopes.push(HashMap::default());
        let l = self.new_local(&name, inner, false, pat.span);
        let (b, then_end) = self.one_way(told, |c| c.block(then, want));
        self.scopes.pop();
        let (els_b, els_end) = self.one_way(Vec::new(), |c| c.else_block(els, hint, as_value));
        self.ways_met(vec![then_end, els_end]);
        self.finish_if(v, Some(l), b, els_b, as_value, span)
    }

    /// Whether an `if let` asks for a case: `Down(until)`, or a name that
    /// is one of the value's cases.
    fn is_case_pat(&self, pat: tree::PatId, ty: TypeId) -> bool {
        let of = match self.p.types.get(self.p.types.strip_optional(ty)) {
            Ty::OwnEnum(e, _) => Some(*e),
            _ => None,
        };
        let known = |n: &str| {
            of.is_some_and(|e| self.p.enums[e as usize].cases.iter().any(|c| c.name == n))
        };
        match &self.tree.pat(pat).kind {
            PatKind::Name(n) => known(n),
            PatKind::Case { path, .. } => {
                path.last().is_some_and(|n| known(&n.text)) || self.struct_pat(pat).is_none()
            }
            _ => false,
        }
    }

    /// `if let Down(until) = man.doing { ... }`: a `match` with that case's
    /// arm, and the `else` for every other value, a missing one too.
    #[allow(clippy::too_many_arguments)]
    fn if_case(
        &mut self,
        pat_id: tree::PatId,
        (v, from): (TExprId, Option<ExprId>),
        told: Vec<sure::Told>,
        then: &tree::Block,
        els: Option<&Else>,
        hint: Option<TypeId>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        let vty = self.p.expr(v).ty;
        let pat = self.tree.pat(pat_id);
        let inner = self.p.types.strip_optional(vty);
        let kind = self.p.types.get(inner).clone();
        match &kind {
            Ty::Error => return self.err_expr(span),
            Ty::OwnEnum(e, _) => {
                let empty = |n: &str| {
                    let def = &self.p.enums[*e as usize];
                    let case = def.cases.iter().find(|c| c.name == n);
                    case.is_some_and(|c| c.fields.is_empty())
                };
                let known = |n: &str| {
                    let cases = &self.p.enums[*e as usize].cases;
                    cases.iter().any(|c| c.name == n)
                };
                let name = match &pat.kind {
                    PatKind::Name(n) => Some(n.clone()),
                    PatKind::Case { path, args: None } => path.last().map(|n| n.text.clone()),
                    PatKind::Case {
                        path,
                        args: Some(args),
                    } => {
                        let blank = |&a: &tree::PatId| matches!(&self.tree.pat(a).kind, PatKind::Name(n) if n == "_");
                        path.last()
                            .map(|n| n.text.clone())
                            .filter(|n| empty(n) || known(n) && args.iter().all(blank))
                    }
                    _ => None,
                };
                if let (Some(n), Some(from)) = (name, from) {
                    let ask = if self.p.enums[*e as usize].has_data() {
                        "is"
                    } else {
                        "=="
                    };
                    let new = format!("{} {ask} .{n}", self.text_of(from));
                    let msg = if empty(&n) {
                        format!("`{n}` holds nothing to take out: ask for it with `{new}`")
                    } else {
                        format!("this takes nothing out of `{n}`: ask for it with `{new}`")
                    };
                    let word = self.tree.lets.get(&pat_id).copied().unwrap_or(pat.span);
                    self.diags
                        .push(Diagnostic::new(pat.span, msg).old_form(Fix::Replace {
                            title: format!("Write `{new}`"),
                            span: word.to(self.tree.expr(from).span),
                            text: new,
                        }));
                    return self.err_expr(span);
                }
            }
            Ty::Result(..) if inner == vty => {}
            _ => {
                let msg = format!(
                    "this is a case of an enum, and the value is {}",
                    self.name_of(vty)
                );
                self.error(pat.span, msg);
                return self.err_expr(span);
            }
        }
        self.scopes.push(HashMap::default());
        let outer = std::mem::take(&mut self.prelude);
        let outer_inner = std::mem::take(&mut self.inner);
        let outer_locals = std::mem::take(&mut self.inner_locals);
        let case = self.pattern(pat_id, inner, false);
        let tests = std::mem::replace(&mut self.inner, outer_inner);
        self.inner_locals = outer_locals;
        let prelude = std::mem::replace(&mut self.prelude, outer);
        let (pats, guard, within) = self.join_inner(vec![case], vec![tests], pat.span);
        let (mut body, then_end) = self.one_way(told, |c| c.block(then, want));
        body.stmts.splice(0..0, prelude);
        self.scopes.pop();
        let (els_b, els_end) = self.one_way(Vec::new(), |c| c.else_block(els, hint, as_value));
        self.ways_met(vec![then_end, els_end]);
        let e = self.finish_if(v, None, body, els_b, as_value, span);
        let TExprKind::If { then, els, .. } =
            std::mem::replace(&mut self.p.exprs[e as usize].kind, TExprKind::Nil)
        else {
            unreachable!("`finish_if` makes an `if`")
        };
        let arms = vec![
            Arm {
                pats,
                guard,
                body: then,
                within,
            },
            Arm {
                pats: vec![Pattern::Any],
                guard: None,
                body: els.unwrap_or_default(),
                within: None,
            },
        ];
        self.p.exprs[e as usize].kind = TExprKind::Match { scrutinee: v, arms };
        e
    }

    /// `if let Down(until) = man?.doing { ... }`, with no `else`: the case
    /// asked where the value is, so none is made only to be asked.
    fn case_inside(&mut self, e: TExprId) {
        let TExprKind::Match { scrutinee, .. } = self.p.expr(e).kind else {
            return;
        };
        let TExprKind::If {
            cond,
            bind: Some(l),
            then,
            els: Some(els),
        } = self.p.expr(scrutinee).kind.clone()
        else {
            return;
        };
        let (Some(t), Some(nil)) = (then.tail, els.tail) else {
            return;
        };
        if !then.stmts.is_empty() || !els.stmts.is_empty() || !self.is_nil(nil) {
            return;
        }
        let mut x = self.p.expr(e).clone();
        if let TExprKind::Match { scrutinee, .. } = &mut x.kind {
            *scrutinee = t;
        }
        let span = x.span;
        let asked = self.p.add(x.kind, x.ty, span);
        self.p.exprs[e as usize].kind = TExprKind::If {
            cond,
            bind: Some(l),
            then: Block {
                stmts: vec![TStmt::Expr { expr: asked, span }],
                tail: None,
            },
            els: None,
        };
    }

    /// The `else` of an `if`: a block, or an `if` of its own.
    fn else_block(
        &mut self,
        els: Option<&Else>,
        hint: Option<TypeId>,
        as_value: bool,
    ) -> Option<Block> {
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        match els {
            None => None,
            Some(Else::Block(b)) => Some(self.block(b, want)),
            Some(Else::If(e)) => {
                let told = self.told.len();
                let gone = std::mem::replace(&mut self.gone, false);
                let inner = match &self.tree.expr(*e).kind {
                    ExprKind::If { cond, then, els } => {
                        let s = self.tree.expr(*e).span;
                        self.if_(cond, then, els.as_ref(), hint, as_value, s)
                    }
                    _ => self.expr(*e, hint),
                };
                let gone = std::mem::replace(&mut self.gone, gone);
                let learned = self.told.split_off(told);
                self.left = (!gone).then_some(learned);
                Some(Block {
                    stmts: Vec::new(),
                    tail: Some(inner),
                })
            }
        }
    }

    /// An `if` made of its parts, given the type of a value when it is one.
    fn finish_if(
        &mut self,
        c: TExprId,
        bind: Option<LocalId>,
        then_b: Block,
        els_b: Option<Block>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        let mut then_b = then_b;
        let mut els_b = els_b;
        // Rich text beside a string: the string is shown as itself.
        if as_value
            && let Some(e) = els_b.as_mut()
            && let (Some(a), Some(b)) = (then_b.tail, e.tail)
        {
            let (at, bt) = (self.p.expr(a).ty, self.p.expr(b).ty);
            if at == STRING && bt == RICH {
                then_b.tail = Some(self.escaped(a));
            } else if at == RICH && bt == STRING {
                e.tail = Some(self.escaped(b));
            }
        }
        let ty = if as_value {
            let tt = self.block_type(&then_b);
            let et = match &els_b {
                Some(b) => self.block_type(b),
                None => {
                    let d = self.no_else(span);
                    self.diags.push(d);
                    ERROR
                }
            };
            match self.p.types.join(tt, et) {
                Some(t) => t,
                None => {
                    let msg = format!(
                        "the branches give different types: {} and {}",
                        self.name_of(tt),
                        self.name_of(et)
                    );
                    self.error(span, msg);
                    ERROR
                }
            }
        } else {
            UNIT
        };
        self.p.add(
            TExprKind::If {
                cond: c,
                bind,
                then: then_b,
                els: els_b,
            },
            ty,
            span,
        )
    }

    fn is_nil(&self, e: TExprId) -> bool {
        matches!(self.p.expr(e).kind, TExprKind::Nil)
    }

    fn block_type(&self, b: &Block) -> TypeId {
        match b.tail {
            Some(t) => self.p.expr(t).ty,
            None if self.ends_in_jump(b) => NEVER,
            None => UNIT,
        }
    }

    // ---- Operators ----

    /// `left ?? size - 2` is `left ?? (size - 2)`, and is as easily read as
    /// `(left ?? size) - 2`, which gives a number too. So brackets say which.
    fn ask_brackets(&mut self, a: ExprId, b: ExprId, span: Span) {
        let two = match &self.tree.expr(b).kind {
            ExprKind::Binary(op, ..) => *op != tree::BinOp::Coalesce,
            ExprKind::Is(..) | ExprKind::IsCase(..) => true,
            _ => false,
        };
        if !two || !self.tree.unbracketed.contains(&b) {
            return;
        }
        let (left, right) = (self.text_of(a), self.text_of(b));
        let new = format!("{left} ?? ({right})");
        // The other way to read it: the first value alone is the `??`'s. One
        // that binds looser than what holds it has brackets of its own.
        let rank = |e: ExprId| match &self.tree.expr(e).kind {
            ExprKind::Binary(op, l, _) => match op {
                tree::BinOp::Coalesce => None,
                tree::BinOp::Or => Some((0, *l)),
                tree::BinOp::And => Some((1, *l)),
                tree::BinOp::Range => Some((3, *l)),
                tree::BinOp::Add | tree::BinOp::Sub => Some((4, *l)),
                tree::BinOp::Mul | tree::BinOp::Div => Some((5, *l)),
                tree::BinOp::FloorDiv | tree::BinOp::Mod => Some((5, *l)),
                tree::BinOp::Pow => Some((6, *l)),
                _ => Some((2, *l)),
            },
            ExprKind::Is(l, ..) | ExprKind::IsCase(l, ..) => Some((2, *l)),
            _ => None,
        };
        let (mut first, mut least) = (b, 0);
        while let Some((r, left)) = rank(first).filter(|&(r, _)| r >= least) {
            (first, least) = (left, r);
        }
        let mut one = self.text_of(first);
        if right.starts_with('(') && !one.starts_with('(') {
            one = format!("({one})");
        }
        let rest = right.strip_prefix(&one).unwrap_or_default();
        let other = format!("({left} ?? {one}){rest}");
        self.diags.push(
            Diagnostic::new(
                span,
                format!("`??` takes all of `{right}`, so write its brackets: `{new}`"),
            )
            .help(format!("or `{other}`, if that is what is meant"))
            .old_form(Fix::Replace {
                title: format!("Write `{new}`"),
                span: self.tree.expr(b).span,
                text: format!("({right})"),
            }),
        );
    }

    fn binary(
        &mut self,
        op: tree::BinOp,
        a: ExprId,
        b: ExprId,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        use tree::BinOp as B;
        match op {
            B::Coalesce => {
                self.ask_brackets(a, b, span);
                let hint_a = hint.map(|t| self.p.types.optional(t));
                let from = a;
                let before = (self.diags.len(), self.p.exprs.len());
                let a = self.expr(a, hint_a);
                let aty = self.p.expr(a).ty;
                if let Some(inner) = self.nil_at_the_end(from, b, before, span) {
                    self.where_told(Vec::new(), |c| c.expr(b, Some(inner)));
                    return self.p.add(TExprKind::Error, aty, span);
                }
                if let Ty::Result(inner, _) = *self.p.types.get(aty) {
                    let b = self.where_told(Vec::new(), |c| c.expr(b, Some(hint.unwrap_or(inner))));
                    let bty = self.p.expr(b).ty;
                    let ty = match self.p.types.join(inner, bty) {
                        Some(t) => t,
                        None => {
                            let msg = format!(
                                "`??` gives {} or {}, which do not fit together",
                                self.name_of(inner),
                                self.name_of(bty)
                            );
                            self.error(span, msg);
                            ERROR
                        }
                    };
                    return self.p.add(TExprKind::OrElse(a, b), ty, span);
                }
                if !self.p.types.is_optional(aty) && aty != ERROR {
                    let text = self.text_of(from);
                    self.never_nil("??", a, from, span, text);
                }
                let inner = self.p.types.strip_optional(aty);
                let b = self.where_told(Vec::new(), |c| c.expr(b, Some(hint.unwrap_or(inner))));
                let bty = self.p.expr(b).ty;
                let ty = match self.p.types.join(inner, bty) {
                    Some(t) => t,
                    None => {
                        let msg = format!(
                            "`??` gives {} or {}, which do not fit together",
                            self.name_of(inner),
                            self.name_of(bty)
                        );
                        self.error(span, msg);
                        ERROR
                    }
                };
                self.p.add(TExprKind::Coalesce(a, b), ty, span)
            }
            B::And | B::Or => {
                let (yes, no) = self.told_by(a);
                let told = if op == B::And { yes } else { no };
                let (before, sides, how) = (self.diags.len(), (a, b), op);
                let a = self.expr_to(a, BOOL);
                let b = self.where_told(told, |c| c.expr_to(b, BOOL));
                if self.diags.len() > before && self.picks_a_value(before, how, sides, span) {
                    return self.err_expr(span);
                }
                let op = if op == B::And { BinOp::And } else { BinOp::Or };
                self.p.add(TExprKind::Binary(op, a, b), BOOL, span)
            }
            B::Eq | B::Ne => {
                let (a_tree, b_tree) = (a, b);
                let a = self.expr(a, None);
                let aty = self.p.expr(a).ty;
                if self.asks_case(op == B::Ne, a_tree, aty, b_tree, span) {
                    return self.err_expr(span);
                }
                let b = self.expr(b, Some(aty));
                let bty = self.p.expr(b).ty;
                if self.asks_case(op == B::Ne, b_tree, bty, a_tree, span) {
                    return self.err_expr(span);
                }
                if let Some(is) = self.same_case(op == B::Ne, (a, b_tree), b, span) {
                    return is;
                }
                if let Some(is) = self.same_case(op == B::Ne, (b, a_tree), a, span) {
                    return is;
                }
                if self.mixed_kinds(a, b) == Some(true) {
                    self.mixed_error(op.symbol(), a, b, span);
                    return self.err_expr(span);
                }
                let sure = |e: TExprId| match self.p.expr(e).kind {
                    TExprKind::Local(l) => self.is_sure(l),
                    _ => false,
                };
                let t = &self.p.types;
                if sure(a) && self.is_nil(b) || self.is_nil(a) && sure(b) {
                    let name = self.text_of(if self.is_nil(b) { a_tree } else { b_tree });
                    let way = if op == B::Ne { "holds" } else { "fails" };
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!("`{name}` is there already: it was tested before this"),
                        )
                        .help(format!("take the test out: it always {way}")),
                    );
                } else if !(t.fits(aty, bty) || t.fits(bty, aty)) {
                    let msg = format!(
                        "{} and {} are never equal",
                        self.name_of(aty),
                        self.name_of(bty)
                    );
                    let mut d = Diagnostic::new(span, msg);
                    if let Some(help) = self
                        .fit_help(b, b_tree, aty)
                        .or_else(|| self.fit_help(a, a_tree, bty))
                        .or_else(|| self.unquoted(b_tree, aty))
                        .or_else(|| self.unquoted(a_tree, bty))
                    {
                        d = d.help(help);
                    } else if self.is_nil(a) || self.is_nil(b) {
                        let there = if self.is_nil(b) { a_tree } else { b_tree };
                        let way = if op == B::Ne { "holds" } else { "fails" };
                        d = d.help(format!(
                            "`{}` is never nil, so take the test out: it always {way}",
                            self.text_of(there)
                        ));
                    }
                    self.diags.push(d);
                } else if matches!(t.get(t.strip_optional(aty)), Ty::Tuple(_))
                    && !self.is_nil(a)
                    && !self.is_nil(b)
                {
                    // `string.find(text, "#") != nil` asks only whether there
                    // is a tuple, which `!= nil` answers.
                    self.diags.push(
                        Diagnostic::new(span, "two tuples are compared value by value")
                            .help("take them apart first: `let (a, b) = pair`"),
                    );
                } else if let Ty::Result(ok, err) = t.get(aty).clone() {
                    let other = self.p.expr(b).ty;
                    let (ok2, err2) = match t.get(other) {
                        Ty::Result(o, e) => (*o, *e),
                        _ => (ok, err),
                    };
                    if ![ok, err, ok2, err2].iter().all(|&x| self.compared(x)) {
                        let name = self.name_of(aty);
                        self.diags.push(
                            Diagnostic::new(span, format!("two {name} values are compared with `match`"))
                                .help("`==` compares Results that hold numbers, strings, bools, Vector3s or cases that hold no values"),
                        );
                    }
                } else if let Ty::OwnEnum(e, _) = t.get(t.strip_optional(aty)).clone()
                    && self.p.enums[e as usize].has_data()
                {
                    if !self.is_nil(a) && !self.is_nil(b) {
                        let name = self.name_of(aty);
                        self.diags.push(
                            Diagnostic::new(span, format!("two {name} values are compared with `match`"))
                                .help("`is` asks which case one is, `goal is .Walking`, and `==` whether it is one written there, `goal == .Hitting(tree)`"),
                        );
                    }
                } else if let Some(d) = self.never_same(op == B::Ne, (a, a_tree), (b, b_tree), span)
                {
                    self.diags.push(d);
                }
                let op = if op == B::Eq { BinOp::Eq } else { BinOp::Ne };
                self.compare(op, a, b, span)
            }
            B::Lt | B::Le | B::Gt | B::Ge => {
                let (a_tree, b_tree) = (a, b);
                let a = self.expr(a, None);
                let b = self.expr(b, None);
                let (aty, bty) = (self.p.expr(a).ty, self.p.expr(b).ty);
                if let Some(mixed) = self.mixed_kinds(a, b) {
                    if !mixed {
                        return self.compare(cmp_op(op), a, b, span);
                    }
                    self.mixed_error(op.symbol(), a, b, span);
                    return self.err_expr(span);
                }
                let num = |t: &Ty| matches!(t, Ty::Int | Ty::Number | Ty::Error);
                let (aty0, bty0) = (aty, bty);
                let (aty, bty) = (self.p.types.base(aty), self.p.types.base(bty));
                let moment = |t: TypeId| t == MOMENT || t == ERROR;
                let ok = (num(self.p.types.get(aty)) && num(self.p.types.get(bty)))
                    || (aty == STRING && bty == STRING)
                    || (moment(aty) && moment(bty));
                if !ok && (aty == MOMENT || bty == MOMENT) {
                    let msg = format!(
                        "`{}` compares two moments, and these are {} and {}",
                        op.symbol(),
                        self.name_of(aty),
                        self.name_of(bty)
                    );
                    self.diags.push(Diagnostic::new(span, msg).help(
                        "a moment and seconds make a moment: `Moment.now() > started + 5`; two moments give the seconds between them: `ends - Moment.now()`",
                    ));
                } else if !ok {
                    let msg = format!(
                        "`{}` compares two numbers or two strings; these are {} and {}",
                        op.symbol(),
                        self.name_of(aty),
                        self.name_of(bty)
                    );
                    let d = Diagnostic::new(span, msg);
                    let d = self.compared_maybe(d, op.symbol(), (a_tree, aty0), (b_tree, bty0));
                    self.diags.push(d);
                }
                let op = match op {
                    B::Lt => BinOp::Lt,
                    B::Le => BinOp::Le,
                    B::Gt => BinOp::Gt,
                    _ => BinOp::Ge,
                };
                self.compare(op, a, b, span)
            }
            B::Range => {
                if let Some(d) = self.luau_join(a, b, span) {
                    self.diags.push(d);
                    return self.p.add(TExprKind::Error, STRING, span);
                }
                let from = self.diags.len();
                let (x, y) = (self.expr(a, None), self.expr(b, None));
                let joins = [x, y].iter().any(|&e| self.p.expr(e).ty == STRING);
                if joins || self.diags.len() > from {
                    if joins {
                        let d = self.joined_by_dots(&[a, b], span);
                        self.diags.push(d);
                    }
                    return self.p.add(TExprKind::Error, STRING, span);
                }
                self.diags.push(
                    Diagnostic::new(span, "a range as a value is planned, not built yet")
                        .help("a range, `a..b`, goes after `for x in`, or in `list[a..b]`"),
                );
                self.err_expr(span)
            }
            B::Add | B::Sub | B::Mul | B::Div | B::FloorDiv | B::Mod | B::Pow => {
                // Whole numbers divide as whole ones wherever the answer goes:
                // a `number` it is for would make one of an `if` with `nil`.
                let hint = hint.filter(|&t| self.p.types.strip_optional(t) != NUMBER);
                let a = self.expr(a, hint);
                let b = self.expr(b, hint);
                self.arith(op, a, b, span)
            }
        }
    }

    /// Arithmetic where a distinct type is met, `coins + 5`: amounts of
    /// one kind add and take away, and compare; one is scaled by a plain
    /// number, `coins * 2`; two of a kind divide into a plain number,
    /// `coins / price`. `None` when neither operand is one.
    fn distinct_arith(
        &mut self,
        op: tree::BinOp,
        a: TExprId,
        b: TExprId,
        span: Span,
    ) -> Option<TExprId> {
        use tree::BinOp as B;
        let (aty, bty) = (self.p.expr(a).ty, self.p.expr(b).ty);
        let t = &self.p.types;
        let (da, db) = (
            matches!(t.get(aty), Ty::Distinct(_)),
            matches!(t.get(bty), Ty::Distinct(_)),
        );
        if !da && !db {
            return None;
        }
        let (own, base) = if da {
            (aty, t.base(aty))
        } else {
            (bty, t.base(bty))
        };
        let top = match op {
            B::Add => BinOp::Add,
            B::Sub => BinOp::Sub,
            B::Mul => BinOp::Mul,
            B::Div => BinOp::Div,
            B::FloorDiv => BinOp::FloorDiv,
            B::Mod => BinOp::Mod,
            _ => BinOp::Pow,
        };
        // The type two plain operands of these types would give.
        let plain = |x: TypeId, y: TypeId| -> Option<TypeId> {
            match op {
                B::Div | B::Pow => Some(NUMBER),
                _ if x == INT && y == INT => Some(INT),
                _ => Some(NUMBER),
            }
        };
        // A number written out is plain where it scales, and of the kind
        // beside it where it adds: `coins * 2`, `coins + 5`.
        let (wa, wb) = (self.written_number(a), self.written_number(b));
        let ka = (da && !wa).then_some(aty);
        let kb = (db && !wb).then_some(bty);
        let plain_of = |x: TypeId, w: bool| if w { self.p.types.base(x) } else { x };
        let (pa, pb) = (plain_of(aty, wa), plain_of(bty, wb));
        let numeric = |x: TypeId| matches!(x, INT | NUMBER);
        let kept = |r: TypeId| if r == base { own } else { r };
        let ty = if base == STRING {
            let same = matches!((ka, kb), (Some(x), Some(y)) if x == y)
                || (ka.is_some() && matches!(self.p.expr(b).kind, TExprKind::String(_)))
                || (kb.is_some() && matches!(self.p.expr(a).kind, TExprKind::String(_)));
            if op == B::Add && same {
                return Some(
                    self.p
                        .add(TExprKind::Binary(BinOp::Join, a, b), STRING, span),
                );
            }
            None
        } else {
            match (op, ka, kb) {
                // Both written out, where one kind is wanted: `2 * 3`.
                (_, None, None) if wa && wb => plain(base, base).map(kept),
                // One written out where a kind is wanted, beside a plain
                // number: plain arithmetic, `(1 - share)`.
                (_, None, None) => {
                    let (pa, pb) = (self.p.types.base(aty), self.p.types.base(bty));
                    if !(numeric(pa) && numeric(pb)) {
                        return None;
                    }
                    let r = plain(pa, pb).unwrap_or(NUMBER);
                    let r = if op == B::Div || op == B::Pow || !(pa == INT && pb == INT) {
                        NUMBER
                    } else {
                        r
                    };
                    return Some(self.p.add(TExprKind::Binary(top, a, b), r, span));
                }
                (B::Add | B::Sub, Some(x), Some(y)) if x == y => Some(own),
                (B::Add | B::Sub, Some(_), None) if wb => Some(own),
                (B::Add | B::Sub, None, Some(_)) if wa => Some(own),
                (B::Mod, Some(x), Some(y)) if x == y => Some(own),
                // Scaled by a plain number: `coins * 2`, `2 * coins`,
                // `coins // 3`, `coins % 4`.
                (B::Mul, Some(_), None) if numeric(pb) => plain(base, pb).map(kept),
                (B::Mul, None, Some(_)) if numeric(pa) => plain(pa, base).map(kept),
                (B::Div | B::FloorDiv | B::Mod, Some(_), None) if numeric(pb) => {
                    plain(base, pb).map(kept)
                }
                // Two of a kind divide into how many times one goes in the
                // other: a plain number.
                (B::Div | B::FloorDiv, Some(x), Some(y)) if x == y => plain(base, base),
                (B::Pow, Some(_), None) => plain(base, pb),
                _ => None,
            }
        };
        let Some(ty) = ty else {
            let what = if da && db && aty == bty && op == B::Mul && !wa && !wb {
                format!(
                    "`*` on two {}: an amount is scaled by a plain number, `x * 2`",
                    self.name_of(aty)
                )
            } else if base == STRING {
                format!(
                    "`{}` does not work on {} and {}",
                    op.symbol(),
                    self.name_of(aty),
                    self.name_of(bty)
                )
            } else if da && db && aty == bty {
                format!(
                    "`{}` does not work on two {}",
                    op.symbol(),
                    self.name_of(aty)
                )
            } else if !da || wa {
                format!(
                    "`{}` on {} and {}: a plain number can't be {} by {}",
                    op.symbol(),
                    self.name_of(aty),
                    self.name_of(bty),
                    if op == B::Mod {
                        "taken modulo"
                    } else {
                        "divided"
                    },
                    self.name_of(bty)
                )
            } else {
                self.mixed_error(op.symbol(), a, b, span);
                return Some(self.err_expr(span));
            };
            let help = format!(
                "{} adds and takes away its own kind, is scaled by a plain number, and two of it divide into a plain number",
                self.name_of(own)
            );
            self.diags.push(Diagnostic::new(span, what).help(help));
            return Some(self.err_expr(span));
        };
        Some(self.p.add(TExprKind::Binary(top, a, b), ty, span))
    }

    /// `x as Coins`: an int made a distinct type made of ints, or one
    /// such type made another, as a game's own rule says; `coins as int`
    /// back. The same value, seen as another kind.
    fn as_kind(&mut self, value: ExprId, ty: tree::TypeId, span: Span) -> TExprId {
        let target = self.ty(ty);
        let v = self.expr(value, Some(target));
        let have = self.p.expr(v).ty;
        if target == ERROR || have == ERROR {
            return self.err_expr(span);
        }
        let t = &self.p.types;
        let (dt, dh) = (
            matches!(t.get(target), Ty::Distinct(_)),
            matches!(t.get(have), Ty::Distinct(_)),
        );
        if !dt && !dh {
            if matches!(self.p.types.get(target), Ty::Class(_)) {
                let d = self.as_class(value, target, span);
                self.diags.push(d);
                return self.err_expr(span);
            }
            let d = self.as_plain(value, have, target, span);
            self.diags.push(d);
            return self.err_expr(span);
        }
        let ok = if dt {
            t.fits(t.base(have), t.base(target))
        } else {
            t.fits(have, target)
        };
        if !ok {
            let msg = format!(
                "`as` makes {} from {}, and this is {}",
                self.name_of(target),
                self.name_of(t.base(if dt { target } else { have })),
                self.name_of(have)
            );
            let mut d = Diagnostic::new(span, msg);
            if t.base(target) == INT && t.fits(t.base(have), NUMBER) {
                d = d.help(format!(
                    "round it first: `math.round(x) as {}`",
                    self.name_of(target)
                ));
            }
            self.diags.push(d);
            return self.err_expr(span);
        }
        self.p.exprs[v as usize].ty = target;
        self.p.exprs[v as usize].span = span;
        v
    }

    /// Whether two operands meet a distinct type, `Coins`: `None` when
    /// neither is one, `Some(false)` when both are the same one or the other
    /// is written out, `Some(true)` when one would pass for the other, as an
    /// int or `Gems` beside `Coins`.
    fn mixed_kinds(&self, a: TExprId, b: TExprId) -> Option<bool> {
        let t = &self.p.types;
        let (aty, bty) = (
            t.strip_optional(self.p.expr(a).ty),
            t.strip_optional(self.p.expr(b).ty),
        );
        let (da, db) = (
            matches!(t.get(aty), Ty::Distinct(_)),
            matches!(t.get(bty), Ty::Distinct(_)),
        );
        if !da && !db {
            return None;
        }
        if aty == bty || aty == ERROR || bty == ERROR {
            return Some(false);
        }
        let written = |x: TExprId, other: TypeId| {
            (self.written_number(x) || matches!(self.p.expr(x).kind, TExprKind::String(_)))
                && t.fits(self.p.expr(x).ty, t.base(other))
        };
        let one_written = (da && !db && written(b, aty)) || (db && !da && written(a, bty));
        Some(!one_written)
    }

    /// One kind of number or string where another is: `coins + gems`,
    /// `coins > price` with `price` an int.
    fn mixed_error(&mut self, op: &str, a: TExprId, b: TExprId, span: Span) {
        let t = &self.p.types;
        let (aty, bty) = (
            t.strip_optional(self.p.expr(a).ty),
            t.strip_optional(self.p.expr(b).ty),
        );
        let msg = format!(
            "`{op}` on {} and {}: one would pass for the other",
            self.name_of(aty),
            self.name_of(bty)
        );
        let (own, plain) = if matches!(t.get(aty), Ty::Distinct(_)) {
            (aty, bty)
        } else {
            (bty, aty)
        };
        let help = if matches!(t.get(plain), Ty::Distinct(_)) {
            format!(
                "{} and {} are two kinds; say how one becomes the other: `(x * RATE) as {}`",
                self.name_of(own),
                self.name_of(plain),
                self.name_of(own)
            )
        } else {
            format!(
                "if this {} is {}, say so where it is made, `x as {}`, or give it the type `{}`",
                self.name_of(plain),
                self.name_of(own),
                self.name_of(own),
                self.name_of(own)
            )
        };
        self.diags.push(Diagnostic::new(span, msg).help(help));
    }

    /// A comparison of two checked values. A map's or set's `len()` compared
    /// with 0 asks whether it is empty, which needs no count of its keys.
    fn compare(&mut self, op: BinOp, a: TExprId, b: TExprId, span: Span) -> TExprId {
        let zero =
            |c: &Self, x: TExprId| matches!(c.p.expr(x).kind, TExprKind::Number(n) if n == 0.0);
        let counted = |c: &Self, x: TExprId| match c.p.expr(x).kind {
            TExprKind::MapLen(m) => Some(m),
            _ => None,
        };
        let empty = match (counted(self, a), counted(self, b), op) {
            (Some(m), _, BinOp::Eq) if zero(self, b) => Some((m, true)),
            (Some(m), _, BinOp::Ne | BinOp::Gt) if zero(self, b) => Some((m, false)),
            (_, Some(m), BinOp::Eq) if zero(self, a) => Some((m, true)),
            (_, Some(m), BinOp::Ne | BinOp::Lt) if zero(self, a) => Some((m, false)),
            _ => None,
        };
        match empty {
            Some((m, is)) => self.p.add(TExprKind::MapEmpty(m, is), BOOL, span),
            None => self.p.add(TExprKind::Binary(op, a, b), BOOL, span),
        }
    }

    /// `==` or `!=` with a list, map, set or plain struct made in place:
    /// `[:]`, `Point(...)`, `copy()`. `==` asks whether two are the same one,
    /// and nothing else is one just made, so `==` is always false.
    fn never_same(
        &self,
        ne: bool,
        (a, a_tree): (TExprId, ExprId),
        (b, b_tree): (TExprId, ExprId),
        span: Span,
    ) -> Option<Diagnostic> {
        let (made, kind, fresh, fresh_tree, other, other_tree) =
            if let Some((made, kind)) = self.new_table(b, b_tree) {
                (made, kind, b, b_tree, a, a_tree)
            } else {
                let (made, kind) = self.new_table(a, a_tree)?;
                (made, kind, a, a_tree, b, b_tree)
            };
        let (sym, outcome, asks) = if ne {
            ("!=", "true", "whether two are not the same")
        } else {
            ("==", "false", "whether two are the same")
        };
        let msg = format!("this is always {outcome}: {made}, and `{sym}` asks {asks} {kind}");
        let mut d = Diagnostic::new(span, msg);
        let both = self.new_table(other, other_tree).is_some();
        let fix = if both {
            None
        } else {
            self.same_fix(ne, other, other_tree, fresh, fresh_tree)
        };
        let help = match (&fix, self.p.types.get(self.p.expr(fresh).ty)) {
            (Some(fix), _) if self.is_empty_made(fresh) => {
                let maybe = self.p.types.is_optional(self.p.expr(other).ty);
                match (ne, maybe) {
                    (false, _) => format!("to ask whether it is empty: `{fix}`"),
                    (true, false) => format!("to ask whether it holds anything: `{fix}`"),
                    (true, true) => format!("to ask whether it isn't an empty one: `{fix}`"),
                }
            }
            (Some(fix), Ty::List(_)) => format!("to compare the items: `{fix}`"),
            (Some(fix), Ty::Map(..)) => format!("to compare the entries: `{fix}`"),
            (Some(fix), Ty::Set(_)) => format!("to compare the values: `{fix}`"),
            (Some(fix), _) => format!("to compare the fields: `{fix}`"),
            (None, Ty::List(_)) => "compare its `len()` and each item you mean".to_string(),
            (None, Ty::Map(..)) => "compare its `len()` and each entry you mean".to_string(),
            (None, Ty::Set(_)) => {
                "compare its `len()` and ask `has` of each value you mean".to_string()
            }
            (None, Ty::Struct(sid, _)) if self.could_be_value(*sid) => format!(
                "compare the fields you mean, or make `{kind}` a `value struct`, whose `==` compares values"
            ),
            (None, _) => "compare the fields you mean".to_string(),
        };
        d = d.help(help);
        if let Some(text) = fix {
            d = d.fix(Fix::Replace {
                title: format!("Change to `{text}`"),
                span,
                text,
            });
        }
        Some(d)
    }

    /// `list.contains(x)` or `set.has(x)` with a list, map, set or plain
    /// struct made in place, which nothing held is.
    fn never_held(&self, method: &str, v: TExprId, tree: ExprId, span: Span) -> Option<Diagnostic> {
        let (made, kind) = self.new_table(v, tree)?;
        let what = if method == "has" {
            "a value"
        } else {
            "an item"
        };
        let msg = format!(
            "this is always false: {made}, and `{method}` asks for {what} that is the same {kind}"
        );
        let value = match self.p.types.get(self.p.expr(v).ty) {
            Ty::Struct(sid, _) => self.could_be_value(*sid),
            _ => false,
        };
        let help = match (method, value) {
            ("has", true) => {
                format!("make `{kind}` a `value struct`, which a set holds by its values")
            }
            ("has", false) => {
                format!("a set holds a {kind} as the one it is, never by what it holds")
            }
            (_, true) => format!(
                "find it by what it holds with `find(|item| ...)`, or make `{kind}` a `value struct`, whose `==` compares values"
            ),
            _ => "find it by what it holds with `find(|item| ...)`".to_string(),
        };
        Some(Diagnostic::new(span, msg).help(help))
    }

    /// A list, map, set or plain struct made here, which nothing else is:
    /// what made it, as a message says it, and what it is (`map`, `Point`).
    fn new_table(&self, e: TExprId, tree: ExprId) -> Option<(String, String)> {
        let kind = match self.p.types.get(self.p.expr(e).ty) {
            Ty::List(_) => "list".to_string(),
            Ty::Map(..) => "map".to_string(),
            Ty::Set(_) => "set".to_string(),
            Ty::Struct(sid, _) => {
                let def = &self.p.structs[*sid as usize];
                if def.value || def.entity.is_some() {
                    return None;
                }
                def.name.clone()
            }
            _ => return None,
        };
        let text = self.text_of(tree);
        let short = text.chars().count() <= 24;
        let what = match &self.p.expr(e).kind {
            TExprKind::NewList(_) | TExprKind::NewMap(_) | TExprKind::NewSet(_) if !short => {
                return Some((format!("the {kind} written here is a new one"), kind));
            }
            TExprKind::NewList(_) | TExprKind::NewMap(_) | TExprKind::NewSet(_) => {
                format!("`{text}`")
            }
            TExprKind::NewStruct(..) => format!("`{kind}(...)`"),
            TExprKind::Static(f, _) if f == "table.clone" => "`copy()`".to_string(),
            TExprKind::ListFn(ListFn::Filter, ..) => "`filter`".to_string(),
            TExprKind::ListFn(ListFn::Map, ..) => "`map`".to_string(),
            TExprKind::Builtin(Builtin::SubList, _) => "`list[a..b]`".to_string(),
            _ => return None,
        };
        Some((format!("{what} makes a new {kind}"), kind))
    }

    /// Whether a plain struct could be a `value struct`: every field holds
    /// a value that never changes itself.
    fn could_be_value(&self, sid: StructId) -> bool {
        let def = &self.p.structs[sid as usize];
        !def.saved
            && !def.per_player
            && !def.asset
            && def.tag.is_none()
            && def.children.is_none()
            && def.input.is_none()
            && def.params.is_empty()
            && def.fields.iter().all(|(_, t, _)| self.fixed_value(*t))
    }

    /// Whether this is an empty list, map or set written out: `[]`, `[:]`,
    /// `Set([])`.
    fn is_empty_made(&self, e: TExprId) -> bool {
        match &self.p.expr(e).kind {
            TExprKind::NewList(items) => items.is_empty(),
            TExprKind::NewMap(entries) => entries.is_empty(),
            TExprKind::NewSet(list) => self.is_empty_made(*list),
            _ => false,
        }
    }

    /// The comparison meant by `==` with a list, map, set or struct made in
    /// place: `carried.len() == 0`, `spot.x == 1 and spot.y == 2`; `None`
    /// when it would be long, or what it holds isn't compared by value.
    fn same_fix(
        &self,
        ne: bool,
        other: TExprId,
        other_tree: ExprId,
        fresh: TExprId,
        fresh_tree: ExprId,
    ) -> Option<String> {
        let t = &self.p.types;
        let oty = self.p.expr(other).ty;
        let text = self.text_of(other_tree);
        let at = if self.postfix(other_tree) {
            text
        } else {
            format!("({text})")
        };
        if self.is_empty_made(fresh) {
            return Some(match (t.is_optional(oty), ne) {
                (false, false) => format!("{at}.len() == 0"),
                (false, true) => format!("{at}.len() > 0"),
                (true, false) => format!("{at}?.len() == 0"),
                (true, true) => format!("{at}?.len() != 0"),
            });
        }
        // Each part reads it again, so it must be a name or a field.
        if t.is_optional(oty) || !self.is_place(other_tree) {
            return None;
        }
        let by_value = |ty: TypeId| self.shown(ty);
        let mut parts = Vec::new();
        match (
            &self.tree.expr(fresh_tree).kind,
            t.get(t.strip_optional(oty)),
        ) {
            (ExprKind::List(items), Ty::List(item)) if by_value(*item) => {
                parts.push(format!("{at}.len() == {}", items.len()));
                for (i, x) in items.iter().enumerate() {
                    parts.push(format!("{at}[{}] == {}", i + 1, self.operand(*x)));
                }
            }
            (ExprKind::Map(entries), Ty::Map(_, value)) if by_value(*value) => {
                parts.push(format!("{at}.len() == {}", entries.len()));
                for (k, v) in entries {
                    let k = self.text_of(*k);
                    parts.push(format!("{at}[{k}] == {}", self.operand(*v)));
                }
            }
            (ExprKind::Call(_, args), Ty::Set(item)) if by_value(*item) => {
                let [arg] = args.as_slice() else {
                    return None;
                };
                let ExprKind::List(items) = &self.tree.expr(arg.value).kind else {
                    return None;
                };
                let mut each: Vec<String> = Vec::new();
                for x in items {
                    let x = self.text_of(*x);
                    if !each.contains(&x) {
                        each.push(x);
                    }
                }
                parts.push(format!("{at}.len() == {}", each.len()));
                parts.extend(each.iter().map(|x| format!("{at}.has({x})")));
            }
            (ExprKind::Call(_, args), Ty::Struct(sid, _)) => {
                let def = &self.p.structs[*sid as usize];
                if args.len() != def.fields.len() {
                    return None;
                }
                for a in args {
                    let name = a.name.as_ref()?;
                    let (_, ty, _) = def.fields.iter().find(|(n, _, _)| *n == name.text)?;
                    if !by_value(*ty) {
                        return None;
                    }
                    parts.push(format!("{at}.{} == {}", name.text, self.operand(a.value)));
                }
            }
            _ => return None,
        }
        let all = parts.join(" and ");
        let fix = if ne { format!("not ({all})") } else { all };
        (parts.len() <= 5 && fix.chars().count() <= 90).then_some(fix)
    }

    /// Whether an expression is a name or a field of one, which reads the
    /// same each time.
    fn is_place(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Name(_) | ExprKind::SelfValue => true,
            ExprKind::Field(o, _) => self.is_place(*o),
            _ => false,
        }
    }

    /// An expression's text, in parentheses when it would not stay whole
    /// on the right of `==`.
    fn operand(&self, e: ExprId) -> String {
        let text = self.text_of(e);
        let loose = match &self.tree.expr(e).kind {
            ExprKind::Binary(op, ..) => matches!(
                op,
                tree::BinOp::Coalesce
                    | tree::BinOp::Or
                    | tree::BinOp::And
                    | tree::BinOp::Eq
                    | tree::BinOp::Ne
                    | tree::BinOp::Lt
                    | tree::BinOp::Le
                    | tree::BinOp::Gt
                    | tree::BinOp::Ge
                    | tree::BinOp::Range
            ),
            ExprKind::Prefix(tree::PrefixOp::Not, _)
            | ExprKind::If { .. }
            | ExprKind::Match { .. }
            | ExprKind::Closure { .. } => true,
            _ => false,
        };
        if loose { format!("({text})") } else { text }
    }

    /// Arithmetic on two checked operands: numbers, strings joined with `+`,
    /// or Roblox data types where Roblox defines the operator.
    fn arith(&mut self, op: tree::BinOp, a: TExprId, b: TExprId, span: Span) -> TExprId {
        use tree::BinOp as B;
        let (aty, bty) = (self.p.expr(a).ty, self.p.expr(b).ty);
        if aty == ERROR || bty == ERROR {
            return self.err_expr(span);
        }
        if let Some(f) = self.op_method(aty, op.symbol(), 2) {
            return self.op_call(f, vec![a, b], span);
        }
        if let Some(e) = self.distinct_arith(op, a, b, span) {
            return e;
        }
        let top = match op {
            B::Add => BinOp::Add,
            B::Sub => BinOp::Sub,
            B::Mul => BinOp::Mul,
            B::Div => BinOp::Div,
            B::FloorDiv => BinOp::FloorDiv,
            B::Mod => BinOp::Mod,
            _ => BinOp::Pow,
        };
        let (ta, tb) = (self.p.types.get(aty).clone(), self.p.types.get(bty).clone());
        let ty = match (&ta, &tb) {
            (Ty::Int, Ty::Int) if matches!(op, B::Add | B::Sub | B::Mul | B::FloorDiv | B::Mod) => {
                if matches!(op, B::FloorDiv | B::Mod)
                    && matches!(self.p.expr(b).kind, TExprKind::Number(n) if n == 0.0)
                {
                    let s = self.p.expr(b).span;
                    self.diags.push(
                        Diagnostic::new(s, format!("an int `{}` by 0 has no answer", op.symbol()))
                            .help("an int is always a whole number; `/` gives a number, and inf for 0"),
                    );
                }
                Some(INT)
            }
            (Ty::Int | Ty::Number, Ty::Int | Ty::Number) => Some(NUMBER),
            // A moment and seconds make a moment; two moments, the seconds
            // between them.
            (Ty::Moment, Ty::Int | Ty::Number) if matches!(op, B::Add | B::Sub) => Some(MOMENT),
            (Ty::Int | Ty::Number, Ty::Moment) if op == B::Add => Some(MOMENT),
            (Ty::Moment, Ty::Moment) if op == B::Sub => Some(NUMBER),
            (Ty::Moment, _) | (_, Ty::Moment) => {
                let msg = format!(
                    "`{}` does not work on {} and {}",
                    op.symbol(),
                    self.name_of(aty),
                    self.name_of(bty)
                );
                self.diags.push(Diagnostic::new(span, msg).help(
                    "a moment and seconds make a moment, `Moment.now() + 5`; two moments give the seconds between them, `ends - Moment.now()`",
                ));
                return self.err_expr(span);
            }
            (Ty::String, Ty::String) if op == B::Add => {
                return self
                    .p
                    .add(TExprKind::Binary(BinOp::Join, a, b), STRING, span);
            }
            // Rich text joins rich text; a string beside it is shown as itself.
            (Ty::Rich | Ty::String, Ty::Rich | Ty::String) if op == B::Add => {
                let a = if aty == STRING { self.escaped(a) } else { a };
                let b = if bty == STRING { self.escaped(b) } else { b };
                return self.p.add(TExprKind::Binary(BinOp::Join, a, b), RICH, span);
            }
            _ => self.data_op(aty, op.symbol(), bty),
        };
        match ty {
            Some(ty) => self.p.add(TExprKind::Binary(top, a, b), ty, span),
            None => {
                let msg = if op == B::Add && (aty == STRING || bty == STRING) {
                    format!(
                        "`+` joins two strings or adds two numbers, and these are {} and {}",
                        self.name_of(aty),
                        self.name_of(bty)
                    )
                } else {
                    format!(
                        "`{}` does not work on {} and {}",
                        op.symbol(),
                        self.name_of(aty),
                        self.name_of(bty)
                    )
                };
                let mut d = Diagnostic::new(span, msg);
                if self.op_method(bty, op.symbol(), 2).is_some() {
                    d = d.help(format!(
                        "`{}` is {}'s own operator, so a {} goes first",
                        op.symbol(),
                        self.name_of(bty),
                        self.name_of(bty)
                    ));
                } else if let Some(owner) = self.owner_of(aty) {
                    let name = self.owner_name(owner).0;
                    d = d.help(format!(
                        "a struct or enum names its operators: `fn {}(self, other: {}) -> {name}` inside `{name}`",
                        op.symbol(),
                        self.name_of(bty)
                    ));
                }
                let of = |e: TExprId| self.written_at(self.p.expr(e).span);
                if op == B::Add && d.help.is_none() {
                    d = self.adds_to(d, aty, of(a));
                }
                if aty == STRING
                    && op == B::Mod
                    && let (Some(x), Some(y)) = (of(a), of(b))
                    && let Some(formatted) = self.formatted(x, y, span)
                {
                    d = formatted;
                } else if op == B::Add
                    && (aty == STRING || bty == STRING)
                    && let (Some(x), Some(y)) = (of(a), of(b))
                    // `line += 1` is a line, and no value.
                    && !self.tree.stmts.iter().any(|s| s.span == span)
                    && let Some(one) = self.as_one_string(&[x, y])
                {
                    d = d.help(format!("`{one}`")).fix(Fix::Replace {
                        title: format!("Write `{one}`"),
                        span,
                        text: one,
                    });
                } else if let (Some(x), Some(y)) = (of(a), of(b)) {
                    d = self.compared_maybe(d, op.symbol(), (x, aty), (y, bty));
                }
                self.diags.push(d);
                self.err_expr(span)
            }
        }
    }

    /// Whether a function named by an operator is where one can be: a
    /// struct's or an enum's method. Says why not.
    fn not_operator(&mut self, name: &tree::Name) -> bool {
        if !is_operator(&name.text) && name.text != "<" {
            return true;
        }
        self.diags.push(
            Diagnostic::new(
                name.span,
                format!("`fn {}` is a struct's or an enum's operator", name.text),
            )
            .help(format!(
                "write it inside the struct, with `self` first: `fn {}(self, other: Money) -> Money`",
                name.text
            )),
        );
        false
    }

    /// Whether an operator's method takes what its operator gives it, `self`
    /// and the value on its right (`self` alone for `-x`), and gives back a
    /// value. Says what it should be when not.
    fn operator_signature(&mut self, owner: &str, f: &tree::FnDecl, has_self: bool) -> bool {
        let op = &f.name.text;
        let shape = format!("`fn {op}(self, other: {owner}) -> {owner}`");
        let others = f.params.len().saturating_sub(1);
        let msg = if !has_self {
            Some(format!(
                "`{op}` is called on a `{owner}`, so it takes `self` first"
            ))
        } else if others > 1 || (others == 0 && op != "-") {
            Some(if op == "-" {
                "`-` takes `self` alone, for `-x`, or `self` and one value, for `a - b`".to_string()
            } else {
                format!("`{op}` takes `self` and one value, the one on its right")
            })
        } else if f.ret.is_none() {
            Some(format!("`{op}` gives back a value, after `->`"))
        } else if f.params.iter().any(|p| p.default.is_some() || p.many) {
            Some(format!("`{op}` takes exactly the value on its right"))
        } else {
            None
        };
        match msg {
            Some(m) => {
                self.diags.push(Diagnostic::new(f.name.span, m).help(shape));
                false
            }
            None => true,
        }
    }

    /// The struct or enum a value of `ty` is, if it is one of the game's.
    fn owner_of(&self, ty: TypeId) -> Option<Owner> {
        match *self.p.types.get(ty) {
            Ty::Struct(s, _) => Some(Owner::Struct(s)),
            Ty::OwnEnum(e, _) => Some(Owner::Enum(e)),
            _ => None,
        }
    }

    /// The method of a value's struct or enum that an operator names, `fn
    /// +(self, other: Money)`: one taking `values` values, `self` among them,
    /// so 1 for `-money` and 2 for `a + b`.
    fn op_method(&self, ty: TypeId, op: &str, values: usize) -> Option<FnId> {
        let owner = self.owner_of(ty)?;
        self.owner_methods(owner)
            .iter()
            .find(|(n, f)| n == op && self.p.fns[*f as usize].params.len() == values)
            .map(|(_, f)| *f)
    }

    /// An operator a struct or enum names, as a call of its method: `a + b`
    /// is `Money.+(a, b)`, each value after the first checked against its
    /// parameter.
    fn op_call(&mut self, f: FnId, values: Vec<TExprId>, span: Span) -> TExprId {
        let recv = self.p.expr(values[0]).ty;
        let func = &self.p.fns[f as usize];
        let (locals, ret) = (func.params.clone(), func.ret);
        let params: Vec<TypeId> = locals
            .iter()
            .map(|&l| self.of_args(recv, self.p.locals[l as usize].ty))
            .collect();
        let ret = self.of_args(recv, ret);
        for (&v, &want) in values.iter().zip(&params).skip(1) {
            self.expect(v, want);
        }
        let fty = self.p.types.add(Ty::Fn(params, ret));
        let fe = self.p.add(TExprKind::Fn(f), fty, span);
        self.p.add(TExprKind::Call(fe, values), ret, span)
    }

    /// An operator Roblox defines on its data types, such as `Vector3 * number`.
    fn data_op(&mut self, a: TypeId, op: &str, b: TypeId) -> Option<TypeId> {
        let api = api();
        for t in [a, b] {
            if let Ty::Data(d, _) = self.p.types.get(t).clone() {
                for (ta, o, tb, r) in &api.datatypes[d as usize].ops {
                    if o != op {
                        continue;
                    }
                    let (ta, tb) = (self.p.types.from_api(ta), self.p.types.from_api(tb));
                    if self.p.types.fits(a, ta) && self.p.types.fits(b, tb) {
                        return Some(self.p.types.from_api(r));
                    }
                }
            }
        }
        None
    }

    // ---- Calls ----

    fn call(&mut self, callee: ExprId, args: &[Arg], hint: Option<TypeId>, span: Span) -> TExprId {
        if let Some(d) = self.method_by_colon(args) {
            self.diags.push(d);
            return self.err_expr(span);
        }
        let e = self.call_of(callee, args, hint, span);
        for a in args.iter().filter(|a| a.spread) {
            if !self.spread_taken.remove(&a.value) {
                let at = self.tree.expr(a.value).span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        "`...` gives a list's values to a function that takes any number of them",
                    )
                    .help("as `fn total(prices: int...)`, called `total(list...)`"),
                );
            }
        }
        e
    }

    /// `list...` as the values of a `T...` parameter: a copy, so the
    /// function's list is its own, as when values are given one by one.
    fn spread_list(&mut self, v: TExprId) -> TExprId {
        if matches!(self.p.expr(v).kind, TExprKind::NewList(_)) {
            return v;
        }
        let (ty, span) = (self.p.expr(v).ty, self.p.expr(v).span);
        self.p.add(
            TExprKind::Static("table.clone".to_string(), vec![v]),
            ty,
            span,
        )
    }

    /// What a list type holds: `int` for `[int]`.
    fn list_elem(&self, ty: TypeId) -> TypeId {
        match self.p.types.get(ty) {
            Ty::List(e) => *e,
            _ => ERROR,
        }
    }

    fn call_of(
        &mut self,
        callee: ExprId,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let api = api();
        self.saw(callee);
        let c = self.tree.expr(callee);
        if let ExprKind::Case(name) = &c.kind {
            let want = hint.map(|t| self.p.types.strip_optional(t));
            return match want.map(|t| self.p.types.get(t).clone()) {
                Some(Ty::OwnEnum(e, _)) => self.new_case(e, name, Some(args), want, span),
                Some(Ty::Error) => self.err_expr(span),
                _ => {
                    let msg = format!(
                        "`.{}` needs to know its enum here: {}",
                        name.text,
                        self.whole_case(&name.text, "(...)")
                    );
                    self.error(span, msg);
                    for a in args {
                        self.expr(a.value, None);
                    }
                    self.err_expr(span)
                }
            };
        }
        if let ExprKind::Name(name) = &c.kind
            && let Some(Binding::Fn(f)) = self.lookup(name)
            && self.p.fns[f as usize].remote != Remote::No
        {
            return self.remote_call(f, callee, args, span);
        }
        if let ExprKind::Name(name) = &c.kind
            && let Some(Binding::Fn(f)) = self.lookup(name)
            && self.p.fns[f as usize].ruling.is_some()
        {
            self.saw(callee);
            return self.saved_ask(f, args, span);
        }
        if let ExprKind::Field(obj, method) = &c.kind
            && method.text == "GetState"
            && args.is_empty()
            && let ExprKind::Field(inner, action) = &self.tree.expr(*obj).kind
            && let ExprKind::Name(n) = &self.tree.expr(*inner).kind
            && let Some(Binding::Struct(sid)) = self.lookup(n)
            && self.p.structs[sid as usize].input.is_some()
        {
            self.saw(*inner);
            self.member(action.span, Recv::Struct(sid));
            self.action_member(method.span);
            let Some(i) = self.action_index(sid, action) else {
                return self.err_expr(span);
            };
            let ty = self.p.structs[sid as usize].fields[i as usize].1;
            return self.p.add(TExprKind::InputState(sid, i), ty, span);
        }
        if let ExprKind::Field(obj, method) = &c.kind
            && let ExprKind::Name(n) = &self.tree.expr(*obj).kind
            && let Some(Binding::Struct(sid)) = self.lookup(n)
            && self.p.structs[sid as usize].input.is_some()
        {
            self.saw(*obj);
            let msg = if method.text == "of" {
                format!(
                    "`{n}.of(player)` reads one action's state: `{n}.of(player).{}`",
                    self.p.structs[sid as usize]
                        .fields
                        .first()
                        .map_or("action", |f| f.0.as_str())
                )
            } else {
                format!("`{n}.{}` is an action; it is not called", method.text)
            };
            for a in args {
                self.expr(a.value, None);
            }
            self.error(span, msg);
            return self.err_expr(span);
        }
        if let ExprKind::Field(obj, method) = &c.kind
            && let ExprKind::Name(n) = &self.tree.expr(*obj).kind
            && (n == "int" || n == "number")
            && self.lookup(n).is_none()
        {
            return self.parse(n == "int", method, args, span);
        }
        if let ExprKind::Field(obj, method) = &c.kind
            && let ExprKind::Name(n) = &self.tree.expr(*obj).kind
        {
            self.saw(*obj);
            match self.lookup(n) {
                Some(Binding::Struct(sid)) => self.member(method.span, Recv::Struct(sid)),
                Some(Binding::Fn(f)) => self.member(method.span, Recv::Remote(f)),
                _ => {}
            }
            match self.lookup(n) {
                Some(Binding::Enum(e))
                    if self.p.enums[e as usize]
                        .methods
                        .iter()
                        .any(|(n, _)| *n == method.text) =>
                {
                    return self.enum_fn(e, callee, method, args, hint, span);
                }
                Some(Binding::Enum(_)) if method.text == "cases" => {
                    for a in args {
                        self.expr(a.value, None);
                    }
                    let whole = format!("{n}.cases");
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!("`{whole}` is every case of `{n}`, and isn't called"),
                        )
                        .help(format!("write `{whole}`"))
                        .fix(Fix::Replace {
                            title: format!("Write `{whole}`"),
                            span,
                            text: whole.clone(),
                        }),
                    );
                    return self.err_expr(span);
                }
                Some(Binding::Enum(e)) => return self.new_case(e, method, Some(args), hint, span),
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].tag.is_some() => {
                    return self.tag_call(sid, method, args, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].entity.is_some() => {
                    return self.entity_call(sid, method, args, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].per_player => {
                    if method.text == "reset" {
                        if !args.is_empty() {
                            self.error(span, format!("`{n}.reset()` takes no values"));
                            return self.err_expr(span);
                        }
                        return self.p.add(TExprKind::PlayerReset(sid), UNIT, span);
                    }
                    if method.text != "of" {
                        self.error(
                            method.span,
                            format!("a player struct has `{n}.of(player)`, `{n}.added` and `{n}.reset()`"),
                        );
                        return self.err_expr(span);
                    }
                    if args.len() != 1 || args[0].name.is_some() {
                        self.error(span, format!("`{n}.of` takes one value, the player"));
                        return self.err_expr(span);
                    }
                    let player = self
                        .p
                        .types
                        .add(Ty::Class(api.class("Player").unwrap() as u32));
                    let p = self.expr_to(args[0].value, player);
                    let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
                    let ty = self.p.types.optional(me);
                    return self.p.add(TExprKind::PlayerOf(sid, p), ty, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].asset => {
                    return self.asset_call(sid, method, args, None, span);
                }
                Some(Binding::Struct(sid)) if self.p.structs[sid as usize].saved => {
                    if method.text == "trade" {
                        return self.saved_trade(sid, n, args, span);
                    }
                    if method.text == "hold" {
                        return self.saved_hold(sid, n, args, span);
                    }
                    let save = method.text == "save";
                    if method.text != "of" && !save {
                        self.error(
                            method.span,
                            format!("a saved struct has `{n}.of(player)`, `{n}.save(player)`, `{n}.hold(player, until: body)`, `{n}.trade(a, b, |x, y| ...)`, `{n}.added`, `{n}.not_loaded` and, on a client, `{n}.mine`"),
                        );
                        return self.err_expr(span);
                    }
                    if args.len() != 1 || args[0].name.is_some() {
                        self.error(
                            span,
                            if save {
                                format!("`{n}.save` takes the player whose save is written now: `await {n}.save(player)`")
                            } else {
                                format!("`{n}.of` takes one value: the player, or a user id")
                            },
                        );
                        return self.err_expr(span);
                    }
                    let p = self.saved_user(args[0].value);
                    let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
                    let ty = self.p.types.optional(me);
                    if save {
                        return self.p.add(TExprKind::SavedSave(sid, p), BOOL, span);
                    }
                    return self.p.add(TExprKind::SavedOf(sid, p), ty, span);
                }
                Some(Binding::Struct(sid))
                    if self.p.structs[sid as usize].tag.is_none()
                        && self.p.structs[sid as usize].children.is_none() =>
                {
                    return self.struct_fn(sid, callee, method, args, hint, span);
                }
                Some(Binding::Alias(a)) if let Some((sid, ty)) = self.alias_struct(a) => {
                    self.member(method.span, Recv::Struct(sid));
                    if let Some(ty) = ty
                        && let Ty::Struct(_, given) = self.p.types.get(ty).clone()
                    {
                        let params = self.p.structs[sid as usize].params.clone();
                        self.of_alias = params.into_iter().zip(given).collect();
                    }
                    let made = self.struct_fn(sid, callee, method, args, hint, span);
                    self.of_alias.clear();
                    return made;
                }
                Some(Binding::Fn(f)) if self.p.fns[f as usize].product.is_some() => {
                    return self.buy(f, *obj, method, args, span);
                }
                Some(Binding::Fn(f))
                    if self.p.fns[f as usize].remote == Remote::Client
                        && method.text == "last"
                        && self.in_test =>
                {
                    return self.last_sent(f, args, span);
                }
                Some(Binding::Fn(f)) if self.p.fns[f as usize].remote == Remote::Client => {
                    if method.text != "all" {
                        self.error(
                            method.span,
                            format!("a client remote is called for one player, `{n}(player, ...)`, or for all, `{n}.all(...)`"),
                        );
                        return self.err_expr(span);
                    }
                    if self.p.fns[f as usize].ret != UNIT {
                        let msg = format!(
                            "`{n}` gives back a value, so a test asks one player for it, `await {n}(ana)`"
                        );
                        self.error(method.span, msg);
                        return self.err_expr(span);
                    }
                    let params: Vec<TypeId> = self.p.fns[f as usize]
                        .params
                        .iter()
                        .map(|&l| self.p.locals[l as usize].ty)
                        .collect();
                    let was = self.line_reader.replace(lines::Reader::All);
                    let values = self.args_to(&params, args, span);
                    self.line_reader = was;
                    return self.p.add(TExprKind::FireAll(f, values), UNIT, span);
                }
                _ => {}
            }
        }
        match &c.kind {
            ExprKind::Name(name)
                if self.lookup(name).is_none() && (name == "Ok" || name == "Err") =>
            {
                return self.result_case(name == "Ok", args, hint, span);
            }
            ExprKind::Name(name) if self.lookup(name).is_none() && name == "Set" => {
                return self.new_set(args, hint, span);
            }
            ExprKind::Name(name) if self.lookup(name).is_none() && name == "Lifetime" => {
                return self.new_life(args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none()
                    && self.in_test
                    && (name == "join" || name == "leave") =>
            {
                return self.play(name == "join", args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none() && self.in_test && name == "crash" =>
            {
                return self.crash(args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none() && self.in_test && name == "outage" =>
            {
                return self.outage(args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none()
                    && self.in_test
                    && matches!(name.as_str(), "press" | "hold" | "release" | "tilt") =>
            {
                let verb = match name.as_str() {
                    "press" => InputVerb::Press,
                    "hold" => InputVerb::Hold,
                    "release" => InputVerb::Release,
                    _ => InputVerb::Tilt,
                };
                return self.play_input(verb, args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none() && self.in_test && name == "pose" =>
            {
                return self.play_pose(args, span);
            }
            ExprKind::Name(name)
                if self.lookup(name).is_none()
                    && matches!(
                        name.as_str(),
                        "join"
                            | "leave"
                            | "press"
                            | "hold"
                            | "release"
                            | "tilt"
                            | "pose"
                            | "crash"
                            | "outage"
                    ) =>
            {
                let what = match name.as_str() {
                    "join" | "leave" => "plays a test player",
                    "crash" | "outage" => "stops a test's saves",
                    _ => "presses a test player's keys",
                };
                // A value may be `.Space`, which only `press` itself knows.
                self.diags.push(
                    Diagnostic::new(span, format!("`{name}` {what}, and goes in a `test`"))
                        .help(self.in_a_helper()),
                );
                return self.err_expr(span);
            }
            ExprKind::Name(name) if self.lookup(name).is_none() => {
                if name == "assert" {
                    let out = self.assert(args, span);
                    // It stops when the test fails, so past it the test held.
                    if let Some(a) = args.first() {
                        let (yes, _) = self.told_by(a.value);
                        self.told.extend(yes);
                    }
                    return out;
                }
                if let Some(b) = Builtin::ALL.into_iter().find(|b| b.name() == name) {
                    return self.builtin(b, args, span);
                }
                if let Some(&d) = api.datatype_index.get(name.as_str()) {
                    let dt = &api.datatypes[d];
                    let forms: Vec<&Sig> = dt
                        .constructors
                        .iter()
                        .filter(|(n, _)| n == "new")
                        .map(|(_, s)| s)
                        .collect();
                    if forms.is_empty() {
                        let mut ways: Vec<String> = dt
                            .constructors
                            .iter()
                            .map(|(n, _)| format!("`{name}.{n}(...)`"))
                            .collect();
                        ways.dedup();
                        let mut d =
                            Diagnostic::new(c.span, format!("`{name}` cannot be made this way"));
                        if !ways.is_empty() {
                            d = d.help(format!("it is made with {}", ways.join(" or ")));
                        }
                        self.diags.push(d);
                        return self.err_expr(span);
                    }
                    let path = format!("{name}.new");
                    let (args, ret) = self.sig_args(&path, &forms, args, span);
                    return self.p.add(TExprKind::Static(path, args), ret, span);
                }
                // A Luau module of the place that gives back a function.
                if let Some(lib) = self.pkg_lib(name)
                    && self.pkg_uses[self.cur].contains(&lib)
                    && let Some(&l) = api.library_index.get(lib.as_str())
                    && let Some(sig) = &api.libraries[l].call
                {
                    let (targs, ret) =
                        self.sig_args_in(&lib, &[sig], args, &HashMap::default(), hint, span);
                    return self.p.add(TExprKind::Static(lib, targs), ret, span);
                }
                if let Some(made) = self.global_call(name, c.span, args, span) {
                    return made;
                }
                if let Some(cl) = api.class(name) {
                    return self.new_instance(cl, args, span);
                }
            }
            ExprKind::Name(name) => match self.lookup(name) {
                Some(Binding::Struct(s)) => return self.new_struct(s, args, hint, span),
                Some(Binding::Alias(a)) => {
                    if let Some((s, ty)) = self.alias_struct(a) {
                        return self.new_struct(s, args, ty.or(hint), span);
                    }
                }
                _ => {}
            },
            ExprKind::OptField(obj, method) => {
                return self.opt_field(*obj, method, Some(args), span);
            }
            ExprKind::Field(obj, method) if matches!(&self.tree.expr(*obj).kind, ExprKind::Name(n) if n == "Moment" && self.lookup(n).is_none()) =>
            {
                return self.moment_call(method, args, span);
            }
            ExprKind::Field(obj, method) => {
                let space = self.space(*obj);
                match space {
                    Some(Space::Library(l)) => self.member(method.span, Recv::Library(l)),
                    Some(Space::DataType(d)) => self.member(method.span, Recv::DataType(d)),
                    _ => {}
                }
                match space {
                    Some(Space::Library(l)) => {
                        let lib = &api.libraries[l];
                        let forms: Vec<&Sig> = lib
                            .functions
                            .iter()
                            .filter(|(n, _)| *n == method.text)
                            .map(|(_, s)| s)
                            .collect();
                        let path = format!("{}.{}", lib.name, method.text);
                        if forms.is_empty() {
                            // A package's type of fields alone is made with them named.
                            if let Some(&d) = api.datatype_index.get(&path)
                                && lib.package
                                && api.datatypes[d].package
                                && api.datatypes[d].methods.is_empty()
                            {
                                return self.fields_table(&path, d, args, span);
                            }
                            return self.field(*obj, method, None, span);
                        }
                        if let Some(made) = self.fields_call(&path, &forms, args, span) {
                            return made;
                        }
                        let pattern = match (path.as_str(), args.get(1)) {
                            ("string.match" | "string.find", Some(a)) => {
                                match &self.tree.expr(a.value).kind {
                                    ExprKind::String(p) => Some(p.clone()),
                                    _ => None,
                                }
                            }
                            _ => None,
                        };
                        self.luau_texts(&path, args);
                        let (targs, mut ret) =
                            self.sig_args_in(&path, &forms, args, &HashMap::default(), hint, span);
                        if ret == NUMBER && self.whole_math(&path, &targs) {
                            ret = INT;
                        }
                        if ret == NUMBER
                            && let Some(kind) = self.kept_kind(&path, &targs)
                        {
                            ret = kind;
                        }
                        if path == "string.match" || path == "string.find" {
                            ret = self.pattern_result(&path, pattern.as_deref(), args.len());
                        }
                        if path == "string.gmatch" && self.looped != Some(span) {
                            self.unwalked_matches(args, &targs, span);
                            return self.err_expr(span);
                        }
                        let args = targs;
                        return self.p.add(TExprKind::Static(path, args), ret, span);
                    }
                    Some(Space::DataType(d)) => {
                        let dt = &api.datatypes[d];
                        let forms: Vec<&Sig> = dt
                            .constructors
                            .iter()
                            .chain(&dt.statics)
                            .filter(|(n, _)| *n == method.text)
                            .map(|(_, s)| s)
                            .collect();
                        if forms.is_empty() {
                            let near = Self::nearest(
                                &method.text,
                                dt.constructors
                                    .iter()
                                    .chain(&dt.statics)
                                    .map(|(n, _)| n.as_str()),
                            );
                            let mut d = Diagnostic::new(
                                method.span,
                                format!("`{}` has no function `{}`", dt.name, method.text),
                            );
                            if let Some(near) = near {
                                d = d.did_you_mean(&near);
                            }
                            self.diags.push(d);
                            return self.err_expr(span);
                        }
                        let path = format!("{}.{}", dt.name, method.text);
                        let (args, ret) = self.sig_args(&path, &forms, args, span);
                        return self.p.add(TExprKind::Static(path, args), ret, span);
                    }
                    Some(Space::Enums | Space::Enum(_)) => {
                        self.error(c.span, "an enum item cannot be called");
                        return self.err_expr(span);
                    }
                    None => {}
                }
                return self.method(*obj, method, args, hint, span);
            }
            _ => {}
        }
        if let ExprKind::Name(name) = &c.kind
            && let Some(Binding::Fn(f)) = self.lookup(name)
        {
            return self.fn_call(f, None, c.span, args, hint, span);
        }
        let f = self.expr(callee, None);
        let fty = self.p.expr(f).ty;
        match self.p.types.get(fty).clone() {
            Ty::Fn(params, ret) => self.call_value(f, &params, ret, args, "this", span),
            // A block, run to its end: `await turn()`.
            Ty::Block(params) => self.call_value(f, &params, UNIT, args, "this block", span),
            Ty::Error => self.err_expr(span),
            _ => {
                let msg = format!("this is {}, which cannot be called", self.name_of(fty));
                let s = self.p.expr(f).span;
                self.error(s, msg);
                self.err_expr(span)
            }
        }
    }

    /// `Lifetime()`, which ends when code says so, or `Lifetime(within: x)`,
    /// which ends with `x` too: an Instance when it is destroyed, or a
    /// lifetime when it ends.
    fn new_life(&mut self, args: &[Arg], span: Span) -> TExprId {
        let mut within = None;
        let mut ok = true;
        for (i, a) in args.iter().enumerate() {
            let named_ok = a.name.as_ref().is_none_or(|n| n.text == "within");
            if i > 0 || !named_ok {
                self.expr(a.value, None);
                ok = false;
                continue;
            }
            let w = self.expr(a.value, None);
            let ty = self.p.expr(w).ty;
            if !matches!(
                self.p.types.get(ty),
                Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) | Ty::Lifetime | Ty::Error
            ) {
                let msg = format!(
                    "a lifetime is within an Instance, which ends it when destroyed, or another `Lifetime`, and this is {}",
                    self.name_of(ty)
                );
                let at = self.p.expr(w).span;
                let d = Diagnostic::new(at, msg);
                let d = if matches!(self.p.types.get(ty), Ty::Optional(_)) {
                    d.help(format!(
                        "it may be nil: name it first, as in `{}`",
                        self.sure_line("arena", "x")
                    ))
                } else {
                    d
                };
                self.diags.push(d);
            }
            within = Some(w);
        }
        if !ok {
            self.diags.push(
                Diagnostic::new(span, "`Lifetime` takes nothing, or what it is within")
                    .help("`Lifetime()` ends when code says so; `Lifetime(within: arena)` ends with `arena` too"),
            );
            return self.err_expr(span);
        }
        self.p.add(
            TExprKind::Static("rivet_life".into(), within.into_iter().collect()),
            LIFETIME,
            span,
        )
    }

    /// `Moment.now()`: now on the game's clock, which the server and every
    /// client agree on.
    fn moment_call(&mut self, method: &tree::Name, args: &[Arg], span: Span) -> TExprId {
        for a in args {
            self.expr(a.value, None);
        }
        if method.text != "now" {
            self.diags.push(
                Diagnostic::new(method.span, format!("`Moment` has no `{}`", method.text))
                    .help("`Moment.now()` is now; a moment later is `Moment.now() + 5`"),
            );
            return self.err_expr(span);
        }
        if !args.is_empty() {
            self.error(span, "`Moment.now()` takes no values");
            return self.err_expr(span);
        }
        self.p.add(
            TExprKind::Static("rivet_now".into(), Vec::new()),
            MOMENT,
            span,
        )
    }

    /// A method an `impl` adds to a Roblox class, read as a value: it is
    /// called, `pad.players()`. `pad.players` was Rivet's own member of a
    /// part before the framework's `impl BasePart` gave it.
    fn method_read(&mut self, obj: ExprId, field: &tree::Name) {
        let written = crate::syntax::print::print_expr(self.tree, obj);
        let mut d = Diagnostic::new(
            field.span,
            format!(
                "`{}` is a method: `{written}.{}()` calls it",
                field.text, field.text
            ),
        );
        let now = match field.text.as_str() {
            "players" => Some(format!(
                "who is in a part is a call now, `{written}.players()`: it works them out each time"
            )),
            "playing" => Some(format!(
                "who can play is a call now, `{written}.playing()`: a new list each time"
            )),
            "life" => Some(format!(
                "a player's life is a call now, `{written}.life()`: the life of their character now, or `nil`"
            )),
            _ => None,
        };
        if let Some(now) = now {
            d = Diagnostic::new(field.span, now).old_form(Fix::Replace {
                title: format!("Write `{written}.{}()`", field.text),
                span: field.span,
                text: format!("{}()", field.text),
            });
        }
        self.diags.push(d);
    }

    /// `life.ended`: the event `on` runs a block on once the lifetime ends.
    fn life_field(&mut self, o: TExprId, field: &tree::Name, span: Span) -> TExprId {
        if field.text != "ended" {
            let mut d =
                Diagnostic::new(field.span, format!("a `Lifetime` has no `{}`", field.text));
            if field.text == "end" {
                d = d.help("call it: `life.end()`");
            } else {
                d = d
                    .help("it has `life.end()`, and `on life.ended { }` runs a block when it ends");
            }
            self.diags.push(d);
            return self.err_expr(span);
        }
        // The lifetime itself, as an event: `on` connects to it.
        let x = self.p.expr(o).clone();
        let ty = self.p.types.add(Ty::Signal(Vec::new(), false));
        self.p.add(x.kind, ty, span)
    }

    /// `life.end()`: ends what is tied to the lifetime, last tied first.
    fn life_method(&mut self, o: TExprId, name: &tree::Name, args: &[Arg], span: Span) -> TExprId {
        for a in args {
            self.expr(a.value, None);
        }
        if name.text != "end" {
            let msg = format!("a `Lifetime` has no method `{}`", name.text);
            self.diags
                .push(Diagnostic::new(name.span, msg).help(
                    "it has `life.end()`, and `on life.ended { }` runs a block when it ends",
                ));
            return self.err_expr(span);
        }
        if !args.is_empty() {
            self.error(span, "`end` takes no values: `life.end()`");
            return self.err_expr(span);
        }
        if let TExprKind::Local(l) = self.p.expr(o).kind
            && self.callers_lives.contains(&l)
        {
            let name = self.p.locals[l as usize].name.clone();
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{name}` is what the call's `until` gave: it is the caller's, and ends when theirs does"),
                )
                .help(format!("to end something sooner, make a lifetime of its own within it: `let mine = Lifetime(within: {name})`")),
            );
            return self.err_expr(span);
        }
        self.p.add(
            TExprKind::Static("rivet_life_end".into(), vec![o]),
            UNIT,
            span,
        )
    }

    /// A call of one of Roblox's global functions that a game calls: `time()`,
    /// the game's clock, and `require(module)`, what a ModuleScript gives
    /// back, as `any`. `tick()` is refused with what Roblox's docs say to use.
    fn global_call(
        &mut self,
        name: &str,
        callee: Span,
        args: &[Arg],
        span: Span,
    ) -> Option<TExprId> {
        match name {
            // `UserSettings()` is Roblox's global function, not the class made.
            "time" | "UserSettings" => {
                let Some(roblox::Global::Function(sig)) = api().globals.get(name) else {
                    return None;
                };
                let (args, ret) = self.sig_args(name, &[sig], args, span);
                Some(self.p.add(TExprKind::Static(name.into(), args), ret, span))
            }
            "tick" => {
                for a in args {
                    self.expr(a.value, None);
                }
                self.diags.push(
                    Diagnostic::new(
                        callee,
                        "`tick()` can be off by up to a second and differs between time zones, Roblox's docs say",
                    )
                    .help("`time()` is the game's clock; `os.clock()` times a stretch of code, and `DateTime.now()` gives the date"),
                );
                Some(self.err_expr(span))
            }
            "require" => {
                if args.len() != 1 || args[0].name.is_some() {
                    for a in args {
                        self.expr(a.value, None);
                    }
                    self.error(span, "`require` takes one value, the ModuleScript");
                    return Some(self.err_expr(span));
                }
                if let ExprKind::String(path) = &self.tree.expr(args[0].value).kind {
                    let at = self.tree.expr(args[0].value).span;
                    self.diags.push(
                        Diagnostic::new(at, "a Luau module named by its path is used with `use`")
                            .help(format!("`use \"{path}\" as name {{ fn ... }}`, with the functions the game calls")),
                    );
                    return Some(self.err_expr(span));
                }
                let module = api().class("ModuleScript").unwrap() as u32;
                let want = self.p.types.add(Ty::Class(module));
                let m = self.expr_to(args[0].value, want);
                Some(
                    self.p
                        .add(TExprKind::Static("require".into(), vec![m]), ANY, span),
                )
            }
            _ => None,
        }
    }

    /// The values of a call of function `f`, in the order of its parameters
    /// after the first `skip`: each given, in order or by its name, or the
    /// parameter's default. Named values follow the order the function
    /// names them, so they run in the order written. None after an error.
    fn arrange(
        &mut self,
        f: FnId,
        skip: usize,
        reserved: usize,
        args: &[Arg],
        span: Span,
    ) -> Option<Vec<Slot>> {
        let func = &self.p.fns[f as usize];
        let fname = func.name.clone();
        let end = func.params.len() - reserved;
        let names: Vec<String> = func.params[skip..end]
            .iter()
            .map(|&l| self.p.locals[l as usize].name.clone())
            .collect();
        let defaults: Vec<Option<TExprId>> = (skip..end)
            .map(|i| func.defaults.get(i).copied().flatten())
            .collect();
        // `prices: int...`, last: every value from its place on is one of it.
        let many = func.many.then(|| names.len() - 1);
        let mut slots: Vec<Option<Slot>> = vec![None; names.len()];
        let mut next = 0;
        let mut named = false;
        let mut ok = true;
        for (k, a) in args.iter().enumerate() {
            if let Some(m) = many
                && a.name.is_none()
                && !named
                && next >= m
            {
                let items = match slots[m].take() {
                    Some(Slot::Many(items)) => items,
                    _ => Vec::new(),
                };
                if a.spread {
                    if !items.is_empty() || k + 1 < args.len() {
                        let at = self.tree.expr(a.value).span;
                        let msg = format!(
                            "`...` gives a list's values as all of `{}`, so it is the only value given for it",
                            names[m]
                        );
                        self.diags.push(
                            Diagnostic::new(at, msg)
                                .help("make one list of them first, and give that: `all...`"),
                        );
                        ok = false;
                    }
                    self.spread_taken.insert(a.value);
                    slots[m] = Some(Slot::Spread(a.value));
                } else {
                    let mut items = items;
                    items.push(a.value);
                    slots[m] = Some(Slot::Many(items));
                }
                next = m + 1;
                continue;
            }
            if let (Some(m), Some(n)) = (many, &a.name)
                && n.text == names[m]
            {
                let msg = format!(
                    "`{}` takes any number of values, given in order, without its name",
                    n.text
                );
                self.diags.push(Diagnostic::new(n.span, msg).help(format!(
                    "`{fname}(1, 2, 3)`, or a list's values: `{fname}(list...)`"
                )));
                ok = false;
                continue;
            }
            match &a.name {
                None if named => {
                    let at = self.tree.expr(a.value).span;
                    self.diags.push(
                        Diagnostic::new(at, "a value after a named one is named too")
                            .help("values without names come first, in order"),
                    );
                    ok = false;
                }
                None if next >= names.len() => {
                    ok = false;
                    next += 1;
                }
                None => {
                    slots[next] = Some(Slot::Given(a.value));
                    next += 1;
                }
                Some(n) => {
                    named = true;
                    let Some(j) = names.iter().position(|m| *m == n.text) else {
                        let near = Self::nearest(&n.text, names.iter().map(String::as_str));
                        let mut d = Diagnostic::new(
                            n.span,
                            format!("`{fname}` has no value named `{}`", n.text),
                        );
                        if let Some(near) = near {
                            d = d.did_you_mean(&near);
                        }
                        self.diags.push(d);
                        ok = false;
                        continue;
                    };
                    if slots[j].is_some() {
                        self.error(n.span, format!("`{}` is given twice", n.text));
                        ok = false;
                    } else if j < next {
                        let after = &names[next - 1];
                        let msg = format!(
                            "`{}` goes before `{after}`: named values come in the order `{fname}` names them",
                            n.text
                        );
                        self.error(n.span, msg);
                        ok = false;
                    } else {
                        slots[j] = Some(Slot::Given(a.value));
                        next = j + 1;
                    }
                }
            }
        }
        let given = args.iter().filter(|a| a.name.is_none()).count();
        if given > names.len() && !named && many.is_none() {
            let n = names.len();
            let msg = format!(
                "`{fname}` takes {n} value{}, and is given {given}",
                if n == 1 { "" } else { "s" }
            );
            let d = Diagnostic::new(span, msg).help(self.takes(f, skip, end));
            self.diags.push(d);
            ok = false;
        }
        let mut missing = Vec::new();
        for (i, s) in slots.iter_mut().enumerate() {
            if s.is_none() && many == Some(i) {
                *s = Some(Slot::Many(Vec::new()));
            } else if s.is_none() {
                match defaults[i] {
                    Some(d) => *s = Some(Slot::Default(d)),
                    None => missing.push(format!("`{}`", names[i])),
                }
            }
        }
        if !missing.is_empty() && ok {
            let msg = if named || defaults.iter().any(Option::is_some) {
                format!("`{fname}` needs {}", missing.join(", "))
            } else {
                let n = names.len();
                format!(
                    "`{fname}` takes {n} value{}, and is given {given}",
                    if n == 1 { "" } else { "s" }
                )
            };
            let d = Diagnostic::new(span, msg).help(self.takes(f, skip, end));
            self.diags.push(d);
            ok = false;
        }
        if !ok {
            for a in args {
                self.expr(a.value, None);
            }
            return None;
        }
        Some(slots.into_iter().map(Option::unwrap).collect())
    }

    /// A call of a named function, given in order, by name or left to its
    /// defaults; with `recv`, a method, its struct first.
    fn fn_call(
        &mut self,
        f: FnId,
        recv: Option<TExprId>,
        callee_span: Span,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let skip = usize::from(recv.is_some());
        let passing = match &self.passing {
            Some(p) if p.call == span => self.passing.take(),
            _ => None,
        };
        let func = &self.p.fns[f as usize];
        let until = func.until;
        let block_param = func
            .params
            .len()
            .checked_sub(1 + usize::from(until))
            .filter(|&i| i >= skip)
            .filter(|&i| {
                let l = func.params[i];
                matches!(self.p.types.get(self.p.locals[l as usize].ty), Ty::Block(_))
            });
        let fname = func
            .name
            .rsplit('.')
            .next()
            .unwrap_or(&func.name)
            .to_string();
        let given_block = passing.as_ref().is_some_and(|p| p.block.is_some());
        if given_block && block_param.is_none() {
            let at = passing.as_ref().unwrap().block.as_ref().unwrap().1.span;
            self.diags.push(
                Diagnostic::new(at, format!("`{fname}` takes no block after its call"))
                    .help("a function given lines after its call names them last: `fn every(seconds: number, turn: block)`"),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        if let Some(u) = passing.as_ref().and_then(|p| p.until.as_ref())
            && !until
        {
            self.diags.push(
                Diagnostic::new(u.word.span, format!("`{fname}` starts nothing that lasts, so it takes no `until`"))
                    .help("a function that does says so after its values: `fn every(seconds: number, turn: block) until life`"),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        let reserved = usize::from(until) + usize::from(given_block);
        let Some(slots) = self.arrange(f, skip, reserved, args, span) else {
            return self.err_expr(span);
        };
        let func = &self.p.fns[f as usize];
        if recv.is_none() && !func.generics.is_empty() {
            return self.generic_call(f, callee_span, &slots, hint, span);
        }
        let ret = func.ret;
        let mut params: Vec<TypeId> = func
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        let mut ret = ret;
        if let Some(o) = recv {
            let oty = self.p.expr(o).ty;
            params = params.iter().map(|&t| self.of_args(oty, t)).collect();
            ret = self.of_args(oty, ret);
        }
        let mut values: Vec<TExprId> = recv.into_iter().collect();
        for (slot, &want) in slots.iter().zip(&params[skip..]) {
            values.push(match slot {
                Slot::Given(e) => self.expr_to(*e, want),
                Slot::Default(d) => *d,
                Slot::Many(items) => {
                    let elem = self.list_elem(want);
                    let vs = items.iter().map(|&e| self.expr_to(e, elem)).collect();
                    let at = items.first().map_or(span, |&e| self.tree.expr(e).span);
                    self.p.add(TExprKind::NewList(vs), want, at)
                }
                Slot::Spread(e) => {
                    let v = self.expr_to(*e, want);
                    self.spread_list(v)
                }
            });
        }
        if given_block {
            let (bparams, block) = passing.as_ref().unwrap().block.clone().unwrap();
            let want = params[block_param.unwrap()];
            let word = passing.as_ref().unwrap().word.clone();
            let b = self.passed_block(want, bparams.as_deref(), &block, &word);
            values.push(b);
        }
        if until {
            let written = match &passing {
                Some(p) if p.block.is_some() => format!("{} until arena {{ }}", p.written),
                Some(p) => format!("{} until arena", p.written),
                None => format!("{fname}(...) until arena"),
            };
            let life = self.call_life(
                &written,
                &fname,
                recv,
                passing.as_ref().and_then(|p| p.until.as_ref()),
                span,
            );
            values.push(life);
        }
        let fty = self.p.types.add(Ty::Fn(params, ret));
        let fe = self.p.add(TExprKind::Fn(f), fty, callee_span);
        self.p.add(TExprKind::Call(fe, values), ret, span)
    }

    /// The lines given after a call, as the `block` it takes: a function
    /// value that can wait, whose stop ends that run alone. It is given the
    /// block's values, and may name fewer.
    fn passed_block(
        &mut self,
        want: TypeId,
        params: Option<&[tree::Param]>,
        block: &tree::Block,
        word: &str,
    ) -> TExprId {
        let Ty::Block(types) = self.p.types.get(want).clone() else {
            return self.err_expr(block.span);
        };
        let given = params.unwrap_or(&[]);
        if given.len() > types.len() {
            let at = given[types.len()].name.span;
            self.error(
                at,
                format!(
                    "the block of `{word}` is given {} value{}",
                    types.len(),
                    if types.len() == 1 { "" } else { "s" }
                ),
            );
        }
        let mut locals = Vec::new();
        for (p, &ty) in given.iter().zip(&types) {
            if let Some(t) = p.ty {
                let written = self.ty(t);
                if !self.p.types.fits(ty, written) {
                    let at = self.tree.ty(t).span;
                    let msg = format!(
                        "`{}` is given {}, not {}",
                        p.name.text,
                        self.name_of(ty),
                        self.name_of(written)
                    );
                    self.error(at, msg);
                }
            }
            let l = self.p.locals.len() as LocalId;
            self.p.locals.push(Local {
                name: p.name.text.clone(),
                ty,
                mutable: false,
                span: p.name.span,
                side: Side::Both,
                made: Made::No,
            });
            self.names.defs.push((p.name.span, Sym::Local(l)));
            locals.push((l, p.name.text.clone()));
        }
        let body = self.handler(&locals, block, false);
        let params = locals.into_iter().map(|(l, _)| l).collect();
        self.p
            .blocks
            .insert(self.p.exprs.len() as TExprId, word.to_string());
        self.p
            .add(TExprKind::Closure { params, body }, want, block.span)
    }

    /// The `Lifetime` a call of a function that lasts `until` gives it: what
    /// its `until` names, as a `Lifetime`; with none, the Instance whose
    /// member it is, or at the top level one that never ends. Lines that can
    /// run more than once say `until`, or each run would start one more.
    fn call_life(
        &mut self,
        written: &str,
        fname: &str,
        recv: Option<TExprId>,
        until: Option<&tree::Until>,
        span: Span,
    ) -> TExprId {
        if let Some(u) = until {
            let o = self.until(u);
            return self.as_life(o);
        }
        if let Some(r) = recv
            && let Some(c) = self.p.types.class_of(self.p.expr(r).ty)
            && !api().classes[c as usize].service
            && api().classes[c as usize].name != "Workspace"
        {
            return self.as_life(r);
        }
        if !self.fns.last().unwrap().once {
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{fname}` lasts until its `until`, and these lines can run more than once: each run starts one more, and none is ever ended"),
                )
                .help(format!(
                    "say when it ends, as in `{written}`, or move it to the top level"
                )),
            );
        }
        self.p.add(
            TExprKind::Static("rivet_life".into(), Vec::new()),
            LIFETIME,
            span,
        )
    }

    /// What `until` names, as a `Lifetime`: an Instance's ends when it is
    /// destroyed.
    fn as_life(&mut self, o: TExprId) -> TExprId {
        let ty = self.p.expr(o).ty;
        match self.p.types.get(ty) {
            Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) => {
                let span = self.p.expr(o).span;
                self.p.add(
                    TExprKind::Static("rivet_life".into(), vec![o]),
                    LIFETIME,
                    span,
                )
            }
            _ => o,
        }
    }

    /// A call of a function value: a local, or a field that holds one.
    fn call_value(
        &mut self,
        f: TExprId,
        params: &[TypeId],
        ret: TypeId,
        args: &[Arg],
        what: &str,
        span: Span,
    ) -> TExprId {
        if let Some(a) = args.iter().find_map(|a| a.name.as_ref()) {
            self.error(
                a.span,
                "a function value's values have no names: give them in order",
            );
        }
        if args.len() != params.len() {
            let msg = format!(
                "{what} takes {} value{}, and is given {}",
                params.len(),
                if params.len() == 1 { "" } else { "s" },
                args.len()
            );
            self.error(span, msg);
        }
        let args = args
            .iter()
            .zip(params.iter().chain(std::iter::repeat(&ERROR)))
            .map(|(a, &t)| self.expr_to(a.value, t))
            .collect();
        self.p.add(TExprKind::Call(f, args), ret, span)
    }

    /// `signal.fire(1)`: a method of a struct, with the struct's types put
    /// in, or a field that holds a function, called.
    fn struct_method(
        &mut self,
        o: TExprId,
        sid: StructId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        let oty = self.p.expr(o).ty;
        let def = &self.p.structs[sid as usize];
        if let Some(&(_, fid)) = def.methods.iter().find(|(n, _)| *n == name.text) {
            self.names.uses.push((name.span, Sym::Fn(fid)));
            let func = &self.p.fns[fid as usize];
            if !func
                .params
                .first()
                .is_some_and(|&l| self.p.locals[l as usize].name == "self")
            {
                let msg = format!(
                    "`{}` has no `self`, so it is called on the struct's name: `{}.{}(...)`",
                    name.text, def.name, name.text
                );
                self.error(name.span, msg);
                for a in args {
                    self.expr(a.value, None);
                }
                return self.err_expr(span);
            }
            return self.fn_call(fid, Some(o), name.span, args, None, span);
        }
        if let Some(&(_, fty, _)) = def.fields.iter().find(|(n, _, _)| *n == name.text) {
            if !self.open_field(sid, name) {
                for a in args {
                    self.expr(a.value, None);
                }
                return self.err_expr(span);
            }
            let fty = self.of_args(oty, fty);
            if let Ty::Fn(params, ret) = self.p.types.get(fty).clone() {
                let fe = self.p.add(
                    TExprKind::Field(o, name.text.as_str().into()),
                    fty,
                    name.span,
                );
                let what = format!("`{}`", name.text);
                return self.call_value(fe, &params, ret, args, &what, span);
            }
            let msg = format!("`{}` is a field, not a method", name.text);
            self.error(name.span, msg);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        if name.text == "copy" {
            if !args.is_empty() {
                self.error(span, "`copy` takes no values: `state.copy()`");
                return self.err_expr(span);
            }
            return self.copy_of(o, span);
        }
        let def = &self.p.structs[sid as usize];
        let near = Self::nearest(
            &name.text,
            def.methods
                .iter()
                .map(|(n, _)| n.as_str())
                .chain(def.fields.iter().map(|(n, _, _)| n.as_str()))
                .chain(std::iter::once("copy")),
        );
        let mut d = Diagnostic::new(
            name.span,
            format!(
                "`{}` has no method `{}`",
                self.struct_called(sid),
                name.text
            ),
        );
        if def.saved && name.text == "save" {
            d = d.help(format!(
                "a save is written for its player: `await {}.save(player)`",
                def.name
            ));
        } else if let Some(near) = near {
            d = d.did_you_mean(&near);
        }
        self.diags.push(d);
        for a in args {
            self.expr(a.value, None);
        }
        self.err_expr(span)
    }

    /// `int.parse(text)` and `number.parse(text)`: the number a text writes,
    /// or nil.
    fn parse(&mut self, whole: bool, method: &tree::Name, args: &[Arg], span: Span) -> TExprId {
        let ty = if whole { "int" } else { "number" };
        if method.text != "parse" {
            self.diags.push(
                Diagnostic::new(method.span, format!("`{ty}` has no `{}`", method.text))
                    .help(format!("`{ty}.parse(text)` reads a number from text")),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        if args.len() != 1 || args[0].name.is_some() {
            self.error(
                span,
                format!("`parse` takes one value, the text: `{ty}.parse(text)`"),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        self.member(method.span, Recv::Number(whole));
        let text = self.expr_to(args[0].value, STRING);
        let (b, t) = if whole {
            (Builtin::ParseInt, INT)
        } else {
            (Builtin::ParseNumber, NUMBER)
        };
        let ty = self.p.types.optional(t);
        self.p.add(TExprKind::Builtin(b, vec![text]), ty, span)
    }

    /// `state.copy()`: a new struct, list, map or set holding the same
    /// values, which are not copied themselves. Luau's `table.clone`, which
    /// keeps every field however the struct is laid out.
    fn copy_of(&mut self, o: TExprId, span: Span) -> TExprId {
        let oty = self.p.expr(o).ty;
        if let Ty::Struct(sid, _) = *self.p.types.get(oty) {
            let def = &self.p.structs[sid as usize];
            let kind = if def.value {
                Some(
                    "a value struct's fields never change, so the one value serves wherever it goes",
                )
            } else if def.saved {
                Some("a saved struct is each player's own, and a copy would be saved nowhere")
            } else if def.per_player {
                Some("a player struct is each player's own, and a copy would be nobody's")
            } else {
                None
            };
            if let Some(why) = kind {
                let msg = format!("`{}` can't be copied: {why}", def.name);
                self.error(span, msg);
                return self.err_expr(span);
            }
        }
        self.p.add(
            TExprKind::Static("table.clone".to_string(), vec![o]),
            oty,
            span,
        )
    }

    /// `Coin.gold(5)`: a function inside a struct with no `self`, called on
    /// the struct's name.
    fn struct_fn(
        &mut self,
        sid: StructId,
        callee: ExprId,
        name: &tree::Name,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let def = &self.p.structs[sid as usize];
        let sname = def.name.clone();
        let found = def
            .methods
            .iter()
            .find(|(n, _)| *n == name.text)
            .map(|&(_, f)| f);
        let Some(fid) = found else {
            let near = Self::nearest(&name.text, def.methods.iter().map(|(n, _)| n.as_str()));
            // A default is worked out before any function of the game is known.
            let mut d = if self.in_defaults && def.methods.is_empty() {
                let msg = format!(
                    "a default can't call `{sname}.{}`, a function of this game",
                    name.text
                );
                Diagnostic::new(self.tree.expr(callee).span, msg).help(DEFAULT_READS)
            } else {
                Diagnostic::new(
                    name.span,
                    format!("`{sname}` has no function `{}`", name.text),
                )
            };
            if let Some(near) = near {
                d = d.did_you_mean(&near);
            }
            self.diags.push(d);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        };
        self.names.uses.push((name.span, Sym::Fn(fid)));
        let func = &self.p.fns[fid as usize];
        if func
            .params
            .first()
            .is_some_and(|&l| self.p.locals[l as usize].name == "self")
        {
            let lower = sname.to_lowercase();
            let msg = format!(
                "`{}` is called on a {sname}: `{lower}.{}(...)`",
                name.text, name.text
            );
            self.error(name.span, msg);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        let cspan = self.tree.expr(callee).span;
        self.fn_call(fid, None, cspan, args, hint, span)
    }

    /// Whether a `math` function gives a whole number here: `math.round`
    /// always, and `max`, `min`, `abs`, `clamp` and `sign` when every value
    /// given is an int.
    /// `math.max(coins, 5)`: the kind of number its values are, `Coins`,
    /// when each is of that kind or written out, for the functions that
    /// give back one of their values or its size.
    fn kept_kind(&self, path: &str, args: &[TExprId]) -> Option<TypeId> {
        if !matches!(path, "math.max" | "math.min" | "math.abs" | "math.clamp") {
            return None;
        }
        let t = &self.p.types;
        let kind = args
            .iter()
            .map(|&a| self.p.expr(a).ty)
            .find(|&ty| matches!(t.get(ty), Ty::Distinct(_)))?;
        args.iter()
            .all(|&a| self.p.expr(a).ty == kind || self.written_number(a))
            .then_some(kind)
    }

    fn whole_math(&self, path: &str, args: &[TExprId]) -> bool {
        match path {
            "math.round" => true,
            "math.max" | "math.min" | "math.abs" | "math.clamp" | "math.sign" => {
                !args.is_empty() && args.iter().all(|&a| self.p.expr(a).ty == INT)
            }
            _ => false,
        }
    }

    /// What the type a generic call must have says of its type parameters.
    /// Nothing, where the call gives back a `T` its values told: an `int`
    /// fits where a number goes, and is still whole.
    fn learn_from_use(
        &mut self,
        ret: TypeId,
        hint: Option<TypeId>,
        found: &mut HashMap<TypeId, TypeId>,
    ) {
        if let Some(h) = hint
            && !found.contains_key(&self.p.types.strip_optional(ret))
        {
            let _ = self.p.types.learn(ret, h, found);
        }
    }

    /// A call of a generic function. Its type parameters are learned from
    /// the values given, in order, then from the type the call must have;
    /// a function value given (`|c| c.weight`) is checked last, once the
    /// types it is given are known, and may teach the type it gives back.
    fn generic_call(
        &mut self,
        f: FnId,
        callee_span: Span,
        slots: &[Slot],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let func = &self.p.fns[f as usize];
        let (fname, generics, ret) = (func.name.clone(), func.generics.clone(), func.ret);
        let params: Vec<TypeId> = func
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        let mut found = std::mem::take(&mut self.of_alias);
        let mut values: Vec<Option<TExprId>> = vec![None; slots.len()];
        // A default is the parameter's own type, checked where it is written.
        let mut told: Vec<bool> = slots
            .iter()
            .map(|s| matches!(s, Slot::Default(_)))
            .collect();
        let closure =
            |this: &Self, e: ExprId| matches!(this.tree.expr(e).kind, ExprKind::Closure { .. });
        // Values first, then calls of generic functions, which may need to
        // know their type, then function values, so `|c| c.weight` knows `c`,
        // and empty lists and maps, which say nothing of theirs.
        let rank = |this: &Self, s: &Slot| match s {
            Slot::Default(_) => 3,
            Slot::Many(_) => 0,
            Slot::Given(e) | Slot::Spread(e) => match &this.tree.expr(*e).kind {
                ExprKind::Closure { .. } => 2,
                ExprKind::List(items) if items.is_empty() => 2,
                ExprKind::Map(entries) if entries.is_empty() => 2,
                ExprKind::Call(c, _) => match &this.tree.expr(*c).kind {
                    ExprKind::Name(n) => match this.lookup(n) {
                        Some(Binding::Fn(g)) if !this.p.fns[g as usize].generics.is_empty() => 1,
                        _ => 0,
                    },
                    _ => 0,
                },
                _ => 0,
            },
        };
        let mut order: Vec<usize> = (0..slots.len()).collect();
        order.sort_by_key(|&i| rank(self, &slots[i]));
        // The values given one by one for `T...`, made a list once `T` is known.
        let mut many: Option<(usize, Vec<TExprId>)> = None;
        for i in order {
            let a = match &slots[i] {
                Slot::Given(e) | Slot::Spread(e) => *e,
                Slot::Default(d) => {
                    values[i] = Some(*d);
                    continue;
                }
                Slot::Many(items) => {
                    let elem = self.list_elem(params[i]);
                    let mut vs = Vec::new();
                    for &a in items {
                        let known = self.p.types.subst(elem, &found);
                        let hint = if self.p.types.has_param(known) && !closure(self, a) {
                            None
                        } else {
                            Some(known)
                        };
                        let v = self.expr(a, hint);
                        let have = self.p.expr(v).ty;
                        if let Err((t, before, now)) = self.p.types.learn(elem, have, &mut found) {
                            let s = self.p.expr(v).span;
                            let msg = format!(
                                "`{}` is {} from an earlier value, and this is {}",
                                self.name_of(t),
                                self.name_of(before),
                                self.name_of(now)
                            );
                            self.error(s, msg);
                            told[i] = true;
                        }
                        vs.push(v);
                    }
                    many = Some((i, vs));
                    continue;
                }
            };
            let want = params[i];
            // A function value may teach the type it gives back: the call's
            // own place says it first, and else the function's body.
            let inner = self.p.types.strip_optional(want);
            let teaches = match (&self.tree.expr(a).kind, self.p.types.get(inner)) {
                (ExprKind::Closure { ret: None, .. }, Ty::Fn(_, r)) => Some(*r),
                _ => None,
            };
            let untold = |this: &Self, r: TypeId, found: &HashMap<TypeId, TypeId>| {
                let is = |t| generics.contains(&t) && !found.contains_key(&t);
                this.p.types.has_param_of(r, &is)
            };
            let mut open = false;
            if let Some(r) = teaches
                && untold(self, r, &found)
            {
                self.learn_from_use(ret, hint, &mut found);
                open = untold(self, r, &found);
            }
            let known = self.p.types.subst(want, &found);
            let inner = self.p.types.strip_optional(known);
            let v = if open
                && let ExprKind::Closure { params, body, .. } = &self.tree.expr(a).kind
                && let Ty::Fn(takes, _) = self.p.types.get(inner).clone()
            {
                let at = self.tree.expr(a).span;
                self.closure_with(params, None, body, Some(takes), None, at)
            } else if self.p.types.has_param(known) && !closure(self, a) {
                self.expr(a, None)
            } else {
                self.expr(a, Some(known))
            };
            let have = self.p.expr(v).ty;
            if let Err((t, before, now)) = self.p.types.learn(want, have, &mut found) {
                let s = self.p.expr(v).span;
                let msg = format!(
                    "`{}` is {} from an earlier value, and this is {}",
                    self.name_of(t),
                    self.name_of(before),
                    self.name_of(now)
                );
                self.error(s, msg);
                told[i] = true;
            }
            values[i] = Some(v);
        }
        self.learn_from_use(ret, hint, &mut found);
        let mut ok = true;
        for &t in &generics {
            match found.get(&t).copied() {
                None => {
                    ok = false;
                    let msg = format!("`{fname}` can't tell what `{}` is here", self.name_of(t));
                    self.diags.push(Diagnostic::new(span, msg).help(
                        "give a value whose type says, or put the call where its type is known: `let x: [int] = ...`",
                    ));
                }
                Some(u) => ok &= self.param_fits(t, u, span),
            }
        }
        if let Some((i, vs)) = many {
            let ty = self.p.types.subst(params[i], &found);
            let elem = self.list_elem(ty);
            if ok && !told[i] {
                for &v in &vs {
                    self.expect(v, elem);
                }
            }
            told[i] = true;
            values[i] = Some(self.p.add(TExprKind::NewList(vs), ty, span));
        }
        let mut out = Vec::new();
        for (i, v) in values.into_iter().enumerate() {
            let v = v.unwrap();
            if let Some(&want) = params.get(i) {
                let want = self.p.types.subst(want, &found);
                if ok && !told[i] {
                    self.expect(v, want);
                }
            }
            let v = if matches!(slots[i], Slot::Spread(_)) {
                self.spread_list(v)
            } else {
                v
            };
            out.push(v);
        }
        let mut param_tys: Vec<TypeId> = params
            .iter()
            .map(|&t| self.p.types.subst(t, &found))
            .collect();
        // Each bound's methods, for the type the call gives it.
        if ok {
            for &t in &generics {
                let traits = self.bounds.get(&t).cloned().unwrap_or_default();
                for tid in traits {
                    match self.witness_values(found[&t], tid, span) {
                        Some(vs) => {
                            param_tys.extend(vs.iter().map(|&v| self.p.expr(v).ty));
                            out.extend(vs);
                        }
                        None => {
                            self.unbound(&fname, t, found[&t], tid, span);
                            ok = false;
                        }
                    }
                }
            }
        }
        let ret = if ok {
            self.p.types.subst(ret, &found)
        } else {
            ERROR
        };
        let fty = self.p.types.add(Ty::Fn(param_tys, ret));
        let fe = self.p.add(TExprKind::Fn(f), fty, callee_span);
        self.p.add(TExprKind::Call(fe, out), ret, span)
    }

    /// Values in order against a list of types, by count.
    fn args_to(&mut self, params: &[TypeId], args: &[Arg], span: Span) -> Vec<TExprId> {
        if let Some(a) = args.iter().find_map(|a| a.name.as_ref()) {
            self.planned(a.span, "a named value in a call to a Rivet function");
        }
        if args.len() != params.len() {
            let msg = format!(
                "this takes {} value{}, and is given {}",
                params.len(),
                if params.len() == 1 { "" } else { "s" },
                args.len()
            );
            self.error(span, msg);
        }
        args.iter()
            .zip(params.iter().chain(std::iter::repeat(&ERROR)))
            .map(|(a, &t)| self.expr_to(a.value, t))
            .collect()
    }

    /// `coin_pack.buy()`: a client asks its player to buy a developer
    /// product, through Roblox's purchase prompt. The product's own lines run
    /// on the server once the player pays, so the call says what it does.
    fn buy(
        &mut self,
        f: FnId,
        named: ExprId,
        method: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        for a in args {
            self.expr(a.value, None);
        }
        let name = self.p.fns[f as usize].name.clone();
        if method.text != "buy" {
            self.error(
                method.span,
                format!("a developer product is bought, `{name}.buy()`, which opens Roblox's purchase prompt"),
            );
            return self.err_expr(span);
        }
        if self.in_test {
            self.error(
                span,
                "a test can't buy a developer product yet: call the function it runs instead",
            );
            return self.err_expr(span);
        }
        if !args.is_empty() {
            self.diags.push(
                Diagnostic::new(span, format!("`{name}.buy()` takes no values"))
                    .help("the player who buys is the client's own, and the server is given their saved struct once they pay"),
            );
            return self.err_expr(span);
        }
        let fty = self.p.types.add(Ty::Fn(Vec::new(), UNIT));
        let nspan = self.tree.expr(named).span;
        let fe = self.p.add(TExprKind::Fn(f), fty, nspan);
        self.p.add(TExprKind::Call(fe, Vec::new()), UNIT, span)
    }

    /// A call of a remote: a client calls a server remote without the player,
    /// whom Roblox names; the server calls a client remote with the player
    /// first.
    fn remote_call(&mut self, f: FnId, callee: ExprId, args: &[Arg], span: Span) -> TExprId {
        let func = &self.p.fns[f as usize];
        // In a test, a server remote is called as a player's client calls
        // it: the player first, as the server declares it.
        if self.in_test && func.remote == Remote::Server && func.product.is_none() {
            let params: Vec<TypeId> = func
                .params
                .iter()
                .map(|&l| self.p.locals[l as usize].ty)
                .collect();
            if params.is_empty() {
                self.error(
                    span,
                    "a test calls a server remote as a player, and this one takes none",
                );
                return self.err_expr(span);
            }
            let ret = func.ret;
            let values = self.args_to(&params, args, span);
            return self
                .p
                .add(TExprKind::Play(Play::Call(f), values), ret, span);
        }
        if func.product.is_some() {
            let name = func.name.clone();
            for a in args {
                self.expr(a.value, None);
            }
            if self.in_test {
                self.error(
                    span,
                    "a test can't buy a developer product yet: call the function it runs instead",
                );
                return self.err_expr(span);
            }
            let mut d = Diagnostic::new(
                span,
                format!(
                    "`{name}` is a developer product: it runs once its player pays, so a call doesn't run it"
                ),
            );
            // `coin_pack()` was how a client bought it.
            if args.is_empty() {
                let at = self.tree.expr(callee).span.end;
                d = d.old_form(Fix::Replace {
                    title: format!("Write `{name}.buy()`"),
                    span: Span { start: at, end: at },
                    text: ".buy".to_string(),
                });
            }
            self.diags.push(d.help(format!(
                "`{name}.buy()` opens Roblox's purchase prompt on a client"
            )));
            return self.err_expr(span);
        }
        let mut params: Vec<TypeId> = func
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        match func.remote {
            Remote::Server if !params.is_empty() => {
                params.remove(0);
            }
            Remote::Client => {
                let player = self
                    .p
                    .types
                    .add(Ty::Class(api().class("Player").unwrap() as u32));
                params.insert(0, player);
            }
            _ => {}
        }
        // A server remote that gives back a value is waited on by its client,
        // and a client remote that does by a test alone.
        let ret = func.ret;
        let told = func.remote == Remote::Client && ret != UNIT;
        if told && !self.in_test {
            let name = func.name.clone();
            self.client_answers(&name, span);
            return self.err_expr(span);
        }
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let name = self.p.fns[f as usize].name.clone();
        let func_remote = func.remote;
        let plain = args.iter().all(|a| a.name.is_none());
        // The slips a remote's sides make: the server forgets whom a client
        // remote goes to, a client names itself to a server remote.
        if func.remote == Remote::Client && plain && args.len() + 1 == params.len() {
            let given: Vec<String> = args.iter().map(|a| self.text_of(a.value)).collect();
            let given = given.join(", ");
            let who = self.player_here(player);
            let comma = if given.is_empty() { "" } else { ", " };
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{name}` runs on one player's client: name the player first"),
                )
                .help(format!(
                    "`{name}({who}{comma}{given})`, or `{name}.all({given})` for every player"
                )),
            );
            self.args_to(&params[1..], args, span);
            return self.err_expr(span);
        }
        if func.remote == Remote::Server
            && func.product.is_none()
            && plain
            && args.len() == params.len() + 1
        {
            let first = self.expr(args[0].value, None);
            let fty = self.p.types.strip_optional(self.p.expr(first).ty);
            if fty == player {
                let rest: Vec<String> = args[1..].iter().map(|a| self.text_of(a.value)).collect();
                self.diags.push(
                    Diagnostic::new(
                        self.p.expr(first).span,
                        format!("a client calls `{name}` without the player: Roblox tells the server who called"),
                    )
                    .help(format!("`{name}({})`", rest.join(", "))),
                );
                self.args_to(&params, &args[1..], span);
                return self.err_expr(span);
            }
        }
        let fty = self.p.types.add(Ty::Fn(params.clone(), ret));
        let cspan = self.tree.expr(callee).span;
        let fe = self.p.add(TExprKind::Fn(f), fty, cspan);
        // A client remote's lines are shown in the language of the player it
        // goes to.
        if func_remote == Remote::Client && plain && args.len() == params.len() {
            let to = self.expr_to(args[0].value, params[0]);
            let was = self.line_reader.replace(self.reader(to));
            let mut values = vec![to];
            values.extend(self.args_to(&params[1..], &args[1..], span));
            self.line_reader = was;
            if told {
                return self.p.add(TExprKind::Play(Play::Ask(f), values), ret, span);
            }
            return self.p.add(TExprKind::Call(fe, values), ret, span);
        }
        let values = self.args_to(&params, args, span);
        self.p.add(TExprKind::Call(fe, values), ret, span)
    }

    /// The game's own code never waits for what a client gives back: the
    /// client could keep it waiting forever.
    fn client_answers(&mut self, name: &str, span: Span) {
        let msg = format!(
            "only a test waits for a client: `{name}` gives back a value, and a client could keep the server waiting forever"
        );
        self.diags.push(Diagnostic::new(span, msg).help(
            "the client answers with a `server remote fn` of its own, and a function that only tests call is a `test fn`",
        ));
    }

    /// A player in scope to name in a help: `player` if there is one.
    fn player_here(&self, player: TypeId) -> String {
        let mut found = None;
        for scope in self.scopes.iter().rev() {
            let mut names: Vec<(&String, &LocalId)> = scope.iter().collect();
            names.sort();
            for (n, &l) in names {
                if self.p.locals[l as usize].ty == player {
                    if n == "player" {
                        return n.clone();
                    }
                    found.get_or_insert_with(|| n.clone());
                }
            }
        }
        found.unwrap_or_else(|| "player".to_string())
    }

    /// `join("Ana")`, `join("Ana", at: spot)` and `leave(ana)` in a test:
    /// a test player joins the server or leaves it, which the test plays on
    /// Roblox.
    fn play(&mut self, join: bool, args: &[Arg], span: Span) -> TExprId {
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let mut values = Vec::new();
        let mut bad = false;
        // `join`'s name, then where the body stands, how long they load and
        // the locale their Roblox account is set to, each `nil` when not
        // given.
        let mut at = None;
        let mut loading = None;
        let mut locale = None;
        for (i, a) in args.iter().enumerate() {
            let name = a.name.as_ref().map(|n| n.text.as_str());
            let want = match (join, i, name) {
                (true, 0, None) => Some(STRING),
                (true, 1..=3, Some("at")) if at.is_none() => {
                    let d = api().datatype_index["Vector3"];
                    Some(self.p.types.add(Ty::Data(d as u32, Vec::new())))
                }
                (true, 1..=3, Some("loading")) if loading.is_none() => Some(NUMBER),
                (true, 1..=3, Some("locale")) if locale.is_none() => Some(STRING),
                (false, 0, None) => Some(player),
                _ => None,
            };
            match want {
                Some(t) => {
                    let v = self.expr_to(a.value, t);
                    match name {
                        Some("at") => at = Some(v),
                        Some("loading") => loading = Some(v),
                        Some("locale") => locale = Some(v),
                        _ => values.push(v),
                    }
                }
                None => {
                    self.expr(a.value, None);
                    bad = true;
                }
            }
        }
        if join && !values.is_empty() && (at.is_some() || loading.is_some() || locale.is_some()) {
            let nil = |c: &mut Self| c.p.add(TExprKind::Nil, NIL, span);
            let at = at.unwrap_or_else(|| nil(self));
            values.push(at);
            if loading.is_some() || locale.is_some() {
                let loading = loading.unwrap_or_else(|| nil(self));
                values.push(loading);
            }
            if let Some(locale) = locale {
                values.push(locale);
            }
        }
        if bad || values.is_empty() {
            let msg = if join {
                "`join` takes the player's name, where their body stands if they have one, how many seconds they are still loading, as behind a pre-roll ad, and the locale their account is set to: `join(\"Ana\")`, `join(\"Ana\", at: Vector3(0, 3, 0))`, `join(\"Ana\", loading: 8)`, `join(\"Ana\", locale: \"es-es\")`"
            } else {
                "`leave` takes the player who leaves: `leave(ana)`"
            };
            self.error(span, msg);
            return self.err_expr(span);
        }
        let (what, ty) = if join {
            (Play::Join, player)
        } else {
            (Play::Leave, UNIT)
        };
        self.p.add(TExprKind::Play(what, values), ty, span)
    }

    /// `crash()` or `crash(after_writes: 2)` in a test: the server stops,
    /// now or just after its next writes to a data store.
    fn crash(&mut self, args: &[Arg], span: Span) -> TExprId {
        let usage = "`crash` stops the server, now or just after its next writes to a data store: `crash()`, `crash(after_writes: 2)`";
        let mut values = Vec::new();
        let mut bad = args.len() > 1;
        for a in args {
            if a.name.as_ref().is_some_and(|n| n.text == "after_writes") {
                values.push(self.expr_to(a.value, INT));
            } else {
                self.expr(a.value, None);
                bad = true;
            }
        }
        if bad {
            self.error(span, usage);
            return self.err_expr(span);
        }
        if !self.p.structs.iter().any(|s| s.saved) {
            self.error(
                span,
                "`crash` stops a server's saves, and this game has no saved struct",
            );
            return self.err_expr(span);
        }
        self.p.add(TExprKind::Play(Play::Crash, values), UNIT, span)
    }

    /// `outage(seconds: 90)` in a test: the data stores fail every request
    /// of a saved struct for that long.
    fn outage(&mut self, args: &[Arg], span: Span) -> TExprId {
        let usage =
            "`outage` makes the data stores fail for so many seconds: `outage(seconds: 90)`";
        let named = |a: &Arg| a.name.as_ref().is_some_and(|n| n.text == "seconds");
        if args.len() != 1 || !named(&args[0]) {
            for a in args {
                self.expr(a.value, None);
            }
            self.error(span, usage);
            return self.err_expr(span);
        }
        let seconds = self.expr_to(args[0].value, NUMBER);
        if !self.p.structs.iter().any(|s| s.saved) {
            self.error(
                span,
                "`outage` fails a server's saves, and this game has no saved struct",
            );
            return self.err_expr(span);
        }
        self.p
            .add(TExprKind::Play(Play::Outage, vec![seconds]), UNIT, span)
    }

    /// Whose save: a player, or a user id, for one who may not be here.
    fn saved_user(&mut self, who: ExprId) -> TExprId {
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let e = self.expr(who, Some(player));
        if self.p.expr(e).ty != INT {
            self.expect_from(e, player, Some(who));
        }
        e
    }

    /// `Garden.hold(user, until: body)`.
    fn saved_hold(&mut self, sid: StructId, n: &str, args: &[Arg], span: Span) -> TExprId {
        let until = |a: &Arg| a.name.as_ref().is_some_and(|name| name.text == "until");
        if args.len() != 2 || args[0].name.is_some() || !until(&args[1]) {
            for a in args {
                self.expr(a.value, None);
            }
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{n}.hold` takes a player, or a user id, and what it lasts until"),
                )
                .help(format!("`await {n}.hold(player, until: body)`: this server keeps the save until `body` is destroyed, with the player here or not; `until` can be a `Lifetime` too")),
            );
            return self.err_expr(span);
        }
        let user = self.saved_user(args[0].value);
        let ends = self.until_owner(args[1].value);
        let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
        let ty = self.p.types.optional(me);
        self.p.add(TExprKind::SavedHold(sid, user, ends), ty, span)
    }

    /// `strike(player, why)`: a `saved remote fn`, called with whose save it
    /// changes in the save's place.
    fn saved_ask(&mut self, f: FnId, args: &[Arg], span: Span) -> TExprId {
        let func = &self.p.fns[f as usize];
        let (name, ret, of) = (func.name.clone(), func.ret, func.ruling.unwrap().of);
        let params: Vec<TypeId> = func
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        if args.len() != params.len() {
            let rest: Vec<String> = func.params[1..]
                .iter()
                .map(|&l| format!("`{}`", self.p.locals[l as usize].name))
                .collect();
            let rest = match rest.as_slice() {
                [] => String::new(),
                all => format!(", then {}", all.join(", ")),
            };
            for a in args {
                self.expr(a.value, None);
            }
            self.error(
                span,
                format!("`{name}` takes whose save it is, a player or a user id{rest}"),
            );
            return self.err_expr(span);
        }
        let me = self.p.types.add(Ty::Struct(of, Vec::new()));
        let first = self.expr(args[0].value, None);
        let user = if self.p.types.strip_optional(self.p.expr(first).ty) == me {
            let mut d = Diagnostic::new(
                self.p.expr(first).span,
                format!(
                    "`{name}` takes whose save it is, a player or a user id, and gets the save itself where it runs"
                ),
            );
            if let TExprKind::Local(_) = self.p.expr(first).kind {
                let rest: Vec<String> = args[1..].iter().map(|a| self.text_of(a.value)).collect();
                let rest: String = rest.iter().map(|a| format!(", {a}")).collect();
                d = d.help(format!("`await {name}(player{rest})`"));
            }
            self.diags.push(d);
            self.err_expr(span)
        } else {
            self.saved_user(args[0].value)
        };
        let values = self.args_to(&params[1..], &args[1..], span);
        let ty = if ret == UNIT {
            BOOL
        } else {
            self.p.types.optional(ret)
        };
        self.p.add(TExprKind::SavedAsk(f, user, values), ty, span)
    }

    /// `Hoard.trade(a, b, |x, y| { ... })`: two players' saves changed
    /// together, kept whole or not at all wherever the server stops. It
    /// waits, and gives whether the trade was kept.
    fn saved_trade(&mut self, sid: StructId, n: &str, args: &[Arg], span: Span) -> TExprId {
        let usage = format!(
            "`{n}.trade` takes two players and a function that changes both their saves: `{n}.trade(seller, buyer, |from, to| {{ ... }})`"
        );
        let me = self.p.types.add(Ty::Struct(sid, Vec::new()));
        let change = self.p.types.add(Ty::Fn(vec![me, me], UNIT));
        if args.len() != 3 || args.iter().any(|a| a.name.is_some()) {
            for (i, a) in args.iter().enumerate() {
                if i + 1 == args.len()
                    && matches!(self.tree.expr(a.value).kind, ExprKind::Closure { .. })
                {
                    self.expr_to(a.value, change);
                } else {
                    self.expr(a.value, None);
                }
            }
            self.error(span, usage);
            return self.err_expr(span);
        }
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let a = self.expr_to(args[0].value, player);
        let b = self.expr_to(args[1].value, player);
        let f = self.expr_to(args[2].value, change);
        self.p.add(TExprKind::SavedTrade(sid, a, b, f), BOOL, span)
    }

    /// `press(ana, .ButtonR2)`, `hold`, `release` and `tilt(ana, .Thumbstick1,
    /// Vector2(0, 1))` in a test: what that player's client sends for each
    /// action of an `input struct` the key, or the touch button of that
    /// text, is bound to.
    /// `pose(ana, .RightHand, at)` in a test: Ana's client has that hand
    /// at `at`, a `CFrame` in the world, and sends where her heads and hands
    /// are, as a client does, to each `Pose` the server hears tracking it.
    fn play_pose(&mut self, args: &[Arg], span: Span) -> TExprId {
        let usage = "`pose` takes the player, `.Head`, `.LeftHand` or `.RightHand`, and where it is: `pose(ana, .RightHand, CFrame(2, 4, -1))`";
        if args.len() != 3 || args.iter().any(|a| a.name.is_some()) {
            for a in args {
                self.expr(a.value, None);
            }
            self.error(span, usage.to_string());
            return self.err_expr(span);
        }
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let cframe = self
            .p
            .types
            .add(Ty::Data(api().datatype_index["CFrame"] as u32, Vec::new()));
        let who = self.expr_to(args[0].value, player);
        let key = self.tree.expr(args[1].value).clone();
        let at = self.expr_to(args[2].value, cframe);
        let what = match &key.kind {
            ExprKind::Case(k) if matches!(k.text.as_str(), "Head" | "LeftHand" | "RightHand") => {
                self.track_member(k.span);
                k.text.clone()
            }
            _ => {
                let held = self.expr(args[1].value, None);
                let ty = self.p.expr(held).ty;
                let d = self.used_by_words(Diagnostic::new(key.span, usage), ty);
                self.diags.push(d);
                return self.err_expr(span);
            }
        };
        let mut moves: Vec<(StructId, u32, &'static str)> = Vec::new();
        for def in &self.p.inputs {
            if self.p.structs[def.sid as usize].input != Some(Side::Server) {
                continue;
            }
            for (i, a) in def.actions.iter().enumerate() {
                if a.track.as_ref().is_some_and(|t| t.0 == what) {
                    moves.push((def.sid, i as u32, ""));
                }
            }
        }
        if moves.is_empty() {
            self.diags.push(
                Diagnostic::new(key.span, format!("no input struct the server hears tracks `.{what}`"))
                    .help(format!("a test poses what an `input struct` tracks: `@track(.{what})` before a `CFrame` field")),
            );
            return self.err_expr(span);
        }
        let k = self.p.input_plays.len() as u32;
        self.p.input_plays.push(moves);
        self.plays.push((k, key.span, what, false));
        self.p.add(
            TExprKind::Play(Play::Input(InputVerb::Pose, k), vec![who, at]),
            UNIT,
            span,
        )
    }

    fn play_input(&mut self, verb: InputVerb, args: &[Arg], span: Span) -> TExprId {
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let usage = match verb {
            InputVerb::Tilt => {
                "`tilt` takes the player, a stick or trigger, and where it is: `tilt(ana, .Thumbstick1, Vector2(0, 1))`, `tilt(ana, .ButtonR2, 0.5)`"
            }
            InputVerb::Press => {
                "`press` takes the player and a key, or the words on a button they see, and for an `Aim` where it aims: `press(ana, .ButtonA)`, `press(ana, \"Jump\")`, `press(ana, .MouseLeftButton, at: Vector3(0, 0, 20))`"
            }
            InputVerb::Hold => {
                "`hold` takes the player and a key, or a touch button's text: `hold(ana, .LeftShift)`"
            }
            InputVerb::Release | InputVerb::Pose => {
                "`release` takes the player and a key, or a touch button's text: `release(ana, .LeftShift)`"
            }
        };
        // `at:` says where a press of an `Aim` aims.
        let at_arg = args
            .iter()
            .find(|a| a.name.as_ref().is_some_and(|n| n.text == "at"));
        let args: Vec<Arg> = args
            .iter()
            .filter(|a| !a.name.as_ref().is_some_and(|n| n.text == "at"))
            .cloned()
            .collect();
        let args = args.as_slice();
        let wanted = if verb == InputVerb::Tilt { 3 } else { 2 };
        if args.len() != wanted || args.iter().any(|a| a.name.is_some()) {
            for a in args.iter().chain(at_arg) {
                if !matches!(self.tree.expr(a.value).kind, ExprKind::Case(_)) {
                    self.expr(a.value, None);
                }
            }
            let d = self.held_for(Diagnostic::new(span, usage), verb, args);
            self.diags.push(d);
            return self.err_expr(span);
        }
        let who = self.expr_to(args[0].value, player);
        let key = self.tree.expr(args[1].value).clone();
        let (what, touch) = match &key.kind {
            ExprKind::Case(k) => {
                self.key_member(k.span);
                (k.text.clone(), false)
            }
            // Words no touch button has are a button's of a screen.
            ExprKind::String(t)
                if verb != InputVerb::Tilt
                    && (verb != InputVerb::Press
                        || self.p.inputs.iter().any(|def| {
                            def.actions
                                .iter()
                                .any(|a| a.touch.as_deref() == Some(t.as_str()))
                        })) =>
            {
                (t.clone(), true)
            }
            _ if verb == InputVerb::Press && at_arg.is_none() => {
                let words = self.expr(args[1].value, Some(STRING));
                let ty = self.p.expr(words).ty;
                if !self.p.types.fits(ty, STRING) {
                    if !matches!(self.p.types.get(ty), Ty::Error) {
                        let d = self.used_by_words(Diagnostic::new(key.span, usage), ty);
                        self.diags.push(d);
                    }
                    return self.err_expr(span);
                }
                self.screen_presses.push(key.span);
                return self
                    .p
                    .add(TExprKind::Play(Play::Screen, vec![who, words]), UNIT, span);
            }
            _ => {
                let mut d = Diagnostic::new(key.span, usage);
                if !matches!(key.kind, ExprKind::Case(_)) {
                    let held = self.expr(args[1].value, None);
                    d = self.used_by_words(d, self.p.expr(held).ty);
                }
                self.diags.push(d);
                return self.err_expr(span);
            }
        };
        let mut moves: Vec<(StructId, u32, &'static str)> = Vec::new();
        for def in &self.p.inputs {
            for (i, a) in def.actions.iter().enumerate() {
                if touch {
                    if a.touch.as_deref() == Some(what.as_str()) {
                        moves.push((def.sid, i as u32, "touch"));
                    }
                    continue;
                }
                for k in &a.keys {
                    for (key, part) in k.parts() {
                        if key == what {
                            moves.push((def.sid, i as u32, part));
                        }
                    }
                }
            }
        }
        if moves.is_empty() {
            let msg = if touch {
                format!("no action has a touch button `\"{what}\"`")
            } else {
                format!("no action is bound to `.{what}`")
            };
            self.diags.push(
                Diagnostic::new(key.span, msg).help(
                    "a test presses what the game's `input struct`s name in `@keys(...)` and what a player's screen shows, by its words; it can't use a `ClickDetector`, so it calls the function its `on` calls",
                ),
            );
            return self.err_expr(span);
        }
        let aimed: Vec<String> = moves
            .iter()
            .filter_map(|&(sid, i, _)| {
                let def = self.p.inputs.iter().find(|d| d.sid == sid)?;
                let a = def.actions.get(i as usize)?;
                (a.kind == ActionKind::Aim).then(|| a.name.clone())
            })
            .collect();
        let shown = if touch {
            format!("\"{what}\"")
        } else {
            format!(".{what}")
        };
        let aim_at = match (at_arg, aimed.first()) {
            (Some(a), Some(_)) if matches!(verb, InputVerb::Press | InputVerb::Hold) => {
                let v = self.expr(a.value, None);
                let ty = self.p.expr(v).ty;
                let api = api();
                let vector = self
                    .p
                    .types
                    .add(Ty::Data(api.datatype_index["Vector3"] as u32, Vec::new()));
                let part = self
                    .p
                    .types
                    .add(Ty::Class(api.class("BasePart").unwrap() as u32));
                if !self.p.types.fits(ty, vector)
                    && !self.p.types.fits(ty, part)
                    && !matches!(self.p.types.get(ty), Ty::Error)
                {
                    let at = self.tree.expr(a.value).span;
                    let msg = format!(
                        "`at:` is a point, a `Vector3`, or a part aimed at, and this is {}",
                        self.name_of(ty)
                    );
                    self.diags.push(Diagnostic::new(at, msg).help(
                        "`at: Vector3(0, 0, 20)` aims at that point and no part; `at: rock` at the part, from its position",
                    ));
                }
                Some(v)
            }
            (Some(a), Some(_)) => {
                self.expr(a.value, None);
                let at = self.tree.expr(a.value).span;
                self.diags.push(
                    Diagnostic::new(at, format!("`at:` goes with a press, which says where an `Aim` aims, and `{}` lets go", match verb { InputVerb::Release => "release", _ => "tilt" }))
                        .help(format!("`press(ana, {shown}, at: Vector3(0, 0, 20))`, or `hold`")),
                );
                None
            }
            (Some(a), None) => {
                self.expr(a.value, None);
                let at = self.tree.expr(a.value).span;
                self.diags.push(
                    Diagnostic::new(
                        at,
                        format!(
                            "`at:` says where an `Aim` is pressed, and `{shown}` presses no `Aim`"
                        ),
                    )
                    .help("take `at:` away"),
                );
                None
            }
            (None, Some(n)) if matches!(verb, InputVerb::Press | InputVerb::Hold) => {
                let verb = if verb == InputVerb::Press {
                    "press"
                } else {
                    "hold"
                };
                self.diags.push(
                    Diagnostic::new(
                        span,
                        format!("`{n}` is an `Aim`, so its press says where the player aims"),
                    )
                    .help(format!(
                        "`{verb}(ana, {shown}, at: Vector3(0, 0, 20))`, or `at:` a part"
                    )),
                );
                None
            }
            (None, _) => None,
        };
        let mut values = vec![who];
        if verb == InputVerb::Tilt {
            let stick = what == "Thumbstick1" || what == "Thumbstick2";
            let trigger = what == "ButtonL2" || what == "ButtonR2";
            let t = if stick {
                let d = api().datatype_index["Vector2"];
                self.p.types.add(Ty::Data(d as u32, Vec::new()))
            } else if trigger {
                NUMBER
            } else {
                self.error(
                    key.span,
                    format!("`.{what}` is pressed, not tilted: `press(ana, .{what})`"),
                );
                return self.err_expr(span);
            };
            values.push(self.expr_to(args[2].value, t));
        }
        if let Some(v) = aim_at {
            values.push(v);
        }
        let k = self.p.input_plays.len() as u32;
        self.p.input_plays.push(moves);
        self.plays.push((k, key.span, what, touch));
        self.p
            .add(TExprKind::Play(Play::Input(verb, k), values), UNIT, span)
    }

    /// `tell.last(ana)` in a test: the value the client remote last sent
    /// that player, or every player, or `nil`.
    fn last_sent(&mut self, f: FnId, args: &[Arg], span: Span) -> TExprId {
        let player = self
            .p
            .types
            .add(Ty::Class(api().class("Player").unwrap() as u32));
        let params: Vec<TypeId> = self.p.fns[f as usize]
            .params
            .iter()
            .map(|&l| self.p.locals[l as usize].ty)
            .collect();
        let name = self.p.fns[f as usize].name.clone();
        if args.len() != 1 || args[0].name.is_some() {
            for a in args {
                self.expr(a.value, None);
            }
            self.error(span, format!("`{name}.last` takes one value, the player"));
            return self.err_expr(span);
        }
        let p = self.expr_to(args[0].value, player);
        if params.len() != 1 {
            self.error(
                span,
                format!("`{name}.last` reads a client remote that sends one value, and `{name}` sends {}", params.len()),
            );
            return self.err_expr(span);
        }
        let ty = self.p.types.optional(params[0]);
        self.p
            .add(TExprKind::Play(Play::Last(f), vec![p]), ty, span)
    }

    /// `assert(ok)` or `assert(ok, "why")`: stops, naming the line, when
    /// `ok` is false, with the message, or else with the check as written,
    /// `` `hp > 0` is false ``. Checked as the `if` it is: `if not ok {
    /// error(...) }`.
    fn assert(&mut self, args: &[Arg], span: Span) -> TExprId {
        if args.is_empty() || args.len() > 2 || args.iter().any(|a| a.name.is_some()) {
            for a in args {
                self.expr(a.value, None);
            }
            self.diags.push(
                Diagnostic::new(
                    span,
                    "`assert` takes what must be true, and a message if you like",
                )
                .help("`assert(hp >= 0)` or `assert(hp >= 0, \"hp went below 0\")`"),
            );
            return self.err_expr(span);
        }
        let ok = self.expr_to(args[0].value, BOOL);
        let message = match args.get(1) {
            Some(m) => self.expr_to(m.value, STRING),
            None => {
                let text = format!("`{}` is false", self.text_of(args[0].value));
                self.p.add(TExprKind::String(text), STRING, span)
            }
        };
        let fail = self.p.add(TExprKind::Not(ok), BOOL, span);
        let stop = self.p.add(
            TExprKind::Builtin(Builtin::Error, vec![message]),
            NEVER,
            span,
        );
        self.p.add(
            TExprKind::If {
                cond: fail,
                bind: None,
                then: Block {
                    stmts: vec![TStmt::Expr { expr: stop, span }],
                    tail: None,
                },
                els: None,
            },
            UNIT,
            span,
        )
    }

    /// How to say, of a word only tests have, where else it goes.
    fn in_a_helper(&self) -> String {
        let name = self
            .fns
            .last()
            .and_then(|c| c.id)
            .map(|f| self.p.fns[f as usize].name.as_str())
            .filter(|n| !n.contains('.'));
        match name {
            Some(n) => format!("if only tests call `{n}`, make it a `test fn {n}`"),
            None => "or in a helper that tests call: `test fn check(run: Run) { ... }`".into(),
        }
    }

    fn builtin(&mut self, b: Builtin, args: &[Arg], span: Span) -> TExprId {
        let name = b.name();
        if args.len() != 1 || args[0].name.is_some() {
            for a in args {
                self.expr(a.value, None);
            }
            let msg = match args {
                [_] => format!("`{name}` takes one value, given without a name"),
                _ => format!("`{name}` takes one value, and this gives it {}", args.len()),
            };
            let d = self.one_value(Diagnostic::new(span, msg), name, args, span);
            self.diags.push(d);
            return self.err_expr(span);
        }
        if b == Builtin::Expect && !self.in_test {
            self.expr(args[0].value, None);
            self.diags.push(
                Diagnostic::new(span, "`expect` goes in a `test`".to_string()).help(format!(
                    "{}; to stop the game when something is wrong, use `error(\"...\")`",
                    self.in_a_helper()
                )),
            );
            return self.err_expr(span);
        }
        let mut arg = self.expr(args[0].value, None);
        let ty = self.p.expr(arg).ty;
        if matches!(b, Builtin::Print | Builtin::Warn)
            && let ExprKind::Interp(pieces) = &self.tree.expr(args[0].value).kind
            && let TExprKind::Interp(typed) = &self.p.expr(arg).kind
        {
            // Each value's text, the key of a structured line on Roblox.
            let keys: Vec<String> = pieces
                .iter()
                .filter_map(|p| match p {
                    tree::Piece::Expr(e) => Some(self.text_of(*e)),
                    tree::Piece::Text(_) => None,
                })
                .collect();
            let values = typed
                .iter()
                .filter(|p| matches!(p, Piece::Value(_)))
                .count();
            if !keys.is_empty() && keys.len() == values {
                self.p.logged.insert(arg, keys);
            }
        }
        if matches!(b, Builtin::Print | Builtin::Warn) && !self.plain_shown(ty) {
            if !self.showable(ty) {
                let at = self.p.expr(arg).span;
                let msg = format!(
                    "`{name}` shows a value of a known type, and {} is a type parameter here",
                    self.name_of(ty)
                );
                self.diags.push(
                    Diagnostic::new(at, msg)
                        .help("show it where the function is called, where its type is known"),
                );
                return self.err_expr(span);
            }
            arg = self.shown_text(arg);
        }
        let ty = self.p.expr(arg).ty;
        let ok = match b {
            Builtin::Print | Builtin::Warn => true,
            Builtin::Error => matches!(self.p.types.get(ty), Ty::String | Ty::Error),
            Builtin::Expect => matches!(self.p.types.get(ty), Ty::Bool | Ty::Error),
            Builtin::ExpectCmp(_)
            | Builtin::ExpectAll
            | Builtin::ParseInt
            | Builtin::ParseNumber
            | Builtin::Quote
            | Builtin::Measuring
            | Builtin::SubList
            | Builtin::Go
            | Builtin::Went
            | Builtin::StateLife
            | Builtin::Escape
            | Builtin::Hex => unreachable!(),
        };
        if !ok {
            let wants = match b {
                Builtin::Print | Builtin::Warn => unreachable!(),
                Builtin::Error => "a string",
                Builtin::Expect => "a bool, what the test expects to be true",
                Builtin::ExpectCmp(_)
                | Builtin::ExpectAll
                | Builtin::ParseInt
                | Builtin::ParseNumber
                | Builtin::Quote
                | Builtin::Measuring
                | Builtin::SubList
                | Builtin::Go
                | Builtin::Went
                | Builtin::StateLife
                | Builtin::Escape
                | Builtin::Hex => {
                    unreachable!()
                }
            };
            let msg = format!("`{name}` takes {wants}, and this is {}", self.name_of(ty));
            let d = Diagnostic::new(self.p.expr(arg).span, msg);
            if b == Builtin::Expect
                && let Some(d) = self.expected_to_be(args, span)
            {
                self.diags.push(d);
                return self.err_expr(span);
            }
            let d = match self.for_a_nil(arg, Some(args[0].value), BOOL) {
                Some(help) if b == Builtin::Expect => d.help(help),
                _ => d,
            };
            self.diags.push(d);
        }
        if b == Builtin::Expect {
            return self.expected(arg, args[0].value, span);
        }
        // `error` never comes back, so it gives no value, as `return` does:
        // `x ?? error("...")` and an `else { error("...") }` fit any type.
        let ty = if b == Builtin::Error { NEVER } else { UNIT };
        self.p.add(TExprKind::Builtin(b, vec![arg]), ty, span)
    }

    /// `expect(ok)`, whose `ok` is checked: what a failure shows of it.
    fn expected(&mut self, ok: TExprId, written: ExprId, span: Span) -> TExprId {
        // `expect(a and b)` is an `expect` of each, so a failure says which.
        if let ExprKind::Binary(tree::BinOp::And, first, second) = self.tree.expr(written).kind
            && let TExprKind::Binary(BinOp::And, a, b) = self.p.expr(ok).kind
        {
            let (told, _) = self.told_by(first);
            let a = self.expected(a, first, self.tree.expr(first).span);
            let b = self.where_told(told, |c| c.expected(b, second, c.tree.expr(second).span));
            let all = Builtin::ExpectAll;
            return self.p.add(TExprKind::Builtin(all, vec![a, b]), UNIT, span);
        }
        // A comparison of values a failure can print shows both sides.
        if let TExprKind::Binary(op, l, r) = self.p.expr(ok).kind
            && matches!(
                op,
                BinOp::Eq | BinOp::Ne | BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge
            )
            && self.shown(self.p.expr(l).ty)
            && self.shown(self.p.expr(r).ty)
        {
            let both = Builtin::ExpectCmp(op);
            return self.p.add(TExprKind::Builtin(both, vec![l, r]), UNIT, span);
        }
        // A test of a case says what the value was: `expect(man.doing is .Up)`.
        let was = self.asked_of(written);
        let values = std::iter::once(ok).chain(was).collect();
        self.p
            .add(TExprKind::Builtin(Builtin::Expect, values), UNIT, span)
    }

    /// The text of the value a test of a case asks about, for the test's
    /// failure: only of one whose read does nothing, since it is read again.
    fn asked_of(&mut self, test: ExprId) -> Option<TExprId> {
        use tree::BinOp as B;
        fn plain(t: &tree::Tree, e: ExprId) -> bool {
            match &t.expr(e).kind {
                ExprKind::Name(_) | ExprKind::SelfValue | ExprKind::Number(..) => true,
                ExprKind::Field(o, _) | ExprKind::Unwrap(o) => plain(t, *o),
                ExprKind::Index(o, keys) => plain(t, *o) && keys.iter().all(|&k| plain(t, k)),
                _ => false,
            }
        }
        let asked = match self.tree.expr(test).kind {
            ExprKind::IsCase(x, ..) => x,
            ExprKind::Binary(B::Eq | B::Ne, a, b) => {
                if matches!(self.tree.expr(b).kind, ExprKind::Call(..)) {
                    a
                } else {
                    b
                }
            }
            _ => return None,
        };
        if !plain(self.tree, asked) {
            return None;
        }
        let v = self.expr(asked, None);
        let ty = self.p.types.strip_optional(self.p.expr(v).ty);
        let holds = matches!(self.p.types.get(ty), Ty::OwnEnum(..));
        (holds && self.showable(ty)).then(|| self.shown_text(v))
    }

    /// Whether a Result holding this compares with `==`: `Ok` and `Err` are
    /// told apart, then what they hold compared as Luau does.
    fn compared(&self, ty: TypeId) -> bool {
        matches!(self.p.types.get(ty), Ty::Never | Ty::Unit | Ty::Error) || self.shown(ty)
    }

    /// Whether a failed `expect` can show a value of this type as Rivet
    /// writes it, and Luau compares it as Rivet does.
    fn shown(&self, ty: TypeId) -> bool {
        match self.p.types.get(self.p.types.base(ty)) {
            Ty::Result(t, e) => self.compared(*t) && self.compared(*e),
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Rich | Ty::Bool | Ty::Nil => true,
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            Ty::Optional(t) => self.shown(*t),
            Ty::Data(d, _) => api().datatypes[*d as usize].name == "Vector3",
            _ => false,
        }
    }

    /// Checks positional values against the forms a Roblox function has, by
    /// count; gives the checked values and what the call gives back.
    /// What `string.match` and `string.find` give, from the pattern when it is
    /// written: each capture a `string`, or an `int` for a position capture
    /// `()`, all `nil` when nothing matches. `match` gives the whole match
    /// when the pattern has no capture; `find` gives where the match starts
    /// and ends first. A pattern not written gives what any pattern gives
    /// first: `string?`, or `(int, int)?` from `find`.
    fn pattern_result(&mut self, path: &str, pattern: Option<&str>, given: usize) -> TypeId {
        let find = path == "string.find";
        // `find` with `plain` given looks for the text itself.
        let pattern = if find && given >= 4 {
            Some("")
        } else {
            pattern
        };
        let mut parts: Vec<TypeId> = if find { vec![INT, INT] } else { Vec::new() };
        let mut caps: Vec<TypeId> = pattern
            .map(luau_text::captures)
            .unwrap_or_default()
            .into_iter()
            .map(luau_text::capture)
            .collect();
        // A pattern every item of which may be left out matches every text, so it never gives `nil`:
        // `^%s*(.-)%s*$` does; held at both ends, only when a `.*` or `.-` can take the rest (`^%s*$` can't).
        let mut all_optional = pattern.is_some() && given == 2;
        let mut takes_any = false;
        if let Some(p) = pattern {
            let b = p.as_bytes();
            let anchored = b.first() == Some(&b'^');
            let mut i = usize::from(anchored);
            let end = if b.len() > i && b.ends_with(b"$") && !b.ends_with(b"%$") {
                b.len() - 1
            } else {
                b.len()
            };
            while i < end {
                let start = i;
                match b[i] {
                    b'%' => {
                        let c = b.get(i + 1).copied();
                        // `%b()` and `%f[set]` take what follows them, and either can fail.
                        if c == Some(b'b') {
                            i += 4;
                            all_optional = false;
                            continue;
                        }
                        i += 2;
                        // A frontier or a capture read again: the frontier's set follows as an item.
                        if c == Some(b'f') || c.is_some_and(|c| c.is_ascii_digit()) {
                            all_optional = false;
                            continue;
                        }
                    }
                    b'[' => i = luau_text::set_end(b, i).unwrap_or(b.len()),
                    b'(' | b')' => {
                        i += 1;
                        continue;
                    }
                    _ => i += 1,
                }
                match b.get(i) {
                    Some(b'*' | b'-') if i < end => {
                        takes_any |= b[start] == b'.';
                        i += 1;
                    }
                    Some(b'?') if i < end => i += 1,
                    _ => all_optional = false,
                }
            }
            if anchored && end < b.len() && !takes_any {
                all_optional = false;
            }
        }
        if caps.is_empty() && !find {
            caps.push(STRING);
        }
        parts.extend(caps);
        let inner = if parts.len() == 1 {
            parts[0]
        } else {
            self.p.types.add(Ty::Tuple(parts))
        };
        if all_optional {
            inner
        } else {
            self.p.types.optional(inner)
        }
    }

    fn sig_args(
        &mut self,
        path: &str,
        forms: &[&Sig],
        args: &[Arg],
        span: Span,
    ) -> (Vec<TExprId>, TypeId) {
        self.sig_args_in(path, forms, args, &HashMap::default(), None, span)
    }

    /// Values against a signature whose types may name type parameters: a
    /// generic type's, given in `env`, and a generic function's own, learned
    /// from the values and from `hint`, the type the call is wanted as.
    fn sig_args_in(
        &mut self,
        path: &str,
        forms: &[&Sig],
        args: &[Arg],
        env: &HashMap<String, TypeId>,
        hint: Option<TypeId>,
        span: Span,
    ) -> (Vec<TExprId>, TypeId) {
        if let Some(n) = args.iter().find_map(|a| a.name.as_ref()) {
            self.error(
                n.span,
                format!("`{path}` takes its values in order, without names"),
            );
        }
        let n = args.len();
        // One that gives a value for each it is given takes one at least.
        let required =
            |s: &Sig| s.params.iter().filter(|p| !p.optional).count() + usize::from(s.each);
        let fits = |s: &&&Sig| n >= required(s) && (n <= s.params.len() || s.rest.is_some());
        // Of the forms that take this many values, the first whose types the
        // values written out fit: `BrickColor.new("Really red")` is the form
        // that takes a name, not the one that takes a number.
        let by_count: Vec<&Sig> = forms.iter().filter(fits).copied().collect();
        let sig = if by_count.len() > 1 {
            by_count
                .iter()
                .find(|s| {
                    args.iter().enumerate().all(|(i, a)| {
                        let p = s.params.get(i).map(|p| &p.ty).or(s.rest.as_ref());
                        p.is_none_or(|p| self.written_fits(a.value, p))
                    })
                })
                .copied()
                .or(by_count.first().copied())
        } else {
            by_count.first().copied()
        };
        let Some(sig) = sig else {
            let counts: Vec<String> = forms
                .iter()
                .map(|s| {
                    let required = required(s);
                    if s.rest.is_some() {
                        format!("{required} or more")
                    } else if required == s.params.len() {
                        required.to_string()
                    } else {
                        format!("{required} to {}", s.params.len())
                    }
                })
                .collect();
            self.error(
                span,
                format!(
                    "`{path}` takes {} values, and is given {n}",
                    counts.join(" or ")
                ),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return (Vec::new(), ERROR);
        };
        if !sig.generics.is_empty() {
            return self.generic_sig_args(path, sig, args, env, hint, span);
        }
        let mut out = Vec::new();
        for (i, a) in args.iter().enumerate() {
            let want = match sig.params.get(i) {
                Some(p) => self.p.types.from_api_in(&p.ty, env),
                None => self.p.types.from_api_in(sig.rest.as_ref().unwrap(), env),
            };
            let before = self.diags.len();
            out.push(self.expr_to(a.value, want));
            let sure = self.sure_line("model", "body as? Model");
            if path.ends_with("GetPlayerFromCharacter")
                && let [d] = &mut self.diags[before..]
                && d.message
                    .starts_with("expected Model, and this is Instance")
            {
                d.help = Some(format!(
                    "`on part.entered |player| {{ ... }}` gives the player who steps on a part, with nothing to look up; elsewhere check first, `{sure}`"
                ));
            }
        }
        let ret = self.p.types.from_api_in(&sig.ret, env);
        if sig.each && n > 1 {
            return (out, self.p.types.add(Ty::Tuple(vec![ret; n])));
        }
        (out, ret)
    }

    /// A call of a package's generic function: each type parameter is
    /// learned from the values given, then from the type the call is wanted
    /// as, as a call of a Rivet generic function is.
    fn generic_sig_args(
        &mut self,
        path: &str,
        sig: &Sig,
        args: &[Arg],
        env: &HashMap<String, TypeId>,
        hint: Option<TypeId>,
        span: Span,
    ) -> (Vec<TExprId>, TypeId) {
        let mut env = env.clone();
        let mut params = Vec::new();
        for g in &sig.generics {
            let t = self.p.types.param(g);
            env.insert(g.clone(), t);
            params.push(t);
        }
        let wants: Vec<TypeId> = (0..args.len())
            .map(|i| match sig.params.get(i) {
                Some(p) => self.p.types.from_api_in(&p.ty, &env),
                None => self.p.types.from_api_in(sig.rest.as_ref().unwrap(), &env),
            })
            .collect();
        let ret = self.p.types.from_api_in(&sig.ret, &env);
        let mut found: HashMap<TypeId, TypeId> = HashMap::default();
        let mut values = Vec::new();
        let mut told = vec![false; args.len()];
        for (i, a) in args.iter().enumerate() {
            let known = self.p.types.subst(wants[i], &found);
            let hint = (!self.p.types.has_param(known)).then_some(known);
            let v = self.expr(a.value, hint);
            let have = self.p.expr(v).ty;
            if let Err((t, before, now)) = self.p.types.learn(wants[i], have, &mut found) {
                let msg = format!(
                    "`{}` is {} from an earlier value, and this is {}",
                    self.name_of(t),
                    self.name_of(before),
                    self.name_of(now)
                );
                let at = self.p.expr(v).span;
                self.error(at, msg);
                told[i] = true;
            }
            values.push(v);
        }
        self.learn_from_use(ret, hint, &mut found);
        let mut ok = true;
        for &t in &params {
            match found.get(&t).copied() {
                None => {
                    ok = false;
                    let msg = format!("`{path}` can't tell what `{}` is here", self.name_of(t));
                    let ret_name = {
                        let mut f = found.clone();
                        for &p in &params {
                            f.entry(p).or_insert(NUMBER);
                        }
                        let r = self.p.types.subst(ret, &f);
                        self.name_of(r)
                    };
                    self.diags.push(Diagnostic::new(span, msg).help(format!(
                        "put the call where its type is known: `let x: {ret_name} = ...`"
                    )));
                }
                Some(u) => ok &= self.param_fits(t, u, span),
            }
        }
        for (i, &v) in values.iter().enumerate() {
            if ok && !told[i] {
                let want = self.p.types.subst(wants[i], &found);
                self.expect(v, want);
            }
        }
        let ret = if ok {
            self.p.types.subst(ret, &found)
        } else {
            ERROR
        };
        (values, ret)
    }

    /// Whether a value, as far as its text shows, can be given where Roblox
    /// takes `ty`: a written string, number, bool or list, or a local. Any
    /// other value may be anything.
    fn written_fits(&self, value: ExprId, ty: &roblox::ApiType) -> bool {
        use roblox::ApiType as A;
        let ty = match ty {
            A::Optional(t) => t.as_ref(),
            t => t,
        };
        if matches!(ty, A::Any) {
            return true;
        }
        match &self.tree.expr(value).kind {
            ExprKind::String(_) | ExprKind::Interp(_) => matches!(ty, A::String),
            ExprKind::Number(..) => matches!(ty, A::Number | A::Int),
            ExprKind::Bool(_) => matches!(ty, A::Bool),
            ExprKind::List(_) => matches!(ty, A::List(_)),
            ExprKind::Map(_) => matches!(ty, A::Map(..)),
            ExprKind::Name(_) | ExprKind::Field(..) => match self.known_ty(value) {
                Some(have) => {
                    let have = self.p.types.strip_optional(have);
                    match ty {
                        A::String => have == STRING,
                        A::Number | A::Int => have == NUMBER || have == INT,
                        A::Bool => have == BOOL,
                        A::List(_) => !matches!(self.p.types.get(have), Ty::Map(..)),
                        A::Map(..) => !matches!(self.p.types.get(have), Ty::List(_)),
                        A::Named(n) => match self.p.types.get(have) {
                            Ty::Class(c) => api()
                                .class_index
                                .get(n)
                                .is_some_and(|&want| api().is_a(*c as usize, want)),
                            Ty::Data(d, _) => api().datatypes[*d as usize].name == *n,
                            _ => true,
                        },
                        _ => true,
                    }
                }
                _ => true,
            },
            _ => true,
        }
    }

    /// The type a value has before it is checked, where it is a local or a
    /// field of one holding a struct: `up.back` in `BrickColor.new(up.back)`.
    fn known_ty(&self, value: ExprId) -> Option<TypeId> {
        match &self.tree.expr(value).kind {
            ExprKind::Name(n) => match self.lookup(n) {
                Some(Binding::Local(l)) => Some(self.p.locals[l as usize].ty),
                _ => None,
            },
            ExprKind::Field(obj, name) => {
                let have = self.p.types.strip_optional(self.known_ty(*obj)?);
                let Ty::Struct(st, args) = self.p.types.get(have) else {
                    return None;
                };
                if !args.is_empty() {
                    return None;
                }
                self.p.structs[*st as usize]
                    .fields
                    .iter()
                    .find(|(f, _, _)| *f == name.text)
                    .map(|(_, t, _)| *t)
            }
            _ => None,
        }
    }

    /// A package's function that takes one table of fields, called with the
    /// fields named: `astar.Grid(width: 16, height: 16)` is
    /// `astar.Grid({width = 16, height = 16})`. A field the table's type marks
    /// optional can be left out.
    fn fields_call(
        &mut self,
        path: &str,
        forms: &[&Sig],
        args: &[Arg],
        span: Span,
    ) -> Option<TExprId> {
        let table = self.fields_arg(path, forms, args, span)?;
        let ret = self.p.types.from_api(&forms[0].ret);
        Some(
            self.p
                .add(TExprKind::Static(path.to_string(), vec![table]), ret, span),
        )
    }

    /// The one table of fields a package's function or method takes, made
    /// from the fields named, when that is how it is called.
    fn fields_arg(
        &mut self,
        path: &str,
        forms: &[&Sig],
        args: &[Arg],
        span: Span,
    ) -> Option<TExprId> {
        let api = api();
        let [sig] = forms else { return None };
        let [param] = sig.params.as_slice() else {
            return None;
        };
        let roblox::ApiType::Named(tname) = &param.ty else {
            return None;
        };
        let &d = api.datatype_index.get(tname)?;
        let dt = &api.datatypes[d];
        if !dt.package
            || !dt.methods.is_empty()
            || args.is_empty()
            || args.iter().any(|a| a.name.is_none())
        {
            return None;
        }
        Some(self.fields_table(path, d, args, span))
    }

    /// A table of a package's type that holds fields alone, made with its
    /// fields named: `vec.Vec(x: 1, y: 2)` is `{x = 1, y = 2}`.
    fn fields_table(&mut self, path: &str, d: usize, args: &[Arg], span: Span) -> TExprId {
        let api = api();
        let dt = &api.datatypes[d];
        let mut given = Vec::new();
        let mut seen = HashSet::default();
        // A misspelt field is told once, as a misspelling, not again as
        // the field left out.
        let mut meant = HashSet::default();
        for a in args {
            let Some(n) = a.name.as_ref() else {
                self.error(
                    self.tree.expr(a.value).span,
                    format!("`{path}` takes its fields by name"),
                );
                self.expr(a.value, None);
                continue;
            };
            if !seen.insert(n.text.clone()) {
                self.error(n.span, format!("`{}` is given twice", n.text));
                continue;
            }
            match dt.fields.get(&n.text) {
                // A Luau module's table: a wrong value names the field and
                // the Luau type it is read from.
                Some(t) if dt.luau.is_some() => {
                    let want = self.p.types.from_api(t);
                    let v = self.expr(a.value, Some(want));
                    let ty = self.p.expr(v).ty;
                    if !self.p.types.fits(ty, want) && ty != ERROR {
                        let at = self.p.expr(v).span;
                        let msg = format!(
                            "`{}` of {} is {}, and this is {}",
                            n.text,
                            dt.name,
                            self.name_of(want),
                            self.name_of(ty)
                        );
                        let luau = dt.luau.clone().unwrap_or_default();
                        self.diags
                            .push(Diagnostic::new(at, msg).help(format!("{} is {luau}", dt.name)));
                    }
                    let key = self
                        .p
                        .add(TExprKind::String(n.text.clone()), STRING, n.span);
                    given.push((key, v));
                }
                Some(t) => {
                    let want = self.p.types.from_api(t);
                    let v = self.expr_to(a.value, want);
                    let key = self
                        .p
                        .add(TExprKind::String(n.text.clone()), STRING, n.span);
                    given.push((key, v));
                }
                None => {
                    let near = Self::nearest(&n.text, dt.fields.keys().map(String::as_str));
                    let mut diag =
                        Diagnostic::new(n.span, format!("`{path}` takes no field `{}`", n.text));
                    if let Some(near) = near {
                        diag = diag.did_you_mean(&near);
                        meant.insert(near);
                    }
                    self.diags.push(diag);
                    self.expr(a.value, None);
                }
            }
        }
        let mut missing: Vec<&String> = dt
            .fields
            .iter()
            .filter(|(f, t)| {
                !seen.contains(*f)
                    && !meant.contains(*f)
                    && !matches!(t, roblox::ApiType::Optional(_) | roblox::ApiType::Any)
            })
            .map(|(f, _)| f)
            .collect();
        missing.sort();
        if !missing.is_empty() {
            let list: Vec<String> = missing.iter().map(|m| format!("`{m}`")).collect();
            self.error(span, format!("`{path}` needs {}", list.join(", ")));
        }
        let table_ty = self.p.types.add(Ty::Data(d as u32, Vec::new()));
        self.p.add(TExprKind::NewMap(given), table_ty, span)
    }

    /// `object.Name(args)`.
    fn method(
        &mut self,
        obj: ExprId,
        name: &tree::Name,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let api = api();
        let o = self.expr(obj, None);
        let oty = self.p.expr(o).ty;
        self.member(name.span, Recv::Ty(oty));
        if oty == LIFETIME {
            return self.life_method(o, name, args, span);
        }
        let mut found = self.p.types.get(oty).clone();
        if let Ty::Tag(sid) = found {
            let def = &self.p.structs[sid as usize];
            if def.fields.iter().any(|(n, _, _)| *n == name.text) {
                self.error(
                    name.span,
                    format!("`{}` is a field, not a method", name.text),
                );
                return self.err_expr(span);
            }
            let base = def.tag.unwrap();
            if api.member(base as usize, &name.text).is_none()
                && self.class_method(base, &name.text).is_none()
            {
                self.no_tag_member(sid, name);
                return self.err_expr(span);
            }
            found = Ty::Class(base);
        }
        // A copy of a model from a file holds what the model does, and Roblox
        // always makes it.
        if let Ty::Kids(sid) = found
            && self.asset_kids.contains_key(&sid)
            && name.text == "Clone"
            && args.is_empty()
        {
            return self.p.add(
                TExprKind::Method(o, name.text.clone(), Vec::new()),
                oty,
                span,
            );
        }
        if let Ty::Kids(sid) = found {
            let def = &self.p.structs[sid as usize];
            if def.fields.iter().any(|(n, _, _)| *n == name.text) {
                self.error(
                    name.span,
                    format!("`{}` is a child, not a method", name.text),
                );
                return self.err_expr(span);
            }
            let base = def.children.unwrap();
            if api.member(base as usize, &name.text).is_none()
                && self.class_method(base, &name.text).is_none()
            {
                self.no_tag_member(sid, name);
                return self.err_expr(span);
            }
            found = Ty::Class(base);
        }
        match found {
            Ty::Class(c) => match api.member(c as usize, &name.text) {
                Some((_, Member::Method(_))) => {
                    let path = format!("{}.{}", api.classes[c as usize].name, name.text);
                    let forms = api.method_forms(c as usize, &name.text);
                    let (args, mut ret) = self.sig_args(&path, &forms, args, span);
                    let sig = forms
                        .iter()
                        .find(|f| {
                            f.params.len() == args.len()
                                || (f.params.len() > args.len()
                                    && f.params[args.len()..].iter().all(|p| p.optional))
                        })
                        .unwrap_or(&forms[0]);
                    // `part.Clone()` gives a Part: the class it is called on.
                    if let roblox::ApiType::Optional(t) = &sig.ret
                        && **t == roblox::ApiType::Same
                    {
                        let me = self.p.types.add(Ty::Class(c));
                        ret = self.p.types.optional(me);
                    } else if sig.ret == roblox::ApiType::Same {
                        ret = self.p.types.add(Ty::Class(c));
                    }
                    self.p
                        .add(TExprKind::Method(o, name.text.clone(), args), ret, span)
                }
                Some(_) => {
                    let (_, member) = api.member(c as usize, &name.text).expect("found above");
                    let d = self.no_call(obj, name, args, member);
                    self.diags.push(d);
                    self.err_expr(span)
                }
                None => {
                    if let Some(fid) = self.class_method(c, &name.text) {
                        self.names.uses.push((name.span, Sym::Fn(fid)));
                        return self.fn_call(fid, Some(o), name.span, args, hint, span);
                    }
                    self.no_member_of(c as usize, name, obj);
                    self.err_expr(span)
                }
            },
            Ty::Data(d, targs) => match api.datatypes[d as usize].methods.get(&name.text) {
                Some(forms) => {
                    let path = format!("{}.{}", api.datatypes[d as usize].name, name.text);
                    let env = data_env(d, &targs);
                    let forms: Vec<&Sig> = forms.iter().collect();
                    // `participant.TryTakeDamage(Amount: 10, Source: "Fall")`:
                    // a package's method that takes one table of fields.
                    if let Some(table) = self.fields_arg(&path, &forms, args, span) {
                        let ret = self.p.types.from_api(&forms[0].ret);
                        return self.p.add(
                            TExprKind::Method(o, name.text.clone(), vec![table]),
                            ret,
                            span,
                        );
                    }
                    let (args, ret) = self.sig_args_in(&path, &forms, args, &env, hint, span);
                    self.p
                        .add(TExprKind::Method(o, name.text.clone(), args), ret, span)
                }
                None => {
                    let dt = &api.datatypes[d as usize];
                    let mut diag = if dt.fields.contains_key(&name.text) {
                        Diagnostic::new(
                            name.span,
                            format!("`{}` of {} is a field, not a method", name.text, dt.name),
                        )
                    } else {
                        let near = Self::nearest(&name.text, dt.methods.keys().map(String::as_str));
                        let mut diag = Diagnostic::new(
                            name.span,
                            format!("{} has no method `{}`", dt.name, name.text),
                        );
                        if let Some(near) = near {
                            diag = diag.did_you_mean(&near);
                        }
                        diag
                    };
                    if diag.help.is_none()
                        && let Some(luau) = &dt.luau
                    {
                        diag = diag.help(format!("{} is {luau}", dt.name));
                    }
                    self.diags.push(diag);
                    self.err_expr(span)
                }
            },
            Ty::List(t) => {
                let n = args.len();
                let arity = |c: &mut Self, want: usize, form: &str| {
                    if n != want || args.iter().any(|a| a.name.is_some()) {
                        let msg = format!("`{}` is written `{form}`", name.text);
                        let mut d = Diagnostic::new(span, msg);
                        if name.text == "count" {
                            d = d.help(
                                "it counts the items that fit: `list.len()` is how many there are",
                            );
                        }
                        c.diags.push(d);
                        false
                    } else {
                        true
                    }
                };
                match name.text.as_str() {
                    "len" if arity(self, 0, "list.len()") => {
                        self.p.add(TExprKind::ListLen(o), INT, span)
                    }
                    "push" if arity(self, 1, "list.push(value)") => {
                        let v = self.expr_to(args[0].value, t);
                        self.p.add(TExprKind::Push(o, v), UNIT, span)
                    }
                    "clear" if arity(self, 0, "list.clear()") => {
                        self.p.add(TExprKind::Clear(o), UNIT, span)
                    }
                    "retain" if arity(self, 1, "list.retain(|value| keep)") => {
                        let keep = self.p.types.add(Ty::Fn(vec![t], BOOL));
                        let f = self.expr_to(args[0].value, keep);
                        self.p.add(TExprKind::Retain(o, f), UNIT, span)
                    }
                    "sort" if arity(self, 1, "list.sort(|a, b| a.score > b.score)") => {
                        let before = self.p.types.add(Ty::Fn(vec![t, t], BOOL));
                        let f = self.expr_to(args[0].value, before);
                        self.p.add(TExprKind::Sort(o, f), UNIT, span)
                    }
                    "remove" if arity(self, 1, "list.remove(i)") => {
                        let i = self.expr_to(args[0].value, INT);
                        self.p.add(TExprKind::ListRemove(o, i), t, span)
                    }
                    "copy" if arity(self, 0, "list.copy()") => self.copy_of(o, span),
                    "find" if arity(self, 1, "list.find(|item| test)") => {
                        let test = self.p.types.add(Ty::Fn(vec![t], BOOL));
                        let f = self.expr_to(args[0].value, test);
                        let ty = self.p.types.optional(t);
                        self.p.add(TExprKind::ListFn(ListFn::Find, o, f), ty, span)
                    }
                    "filter" if arity(self, 1, "list.filter(|item| keep)") => {
                        let keep = self.p.types.add(Ty::Fn(vec![t], BOOL));
                        let f = self.expr_to(args[0].value, keep);
                        self.p
                            .add(TExprKind::ListFn(ListFn::Filter, o, f), oty, span)
                    }
                    "any" | "all" | "count"
                        if arity(self, 1, &format!("list.{}(|item| test)", name.text)) =>
                    {
                        let test = self.p.types.add(Ty::Fn(vec![t], BOOL));
                        let f = self.expr_to(args[0].value, test);
                        let (which, ty) = match name.text.as_str() {
                            "any" => (ListFn::Any, BOOL),
                            "all" => (ListFn::All, BOOL),
                            _ => (ListFn::Count, INT),
                        };
                        self.p.add(TExprKind::ListFn(which, o, f), ty, span)
                    }
                    "first" | "last" if arity(self, 0, &format!("list.{}()", name.text)) => {
                        let which = match name.text.as_str() {
                            "first" => ListFn::Find,
                            _ => ListFn::Last,
                        };
                        self.list_end(o, t, which, span)
                    }
                    "least" if arity(self, 1, "list.least(|item| number)") => {
                        self.list_least(o, t, args[0].value, span)
                    }
                    "map" if arity(self, 1, "list.map(|item| value)") => {
                        self.list_map(o, t, args[0].value, span)
                    }
                    "contains" if arity(self, 1, "list.contains(value)") => {
                        let v = self.expr_to(args[0].value, t);
                        if let Some(d) = self.never_held("contains", v, args[0].value, span) {
                            self.diags.push(d);
                        }
                        self.p.add(TExprKind::Contains(o, v), BOOL, span)
                    }
                    "pop" if arity(self, 0, "list.pop()") => {
                        let ty = self.p.types.optional(t);
                        self.p.add(TExprKind::Pop(o), ty, span)
                    }
                    "join" if arity(self, 1, "list.join(\", \")") => {
                        if !matches!(self.p.types.get(t), Ty::String | Ty::Error) {
                            let msg = format!(
                                "`join` makes one string of a list of strings, and this is a list of {}",
                                self.name_of(t)
                            );
                            let at = self.p.expr(o).span;
                            self.diags.push(
                                Diagnostic::new(at, msg)
                                    .help("make each a string first, as in `\"{n}\"` for an int"),
                            );
                        }
                        let sep = self.expr_to(args[0].value, STRING);
                        self.p.add(TExprKind::Join(o, sep), STRING, span)
                    }
                    "len" | "push" | "clear" | "retain" | "sort" | "remove" | "join" | "copy"
                    | "find" | "filter" | "map" | "contains" | "pop" | "any" | "all" | "count"
                    | "first" | "last" | "least" => self.err_expr(span),
                    // A walk, not a list: it is only a `for`'s head.
                    "enumerate" => {
                        self.diags.push(
                            Diagnostic::new(
                                name.span,
                                "`enumerate()` walks a list in a `for`, each item with its place",
                            )
                            .help("`for (i, item) in list.enumerate() { ... }`; `list.map(...)` makes a new list"),
                        );
                        self.err_expr(span)
                    }
                    other => {
                        let near = Self::nearest(
                            other,
                            [
                                "len",
                                "push",
                                "clear",
                                "retain",
                                "sort",
                                "remove",
                                "join",
                                "copy",
                                "find",
                                "filter",
                                "map",
                                "any",
                                "all",
                                "count",
                                "first",
                                "last",
                                "least",
                                "contains",
                                "pop",
                                "enumerate",
                            ]
                            .into_iter(),
                        );
                        self.no_list_method(obj, name, args, near);
                        self.err_expr(span)
                    }
                }
            }
            Ty::Map(..) if name.text == "len" => {
                if !args.is_empty() {
                    self.error(span, "`len` takes no values: `map.len()`");
                    return self.err_expr(span);
                }
                self.p.add(TExprKind::MapLen(o), INT, span)
            }
            Ty::Map(..) if name.text == "copy" => {
                if !args.is_empty() {
                    self.error(span, "`copy` takes no values: `map.copy()`");
                    return self.err_expr(span);
                }
                self.copy_of(o, span)
            }
            Ty::Map(..) if name.text == "clear" => {
                if !args.is_empty() {
                    self.error(span, "`clear` takes no values: `map.clear()`");
                    return self.err_expr(span);
                }
                self.p.add(TExprKind::Clear(o), UNIT, span)
            }
            Ty::Map(k, _) if name.text == "remove" => {
                if args.len() != 1 || args[0].name.is_some() {
                    self.error(span, "`remove` takes one value, the key");
                    return self.err_expr(span);
                }
                let key = self.expr_to(args[0].value, k);
                self.p.add(TExprKind::Remove(o, key), UNIT, span)
            }
            Ty::Map(..) => {
                self.no_map_method(name);
                self.err_expr(span)
            }
            Ty::Set(t) => self.set_method(o, t, name, args, span),
            Ty::Struct(sid, _) => self.struct_method(o, sid, name, args, span),
            Ty::Param(_) => self.bound_method(o, name, args, span),
            Ty::OwnEnum(eid, _) => self.enum_method(o, eid, name, args, span),
            Ty::Optional(_) if let Some(d) = self.asked_of_nil(obj, name, args, span) => {
                self.diags.push(d);
                self.err_expr(span)
            }
            Ty::Optional(_) => {
                let call = format!("{}(...)", name.text);
                let through = self.may_be_nil == Some(span);
                if let Some((what, help)) = self.nil_note(o, Some(obj), Some(&call), through) {
                    let msg = format!(
                        "{what} may be nil ({}), so it has no `{}`",
                        self.name_of(oty),
                        name.text
                    );
                    let at = self.p.expr(o).span;
                    self.diags.push(Diagnostic::new(at, msg).help(help));
                }
                self.err_expr(span)
            }
            Ty::Error => self.err_expr(span),
            _ => {
                if matches!(self.p.types.get(oty), Ty::Signal(..))
                    && let Some(d) = self.event_method(obj, name)
                {
                    self.diags.push(d);
                    return self.err_expr(span);
                }
                let msg = format!("{} has no method `{}`", self.name_of(oty), name.text);
                let d = Diagnostic::new(name.span, msg);
                let d = self.no_such_method(d, obj, oty, name, args, span);
                self.diags.push(d);
                self.err_expr(span)
            }
        }
    }

    /// `list.map(|item| value)`: a new list of what the function gives for
    /// each item, its type learned from the function.
    /// `list.first()` and `list.last()`: the item at that end, or nil. Every
    /// item fits, so each is what a `find` from its end gives.
    fn list_end(&mut self, o: TExprId, t: TypeId, which: ListFn, span: Span) -> TExprId {
        let item = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: "item".into(),
            ty: t,
            mutable: false,
            span,
            side: Side::Both,
            made: Made::Read,
        });
        let yes = self.p.add(TExprKind::Bool(true), BOOL, span);
        let test = self.p.types.add(Ty::Fn(vec![t], BOOL));
        let f = TExprKind::Closure {
            params: vec![item],
            body: Block {
                stmts: Vec::new(),
                tail: Some(yes),
            },
        };
        let f = self.p.add(f, test, span);
        let ty = self.p.types.optional(t);
        self.p.add(TExprKind::ListFn(which, o, f), ty, span)
    }

    /// `list.least(|item| number)`: the item with the least number, the
    /// first of equals; one whose function gives nil doesn't count.
    fn list_least(&mut self, o: TExprId, t: TypeId, arg: ExprId, span: Span) -> TExprId {
        let f = self.item_fn("least", t, arg);
        let fty = self.p.expr(f).ty;
        let Ty::Fn(_, given) = self.p.types.get(fty).clone() else {
            return self.err_expr(span);
        };
        let kind = self.p.types.base(self.p.types.strip_optional(given));
        if !matches!(
            self.p.types.get(kind),
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Error
        ) {
            let at = match &self.p.expr(f).kind {
                TExprKind::Closure { body, .. } if body.tail.is_some() => {
                    self.p.expr(body.tail.unwrap()).span
                }
                _ => self.p.expr(f).span,
            };
            let msg = format!(
                "`least` looks for the item with the least number, and this gives {}",
                self.name_of(given)
            );
            self.diags.push(Diagnostic::new(at, msg).help(
                "give the number: `men.least(|man| (man.pos - at).Magnitude)`, and `nil` for one that doesn't count",
            ));
            return self.err_expr(span);
        }
        let ty = self.p.types.optional(t);
        self.p.add(TExprKind::ListFn(ListFn::Least, o, f), ty, span)
    }

    fn list_map(&mut self, o: TExprId, t: TypeId, arg: ExprId, span: Span) -> TExprId {
        let f = self.item_fn("map", t, arg);
        let fty = self.p.expr(f).ty;
        let Ty::Fn(_, made) = self.p.types.get(fty).clone() else {
            return self.err_expr(span);
        };
        let at = self.p.expr(f).span;
        if !self.list_item_ok(made, at) {
            return self.err_expr(span);
        }
        let ty = self.p.types.add(Ty::List(made));
        self.p.add(TExprKind::ListFn(ListFn::Map, o, f), ty, span)
    }

    /// A list's function of one item, whatever it gives; one of anything else
    /// is told of, and is an error.
    fn item_fn(&mut self, what: &str, t: TypeId, arg: ExprId) -> TExprId {
        let f = match &self.tree.expr(arg).kind {
            ExprKind::Closure { params, ret, body } => {
                let aspan = self.tree.expr(arg).span;
                // Lines that end in `return` say what they give when told;
                // `least`'s give a number, or nil.
                let gives = match body {
                    tree::ClosureBody::Block(_) if what == "least" => {
                        Some(self.p.types.optional(NUMBER))
                    }
                    _ => None,
                };
                self.closure_with(params, *ret, body, Some(vec![t]), gives, aspan)
            }
            _ => self.expr(arg, None),
        };
        let fty = self.p.expr(f).ty;
        let at = self.p.expr(f).span;
        match self.p.types.get(fty).clone() {
            Ty::Fn(ps, _) if ps.len() == 1 && self.p.types.fits(t, ps[0]) => f,
            Ty::Error => f,
            // One written in place with more values is told of already.
            Ty::Fn(..) if matches!(self.p.expr(f).kind, TExprKind::Closure { .. }) => {
                self.err_expr(at)
            }
            _ => {
                let msg = format!(
                    "`{what}` takes a function of one {}, and this is {}",
                    self.name_of(t),
                    self.name_of(fty)
                );
                self.error(at, msg);
                self.err_expr(at)
            }
        }
    }

    /// `Part(Name: "Coin", Parent: workspace)`.
    fn new_instance(&mut self, class: usize, args: &[Arg], span: Span) -> TExprId {
        let api = api();
        let cl = &api.classes[class];
        if !cl.creatable {
            let msg = if cl.service {
                format!(
                    "`{}` is a service: use it by its name, without `(...)`",
                    cl.name
                )
            } else {
                format!("Roblox does not let scripts make a `{}`", cl.name)
            };
            self.error(span, msg);
            return self.err_expr(span);
        }
        let mut props: Vec<(Name, TExprId)> = Vec::new();
        let me = self.p.types.add(Ty::Class(class as u32));
        // A label's text: rich text where `RichText: true` is written, and a
        // `Rich` given to it turns `RichText` on.
        let shows_rich = matches!(
            api.member(class, "RichText"),
            Some((_, Member::Prop { .. }))
        );
        let rich_on = args.iter().find_map(|a| {
            (a.name.as_ref()?.text == "RichText").then(|| match &self.tree.expr(a.value).kind {
                ExprKind::Bool(b) => Some(*b),
                _ => None,
            })
        });
        let mut rich_given = false;
        for a in args {
            if let Some(name) = &a.name {
                self.member(name.span, Recv::Ty(me));
            }
            let Some(name) = &a.name else {
                let s = self.tree.expr(a.value).span;
                self.error(
                    s,
                    format!(
                        "name the property: `{}(Name: \"x\", Parent: workspace)`",
                        cl.name
                    ),
                );
                continue;
            };
            if props.iter().any(|(n, _)| *n == name.text) {
                self.error(name.span, format!("`{}` is set twice", name.text));
            }
            match api.member(class, &name.text) {
                Some((_, Member::Prop { ty, readonly })) => {
                    if *readonly {
                        self.error(
                            name.span,
                            format!("`{}` can be read but not set", name.text),
                        );
                    }
                    let ty = self.p.types.from_api(ty);
                    let v = if shows_rich && name.text == "Text" && rich_on == Some(Some(true)) {
                        self.expr_to(a.value, RICH)
                    } else if shows_rich && name.text == "Text" {
                        let v = self.expr(a.value, Some(ty));
                        let v = self.shown_line(v).unwrap_or(v);
                        if self.p.expr(v).ty == RICH {
                            rich_given = true;
                            if rich_on == Some(Some(false)) {
                                let at = self.p.expr(v).span;
                                self.diags.push(
                                    Diagnostic::new(
                                        at,
                                        "a `Rich` shows its tags only with `RichText` on",
                                    )
                                    .help(
                                        "leave `RichText` out: a label given a `Rich` turns it on",
                                    ),
                                );
                            }
                        } else {
                            self.expect_from(v, ty, Some(a.value));
                        }
                        v
                    } else {
                        self.expr_to(a.value, ty)
                    };
                    props.push((name.text.as_str().into(), v));
                }
                Some((_, Member::Callback(_))) => self.callback(name.span, &name.text),
                Some(_) => {
                    let d = self.event_as_property(class, name, Some(a.value), None);
                    self.diags.push(d);
                }
                None => self.no_member(class, name, None),
            }
        }
        if rich_given && rich_on.is_none() {
            // Before the text, so it is read as rich text from the start.
            let at = props
                .iter()
                .position(|(n, _)| n == "Text")
                .unwrap_or(props.len());
            let on = self.p.add(TExprKind::Bool(true), BOOL, span);
            props.insert(at, ("RichText".into(), on));
            // Roblox's translation would take its tags out: Rivet's lines
            // are translated already.
            if !props.iter().any(|(n, _)| n == "AutoLocalize") {
                let off = self.p.add(TExprKind::Bool(false), BOOL, span);
                props.insert(at, ("AutoLocalize".into(), off));
            }
        }
        // A list or grid shows its children as written. Roblox sorts them by
        // name unless told, which puts every Frame above every TextLabel.
        if !props.iter().any(|(n, _)| n == "SortOrder")
            && (api.class("UIGridStyleLayout")).is_some_and(|l| api.is_a(class, l))
            && let Some((_, Member::Prop { ty, .. })) = api.member(class, "SortOrder")
        {
            let ty = self.p.types.from_api(ty);
            let item = TExprKind::EnumItem("SortOrder".to_string(), "LayoutOrder".to_string());
            let item = self.p.add(item, ty, span);
            props.push(("SortOrder".into(), item));
        }
        let ty = self.p.types.add(Ty::Class(class as u32));
        self.p
            .add(TExprKind::NewInstance(cl.name.clone(), props), ty, span)
    }

    /// `Kind(value: 1, size: 2.5)`.
    fn new_struct(
        &mut self,
        s: StructId,
        args: &[Arg],
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let def = self.p.structs[s as usize].clone();
        if def.entity.is_some() || def.per_player {
            let n = &def.name;
            let msg = if def.per_player {
                format!(
                    "a `{n}` is each player's own: Rivet makes one as each joins, and `{n}.of(player)` reads it"
                )
            } else {
                format!("a `{n}` is an entity: make one with `{n}.add(field: value)`")
            };
            let mut d = Diagnostic::new(span, msg);
            if def.per_player && self.in_test {
                d = d.help(format!(
                    "a player joins in a test, `let ana = await join(\"Ana\")`, and theirs is `{}.of(ana)!`",
                    def.name
                ));
            }
            self.diags.push(d);
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        if self.is_sending(s) && args.is_empty() {
            let of = hint.and_then(|h| match self.p.types.get(self.p.types.strip_optional(h)) {
                Ty::Struct(hs, hargs) if *hs == s => Some(hargs[0]),
                _ => None,
            });
            if let Some(of) = of {
                return self.new_sending(s, of, span);
            }
        }
        let mut given: Vec<(Name, TExprId)> = Vec::new();
        // A generic struct's types come from where it is made, or from its
        // values: `let e: Event[int] = Event()`, `Box(value: 5)`.
        let mut found: HashMap<TypeId, TypeId> = HashMap::default();
        if let Some(h) = hint
            && let Ty::Struct(hs, hargs) = self.p.types.get(h).clone()
            && hs == s
        {
            found.extend(def.params.iter().copied().zip(hargs));
        }
        // Nothing more is said when the type it should have, or a value, is
        // already an error.
        let mut told = hint == Some(ERROR);
        let mut later = Vec::new();
        // A misspelt field is told once, as a misspelling.
        let mut meant: Vec<String> = Vec::new();
        let me = self.p.types.add(Ty::Struct(s, def.params.clone()));
        let mut by_place = false;
        for a in args {
            if let Some(name) = &a.name {
                self.member(name.span, Recv::Ty(me));
            }
            let Some(name) = &a.name else {
                if !by_place {
                    let fields: Vec<String> = def.fields.iter().map(|f| f.0.to_string()).collect();
                    let d = self.by_names(&def.name, &fields, args, span);
                    self.diags.push(d);
                }
                by_place = true;
                continue;
            };
            if !self.open_field(s, name) {
                self.expr(a.value, None);
                meant.push(name.text.clone());
                continue;
            }
            let Some((_, ty, _)) = def.fields.iter().find(|(n, _, _)| *n == name.text) else {
                let near = Self::nearest(&name.text, def.fields.iter().map(|(n, _, _)| n.as_str()));
                let mut d = Diagnostic::new(
                    name.span,
                    format!("`{}` has no field `{}`", self.struct_called(s), name.text),
                );
                if let Some(near) = near {
                    d = d.did_you_mean(&near);
                    meant.push(near);
                }
                self.diags.push(d);
                continue;
            };
            if given.iter().any(|(n, _)| *n == name.text) {
                self.error(name.span, format!("`{}` is given twice", name.text));
            }
            let want = *ty;
            let known = self.p.types.subst(want, &found);
            let v = if self.p.types.has_param(known) {
                let closure = matches!(self.tree.expr(a.value).kind, ExprKind::Closure { .. });
                let v = self.expr(a.value, closure.then_some(known));
                let have = self.p.expr(v).ty;
                if have == ERROR {
                    told = true;
                } else if let Err((t, before, now)) = self.p.types.learn(want, have, &mut found) {
                    let msg = format!(
                        "`{}` is {} from an earlier value, and this is {}",
                        self.name_of(t),
                        self.name_of(before),
                        self.name_of(now)
                    );
                    self.error(self.p.expr(v).span, msg);
                    told = true;
                }
                later.push((v, want));
                v
            } else {
                self.expr_to(a.value, known)
            };
            given.push((name.text.as_str().into(), v));
        }
        let mut targs = Vec::new();
        for &t in &def.params {
            match found.get(&t).copied() {
                _ if told => targs.push(ERROR),
                Some(u) => {
                    if !self.param_fits(t, u, span) {
                        told = true;
                    }
                    targs.push(u);
                }
                None => {
                    told = true;
                    let n = &def.name;
                    let msg = format!("`{n}` can't tell what `{}` is here", self.name_of(t));
                    let ts = vec!["int"; def.params.len()].join(", ");
                    self.diags.push(Diagnostic::new(span, msg).help(format!(
                        "put it where its type is known: `let x: {n}[{ts}] = {n}(...)`"
                    )));
                    targs.push(ERROR);
                }
            }
        }
        if !told {
            // A value that told a type, against its field's type now known.
            for (v, want) in later {
                let want = self.p.types.subst(want, &found);
                self.expect(v, want);
            }
        }
        if self.rules == Some(s) && !given.iter().any(|(g, _)| g == "hands_hold") {
            let hands = def.fields.iter().find(|f| f.0 == "hands");
            let hands = hands.map_or(ERROR, |f| self.p.types.subst(f.1, &found));
            let made = self.hands_hold(if told { ERROR } else { hands }, span);
            given.push(("hands_hold".into(), made));
        }
        // Rivet's own to fill, now that its type is known.
        for (n, want, d) in &def.fields {
            if let &Ty::Struct(of, _) = self.p.types.get(*want)
                && (self.is_sending(of) || self.walkers.contains(&of))
                && d.is_none()
                && !given.iter().any(|(g, _)| g == n)
            {
                let known = self.p.types.subst(*want, &found);
                let made = match self.p.types.get(known) {
                    Ty::Struct(_, ts) if !told => {
                        let held = ts[0];
                        if self.is_sending(of) {
                            self.new_sending(of, held, span)
                        } else {
                            self.new_walks(of, held, span)
                        }
                    }
                    _ => self.err_expr(span),
                };
                given.push((*n, made));
            }
        }
        // Its own default, still being checked, makes this one.
        if !self.unmade.is_empty()
            && let Some((n, t, _)) = def.fields.iter().find(|(n, _, d)| {
                d.is_none() && !given.iter().any(|(g, _)| g == n) && self.unmade.contains(&(s, *n))
            })
        {
            let msg = format!("making `{}` here makes another, without end", def.name);
            let t = self.p.types.strip_optional(*t);
            let help = format!("let one have none: `{n}: {}? = nil`", self.name_of(t));
            self.diags.push(Diagnostic::new(span, msg).help(help));
            return self.err_expr(span);
        }
        let missing: Vec<&str> = def
            .fields
            .iter()
            .filter(|(n, _, d)| {
                d.is_none() && !given.iter().any(|(g, _)| g == n) && !meant.iter().any(|m| n == m)
            })
            .map(|(n, _, _)| n.as_str())
            .collect();
        // What no other file can give.
        let own = missing
            .iter()
            .find_map(|m| def.private.iter().find(|(p, _)| p == m))
            .filter(|_| !by_place);
        if let Some(&(ref field, at)) = own
            && let (home, here) = (self.module_of(at), self.module_of(span))
            && !crate::source::together(&self.parts[home].name, &self.parts[here].name)
        {
            let msg = format!(
                "`{}` is made in `{}` alone: its `{field}` is private and has no default",
                def.name, self.parts[home].name
            );
            self.error(span, msg);
        } else if !missing.is_empty() && !by_place {
            self.error(
                span,
                format!(
                    "`{}` needs {}",
                    def.name,
                    missing
                        .iter()
                        .map(|m| format!("`{m}`"))
                        .collect::<Vec<_>>()
                        .join(", ")
                ),
            );
        }
        for (n, _, d) in &def.fields {
            if let Some(d) = d
                && !given.iter().any(|(g, _)| g == n)
            {
                given.push((*n, *d));
            }
        }
        let ty = if told {
            ERROR
        } else {
            self.p.types.add(Ty::Struct(s, targs))
        };
        self.p.add(TExprKind::NewStruct(s, given), ty, span)
    }

    /// Whether the struct is `rivet.sending`'s `Sending[T]`.
    fn is_sending(&self, s: StructId) -> bool {
        self.p.sending == Some(s)
    }

    /// `Sending[T]`: the functions the writer makes for the type.
    fn new_sending(&mut self, s: StructId, of: TypeId, span: Span) -> TExprId {
        if of == ERROR {
            return self.err_expr(span);
        }
        if let Some((what, why)) = self.not_written(of, self.name_of(of), &mut Vec::new()) {
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{}` can't be sent: {what} {why}", self.name_of(of)),
                )
                .help("send what it holds, or leave the field out with `@sent(never)`"),
            );
            return self.err_expr(span);
        }
        let known = self.p.sendings.iter().position(|&t| t == of);
        let i = known.unwrap_or_else(|| {
            self.p.sendings.push(of);
            self.p.sendings.len() - 1
        });
        let i = self.p.add(TExprKind::Number((i + 1) as f64), INT, span);
        let ty = self.p.types.add(Ty::Struct(s, vec![of]));
        self.p
            .add(TExprKind::Static("rivet_sends".into(), vec![i]), ty, span)
    }

    /// What in a type a `Sending` can't write into a buffer, and why.
    fn not_written(
        &mut self,
        ty: TypeId,
        what: String,
        seen: &mut Vec<TypeId>,
    ) -> Option<(String, String)> {
        let no = |why: &str| Some((what.clone(), why.to_string()));
        match self.p.types.get(self.p.types.base(ty)).clone() {
            Ty::Int | Ty::Number | Ty::Moment | Ty::String | Ty::Rich | Ty::Bool | Ty::Error => {
                None
            }
            Ty::Data(d, _) => match api().datatypes[d as usize].name.as_str() {
                "Vector3" | "Vector2" | "Color3" | "CFrame" => None,
                name => no(&format!("is a `{name}`, which goes in no buffer")),
            },
            Ty::Class(_) | Ty::Tag(_) => no("is an Instance, which goes in no buffer"),
            Ty::Param(_) => no("is known only where this is used"),
            Ty::Optional(t) | Ty::List(t) => self.not_written(t, what, seen),
            Ty::Map(k, v) => {
                let key = self.not_written(k, what.clone(), seen);
                key.or_else(|| self.not_written(v, what, seen))
            }
            Ty::Struct(..) | Ty::OwnEnum(..) if self.p.holds_itself(ty, seen) => no("holds itself"),
            Ty::Struct(s, _) => {
                let def = &self.p.structs[s as usize];
                if def.saved || def.per_player || def.children.is_some() || def.tag.is_some() {
                    return no("is no plain struct");
                }
                let name = def.name.clone();
                let fields: Vec<String> = def.fields.iter().map(|f| f.0.to_string()).collect();
                let left: Vec<bool> = fields.iter().map(|f| def.unsent(f)).collect();
                seen.push(ty);
                let held = self.p.held(ty);
                let mut found = None;
                for ((f, left), t) in fields.iter().zip(left).zip(held) {
                    if !left && found.is_none() {
                        found = self.not_written(t, format!("`{name}.{f}`"), seen);
                    }
                }
                seen.pop();
                found
            }
            Ty::OwnEnum(e, _) => {
                let def = &self.p.enums[e as usize];
                let cases = def.cases.iter();
                let names: Vec<String> = cases
                    .flat_map(|c| {
                        c.fields
                            .iter()
                            .map(|_| format!("`{}.{}`", def.name, c.name))
                    })
                    .collect();
                seen.push(ty);
                let held = self.p.held(ty);
                let mut each = names.into_iter().zip(held);
                let found = each.find_map(|(name, t)| self.not_written(t, name, seen));
                seen.pop();
                found
            }
            _ => no("goes in no buffer"),
        }
    }

    // ---- Lists ----

    /// `[a, b, c]`, or `[]` where the place says the list's type.
    fn list(&mut self, items: &[ExprId], hint: Option<TypeId>, span: Span) -> TExprId {
        let want = hint.and_then(|t| match self.p.types.get(self.p.types.strip_optional(t)) {
            Ty::List(e) => Some(*e),
            _ => None,
        });
        let elem = match want {
            Some(e) => e,
            None if items.is_empty() => {
                self.error(span, self.empty_needs(span, "[string]", "[]"));
                return self.err_expr(span);
            }
            None => {
                // The type every value fits.
                let mut values = Vec::new();
                let mut elem: Option<TypeId> = None;
                for &i in items {
                    let v = self.expr(i, elem);
                    let ty = self.p.expr(v).ty;
                    elem = match elem {
                        None => Some(ty),
                        Some(e) => match self.p.types.join(e, ty) {
                            Some(t) => Some(t),
                            None => {
                                let msg = format!(
                                    "a list holds one type, and this is {} among {}",
                                    self.name_of(ty),
                                    self.name_of(e)
                                );
                                let at = self.p.expr(v).span;
                                self.diags.push(Diagnostic::new(at, msg).help(
                                    "a tuple holds some of each in a known order, `(\"Ana\", 3)`; an enum is one or another, each case holding its own",
                                ));
                                Some(e)
                            }
                        },
                    };
                    values.push(v);
                }
                let elem = elem.unwrap();
                if !self.list_item_ok(elem, span) {
                    return self.err_expr(span);
                }
                let ty = self.p.types.add(Ty::List(elem));
                return self.p.add(TExprKind::NewList(values), ty, span);
            }
        };
        let values = items.iter().map(|&i| self.expr_to(i, elem)).collect();
        let ty = self.p.types.add(Ty::List(elem));
        self.p.add(TExprKind::NewList(values), ty, span)
    }

    /// `["Ana": 9, "Bo": 12]`.
    fn map(&mut self, entries: &[(ExprId, ExprId)], hint: Option<TypeId>, span: Span) -> TExprId {
        let want = hint.and_then(|t| match self.p.types.get(self.p.types.strip_optional(t)) {
            Ty::Map(k, v) => Some((*k, *v)),
            _ => None,
        });
        let mut out = Vec::new();
        let (mut kt, mut vt) = (want.map(|w| w.0), want.map(|w| w.1));
        // A key written twice: the map keeps only the last value.
        let mut written: Vec<String> = Vec::new();
        for &(k, _) in entries {
            let key = self.tree.expr(k);
            if matches!(
                key.kind,
                ExprKind::String(_) | ExprKind::Number(..) | ExprKind::Bool(_) | ExprKind::Case(_)
            ) {
                let text = self.tree.sexp_expr(k);
                if written.contains(&text) {
                    let shown = crate::syntax::print::print_expr(self.tree, k);
                    self.diags.push(
                        Diagnostic::new(key.span, format!("`{shown}` is a key twice in this map"))
                            .help("a map keeps one value for each key: take one of them out"),
                    );
                }
                written.push(text);
            }
        }
        for &(k, v) in entries {
            let key = self.tree.expr(k);
            let (ke, ve) = match &key.kind {
                // `[.Weapon: Stack(item: .Stick)]`: nothing says the key's
                // enum, so the help names the map's type.
                ExprKind::Case(name) if kt.is_none() => {
                    let (name, at) = (name.text.clone(), key.span);
                    let ve = self.expr(v, vt);
                    let value = self.p.expr(ve).ty;
                    let keys = self.case_enums(&name, true);
                    let key_ty = keys.first().map_or("Goal", |n| n.as_str());
                    let value = if value == ERROR {
                        "...".to_string()
                    } else {
                        self.name_of(value)
                    };
                    let help = if keys.len() == 1 {
                        format!(
                            "give the map its type, `[{key_ty}: {value}]`, or write the key whole, `{key_ty}.{name}`"
                        )
                    } else {
                        format!("give the map its type, as in `[{key_ty}: {value}]`")
                    };
                    self.diags.push(
                        Diagnostic::new(at, format!("`.{name}` needs to know its enum here"))
                            .help(help),
                    );
                    (self.err_expr(at), ve)
                }
                _ => (self.expr(k, kt), self.expr(v, vt)),
            };
            for (e, slot) in [(ke, &mut kt), (ve, &mut vt)] {
                let ty = self.p.expr(e).ty;
                match *slot {
                    None => *slot = Some(ty),
                    Some(t) => match self.p.types.join(t, ty) {
                        Some(j) if want.is_none() => *slot = Some(j),
                        Some(_) if self.p.types.fits(ty, t) => {}
                        _ => {
                            let msg = format!(
                                "a map holds one type of key and one of value, and this is {} among {}",
                                self.name_of(ty),
                                self.name_of(t)
                            );
                            let at = self.p.expr(e).span;
                            self.error(at, msg);
                        }
                    },
                }
            }
            out.push((ke, ve));
        }
        let (k, v) = (kt.unwrap(), vt.unwrap());
        // A map Roblox takes, such as a key's metadata, holds `any`: then each
        // value given must not be nil.
        let given: Vec<(TypeId, Span)> = if v == ANY {
            out.iter()
                .map(|&(_, ve)| (self.p.expr(ve).ty, self.p.expr(ve).span))
                .filter(|&(t, _)| self.p.types.is_optional(t) && t != ERROR && t != ANY)
                .collect()
        } else {
            Vec::new()
        };
        for (t, at) in given {
            let msg = format!(
                "a map's value cannot be nil, and this is {}",
                self.name_of(t)
            );
            self.diags
                .push(Diagnostic::new(at, msg).help("leave the key out instead"));
        }
        if v != ANY && self.p.types.is_optional(v) && v != ERROR {
            let msg = format!(
                "a map's value cannot be nil, and this is {}",
                self.name_of(v)
            );
            self.diags
                .push(Diagnostic::new(span, msg).help("leave the key out instead"));
        }
        let ty = self.p.types.add(Ty::Map(k, v));
        self.p.add(TExprKind::NewMap(out), ty, span)
    }

    /// A set cannot hold nil: Luau's tables take no nil key.
    fn set_item_ok(&mut self, item: TypeId, span: Span) -> bool {
        if matches!(self.p.types.get(item), Ty::Optional(_) | Ty::Nil) {
            let msg = format!(
                "a set cannot hold nil, and this holds {}",
                self.name_of(item)
            );
            self.diags
                .push(Diagnostic::new(span, msg).help("hold the values themselves: `Set[Part]`"));
            return false;
        }
        true
    }

    /// `Set([a, b])`, or `Set([])` where the type it should have says what
    /// it holds.
    fn new_set(&mut self, args: &[Arg], hint: Option<TypeId>, span: Span) -> TExprId {
        let want = hint.and_then(|t| match self.p.types.get(self.p.types.strip_optional(t)) {
            Ty::Set(t) => Some(*t),
            _ => None,
        });
        let [a] = args else {
            for a in args {
                self.expr(a.value, None);
            }
            self.diags.push(
                Diagnostic::new(span, "a set is made from a list: `Set([a, b])`")
                    .help("`Set([])` makes an empty one"),
            );
            return self.err_expr(span);
        };
        if let Some(n) = &a.name {
            self.error(n.span, "a set is made from a list, given without a name");
        }
        let empty =
            matches!(&self.tree.expr(a.value).kind, ExprKind::List(items) if items.is_empty());
        if empty && want.is_none() {
            if hint != Some(ERROR) {
                self.error(span, self.empty_needs(span, "Set[string]", "Set([])"));
            }
            return self.err_expr(span);
        }
        let list = match want {
            Some(t) => {
                let lt = self.p.types.add(Ty::List(t));
                self.expr_to(a.value, lt)
            }
            None => self.expr(a.value, None),
        };
        let lty = self.p.expr(list).ty;
        let item = match self.p.types.get(lty) {
            Ty::List(t) => *t,
            Ty::Error => return self.err_expr(span),
            _ => {
                let msg = format!(
                    "a set is made from a list, and this is {}",
                    self.name_of(lty)
                );
                let at = self.p.expr(list).span;
                self.error(at, msg);
                return self.err_expr(span);
            }
        };
        if !self.set_item_ok(item, span) {
            return self.err_expr(span);
        }
        let ty = self.p.types.add(Ty::Set(item));
        self.p.add(TExprKind::NewSet(list), ty, span)
    }

    /// `set.add(x)`, `remove(x)`, `has(x)`, `len()` and `clear()`.
    fn set_method(
        &mut self,
        o: TExprId,
        t: TypeId,
        name: &tree::Name,
        args: &[Arg],
        span: Span,
    ) -> TExprId {
        const METHODS: [&str; 6] = ["add", "remove", "has", "len", "clear", "copy"];
        let want = match name.text.as_str() {
            "add" | "remove" | "has" => 1,
            "len" | "clear" | "copy" => 0,
            other => {
                let mut d = Diagnostic::new(name.span, format!("a set has no method `{other}`"));
                if let Some(near) = Self::nearest(other, METHODS.into_iter()) {
                    d = d.did_you_mean(&near);
                }
                self.diags.push(d);
                for a in args {
                    self.expr(a.value, None);
                }
                return self.err_expr(span);
            }
        };
        if args.len() != want || args.iter().any(|a| a.name.is_some()) {
            let form = if want == 1 { "(value)" } else { "()" };
            self.error(
                span,
                format!("`{}` is written `set.{}{form}`", name.text, name.text),
            );
            for a in args {
                self.expr(a.value, None);
            }
            return self.err_expr(span);
        }
        match name.text.as_str() {
            "add" => {
                let v = self.expr_to(args[0].value, t);
                self.p.add(TExprKind::SetAdd(o, v), UNIT, span)
            }
            "remove" => {
                let v = self.expr_to(args[0].value, t);
                self.p.add(TExprKind::Remove(o, v), UNIT, span)
            }
            "has" => {
                let v = self.expr_to(args[0].value, t);
                if let Some(d) = self.never_held("has", v, args[0].value, span) {
                    self.diags.push(d);
                }
                let held = self.p.types.optional(BOOL);
                let read = self.p.add(TExprKind::Index(o, v), held, span);
                let nil = self.p.add(TExprKind::Nil, NIL, span);
                self.p
                    .add(TExprKind::Binary(BinOp::Ne, read, nil), BOOL, span)
            }
            "len" => self.p.add(TExprKind::MapLen(o), INT, span),
            "copy" => self.copy_of(o, span),
            _ => self.p.add(TExprKind::Clear(o), UNIT, span),
        }
    }

    /// A list cannot hold nil: Luau's lists end at the first nil.
    fn list_item_ok(&mut self, elem: TypeId, span: Span) -> bool {
        match self.p.types.get(elem) {
            Ty::Optional(_) | Ty::Nil => {
                let msg = format!(
                    "a list cannot hold nil, and this holds {}",
                    self.name_of(elem)
                );
                self.diags.push(
                    Diagnostic::new(span, msg).help("a map, `[int: Part]`, can leave places empty"),
                );
                false
            }
            Ty::Unit | Ty::Never => {
                self.error(span, "a list holds values, and this gives none");
                false
            }
            _ => true,
        }
    }

    // ---- match ----

    fn match_(
        &mut self,
        scrutinee: ExprId,
        arms: &[tree::Arm],
        hint: Option<TypeId>,
        as_value: bool,
        span: Span,
    ) -> TExprId {
        let s = self.expr(scrutinee, None);
        let mut sty = self.p.expr(s).ty;
        let kind = self.p.types.get(self.p.types.base(sty)).clone();
        let ok = matches!(
            kind,
            Ty::OwnEnum(..)
                | Ty::Enum(_)
                | Ty::Int
                | Ty::Number
                | Ty::String
                | Ty::Bool
                | Ty::Result(..)
                | Ty::Error
        );
        if let Ty::Struct(..) = kind {
            self.planned(
                self.p.expr(s).span,
                "testing a struct's fields with `match`",
            );
            return self.err_expr(span);
        }
        if !ok {
            let msg = format!(
                "`match` goes over an enum, a Result, a number, a string or a bool, and this is {}",
                self.name_of(sty)
            );
            let at = self.p.expr(s).span;
            let mut d = Diagnostic::new(at, msg);
            if self.p.types.is_optional(sty) {
                d = d.help(self.match_maybe(scrutinee));
            } else if let Ty::Tuple(ts) = self.p.types.get(sty) {
                let names = ["a", "b", "c", "d", "e", "f"];
                let names = names[..ts.len().min(names.len())].join(", ");
                d = d.help(format!(
                    "take it apart, and ask with an `if`: `let ({names}) = {}`",
                    self.text_of(scrutinee)
                ));
            }
            self.diags.push(d);
            // Its arms say nothing more until it is one of those.
            sty = ERROR;
        }
        let want = if as_value {
            Want::Value(hint)
        } else {
            Want::Nothing
        };
        let mut out = Vec::new();
        // Cases an arm without a guard takes, and whether one takes anything.
        let mut covered: Vec<u32> = Vec::new();
        // What arms that name cases among a case's values take: the case,
        // the value, its enum and the cases named there.
        let mut within: Vec<(u32, usize, EnumId, Vec<u32>)> = Vec::new();
        let mut any = false;
        let mut bools = [false, false];
        // What holds at the end of each arm.
        let mut ways = Vec::new();
        for arm in arms {
            self.scopes.push(HashMap::default());
            let mut pats = Vec::new();
            let mut tests = Vec::new();
            let outer = std::mem::take(&mut self.prelude);
            let outer_inner = std::mem::take(&mut self.inner);
            let outer_locals = std::mem::take(&mut self.inner_locals);
            for &p in &arm.pats {
                let pat = self.pattern(p, sty, arm.pats.len() > 1);
                pats.push(pat);
                tests.push(std::mem::take(&mut self.inner));
            }
            self.inner = outer_inner;
            self.inner_locals = outer_locals;
            let prelude = std::mem::replace(&mut self.prelude, outer);
            if let (Some(g), false) = (arm.guard, prelude.is_empty()) {
                let at = self.tree.expr(g).span;
                self.planned(at, "an `if` on an arm that takes a tuple apart");
            }
            let pspan = {
                let first = self.tree.pat(arm.pats[0]).span;
                first.to(self.tree.pat(*arm.pats.last().unwrap()).span)
            };
            let (pats, inner, arm_within) = self.join_inner(pats, tests, pspan);
            let written = arm.guard.map(|g| self.expr_to(g, BOOL));
            let told = arm.guard.map_or(Vec::new(), |g| self.told_by(g).0);
            let arm_within = arm_within.map(|w| Within {
                guarded: written.is_some(),
                ..w
            });
            let guard = match (inner, written) {
                (Some(a), Some(b)) => {
                    let at = self.p.expr(a).span.to(self.p.expr(b).span);
                    Some(self.p.add(TExprKind::Binary(BinOp::And, a, b), BOOL, at))
                }
                (a, b) => a.or(b),
            };
            let (mut body, end) = self.one_way(told, |c| c.arm_body(arm.body, want));
            ways.push(end);
            body.stmts.splice(0..0, prelude);
            self.scopes.pop();
            if let Some(w) = &arm_within
                && !w.guarded
            {
                for p in &pats {
                    if let Pattern::Case(c, _) = p {
                        within.push((*c, w.slot, w.of, w.cases.clone()));
                    }
                }
            }
            if guard.is_none() {
                for p in &pats {
                    match p {
                        Pattern::Any => any = true,
                        Pattern::Case(c, _) => covered.push(*c),
                        Pattern::Value(v) => {
                            if let TExprKind::Bool(b) = self.p.expr(*v).kind {
                                bools[b as usize] = true;
                            }
                        }
                    }
                }
            }
            out.push(Arm {
                pats,
                guard,
                body,
                within: arm_within,
            });
        }
        if !ways.is_empty() {
            self.ways_met(ways);
        }
        // A case is covered too when the arms name every case of the enum in
        // one of its values; otherwise the cases they leave are what it misses.
        let mut partly: HashMap<u32, (usize, Vec<String>)> = HashMap::default();
        for &(c, slot, of, _) in &within {
            if covered.contains(&c) {
                continue;
            }
            let named: HashSet<u32> = within
                .iter()
                .filter(|w| w.0 == c && w.1 == slot)
                .flat_map(|w| w.3.iter().copied())
                .collect();
            let def = &self.p.enums[of as usize];
            let left: Vec<String> = (0..def.cases.len() as u32)
                .filter(|i| !named.contains(i))
                .map(|i| def.cases[i as usize].name.clone())
                .collect();
            if left.is_empty() {
                covered.push(c);
            } else if partly.get(&c).is_none_or(|(_, l)| left.len() < l.len()) {
                partly.insert(c, (slot, left));
            }
        }
        // A missed case, or what it misses in one value: `Err(Locked)`,
        // `Hitting(_, Bow)`.
        let shown = |c: u32, name: &str, count: usize| -> Vec<String> {
            match partly.get(&c) {
                Some((slot, left)) => left
                    .iter()
                    .map(|l| {
                        let values: Vec<&str> = (0..count)
                            .map(|i| if i == *slot { l.as_str() } else { "_" })
                            .collect();
                        format!("{name}({})", values.join(", "))
                    })
                    .collect(),
                None => vec![name.to_string()],
            }
        };
        if !any && ok {
            match kind {
                Ty::OwnEnum(e, _) => {
                    let def = &self.p.enums[e as usize];
                    let missing: Vec<String> = def
                        .cases
                        .iter()
                        .enumerate()
                        .filter(|(i, _)| !covered.contains(&(*i as u32)))
                        .flat_map(|(i, c)| shown(i as u32, &c.name, c.fields.len()))
                        .collect();
                    if !missing.is_empty() {
                        let list = missing
                            .iter()
                            .map(|m| format!("`{m}`"))
                            .collect::<Vec<_>>()
                            .join(", ");
                        let first = &missing[0];
                        // `Hitting(Bow, _)` says its values already.
                        let holds = |m: &str| def.cases.iter().find(|c| c.name == m);
                        let arms = missing
                            .iter()
                            .map(|m| match holds(m).map_or(0, |c| c.fields.len()) {
                                0 => m.clone(),
                                n => format!("{m}({})", vec!["_"; n].join(", ")),
                            })
                            .collect();
                        self.diags.push(
                            Diagnostic::new(span, format!("this `match` misses {list}"))
                                .help(format!("add `{first} => ...`, or `_ => ...` for the rest"))
                                .fix(Fix::Arms(arms)),
                        );
                    }
                }
                Ty::Bool if bools == [true, true] => {}
                Ty::Result(..) => {
                    let missing: Vec<String> = ["Ok", "Err"]
                        .into_iter()
                        .enumerate()
                        .filter(|(i, _)| !covered.contains(&(*i as u32)))
                        .flat_map(|(i, w)| shown(i as u32, w, 1))
                        .collect();
                    if !missing.is_empty() {
                        let first = &missing[0];
                        let list = missing
                            .iter()
                            .map(|m| format!("`{m}`"))
                            .collect::<Vec<_>>()
                            .join(", ");
                        let help = match first.split_once('(') {
                            Some((word, _)) => {
                                format!("add `{first} => ...`, or `{word}(_) => ...` for the rest")
                            }
                            None => format!("add `{first}(_) => ...`"),
                        };
                        self.diags.push(
                            Diagnostic::new(span, format!("this `match` misses {list}"))
                                .help(help)
                                .fix(Fix::Arms(
                                    missing
                                        .iter()
                                        .map(|m| {
                                            if m.contains('(') {
                                                m.clone()
                                            } else {
                                                format!("{m}(_)")
                                            }
                                        })
                                        .collect(),
                                )),
                        );
                    }
                }
                Ty::Error => {}
                _ => {
                    self.diags.push(Diagnostic::new(
                        span,
                        "this `match` misses values: add `_ => ...` for the rest",
                    ));
                }
            }
        }
        let ty = if as_value {
            let mut ty: Option<TypeId> = None;
            for arm in &out {
                let t = self.block_type(&arm.body);
                ty = match ty {
                    None => Some(t),
                    Some(prev) => match self.p.types.join(prev, t) {
                        Some(j) => Some(j),
                        None => {
                            let msg = format!(
                                "the arms give different types: {} and {}",
                                self.name_of(prev),
                                self.name_of(t)
                            );
                            self.error(span, msg);
                            Some(ERROR)
                        }
                    },
                };
            }
            ty.unwrap_or(NEVER)
        } else {
            UNIT
        };
        self.p.add(
            TExprKind::Match {
                scrutinee: s,
                arms: out,
            },
            ty,
            span,
        )
    }

    /// An arm's body: a block, or one line.
    fn arm_body(&mut self, body: StmtId, want: Want) -> Block {
        let stmt = self.tree.stmt(body);
        match &stmt.kind {
            StmtKind::Block(b) => self.block_stmts(&b.stmts, want, b.span),
            _ => self.block_stmts(&[body], want, stmt.span),
        }
    }

    fn pattern(&mut self, id: tree::PatId, sty: TypeId, alternatives: bool) -> Pattern {
        let pat = self.tree.pat(id);
        let span = pat.span;
        let kind = self.p.types.get(sty).clone();
        if let Ty::Result(t, e) = kind {
            return self.result_pattern(id, t, e, alternatives);
        }
        match &pat.kind {
            PatKind::Name(n) if n == "_" => Pattern::Any,
            PatKind::Name(n) => match kind {
                Ty::OwnEnum(e, _) if self.takes_the_rest(e, n) => {
                    self.rest_arm(id, n, span);
                    Pattern::Any
                }
                Ty::OwnEnum(e, _) => match self.case_index(e, n, span) {
                    Some(c) => {
                        let count = self.p.enums[e as usize].cases[c as usize].fields.len();
                        Pattern::Case(c, vec![None; count])
                    }
                    None => Pattern::Any,
                },
                Ty::Enum(e) => {
                    let name = tree::Name {
                        text: n.clone(),
                        span,
                    };
                    let v = self.enum_item(e as usize, &name, sty, span);
                    Pattern::Value(v)
                }
                Ty::Error => Pattern::Any,
                _ => {
                    self.rest_arm(id, n, span);
                    Pattern::Any
                }
            },
            PatKind::Case { path, args } => {
                let Ty::OwnEnum(e, _) = kind else {
                    if kind != Ty::Error {
                        let msg = format!(
                            "this is a case of an enum, and the value is {}",
                            self.name_of(sty)
                        );
                        self.error(span, msg);
                    }
                    return Pattern::Any;
                };
                let def_name = self.enum_called(e);
                let own = path.len() == 2 && self.names_enum(&path[0].text, e);
                if own {
                    self.names.uses.push((path[0].span, Sym::Enum(e)));
                }
                if path.len() == 2 && !own {
                    let msg = format!("the value is {def_name}, not {}", path[0].text);
                    self.error(path[0].span, msg);
                } else if path.len() > 2 {
                    self.error(
                        span,
                        format!("a case is written `{def_name}.Case`, or `Case` alone"),
                    );
                    return Pattern::Any;
                }
                let last = path.last().unwrap();
                let Some(c) = self.case_index(e, &last.text, last.span) else {
                    return Pattern::Any;
                };
                let fields = self.p.enums[e as usize].cases[c as usize].fields.clone();
                let Some(args) = args else {
                    return Pattern::Case(c, vec![None; fields.len()]);
                };
                if fields.is_empty() {
                    self.error(span, format!("`{}` holds no values", last.text));
                    return Pattern::Case(c, Vec::new());
                }
                // `Hitting(next_swing: t)` takes the values it names, by name;
                // values in order name them all.
                let named = args
                    .iter()
                    .any(|&a| matches!(self.tree.pat(a).kind, PatKind::Named(..)));
                if args.len() != fields.len() && !named {
                    let msg = format!(
                        "`{}` holds {} value{}, and this names {}",
                        last.text,
                        fields.len(),
                        if fields.len() == 1 { "" } else { "s" },
                        args.len()
                    );
                    self.error(span, msg);
                }
                let mut binds: Vec<Option<LocalId>> = vec![None; fields.len()];
                let mut taken = vec![false; fields.len()];
                let mut after_name = false;
                let mut out_of_place = false;
                for (k, &a) in args.iter().enumerate() {
                    let ap = self.tree.pat(a);
                    let (i, q) = match &ap.kind {
                        PatKind::Named(n, r) => {
                            after_name = true;
                            match fields.iter().position(|(f, _)| *f == n.text) {
                                Some(i) => (i, *r),
                                None => {
                                    let near = Self::nearest(
                                        &n.text,
                                        fields.iter().map(|(f, _)| f.as_str()),
                                    );
                                    let mut d = Diagnostic::new(
                                        n.span,
                                        format!("`{}` has no value named `{}`", last.text, n.text),
                                    );
                                    if let Some(near) = near {
                                        d = d.did_you_mean(&near);
                                    }
                                    self.diags.push(d);
                                    continue;
                                }
                            }
                        }
                        _ if after_name => {
                            self.diags.push(
                                Diagnostic::new(ap.span, "a value after a named one is named too")
                                    .help("values without names come first, in order"),
                            );
                            continue;
                        }
                        // `Move(to, from)` takes values in order, so `to`
                        // would hold the case's `from`: a struct's pattern,
                        // `Shot(to, from)`, takes each by its name. A name
                        // one of the case's values has means that value, in
                        // both, so it stands at its place.
                        PatKind::Name(n) => {
                            if !out_of_place
                                && k < fields.len()
                                && fields[k].0 != *n
                                && fields.iter().any(|(f, _)| f == n)
                            {
                                let order = fields
                                    .iter()
                                    .map(|(f, _)| f.as_str())
                                    .collect::<Vec<_>>()
                                    .join(", ");
                                let msg = format!(
                                    "`{n}` stands where `{}` holds `{}`: values without names are taken in order, so `{n}` would be its `{}`",
                                    last.text, fields[k].0, fields[k].0
                                );
                                self.diags.push(Diagnostic::new(ap.span, msg).help(format!(
                                    "write them in order, `{}({order})`, or take one by its name, `{n}: {n}`",
                                    last.text
                                )));
                                out_of_place = true;
                            }
                            (k, a)
                        }
                        _ => (k, a),
                    };
                    if i >= fields.len() {
                        continue;
                    }
                    if taken[i] {
                        let msg = format!("`{}` is given twice", fields[i].0);
                        self.error(ap.span, msg);
                        continue;
                    }
                    taken[i] = true;
                    let ty = self.of_args(sty, fields[i].1);
                    binds[i] = self.value_pattern(q, ty, c, i, alternatives);
                }
                Pattern::Case(c, binds)
            }
            PatKind::Lit(lit) => {
                let (kind_lit, ty) = match lit {
                    tree::Lit::Number(n, whole) => {
                        (TExprKind::Number(*n), if *whole { INT } else { NUMBER })
                    }
                    tree::Lit::String(t) => (TExprKind::String(t.clone()), STRING),
                    tree::Lit::Bool(b) => (TExprKind::Bool(*b), BOOL),
                    tree::Lit::Nil => {
                        if sty != ERROR {
                            self.planned(span, "`nil` in a pattern");
                        }
                        return Pattern::Any;
                    }
                };
                let v = self.p.add(kind_lit, ty, span);
                if !self.p.types.fits(ty, sty) {
                    let msg = format!(
                        "this is {}, and the value is {}",
                        self.name_of(ty),
                        self.name_of(sty)
                    );
                    self.error(span, msg);
                }
                Pattern::Value(v)
            }
            _ => {
                if sty != ERROR {
                    self.planned(span, "this pattern");
                }
                Pattern::Any
            }
        }
    }

    /// `Ok(x)`, `Err(e)`, `Ok(_)`, `Ok` or `_` over a Result: case 0 is
    /// `Ok`, case 1 `Err`.
    fn result_pattern(
        &mut self,
        id: tree::PatId,
        t: TypeId,
        e: TypeId,
        alternatives: bool,
    ) -> Pattern {
        let pat = self.tree.pat(id);
        let span = pat.span;
        let (word, args) = match &pat.kind {
            PatKind::Name(n) if n == "_" => return Pattern::Any,
            PatKind::Name(n) => (n.clone(), None),
            PatKind::Case { path, args } if path.len() == 1 => (path[0].text.clone(), args.clone()),
            _ => {
                self.error(
                    span,
                    "a Result's arms are `Ok(value) => ...` and `Err(error) => ...`",
                );
                return Pattern::Any;
            }
        };
        let c = match word.as_str() {
            "Ok" => 0,
            "Err" => 1,
            _ => {
                let msg = format!("a Result is `Ok` or `Err`, never `{word}`");
                self.error(span, msg);
                return Pattern::Any;
            }
        };
        let ty = if c == 0 { t } else { e };
        let Some(args) = args else {
            return Pattern::Case(c, vec![None]);
        };
        if args.len() != 1 {
            self.error(span, format!("`{word}` holds one value"));
            return Pattern::Case(c, vec![None]);
        }
        let ap = self.tree.pat(args[0]);
        if ty == UNIT && matches!(&ap.kind, PatKind::Name(n) if n != "_") {
            self.error(ap.span, "this `Ok` holds no value: write `Ok(_)`");
            return Pattern::Case(c, vec![None]);
        }
        Pattern::Case(c, vec![self.value_pattern(args[0], ty, c, 0, alternatives)])
    }

    /// A pattern among the values of case `c`, at `slot`: `_`, a name that
    /// takes the value, a tuple taken apart, or a case of the value's enum
    /// named alone, `Err(TooPoor)`, which the arm's guard tests (`inner`)
    /// through a name of its own.
    fn value_pattern(
        &mut self,
        q: tree::PatId,
        ty: TypeId,
        c: u32,
        slot: usize,
        alternatives: bool,
    ) -> Option<LocalId> {
        let qp = self.tree.pat(q);
        let span = qp.span;
        match qp.kind.clone() {
            PatKind::Name(n) if n == "_" => None,
            PatKind::Name(n) => match self.case_in_value(&n, ty, span) {
                InValue::Binds => {
                    if alternatives {
                        self.planned(span, "names in a pattern with `|`");
                    }
                    Some(self.new_local(&n, ty, false, span))
                }
                InValue::Wrong => None,
                found => self.inner_test(found, ty, c, slot, span),
            },
            PatKind::Case { path, args: None } if path.len() == 2 => {
                let base = self.p.types.strip_optional(ty);
                let Ty::OwnEnum(e, _) = self.p.types.get(base).clone() else {
                    if ty != ERROR {
                        let msg = format!(
                            "this is a case of an enum, and the value is {}",
                            self.name_of(ty)
                        );
                        self.error(span, msg);
                    }
                    return None;
                };
                let def_name = self.enum_called(e);
                if !self.names_enum(&path[0].text, e) {
                    let msg = format!("the value is {def_name}, not {}", path[0].text);
                    self.error(path[0].span, msg);
                    return None;
                }
                self.names.uses.push((path[0].span, Sym::Enum(e)));
                let k = self.case_index(e, &path[1].text, path[1].span)?;
                self.inner_test(InValue::Own(e, k), ty, c, slot, span)
            }
            // `Ok(Tile(x, y))`: the struct in a name, taken apart as a tuple is.
            PatKind::Case { .. } if !alternatives && self.struct_pat(q).is_some() => {
                Some(self.tuple_in_pattern(q, ty))
            }
            PatKind::Case { args: Some(_), .. } => {
                self.planned(span, "a case's values named inside another case's values");
                None
            }
            PatKind::Tuple(_) if !alternatives => Some(self.tuple_in_pattern(q, ty)),
            _ => {
                self.planned(span, "this pattern among a case's values");
                None
            }
        }
    }

    /// What a name among a case's values is. A case of the value's enum, or
    /// an item of its Roblox enum, is named alone, as at an arm's start; a
    /// capitalised name that is neither is a mistake; any other name takes
    /// the value.
    fn case_in_value(&mut self, name: &str, ty: TypeId, span: Span) -> InValue {
        let base = self.p.types.strip_optional(ty);
        let capital = name.starts_with(|ch: char| ch.is_uppercase());
        match self.p.types.get(base).clone() {
            Ty::OwnEnum(e, _) => {
                let known = self.p.enums[e as usize]
                    .cases
                    .iter()
                    .any(|x| x.name == name);
                if !known && !capital {
                    return InValue::Binds;
                }
                match self.case_index(e, name, span) {
                    Some(k) => InValue::Own(e, k),
                    None => InValue::Wrong,
                }
            }
            Ty::Enum(e) if capital => {
                let item = tree::Name {
                    text: name.to_string(),
                    span,
                };
                let v = self.enum_item(e as usize, &item, base, span);
                if self.p.expr(v).ty == ERROR {
                    InValue::Wrong
                } else {
                    InValue::Item(v)
                }
            }
            Ty::Error if capital => InValue::Wrong,
            _ if capital => {
                let lower: String = name
                    .chars()
                    .enumerate()
                    .flat_map(|(i, ch)| {
                        if ch.is_uppercase() {
                            let under = (i > 0).then_some('_');
                            under
                                .into_iter()
                                .chain(ch.to_lowercase())
                                .collect::<Vec<_>>()
                        } else {
                            vec![ch]
                        }
                    })
                    .collect();
                let msg = format!(
                    "`{name}` is named as a case, and the value is {}",
                    self.name_of(ty)
                );
                self.diags.push(Diagnostic::new(span, msg).help(format!(
                    "a name that takes the value starts lowercase: `{lower}`"
                )));
                InValue::Wrong
            }
            _ => InValue::Binds,
        }
    }

    /// The test of a case named among case `c`'s values, at `slot`, kept for
    /// the arm's guard; the name it reads the value through.
    fn inner_test(
        &mut self,
        found: InValue,
        ty: TypeId,
        c: u32,
        slot: usize,
        span: Span,
    ) -> Option<LocalId> {
        let base = self.p.types.strip_optional(ty);
        let local = match self.inner_locals.iter().find(|(k, _)| *k == (c, slot)) {
            Some(&(_, l)) => l,
            None => {
                let l = self.p.locals.len() as LocalId;
                self.p.locals.push(Local {
                    name: "value".into(),
                    ty,
                    mutable: false,
                    span,
                    side: Side::Both,
                    made: Made::Read,
                });
                self.inner_locals.push(((c, slot), l));
                l
            }
        };
        let read = self.p.add(TExprKind::Local(local), ty, span);
        let (test, case) = match found {
            InValue::Own(e, k) => {
                let count = self.p.enums[e as usize].cases[k as usize].fields.len();
                let test = if count == 0 {
                    let case = self.p.add(TExprKind::NewCase(e, k, Vec::new()), base, span);
                    self.p
                        .add(TExprKind::Binary(BinOp::Eq, read, case), BOOL, span)
                } else if base != ty {
                    self.planned(
                        span,
                        "a case that holds values, among values that may be nil",
                    );
                    return None;
                } else {
                    // A case that holds values is told apart with `match`.
                    let yes = self.p.add(TExprKind::Bool(true), BOOL, span);
                    let no = self.p.add(TExprKind::Bool(false), BOOL, span);
                    let arm = |pat: Pattern, tail: TExprId| Arm {
                        pats: vec![pat],
                        guard: None,
                        body: Block {
                            stmts: Vec::new(),
                            tail: Some(tail),
                        },
                        within: None,
                    };
                    let arms = vec![
                        arm(Pattern::Case(k, vec![None; count]), yes),
                        arm(Pattern::Any, no),
                    ];
                    self.p.add(
                        TExprKind::Match {
                            scrutinee: read,
                            arms,
                        },
                        BOOL,
                        span,
                    )
                };
                (test, (base == ty).then_some((e, k)))
            }
            InValue::Item(item) => (
                self.p
                    .add(TExprKind::Binary(BinOp::Eq, read, item), BOOL, span),
                None,
            ),
            InValue::Binds | InValue::Wrong => return None,
        };
        self.inner.push(Inner { slot, test, case });
        Some(local)
    }

    /// One arm's patterns and the tests of the cases they name among a
    /// case's values: the patterns, with alternatives that name cases in one
    /// case's values made one, the guard that tests the cases, and what the
    /// arm covers when they are all cases of one Rivet enum in one value.
    fn join_inner(
        &mut self,
        pats: Vec<Pattern>,
        tests: Vec<Vec<Inner>>,
        span: Span,
    ) -> (Vec<Pattern>, Option<TExprId>, Option<Within>) {
        if tests.iter().all(|t| t.is_empty()) {
            return (pats, None, None);
        }
        let both = |s: &mut Self, op: BinOp, a: TExprId, b: TExprId| {
            let at = s.p.expr(a).span.to(s.p.expr(b).span);
            s.p.add(TExprKind::Binary(op, a, b), BOOL, at)
        };
        // The cases named, when all are cases of one Rivet enum, one to an
        // alternative, all in one value.
        let one_value = tests.iter().all(|t| t.len() == 1)
            && tests
                .iter()
                .all(|t| t[0].slot == tests[0][0].slot && t[0].case.is_some())
            && tests
                .iter()
                .all(|t| t[0].case.map(|x| x.0) == tests[0][0].case.map(|x| x.0));
        let within = one_value.then(|| Within {
            slot: tests[0][0].slot,
            of: tests[0][0].case.unwrap().0,
            cases: tests.iter().map(|t| t[0].case.unwrap().1).collect(),
            guarded: false,
        });
        let mut alts = Vec::new();
        for t in &tests {
            let mut test: Option<TExprId> = None;
            for x in t {
                test = Some(match test {
                    Some(a) => both(self, BinOp::And, a, x.test),
                    None => x.test,
                });
            }
            alts.push(test);
        }
        if pats.len() == 1 {
            return (pats, alts[0], within);
        }
        let Some(Pattern::Case(c, _)) = pats.first().cloned() else {
            self.planned(
                span,
                "`|` between two cases, one with a case named among its values,",
            );
            return (pats, None, None);
        };
        if !pats
            .iter()
            .all(|p| matches!(p, Pattern::Case(x, _) if *x == c))
        {
            self.planned(
                span,
                "`|` between two cases, one with a case named among its values,",
            );
            return (pats, None, None);
        }
        // One case: one pattern, and a guard that takes any alternative.
        let mut binds: Vec<Option<LocalId>> = Vec::new();
        for p in &pats {
            if let Pattern::Case(_, bs) = p {
                binds.resize(binds.len().max(bs.len()), None);
                for (i, b) in bs.iter().enumerate() {
                    if binds[i].is_none() {
                        binds[i] = *b;
                    }
                }
            }
        }
        let merged = vec![Pattern::Case(c, binds)];
        if alts.iter().any(|a| a.is_none()) {
            return (merged, None, None);
        }
        let mut guard: Option<TExprId> = None;
        for a in alts.into_iter().flatten() {
            guard = Some(match guard {
                Some(g) => both(self, BinOp::Or, g, a),
                None => a,
            });
        }
        (merged, guard, within)
    }

    fn case_index(&mut self, e: EnumId, name: &str, span: Span) -> Option<u32> {
        self.member(span, Recv::OwnEnum(e));
        let def = &self.p.enums[e as usize];
        match def.cases.iter().position(|c| c.name == name) {
            Some(i) => Some(i as u32),
            None => {
                let near = Self::nearest(name, def.cases.iter().map(|c| c.name.as_str()));
                let called = self.enum_called(e);
                let mut d = Diagnostic::new(span, format!("`{called}` has no case `{name}`"));
                if let Some(near) = near {
                    d = d.did_you_mean(&near);
                }
                self.diags.push(d);
                None
            }
        }
    }

    // ---- Results ----

    /// `Result[t, e]`; a Result can't hold a Result, which in Luau would
    /// read as the one it holds.
    fn result_type(&mut self, t: TypeId, e: TypeId, span: Span) -> TypeId {
        if matches!(self.p.types.get(t), Ty::Result(..)) {
            self.error(
                span,
                "a Result can't hold a Result: `try` the inner one first",
            );
            return ERROR;
        }
        self.p.types.add(Ty::Result(t, e))
    }

    /// `Ok(value)`, `Ok()` or `Err(error)`, typed by the Result it goes into
    /// when that is known.
    fn result_case(&mut self, ok: bool, args: &[Arg], hint: Option<TypeId>, span: Span) -> TExprId {
        let word = if ok { "Ok" } else { "Err" };
        let want =
            hint.map(|t| self.p.types.strip_optional(t))
                .and_then(|t| match self.p.types.get(t) {
                    Ty::Result(a, e) => Some((*a, *e)),
                    _ => None,
                });
        if let Some(a) = args.iter().find_map(|a| a.name.as_ref()) {
            self.error(a.span, format!("`{word}` takes its value without a name"));
        }
        if ok && args.is_empty() {
            let (t, e) = want.unwrap_or((UNIT, NEVER));
            if t != UNIT && t != ERROR {
                let msg = format!(
                    "`Ok()` holds no value, and this Result holds {}",
                    self.name_of(t)
                );
                self.error(span, msg);
                return self.err_expr(span);
            }
            let ty = self.p.types.add(Ty::Result(UNIT, e));
            return self.p.add(TExprKind::MakeOk(None), ty, span);
        }
        if args.len() != 1 {
            for a in args {
                self.expr(a.value, None);
            }
            let msg = if ok {
                "`Ok` holds one value, or none for a Result[(), E]: `Ok(x)`, `Ok()`"
            } else {
                "`Err` holds one value, what went wrong: `Err(.TooPoor)`"
            };
            self.error(span, msg);
            return self.err_expr(span);
        }
        let inner_hint = want.map(|(t, e)| if ok { t } else { e });
        let v = match inner_hint {
            Some(h) if h != ERROR => self.expr_to(args[0].value, h),
            _ => self.expr(args[0].value, None),
        };
        let vty = self.p.expr(v).ty;
        if matches!(self.p.types.get(vty), Ty::Unit) {
            let at = self.p.expr(v).span;
            self.error(at, format!("this gives no value for `{word}` to hold"));
        }
        let ty = match want {
            Some((t, e)) if t != ERROR && e != ERROR => self.p.types.add(Ty::Result(t, e)),
            _ if ok => self.result_type(vty, NEVER, span),
            _ => self.p.types.add(Ty::Result(NEVER, vty)),
        };
        let kind = if ok {
            TExprKind::MakeOk(Some(v))
        } else {
            TExprKind::MakeErr(v)
        };
        self.p.add(kind, ty, span)
    }

    /// `try value`: a Result's value, or the function gives back its error;
    /// before a Roblox call, the call's value, or the function gives back
    /// what Roblox stopped it with.
    fn try_(&mut self, a: ExprId, span: Span) -> TExprId {
        if self.fns.last().unwrap().defer {
            self.expr(a, None);
            self.leaves_defer(span, "`try`");
            return self.err_expr(span);
        }
        let v = self.expr(a, None);
        let vty = self.p.expr(v).ty;
        let ret = self.fns.last().unwrap().ret;
        let gives = ret.and_then(|r| match self.p.types.get(r) {
            Ty::Result(_, e) => Some(*e),
            _ => None,
        });
        let call = self.awaited(v);
        let (fails_with, kind, ty) = match self.p.types.get(vty).clone() {
            Ty::Result(t, e) => (e, TExprKind::Try(v), t),
            Ty::Error => return v,
            _ if matches!(
                self.p.expr(call).kind,
                TExprKind::Method(..) | TExprKind::Static(..)
            ) =>
            {
                self.try_before(call);
                (STRING, TExprKind::TryCall(v), vty)
            }
            _ => {
                let msg = format!(
                    "`try` goes before a Result, or a Roblox call that can fail, and this is {}",
                    self.name_of(vty)
                );
                self.error(span, msg);
                return self.err_expr(span);
            }
        };
        match (ret, gives) {
            (None, _) => {
                self.diags.push(
                    Diagnostic::new(span, "`try` gives back the error from a function, and this is the top level")
                        .help("`match` the Result here, or move the lines into a function that gives back a Result"),
                );
                return self.err_expr(span);
            }
            (Some(r), None) => {
                if r != ERROR {
                    let what = if r == UNIT {
                        "gives back nothing".to_string()
                    } else {
                        format!("gives back {}", self.name_of(r))
                    };
                    let e = self.name_of(fails_with);
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!(
                                "`try` gives back the error from its function, and this one {what}"
                            ),
                        )
                        .help(format!(
                            "make it give back `Result[..., {e}]`, or `match` the Result here"
                        )),
                    );
                }
                return self.err_expr(span);
            }
            (Some(_), Some(e)) => {
                if !self.p.types.fits(fails_with, e) {
                    let msg = if matches!(kind, TExprKind::TryCall(_)) {
                        format!(
                            "a Roblox call fails with its message, a string, and this function's errors are {}",
                            self.name_of(e)
                        )
                    } else {
                        format!(
                            "this fails with {}, and this function's errors are {}",
                            self.name_of(fails_with),
                            self.name_of(e)
                        )
                    };
                    let mut d = Diagnostic::new(span, msg);
                    if matches!(kind, TExprKind::TryCall(_)) {
                        d = d.help("put the call in a function that gives back `Result[..., string]`, and `match` that");
                    }
                    self.diags.push(d);
                }
            }
        }
        self.p.add(kind, ty, span)
    }

    /// `catch call`: a Roblox call's value as `Ok`, or what Roblox stopped
    /// it with as `Err`, a string, where the call is made.
    fn catch_(&mut self, a: ExprId, span: Span) -> TExprId {
        let v = self.expr(a, None);
        let vty = self.p.expr(v).ty;
        if vty == ERROR {
            return v;
        }
        let call = self.awaited(v);
        if !matches!(
            self.p.expr(call).kind,
            TExprKind::Method(..) | TExprKind::Static(..)
        ) {
            let msg = format!(
                "`catch` goes before a Roblox call that can fail, and this is {}",
                self.name_of(vty)
            );
            let mut d = Diagnostic::new(span, msg);
            if matches!(self.p.types.get(vty), Ty::Result(..)) {
                d = d.help(
                    "a Result already holds its error: `match` it, or give a value with `??`",
                );
            }
            self.diags.push(d);
            return self.err_expr(span);
        }
        let ty = self.p.types.add(Ty::Result(vty, STRING));
        self.catch_from(v, call, ty, span)
    }

    /// `catch a().b()`: Roblox may stop `a` as well as `b`, so each is caught,
    /// `a` first, and so is `c` in `catch b(c())`:
    ///
    /// ```rivet
    /// match catch a() {
    ///     Ok(object) => catch object.b()
    ///     Err(why) => Err(why)
    /// }
    /// ```
    fn catch_from(&mut self, v: TExprId, call: TExprId, ty: TypeId, span: Span) -> TExprId {
        let first = self.calls_before(call).first().copied();
        let Some(at) = first.filter(|&at| self.runs_first(call, at)) else {
            return self.p.add(TExprKind::Catch(v), ty, span);
        };
        let first = self.p.expr(at).clone();
        let object = self.read_name("object", first.ty, first.span);
        self.p.exprs[at as usize].kind = TExprKind::Local(object);
        let rest = self.catch_from(v, call, ty, span);

        let (first_ty, first_span) = (first.ty, first.span);
        let first = self.p.add(first.kind, first_ty, first_span);
        let first_call = self.awaited(first);
        let caught = self.p.types.add(Ty::Result(first_ty, STRING));
        let scrutinee = self.catch_from(first, first_call, caught, first_span);

        let why = self.read_name("why", STRING, first_span);
        let said = self.p.add(TExprKind::Local(why), STRING, first_span);
        let failed = self.p.add(TExprKind::MakeErr(said), ty, first_span);
        let arm = |case: u32, name: LocalId, value: TExprId| Arm {
            pats: vec![Pattern::Case(case, vec![Some(name)])],
            guard: None,
            body: Block {
                stmts: Vec::new(),
                tail: Some(value),
            },
            within: None,
        };
        let arms = vec![arm(0, object, rest), arm(1, why, failed)];
        self.p.add(TExprKind::Match { scrutinee, arms }, ty, span)
    }

    /// `try a().b(c())` is `(try a()).b(try c())`.
    fn try_before(&mut self, call: TExprId) {
        for at in self.calls_before(call) {
            let first = self.p.expr(at).clone();
            let first_call = self.p.add(first.kind, first.ty, first.span);
            let inner = self.awaited(first_call);
            self.try_before(inner);
            self.p.exprs[at as usize].kind = TExprKind::TryCall(first_call);
        }
    }

    /// The Roblox calls that give a call its object, and then its values, in
    /// the order they run: `a()` and `c()` for `a()!.b(c())`, each with its
    /// `await`.
    fn calls_before(&self, call: TExprId) -> Vec<TExprId> {
        let (object, args) = match &self.p.expr(call).kind {
            TExprKind::Method(object, _, args) => (Some(*object), args.as_slice()),
            TExprKind::Static(_, args) => (None, args.as_slice()),
            _ => return Vec::new(),
        };
        let given = object.into_iter().chain(args.iter().copied());
        given.filter_map(|e| self.call_giving(e)).collect()
    }

    /// The Roblox call a value comes from: `a()` for `a()!.Name`. One of a
    /// CFrame or another value of Roblox's can't fail.
    fn call_giving(&self, mut e: TExprId) -> Option<TExprId> {
        loop {
            e = match self.p.expr(self.awaited(e)).kind {
                TExprKind::Method(of, ..)
                    if !matches!(self.p.types.get(self.p.expr(of).ty), Ty::Data(..)) =>
                {
                    return Some(e);
                }
                TExprKind::Method(of, ..) => of,
                TExprKind::Coalesce(a, _)
                | TExprKind::Field(a, _)
                | TExprKind::AsClass(a, _)
                | TExprKind::AsTag(a, _)
                | TExprKind::AsKids(a, _) => a,
                _ => return None,
            };
        }
    }

    /// Whether what a call is given before `at` runs nothing, so that `at`
    /// may be worked out ahead of it.
    fn runs_first(&self, call: TExprId, at: TExprId) -> bool {
        let mut runs = false;
        for e in self.p.children(call) {
            if self.call_giving(e) == Some(at) {
                break;
            }
            self.p.each_expr(e, &mut |x| {
                runs |= matches!(
                    self.p.expr(x).kind,
                    TExprKind::Call(..)
                        | TExprKind::Method(..)
                        | TExprKind::Static(..)
                        | TExprKind::Builtin(..)
                );
            });
        }
        !runs
    }

    /// What `await` waits for, or the value itself.
    fn awaited(&self, mut e: TExprId) -> TExprId {
        while let TExprKind::Await(inner) = self.p.expr(e).kind {
            e = inner;
        }
        e
    }

    /// A name the program doesn't have, for a value read once.
    fn read_name(&mut self, name: &str, ty: TypeId, span: Span) -> LocalId {
        let l = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: name.into(),
            ty,
            mutable: false,
            span,
            side: Side::Both,
            made: Made::Read,
        });
        l
    }

    /// `value?.field` and `value?.method(...)`: nil when the value is nil,
    /// else the field or the call's value, read once. Written as `if let`.
    fn opt_field(
        &mut self,
        obj: ExprId,
        field: &tree::Name,
        args: Option<&[Arg]>,
        span: Span,
    ) -> TExprId {
        // A `?.` inside a chain the `?.` already checked reads on.
        if self.through.contains(&obj) {
            return match args {
                Some(args) => self.method(obj, field, args, None, span),
                None => self.field(obj, field, None, span),
            };
        }
        let Some((o, l, was)) = self.opt_base(obj) else {
            if let Some(args) = args {
                for a in args {
                    self.expr(a.value, None);
                }
            }
            return self.err_expr(span);
        };
        let then = match args {
            Some(args) => self.method(obj, field, args, None, span),
            None => self.field(obj, field, None, span),
        };
        self.unpin(obj, was);
        self.opt_wrap(o, l, then, span)
    }

    /// The nearest `?.` below a field, index or method call, in the chain
    /// of them it reads through: `a?.b` in `a?.b.c[1].d()`.
    fn opt_below(&self, id: ExprId) -> Option<ExprId> {
        let chain = |kind: &ExprKind| match kind {
            ExprKind::Field(o, _) | ExprKind::Index(o, _) => Some(*o),
            ExprKind::Call(c, _) => match &self.tree.expr(*c).kind {
                ExprKind::Field(o, _) => Some(*o),
                _ => None,
            },
            _ => None,
        };
        let mut at = chain(&self.tree.expr(id).kind)?;
        loop {
            if self.pinned.contains_key(&at) {
                return None;
            }
            let kind = &self.tree.expr(at).kind;
            if let ExprKind::OptField(o, _) = kind {
                return (!self.through.contains(o)).then_some(at);
            }
            if let ExprKind::Call(c, _) = kind
                && let ExprKind::OptField(o, _) = &self.tree.expr(*c).kind
            {
                return (!self.through.contains(o)).then_some(*c);
            }
            at = chain(kind)?;
        }
    }

    /// `a?.b.c`: the whole chain after `?.` is read only when `a` is there,
    /// and gives `nil` when it is not.
    fn opt_chain(&mut self, id: ExprId, q: ExprId, hint: Option<TypeId>, span: Span) -> TExprId {
        let ExprKind::OptField(obj, _) = self.tree.expr(q).kind else {
            unreachable!("opt_below gives a `?.`")
        };
        let Some((o, l, was)) = self.opt_base(obj) else {
            return self.err_expr(span);
        };
        self.through.insert(obj);
        let hint = hint.map(|t| self.p.types.strip_optional(t));
        let then = self.expr(id, hint);
        self.through.remove(&obj);
        self.unpin(obj, was);
        self.opt_wrap(o, l, then, span)
    }

    /// The value before a `?.`, checked, with its name for the reads after
    /// it pinned in its place, and what was pinned there before; None when
    /// it has an error.
    fn opt_base(&mut self, obj: ExprId) -> Option<(TExprId, LocalId, Option<TExprId>)> {
        let o = self.expr(obj, None);
        let oty = self.p.expr(o).ty;
        if oty == ERROR {
            return None;
        }
        if !matches!(self.p.types.get(oty), Ty::Optional(_)) {
            // Only the `?.` itself is written again.
            let from = self.tree.expr(obj).span.end;
            let dot = Span {
                start: from,
                end: from + 2,
            };
            self.never_nil("?.", o, obj, dot, ".".to_string());
        }
        let inner = self.p.types.strip_optional(oty);
        let ospan = self.p.expr(o).span;
        let l = self.p.locals.len() as LocalId;
        self.p.locals.push(Local {
            name: "it".into(),
            ty: inner,
            mutable: false,
            span: ospan,
            side: Side::Both,
            made: Made::Read,
        });
        let read = self.p.add(TExprKind::Local(l), inner, ospan);
        let was = self.pinned.insert(obj, read);
        Some((o, l, was))
    }

    fn unpin(&mut self, obj: ExprId, was: Option<TExprId>) {
        match was {
            Some(w) => self.pinned.insert(obj, w),
            None => self.pinned.remove(&obj),
        };
    }

    /// `then` when `o`, named `l`, is there, else `nil`.
    fn opt_wrap(&mut self, o: TExprId, l: LocalId, then: TExprId, span: Span) -> TExprId {
        let tty = self.p.expr(then).ty;
        if tty == ERROR {
            return self.err_expr(span);
        }
        if tty == UNIT || tty == NEVER {
            let body = Block {
                stmts: vec![TStmt::Expr { expr: then, span }],
                tail: None,
            };
            return self.p.add(
                TExprKind::If {
                    cond: o,
                    bind: Some(l),
                    then: body,
                    els: None,
                },
                UNIT,
                span,
            );
        }
        let ty = self.p.types.optional(tty);
        let nil = self.p.add(TExprKind::Nil, ty, span);
        self.p.add(
            TExprKind::If {
                cond: o,
                bind: Some(l),
                then: Block {
                    stmts: Vec::new(),
                    tail: Some(then),
                },
                els: Some(Block {
                    stmts: Vec::new(),
                    tail: Some(nil),
                }),
            },
            ty,
            span,
        )
    }

    // ---- Function values ----

    /// `|a, b| a + b`: its values' types are written, or come from the
    /// place it goes.
    fn closure(
        &mut self,
        params: &[tree::Param],
        ret: Option<tree::TypeId>,
        body: &tree::ClosureBody,
        hint: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        let (hint_params, hint_ret) =
            match hint.map(|t| self.p.types.get(self.p.types.strip_optional(t)).clone()) {
                Some(Ty::Fn(ps, r)) => (Some(ps), Some(r)),
                _ => (None, None),
            };
        self.closure_with(params, ret, body, hint_params, hint_ret, span)
    }

    /// A function value whose values' types the place knows, and, when
    /// `hint_ret` is given, what it gives back: `list.map(|x| ...)` knows
    /// `x` and learns what the function gives from its body.
    fn closure_with(
        &mut self,
        params: &[tree::Param],
        ret: Option<tree::TypeId>,
        body: &tree::ClosureBody,
        hint_params: Option<Vec<TypeId>>,
        hint_ret: Option<TypeId>,
        span: Span,
    ) -> TExprId {
        if let Some(ps) = &hint_params
            && ps.len() != params.len()
        {
            let msg = format!(
                "this place wants a function of {} value{}, and this takes {}",
                ps.len(),
                if ps.len() == 1 { "" } else { "s" },
                params.len()
            );
            self.error(span, msg);
        }
        self.scopes.push(HashMap::default());
        let mut locals = Vec::new();
        let mut types = Vec::new();
        for (i, p) in params.iter().enumerate() {
            let ty = match (p.ty, hint_params.as_ref().and_then(|ps| ps.get(i))) {
                (Some(t), _) => self.ty(t),
                (None, Some(&t)) => t,
                (None, None) => {
                    let n = &p.name.text;
                    self.error(
                        p.name.span,
                        format!("`{n}` needs a type here: `|{n}: int| ...`"),
                    );
                    ERROR
                }
            };
            types.push(ty);
            locals.push(self.new_local(&p.name.text, ty, false, p.name.span));
        }
        let declared = ret.map(|r| self.ty(r)).or(hint_ret);
        self.fns.push(FnCtx {
            ret: Some(declared.unwrap_or(ERROR)),
            loops: 0,
            once: false,
            defer: false,
            scopes_at: self.scopes.len(),
            id: None,
        });
        let want = match declared {
            Some(UNIT) => Want::Nothing,
            other => Want::Value(other),
        };
        let owner = self.owner.take();
        let told = self.told.len();
        let mut b = match body {
            tree::ClosureBody::Expr(e) => {
                let stmt_like = Block {
                    stmts: Vec::new(),
                    tail: None,
                };
                let _ = stmt_like;
                match want {
                    Want::Value(h) => Block {
                        stmts: Vec::new(),
                        tail: Some(self.expr(*e, h)),
                    },
                    Want::Nothing => {
                        let v = self.expr(*e, None);
                        let sp = self.p.expr(v).span;
                        Block {
                            stmts: vec![TStmt::Expr { expr: v, span: sp }],
                            tail: None,
                        }
                    }
                }
            }
            tree::ClosureBody::Block(b) => self.block_stmts(&b.stmts, want, b.span),
        };
        self.told.truncate(told);
        self.owner = owner;
        self.fns.pop();
        self.scopes.pop();
        let r = match declared {
            Some(r) => {
                if r != UNIT {
                    let from = match body {
                        tree::ClosureBody::Expr(e) => Some(*e),
                        tree::ClosureBody::Block(_) => None,
                    };
                    b.tail = b.tail.map(|t| self.rich_tail(t, r));
                    match b.tail {
                        Some(t) => self.expect_from(t, r, from),
                        None if self.ends_in_jump(&b) => {}
                        None => self.error(
                            span,
                            format!(
                                "this function gives back {}, but its last line gives no value",
                                self.name_of(r)
                            ),
                        ),
                    }
                }
                r
            }
            None => self.block_type(&b),
        };
        let ty = self.p.types.add(Ty::Fn(types, r));
        self.p.add(
            TExprKind::Closure {
                params: locals,
                body: b,
            },
            ty,
            span,
        )
    }

    // ---- Server and client ----

    /// Whether a top-level `let`'s value can be worked out again on each
    /// side: plain values with no effects, which no code can change.
    fn shareable(&self, v: TExprId) -> bool {
        self.each_its_own(self.p.expr(v).ty) && self.pure(v)
    }

    fn pure(&self, v: TExprId) -> bool {
        match &self.p.expr(v).kind {
            // A function is made without running it. What it uses is checked
            // on each side that reads the name (`sides`).
            TExprKind::Closure { .. } => true,
            TExprKind::Fn(f) => {
                let f = &self.p.fns[*f as usize];
                f.side == Side::Both && f.remote == Remote::No
            }
            _ => self.pure_here(v) && self.p.children(v).into_iter().all(|c| self.pure(c)),
        }
    }

    /// Whether `v` itself, not what it reads, gives the same on each side.
    fn pure_here(&self, v: TExprId) -> bool {
        let api = api();
        match &self.p.expr(v).kind {
            TExprKind::Number(_)
            | TExprKind::String(_)
            | TExprKind::Bool(_)
            | TExprKind::EnumItem(..)
            | TExprKind::NewCase(..)
            | TExprKind::IsCase(..)
            | TExprKind::Binary(..)
            | TExprKind::Neg(_)
            | TExprKind::Not(_)
            | TExprKind::Interp(_)
            | TExprKind::NewStruct(..)
            | TExprKind::NewList(_)
            | TExprKind::Tuple(_)
            | TExprKind::NewMap(_)
            | TExprKind::NewSet(_)
            | TExprKind::Nil => true,
            TExprKind::Local(l) => self.p.locals[*l as usize].side == Side::Both,
            TExprKind::Global(g) | TExprKind::Static(g, _) => {
                api.datatype_index
                    .contains_key(g.split('.').next().unwrap())
                    || g.starts_with("math.pi")
                    || g.starts_with("math.huge")
                    || g == "rivet_sends"
            }
            TExprKind::Field(o, _) => matches!(self.p.types.get(self.p.expr(*o).ty), Ty::Data(..)),
            _ => false,
        }
    }

    /// A `test fn` the game itself names: only tests, and other `test fn`s,
    /// may call one, since the game is built without it.
    fn helpers_in_tests(&mut self) {
        let p = &self.p;
        let mut found: Vec<(Span, FnId)> = Vec::new();
        for s in &p.body.stmts {
            if matches!(s, TStmt::Fn { f, .. } if p.fns[*f as usize].tests()) {
                continue;
            }
            p.each_expr_in_stmt(s, &mut |e| {
                if let TExprKind::Fn(g) = p.expr(e).kind
                    && p.fns[g as usize].helper.is_some()
                {
                    found.push((p.expr(e).span, g));
                }
            });
        }
        for (span, g) in found {
            let name = &self.p.fns[g as usize].name;
            self.diags.push(
                Diagnostic::new(
                    span,
                    format!("`{name}` is a `test fn`, which only a test calls, and this is the game's"),
                )
                .help(format!(
                    "the game is built without it: a plain `fn {name}` can be called here too, with no `expect`, `join` or `press` in it"
                )),
            );
        }
    }

    /// The game's own top lines, which an empty test begins without: the
    /// framework's and a package's stay, since the game's names need them. An
    /// empty test has no players: what makes a newcomer a player of the game
    /// is in those lines.
    fn top_lines(&mut self) {
        for &id in &self.tree.top {
            let st = self.tree.stmt(id);
            let part = &self.parts[self.module_of(st.span)].name;
            let names = match &st.kind {
                StmtKind::Decl {
                    decl: DeclKind::Let { pat, .. },
                    ..
                } => !matches!(&self.tree.pat(*pat).kind, PatKind::Name(n) if n == "_"),
                StmtKind::Decl { .. } => true,
                _ => false,
            };
            if !names && !crate::framework::owns(part) && crate::source::package_of(part).is_none()
            {
                self.p.top_lines.push(st.span);
            }
        }
        let p = &self.p;
        let mut joins = Vec::new();
        for f in p.fns.iter().filter(|f| f.empty) {
            let mut look = |e: TExprId| {
                if matches!(p.expr(e).kind, TExprKind::Play(Play::Join, _)) {
                    joins.push(p.expr(e).span);
                }
            };
            p.each_expr_in_block(&f.body, &mut look);
            for h in crate::tests::helpers(p, &f.body) {
                p.each_expr_in_block(&p.fns[h as usize].body, &mut look);
            }
        }
        joins.sort_by_key(|s| s.start);
        joins.dedup();
        for span in joins {
            self.diags.push(
                Diagnostic::new(
                    span,
                    "`join` plays a test player, and an empty game has none: nothing in it hears them come",
                )
                .help("leave out `empty: true`, and clear away what the test doesn't want"),
            );
        }
    }

    /// What the server hears of each action of an `input struct`, from what
    /// the game reads of it on the server, its tests aside: each client
    /// sends that and no more. A test that reads or presses what the game
    /// doesn't hear would check what no client sends, and is told so.
    fn heard(&mut self) {
        let p = &self.p;
        let mut hears: HashMap<(StructId, u32), Hears> = HashMap::default();
        let mut in_tests: Vec<TExprId> = Vec::new();
        // What the game reads of each action, on whichever side.
        let mut read: HashSet<(StructId, u32)> = HashSet::default();
        let mut handed: HashSet<StructId> = HashSet::default();
        for s in &p.body.stmts {
            let test = matches!(s, TStmt::Fn { f, .. } if p.fns[*f as usize].tests());
            p.each_expr_in_stmt(s, &mut |e| {
                let (sid, i, which) = match p.expr(e).kind {
                    TExprKind::InputSignal(sid, i, which) => (sid, i, which),
                    TExprKind::InputOf(sid, i, _) => (sid, i, 3),
                    TExprKind::InputState(sid, i) | TExprKind::InputAction(sid, i) => {
                        read.insert((sid, i));
                        return;
                    }
                    TExprKind::InputContext(sid) => {
                        handed.insert(sid);
                        return;
                    }
                    _ => return,
                };
                if !test {
                    read.insert((sid, i));
                }
                if test {
                    in_tests.push(e);
                } else {
                    let h = hears.entry((sid, i)).or_default();
                    *h = h.and(which);
                }
            });
        }
        for d in &mut self.p.inputs {
            if self.p.structs[d.sid as usize].input != Some(Side::Server) {
                continue;
            }
            for (i, a) in d.actions.iter_mut().enumerate() {
                a.hears = hears.get(&(d.sid, i as u32)).copied().unwrap_or_default();
            }
        }
        // After another error, an action may be heard where a line that
        // failed to check doesn't say so: the tests are checked once the
        // game checks well.
        if self.diags.iter().any(|d| !d.is_warning()) {
            return;
        }
        let hears_of = |p: &Program, sid: StructId, i: u32| -> Hears {
            p.inputs
                .iter()
                .find(|d| d.sid == sid)
                .and_then(|d| d.actions.get(i as usize))
                .map_or(Hears::Changes, |a| a.hears)
        };
        let alone = |h: Hears, name: &str, action: &str| -> String {
            match h {
                Hears::Presses => format!(
                    "the game hears `{name}.{action}` pressed, and no more: test what a press does"
                ),
                Hears::Releases => format!(
                    "the game hears `{name}.{action}` released, and no more: test what letting go does"
                ),
                _ => {
                    format!("the game never listens to `{name}.{action}`: test what the game does")
                }
            }
        };
        for e in in_tests {
            let x = self.p.expr(e);
            let (sid, i, which) = match x.kind {
                TExprKind::InputSignal(sid, i, which) => (sid, i, which),
                TExprKind::InputOf(sid, i, _) => (sid, i, 3),
                _ => continue,
            };
            if self.p.structs[sid as usize].input != Some(Side::Server) {
                continue;
            }
            let h = hears_of(&self.p, sid, i);
            if h.covers(which) {
                continue;
            }
            let def = &self.p.structs[sid as usize];
            let action = &def.fields[i as usize].0;
            let msg = if which == 3 {
                format!(
                    "the game never reads `{}.of(player).{action}`, so no client sends its state",
                    def.name
                )
            } else {
                let event = ["Pressed", "Released", "StateChanged"][which as usize];
                format!(
                    "the game never listens to `{}.{action}.{event}`, so no client sends it",
                    def.name
                )
            };
            let help = alone(h, &def.name, action);
            self.diags.push(Diagnostic::new(x.span, msg).help(help));
        }
        // Only a client's code makes a screen.
        let presses = std::mem::take(&mut self.screen_presses);
        if !crate::luau::has_client(&self.p) {
            for span in presses {
                self.diags.push(
                    Diagnostic::new(span, "no player sees a button: the game has no client code, nor a touch button with these words")
                        .help("a touch button is an action's, `@keys(.Space, .ButtonA, touch: \"Jump\")`; a screen's own is made in a `client` block"),
                );
            }
        }
        for (k, span, what, touch) in std::mem::take(&mut self.plays) {
            let moves = std::mem::take(&mut self.p.input_plays[k as usize]);
            // A head or hand is the server's to hear. A key moves what each
            // client reads for itself too.
            let pose = moves
                .iter()
                .any(|&(sid, i, _)| self.p.input(sid).actions[i as usize].kind == ActionKind::Pose);
            let (heard, unheard): (Vec<_>, Vec<_>) = moves.into_iter().partition(|&(sid, i, _)| {
                self.p.input(sid).actions[i as usize].hears != Hears::Nothing
                    || !pose && (read.contains(&(sid, i)) || handed.contains(&sid))
            });
            if heard.is_empty()
                && let Some(&(sid, i, _)) = unheard.first()
            {
                let def = &self.p.structs[sid as usize];
                let action = &def.fields[i as usize].0;
                let msg = if pose {
                    format!("no input struct the server hears tracks `.{what}`")
                } else if touch {
                    format!("no action the game reads has a touch button `\"{what}\"`")
                } else {
                    format!("no action the game reads is bound to `.{what}`")
                };
                self.diags.push(Diagnostic::new(span, msg).help(format!(
                    "it moves `{}.{action}`, which the game never reads",
                    def.name
                )));
            }
            self.p.input_plays[k as usize] = heard;
        }
    }

    /// Checks that each side uses only what lives on it, and works out what
    /// each player's client needs. The top level runs on the server; `client`
    /// declarations and blocks run on each client; a plain `fn` runs on the
    /// side that calls it.
    fn sides(&mut self) {
        // What a client runs, without what stands under `if at.server`.
        let less = self.less.take();
        let less = less.unwrap_or_else(|| crate::on_client::left_out(&self.p));
        let p = &self.p;
        let on_client = less.as_ref().unwrap_or(p);
        let marked = crate::on_client::Known::marked(on_client);
        let mut client_fns = vec![false; p.fns.len()];
        let mut client_locals = vec![false; p.locals.len()];
        let mut errors = Vec::new();
        // Which errors are a name read on the side it does not live on.
        let mut other_side: Vec<(usize, LocalId, Side)> = Vec::new();
        let mut mine_reads: Vec<(StructId, Name, Span)> = Vec::new();
        // Where a client reads what the server has, and where that is told
        // with the `if at.server` it goes under.
        let mut knows: Vec<(Span, Span)> = Vec::new();
        // Each plain function, once per side that reaches it.
        let mut seen: Vec<[bool; 2]> = vec![[false, false]; p.fns.len()];
        // The blocks to look at, each with the function it is of.
        let mut work: Vec<(Side, Option<FnId>, &Block)> = Vec::new();
        // The name by which a client first reached each function, and the
        // function that name is in.
        let mut reached: HashMap<FnId, (TExprId, Option<FnId>)> = HashMap::default();
        // A given framework file's `client` block, such as the one that hears
        // joins for `Players.playing()`, runs where a client's code asks the
        // file for something.
        let given = |span: Span| {
            let m = self.module_of(span);
            crate::framework::GIVEN
                .contains(&self.parts[m].name.as_str())
                .then_some(m)
        };
        let mut idle: Vec<(usize, Span, &Block)> = Vec::new();
        for s in &on_client.body.stmts {
            match s {
                TStmt::Client { body, span } => match given(*span) {
                    Some(m) => idle.push((m, *span, body)),
                    None => work.push((Side::Client, None, body)),
                },
                TStmt::Fn { f, .. } => {
                    let side = p.fns[*f as usize].side;
                    if side == Side::Client {
                        client_fns[*f as usize] = true;
                        work.push((side, Some(*f), &on_client.fns[*f as usize].body));
                    } else if side == Side::Server {
                        work.push((side, Some(*f), &p.fns[*f as usize].body));
                    }
                }
                TStmt::Let { local, .. } if p.locals[*local as usize].side == Side::Client => {
                    client_locals[*local as usize] = true;
                }
                _ => {}
            }
        }
        // Each client keeps its own copy of a synced name, which its remote sets.
        for &(l, _) in &p.synced {
            client_locals[l as usize] = true;
        }
        // What each top-level name either side may read is worked out from: a
        // client that reads one works it out for itself, so all that takes
        // comes with it. It starts with every synced one's, as declared,
        // until the server sends what it holds.
        let shared: HashMap<LocalId, TExprId> = p
            .body
            .stmts
            .iter()
            .filter_map(|s| match s {
                TStmt::Let { local, value, .. } if p.locals[*local as usize].side == Side::Both => {
                    Some((*local, *value))
                }
                _ => None,
            })
            .collect();
        let synced = p.synced.iter().filter_map(|(l, _)| shared.get(l));
        let mut read: Vec<TExprId> = synced.copied().collect();
        // The top level's own lines, each on its side.
        let mut tops: Vec<(Side, &TStmt)> = Vec::new();
        for s in &p.body.stmts {
            match s {
                TStmt::Client { .. } | TStmt::Fn { .. } => {}
                TStmt::Let { local, .. } if p.locals[*local as usize].side == Side::Client => {
                    tops.push((Side::Client, s))
                }
                _ => tops.push((Side::Server, s)),
            }
        }
        let runs = |side: Side| if side == Side::Client { on_client } else { p };
        let mut exprs: Vec<(Side, Option<FnId>, TExprId)> = Vec::new();
        for (side, s) in tops {
            runs(side).each_expr_in_stmt(s, &mut |e| exprs.push((side, None, e)));
        }
        loop {
            for (side, f, b) in work.drain(..) {
                runs(side).walk_block(b, &mut |at| {
                    match at {
                        At::Expr(e) => exprs.push((side, f, e)),
                        At::Stmt(s) if side == Side::Client => {
                            errors.extend(marked.as_ref().and_then(|m| m.set_there(s)));
                        }
                        At::Stmt(_) => {}
                    }
                    true
                });
            }
            for value in read.drain(..) {
                on_client.each_expr(value, &mut |e| exprs.push((Side::Client, None, e)));
            }
            if exprs.is_empty() {
                let asked = |m: usize| {
                    (p.fns.iter().zip(&client_fns)).any(|(f, &c)| c && given(f.span) == Some(m))
                };
                idle.retain(|&(m, _, body)| {
                    let runs = asked(m);
                    if runs {
                        work.push((Side::Client, None, body));
                    }
                    !runs
                });
                if work.is_empty() {
                    break;
                }
                continue;
            }
            let callees: crate::fast::HashSet<TExprId> = exprs
                .iter()
                .filter_map(|&(side, _, e)| match &runs(side).expr(e).kind {
                    TExprKind::Call(f, _) => Some(*f),
                    _ => None,
                })
                .collect();
            for (side, within, e) in exprs.drain(..) {
                let x = runs(side).expr(e);
                // A name of the server's that a client reaches from a function
                // that knows where it runs: the mistake is there.
                let mut told = |d: Diagnostic| {
                    let better = marked
                        .as_ref()
                        .filter(|_| side == Side::Client)
                        .and_then(|m| m.told(&reached, within, &d));
                    let Some(better) = better else {
                        return d;
                    };
                    knows.push((d.span, better.span));
                    better
                };
                let here = if side == Side::Client {
                    "the client"
                } else {
                    "the server"
                };
                let entity = match (&x.kind, p.types.get(x.ty)) {
                    (TExprKind::EntityLen(sid) | TExprKind::Entities(sid), _)
                    | (_, Ty::Entity(sid)) => Some(*sid),
                    _ => None,
                };
                if let Some(sid) = entity
                    && p.structs[sid as usize].entity != Some(side)
                {
                    errors.push(told(entity_side(p, sid, x.span, here)));
                    continue;
                }
                if let Some(d) = input_side(p, &x.kind, side, x.span, here) {
                    errors.push(d);
                    continue;
                }
                if let TExprKind::Animate(sid, ..) | TExprKind::Animates(sid, _) = &x.kind
                    && side == Side::Client
                {
                    let n = &p.structs[*sid as usize].name;
                    let m = if matches!(x.kind, TExprKind::Animate(..)) {
                        "animate"
                    } else {
                        "animates"
                    };
                    errors.push(
                        Diagnostic::new(
                            x.span,
                            format!("`{n}.{m}` is about a character's moves, which the server gives, so it runs on the server"),
                        )
                        .help("call it from the server; a client plays its own with `Axe.of(x).chop.Play()`"),
                    );
                    continue;
                }
                match &x.kind {
                    TExprKind::Local(l) => {
                        let local = &p.locals[*l as usize];
                        if local.side != Side::Both && local.side != side {
                            let mut wrong = wrong_side(&local.name, local.side, side, x.span);
                            if let Some(how) = self.one_side.get(l) {
                                wrong = wrong.help(match local.side {
                                    Side::Client => format!(
                                        "`{how}` changes a client's own alone: a `server remote fn` changes the server's"
                                    ),
                                    _ => format!(
                                        "`{how}` changes the server's alone. Make it whole in a function, `let {name} = made()`, and each side has its own",
                                        name = local.name
                                    ),
                                });
                            } else if side == Side::Client
                                && let Some((_, why)) = self.not_same.iter().find(|(n, _)| n == l)
                            {
                                wrong = wrong.help(format!(
                                    "working it out {why}, so a client can't make the same: send it in a client remote, or give the client its own with `client let`"
                                ));
                            }
                            let plain = wrong.help.clone();
                            let wrong = told(wrong);
                            // A step says how it is mended itself.
                            if wrong.help == plain && !self.one_side.contains_key(l) {
                                other_side.push((errors.len(), *l, side));
                            }
                            errors.push(wrong);
                        } else if side == Side::Client
                            && !std::mem::replace(&mut client_locals[*l as usize], true)
                            && let Some(&value) = shared.get(l)
                        {
                            read.push(value);
                        }
                    }
                    TExprKind::Fn(f) => {
                        let func = &p.fns[*f as usize];
                        let name = &func.name;
                        match func.remote {
                            Remote::Server | Remote::Client => {
                                let runs = func.side;
                                if !callees.contains(&e) {
                                    errors.push(Diagnostic::new(
                                        x.span,
                                        format!("`{name}` is a remote: call it"),
                                    ));
                                } else if runs == side {
                                    let (word, caller) = if runs == Side::Server {
                                        ("server", "a client")
                                    } else {
                                        ("client", "the server")
                                    };
                                    errors.push(told(
                                        Diagnostic::new(
                                            x.span,
                                            format!("`{name}` is a {word} remote, which {caller} calls; this runs on {here}"),
                                        )
                                        .help("move the shared lines into a plain `fn`, and call that"),
                                    ));
                                }
                            }
                            Remote::No => {
                                if func.side == Side::Both {
                                    let i = (side == Side::Client) as usize;
                                    if !seen[*f as usize][i] {
                                        seen[*f as usize][i] = true;
                                        if side == Side::Client {
                                            client_fns[*f as usize] = true;
                                            reached.insert(*f, (e, within));
                                        }
                                        work.push((
                                            side,
                                            Some(*f),
                                            &runs(side).fns[*f as usize].body,
                                        ));
                                    }
                                } else if func.side != side && self.shown_lines.contains(&e) {
                                    errors.push(
                                        Diagnostic::new(
                                            x.span,
                                            "a line is shown in its reader's language, and this runs on the server",
                                        )
                                        .help("send it to a player, `tell(player, line)`, or keep it in a synced var a client shows; or write `line.text(language_of(player))`"),
                                    );
                                } else if func.side != side {
                                    errors.push(told(Diagnostic::new(
                                        x.span,
                                        format!(
                                            "`{name}` runs on {}, and this runs on {here}",
                                            func.side.name()
                                        ),
                                    )));
                                }
                            }
                        }
                    }
                    TExprKind::FireAll(f, _) if side != Side::Server => {
                        let name = &p.fns[*f as usize].name;
                        errors.push(told(Diagnostic::new(
                            x.span,
                            format!("`{name}.all` is the server's call to every client; this runs on {here}"),
                        )));
                    }
                    TExprKind::SetAttr(_, sid, _, _)
                    | TExprKind::TagAdd(sid, ..)
                    | TExprKind::TagRemove(sid, _)
                        if side == Side::Client =>
                    {
                        let name = &p.structs[*sid as usize].name;
                        errors.push(told(
                            Diagnostic::new(
                                x.span,
                                format!("a client's change to a `{name}`'s tag or fields stays on that client: the server and the other players never see it"),
                            )
                            .help("change it on the server, from a server remote"),
                        ));
                    }
                    TExprKind::SavedMine(sid) if side == Side::Server => {
                        let name = &p.structs[*sid as usize].name;
                        errors.push(
                            Diagnostic::new(
                                x.span,
                                format!("`{name}.mine` is a client's copy of its own player's; this runs on the server"),
                            )
                            .help(format!("the server reads a player's with `{name}.of(player)`")),
                        );
                    }
                    TExprKind::PlayerOf(sid, _)
                    | TExprKind::PlayerAdded(sid)
                    | TExprKind::PlayerReset(sid)
                        if side != Side::Server =>
                    {
                        let name = &p.structs[*sid as usize].name;
                        errors.push(told(
                            Diagnostic::new(
                                x.span,
                                format!("each player's `{name}` is the server's, and this runs on {here}"),
                            )
                            .help("send a client what it shows, with a client remote or a `synced var`"),
                        ));
                    }
                    TExprKind::SavedOf(sid, _)
                    | TExprKind::SavedTrade(sid, ..)
                    | TExprKind::SavedSave(sid, _)
                    | TExprKind::SavedHold(sid, ..)
                    | TExprKind::SavedLoaded(sid)
                    | TExprKind::SavedNotLoaded(sid)
                        if side != Side::Server =>
                    {
                        let name = &p.structs[*sid as usize].name;
                        errors.push(told(
                            Diagnostic::new(
                                x.span,
                                format!("`{name}` is saved on the server, and this runs on {here}"),
                            )
                            .help(format!("a client reads its own player's as `{name}.mine`")),
                        ));
                    }
                    TExprKind::SavedAsk(f, ..) if side != Side::Server => {
                        let name = &p.fns[*f as usize].name;
                        errors.push(told(
                            Diagnostic::new(
                                x.span,
                                format!("`{name}` changes a save, which a server asks for, and this runs on {here}"),
                            )
                            .help("a client asks its own server in a `server remote fn`, which looks whether the player may, and calls this"),
                        ));
                    }
                    // `Step(server: true)` on a client would run nothing of
                    // what it says it runs.
                    TExprKind::NewStruct(sid, fields) if side == Side::Client => {
                        if let Some(m) = &marked {
                            errors.extend(m.made_there(*sid, fields));
                        }
                    }
                    // What a client reads of its player struct is what the
                    // server sends it.
                    TExprKind::Field(o, name) if side == Side::Client => {
                        if let Ty::Struct(s, _) = p.types.get(p.expr(*o).ty)
                            && p.structs[*s as usize].per_player
                        {
                            mine_reads.push((*s, *name, x.span));
                        }
                    }
                    _ => {}
                }
            }
        }
        let idle: Vec<Span> = idle.into_iter().map(|(_, span, _)| span).collect();
        for (i, l, side) in other_side {
            if let Some(help) = self.other_side_help(l, side) {
                errors[i].help = Some(help);
            }
        }
        self.diags.extend(errors);
        self.told_once = knows;
        self.mine_fields(mine_reads);
        // A given framework file's plain function that nothing on the server
        // reaches is left out there: `players.rivet`'s lives, where only
        // `Players.entered` is heard.
        let skips: Vec<bool> = (0..self.p.fns.len())
            .map(|i| {
                let func = &self.p.fns[i];
                func.side == Side::Both
                    && func.remote == Remote::No
                    && !func.tests()
                    && !func.event
                    && !seen[i][0]
                    && crate::framework::GIVEN
                        .contains(&self.parts[self.module_of(func.span)].name.as_str())
            })
            .collect();
        self.p
            .body
            .stmts
            .retain(|s| !matches!(s, TStmt::Client { span, .. } if idle.contains(span)));
        self.p.client_fns = client_fns;
        self.p.client_locals = client_locals;
        self.p.server_skips = skips;
    }

    /// The fields of each player struct its client reads, through `.mine`:
    /// only these are sent, so each must hold what a client's copy can,
    /// which is what a save can, and players.
    fn mine_fields(&mut self, reads: Vec<(StructId, Name, Span)>) {
        let mut out: Vec<(StructId, Vec<Name>)> = Vec::new();
        let mut told: Vec<(StructId, Name)> = Vec::new();
        for (s, name, span) in reads {
            let def = &self.p.structs[s as usize];
            let Some(&(_, ty, _)) = def.fields.iter().find(|f| f.0 == name) else {
                continue;
            };
            if let Some((what, why)) = self.unkept(ty, &mut Vec::new(), Copied::Stays) {
                if !told.contains(&(s, name)) {
                    told.push((s, name));
                    let n = &self.p.structs[s as usize].name;
                    let held = self.p.types.name(ty);
                    let player = matches!(self.p.types.get(what), Ty::Class(c) if is_player(*c));
                    let (holds, help) = if player {
                        ("in it is a `Player`, who may have left", why.as_str())
                    } else {
                        (
                            "a client's copy holds what a save can, and players",
                            "ints, numbers, strings, bools, moments, enums, Vector3, CFrame, Color3, players, and lists, sets, maps and structs of these; send the rest with a client remote",
                        )
                    };
                    self.diags.push(
                        Diagnostic::new(
                            span,
                            format!("`{n}.mine` can't hold `{name}`, a `{held}`: {holds}"),
                        )
                        .help(help),
                    );
                }
                continue;
            }
            match out.iter_mut().find(|(t, _)| *t == s) {
                Some((_, fields)) => {
                    if !fields.contains(&name) {
                        fields.push(name)
                    }
                }
                None => out.push((s, vec![name])),
            }
        }
        // In the struct's own order, so both sides list them alike.
        for (s, fields) in &mut out {
            let order: Vec<Name> = self.p.structs[*s as usize]
                .fields
                .iter()
                .map(|f| f.0)
                .collect();
            fields.sort_by_key(|f| order.iter().position(|o| o == f));
        }
        out.sort_by_key(|(s, _)| *s);
        self.p.mine_fields = out;
    }
}

/// A use of an entity struct's things on the side they don't live on.
/// An input struct's actions are made on each client, and heard where it
/// says: the server for an `input struct`, the client for a `client input
/// struct`.
fn input_side(p: &Program, x: &TExprKind, side: Side, at: Span, here: &str) -> Option<Diagnostic> {
    let (sid, client_only, heard) = match x {
        TExprKind::InputContext(s) | TExprKind::InputAction(s, _) | TExprKind::InputState(s, _) => {
            (*s, true, false)
        }
        TExprKind::InputOf(s, _, _) => (*s, false, false),
        TExprKind::InputSignal(s, _, _) => (*s, false, true),
        _ => return None,
    };
    let def = &p.structs[sid as usize];
    let name = &def.name;
    if client_only && side == Side::Server {
        return Some(
            Diagnostic::new(
                at,
                format!(
                    "`{name}`'s actions are made on each player's client, and this runs on {here}"
                ),
            )
            .help(format!(
                "on the server, `{name}.of(player)` reads what a player's client sent"
            )),
        );
    }
    if heard && def.input != Some(side) {
        let help = if def.input == Some(Side::Server) {
            format!(
                "each client sends `{name}` to the server; for a client to hear it instead, declare it `client input struct`"
            )
        } else {
            format!(
                "`{name}` is a `client input struct`, heard on each client; take `client` away for the server to hear it"
            )
        };
        return Some(
            Diagnostic::new(
                at,
                format!(
                    "`{name}` is heard on {}, and this runs on {here}",
                    def.input.unwrap().name()
                ),
            )
            .help(help),
        );
    }
    if let TExprKind::InputOf(_, i, _) = x
        && side == Side::Client
    {
        let action = &def.fields[*i as usize].0;
        return Some(
            Diagnostic::new(at, format!("`{name}.of(player)` is the server's")).help(format!(
                "on a client, `{name}.{action}.GetState()` is its own"
            )),
        );
    }
    None
}

fn entity_side(p: &Program, sid: StructId, at: Span, here: &str) -> Diagnostic {
    let name = &p.structs[sid as usize].name;
    let (lives, help) = if p.structs[sid as usize].entity == Some(Side::Client) {
        (
            "each player's client",
            "the server tells a client through a client remote",
        )
    } else {
        (
            "the server",
            "make the client its own with `client entity struct`, or send what it needs in a client remote",
        )
    };
    Diagnostic::new(
        at,
        format!("`{name}`s live on {lives}, and this runs on {here}"),
    )
    .help(help)
}

/// How many letters must be added, dropped, changed or swapped with the next
/// to turn `a` into `b`: a swap counts once, since `Glwo` is a slip of `Glow`.
fn edit_distance(a: &str, b: &str) -> usize {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    let mut rows = vec![vec![0usize; b.len() + 1]; a.len() + 1];
    for (i, row) in rows.iter_mut().enumerate() {
        row[0] = i;
    }
    for (j, cell) in rows[0].iter_mut().enumerate() {
        *cell = j;
    }
    for i in 1..=a.len() {
        for j in 1..=b.len() {
            let cost = usize::from(a[i - 1] != b[j - 1]);
            let mut d = (rows[i - 1][j] + 1)
                .min(rows[i][j - 1] + 1)
                .min(rows[i - 1][j - 1] + cost);
            if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1] {
                d = d.min(rows[i - 2][j - 2] + 1);
            }
            rows[i][j] = d;
        }
    }
    rows[a.len()][b.len()]
}

/// Which device a key is on, by Roblox's `KeyCode` names.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Device {
    Keyboard,
    Gamepad,
    Other,
}

pub fn device(key: &str) -> Device {
    let Some(&en) = api().enum_index.get("KeyCode") else {
        return Device::Other;
    };
    let Some(&(_, value)) = api().enums[en].items.iter().find(|(i, _)| i == key) else {
        return Device::Other;
    };
    match value {
        1..=999 => Device::Keyboard,
        1026..=1028 => Device::Keyboard,
        1000..=1025 | 1051..=1056 => Device::Gamepad,
        _ => Device::Other,
    }
}

/// What Roblox does on the keys no game can take ("the reserved inputs cannot
/// be overridden", create.roblox.com/docs/input, read 2026-12-25).
fn roblox_keeps(key: &str) -> Option<&'static str> {
    Some(match key {
        "Escape" | "ButtonStart" => "opens Roblox's menu",
        "F9" => "opens Roblox's console",
        "F11" => "fills the screen, and shows the desktop on a Mac",
        "F12" => "records a video",
        "Print" => "takes a picture of the screen",
        _ => return None,
    })
}

/// `"swing"` as a button's text: `"Swing"`.
fn title(name: &str) -> String {
    let mut c = name.chars();
    match c.next() {
        Some(f) => f
            .to_uppercase()
            .chain(c)
            .collect::<String>()
            .replace('_', " "),
        None => String::new(),
    }
}

/// Whether `name` is one of Rivet's own members that the framework's `impl`s
/// made methods: `players` on a part, `playing` on `Players` and `life` on a
/// `Player`. Read without `()`, its file is not part of the game, and the
/// error says to call it.
pub(crate) fn method_old(class: u32, name: &str) -> bool {
    let api = api();
    let owner = match name {
        "players" => "BasePart",
        "playing" => "Players",
        "life" => "Player",
        _ => return false,
    };
    api.is_a(class as usize, api.class(owner).unwrap())
        && api.member(class as usize, name).is_none()
}

/// The methods the framework's files that a game reads without `use` add
/// to `class`, each with a line saying what it does, for the editor.
pub(crate) fn given_methods(class: u32) -> Vec<(&'static str, &'static str)> {
    let api = api();
    let is = |name: &str| api.is_a(class as usize, api.class(name).unwrap());
    let mut out = Vec::new();
    if is("BasePart") {
        out.push(("entered", "entered(heard: block(Player, Lifetime)): `on pad.entered |player, stay|` runs as each player comes into the part; `stay` ends when they are out of it"));
        out.push(("players", "players() -> [Player]: who is in the part now"));
    }
    if is("Players") {
        out.push(("entered", "entered(heard: block(Player, Lifetime)): `on Players.entered |player, stay|` runs once a joining player can play, past loading and any pre-roll ad; `stay` ends when they leave"));
        out.push(("playing", "playing() -> [Player]: who can play now, in the order they came in: not those still loading or watching a pre-roll ad"));
        out.push(("spawned", "spawned(heard: block(Player, Character, Lifetime)): `on Players.spawned |player, character, life|` runs once each life of a character of a player who can play; `life` ends when the character dies, is removed or the player leaves"));
    }
    if is("Player") {
        out.push(("life", "life() -> Lifetime?: the life of the player's character now, from its spawn until it dies, is removed or the player leaves; nil while none lives"));
    }
    out
}

/// What of an asset struct is a file's own Instances: a model, one part, or a
/// folder of things that belong together, saved from Studio.
const SHAPES: [&str; 3] = ["Model", "MeshPart", "Folder"];

/// The file `@file` names, checked: a path in the game's folder, with `/`
/// between folders, of a kind Open Cloud uploads as that asset (Assets API,
/// read 2026-12-15: audio as .mp3, .ogg, .wav or .flac; an image as .png,
/// .jpeg, .bmp or .tga). An error is its message and its help.
fn asset_file(
    value: &ExprKind,
    sound: bool,
    image: bool,
    model: bool,
) -> Result<String, (String, String)> {
    let example = if model {
        "`@file(\"art/axe.glb\")`"
    } else if image {
        "`@file(\"images/coin.png\")`"
    } else {
        "`@file(\"sounds/thunk.ogg\")`"
    };
    let ExprKind::String(path) = value else {
        return Err((
            "`@file` takes the file's path in the game's folder, in quotes".into(),
            example.into(),
        ));
    };
    let parts: Vec<&str> = path.split('/').collect();
    if path.is_empty()
        || path.contains('\\')
        || path.starts_with('/')
        || path.contains(':')
        || parts
            .iter()
            .any(|p| p.is_empty() || *p == "." || *p == "..")
    {
        return Err((
            format!("`{path}` is not a path inside the game's folder"),
            format!(
                "a path from the folder that holds rivet.toml, with `/` between folders: {example}"
            ),
        ));
    }
    let ext = path.rsplit_once('.').map(|(_, e)| e.to_ascii_lowercase());
    let (kinds, what): (&[&str], &str) = if sound {
        (
            &["mp3", "ogg", "wav", "flac"],
            "a sound is a .mp3, .ogg, .wav or .flac file",
        )
    } else if image {
        (
            &["png", "jpg", "jpeg", "bmp", "tga"],
            "an image is a .png, .jpg, .bmp or .tga file",
        )
    } else {
        (
            &["glb", "rbxm", "rbxmx"],
            if model {
                "a model is a .glb file, which Blender writes with File, Export, glTF 2.0, or a .rbxm file, which Studio writes with Save to File"
            } else {
                "an animation is in a .glb file, which Blender writes with File, Export, glTF 2.0, or a .rbxm file of the Animation Editor's KeyframeSequence, which Studio writes with Save to File"
            },
        )
    };
    if !ext.as_deref().is_some_and(|e| kinds.contains(&e)) {
        return Err((
            format!(
                "Roblox can't take `{path}` as {}",
                if sound {
                    "a sound"
                } else if image {
                    "an image"
                } else if model {
                    "a model"
                } else {
                    "an animation"
                }
            ),
            what.into(),
        ));
    }
    Ok(path.clone())
}

fn cmp_op(op: tree::BinOp) -> BinOp {
    match op {
        tree::BinOp::Lt => BinOp::Lt,
        tree::BinOp::Le => BinOp::Le,
        tree::BinOp::Gt => BinOp::Gt,
        _ => BinOp::Ge,
    }
}
