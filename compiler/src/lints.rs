//! Lints: code that checks, and is likely a mistake. They run on what the
//! checker gives, before the optimizer, so every level gives the same
//! warnings (hard limit 1). A warning never stops a build: the game is built
//! and played as written. `rivet check` lists them and fails on any, for CI;
//! the editor shows them as you type.
//!
//! Each lint has one fix that changes the code, so nothing turns one off: a
//! name that starts with `_` is kept on purpose, and every other warning goes
//! when the code says what it means. Only the game's own files are linted,
//! never a package's.

use crate::fast::{HashMap, HashSet};
use std::cell::OnceCell;
use std::rc::Rc;

use crate::assets::found::Uncredited;
use crate::diag::{Diagnostic, Fix};
use crate::names::{Names, Sym};
use crate::source::{SourceFile, Span};
use crate::syntax::tree::{
    self, BinOp as TBinOp, Block as TBlock, ClosureBody, Cond, DeclKind, Else, ExprId, ExprKind,
    Member, PrefixOp, StmtId, StmtKind, Tree,
};
use crate::typed::*;
use crate::types::Ty;

mod cases;
mod copies;
mod keys;
mod lists;
mod older;
mod silent;
mod slips;
mod stale;
mod studio;

/// Every lint, each with its own name, which the editor shows beside the
/// warning.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Lint {
    /// A name nothing reads: a `let`, a `var` only ever set, a parameter, a
    /// name in a pattern.
    Unused,
    /// A `var` nothing sets again, which `let` says.
    NeverSet,
    /// A function, method or remote nothing calls.
    Uncalled,
    /// A name a `use` brings in that its file never uses.
    UnusedUse,
    /// Lines after a `return`, `break`, `continue` or `error`.
    Unreachable,
    /// A `match` arm an arm above it already takes, or a `_` after arms that
    /// take every case.
    DeadArm,
    /// An `else if` that tests what a test above it did.
    SameTest,
    /// An `if` whose two branches are the same.
    SameBranches,
    /// `if true`, `if false`, `while true`, `while false`.
    FixedTest,
    /// A block with nothing in it, after an `if`, `else` or loop.
    Empty,
    /// `x = x`.
    SelfSet,
    /// `a = b` then `b = a`: a swap that loses `a`.
    HalfSwap,
    /// `for i in 10..1`, which never runs.
    Backward,
    /// A call that only gives back a value, whose value nothing keeps.
    Dropped,
    /// `Color3.new(255, 0, 0)`: a part past 1.
    ColorRange,
    /// `Moment.now()` read on both sides of a comparison or a `-`, where
    /// Roblox's two reads may differ or not.
    TwoNows,
    /// A sort's function that is one `>=` or `<=`: it puts a tie both
    /// ways, so the sort turns tied items around.
    SortTie,
    // Code a form of Rivet says better: each names the form, as
    // docs/style.md does.
    /// `x = x + v`, which `x += v` says.
    Compound,
    /// `"a" + b`, which `"a{b}"` says.
    Joined,
    /// `x == true`, `x != false`: a bool compared with one.
    BoolCompare,
    /// An `if` chain comparing one value with a written one in each branch,
    /// which `match` says.
    IfChain,
    /// A `match` that asks for one case alone, which `is` and `if let` do.
    OneCase,
    /// `find(...) != nil` and `filter(...).len()`, which `any` and `count`
    /// say.
    ListWord,
    /// `x!` where a test just said `x` is there, which `if let` says.
    TestThenForce,
    /// `math.floor(a / b)` of two ints, which `a // b` says.
    WholeDivision,
    /// `a + (b - a) * t` of numbers, which `math.lerp(a, b, t)` says, exact
    /// at both ends.
    LerpByHand,
    /// `a and b or c`, read twice to be sure: `(a and b) or c` says it.
    LooseAnd,
    /// `task.spawn` and `task.delay`, which `spawn` and `after` say.
    TaskCall,
    /// `spawn { loop { await task.wait(n) ... } }`, which `every(n)` says.
    RepeatByHand,
    /// `on round.ended { glow.Destroy() }` for an Instance made in the
    /// same block, which `let glow = Highlight(...) until round` says.
    DestroyedByHand,
    /// `table.insert(list, x)` and the rest of Luau's `table` functions a
    /// list or map has as methods: `list.push(x)`.
    TableCall,
    /// `WaitForChild`, which `await x as? T` says.
    WaitForChild,
    /// CollectionService's `GetTagged` and `GetInstanceAddedSignal`, which
    /// a `tag struct` says.
    TagByHand,
    /// A file's map keyed by `Player`, which a `player struct` says.
    PlayerMap,
    /// `Players.GetPlayers()`, which counts players still loading: who can
    /// play is `Players.playing()`.
    LoadingPlayers,
    /// `Players.GetPlayerFromCharacter(hit.Parent as? Model ?? return)`: a
    /// player found from a part's parent, which misses an accessory's
    /// handle. A player coming into a part is `on part.entered`, and the
    /// player a part belongs to is `rivet.hits`' `player_of(part)`.
    PlayerFromParent,
    /// `workspace.GetServerTimeNow()`, the clock every side shares as a
    /// bare number, which `Moment.now()` is with a moment's checks.
    ServerTime,
    /// A `leaderstats` folder made by hand, which `@leaderboard` says.
    Leaderstats,
    /// `type PlayerId = int`: another name for an int, which any int passes
    /// for. A type of its own, `type PlayerId: int`, keeps them apart.
    BareAlias,
    /// A `SoundId` or `AnimationId` written where it plays, or an image's id
    /// where it shows, which an `asset struct` says.
    AssetId,
    /// An Instance made with no `Parent`, its parts put in it one by one,
    /// then put in its own parent: a tree built by hand, which one tree says.
    TreeByHand,
    /// Controls read from `InputBegan` or a mouse's buttons, which an
    /// `input struct` says.
    InputByHand,
    /// A mouse's `Hit` or `Target`, where a mouse last was, which an `Aim`
    /// says on a gamepad and on touch too.
    MouseAim,
    /// An asset's `@file` that isn't on Roblox yet: no id in `assets.lock`.
    NotUploaded,
    /// An asset's `@file` nobody says the maker, source, license and day of
    /// in `credits.toml`. It stops `rivet build`, as the next three do.
    NoCredit,
    /// An asset's `@file` that changed since `assets.lock`'s upload of it.
    ChangedSince,
    /// An asset's `@file` Roblox's moderation refused.
    Refused,
    /// A model, or the game's pictures, over what `[limits]` in rivet.toml
    /// lets it cost.
    OverLimit,
    /// A rich text tag in a plain string, `"<b>{name}</b>"`, which shows as
    /// written: a `Rich` reads it.
    TagsInString,
    /// `for i in 1..list.len()` reading `list[i]`, which `for item in list`
    /// says, or with the place, `for (i, item) in list.enumerate()`; and
    /// `enumerate()` with its place or its item unnamed.
    IndexLoop,
    /// A list of every case of an enum, written out in order, which
    /// `Ore.cases` says, with a case added later.
    EveryCase,
    /// `until body` inside `on player.CharacterAdded |body|`: work that ends
    /// when the body is destroyed, seconds after it dies, which a life from
    /// `on Players.spawned` ends at the death.
    UntilBody,
    /// A screen that reads a value worked out once, which won't follow what
    /// the value was worked out from: a `let` it can't work out again, or a
    /// value given to a function that can't be given it again
    /// (`crate::follow`).
    SetOnce,
    // Slips that said nothing (`silent.rs`, `slips.rs`).
    /// `Part(Position: Vector3(x, 0, 0))` in a loop that sets `x` again
    /// before anything waits: each Part follows `x`, so all of them end
    /// where the last one is.
    LastValue,
    /// A map's key or a set's value that is never found again, since each
    /// one made is a new one: a tuple, a Vector2 (`keys.rs`).
    LostKey,
    /// A `loop` that waits and never ends, straight in a file: no line after
    /// it runs, and `rivet test` waits for the file for ever.
    TopLoop,
    /// A property set on two lines in a row, or a part's `Position` written
    /// before the `CFrame` that moves it: the first is lost.
    SetTwice,
    /// A function's ScreenGui that says its own `Parent`, made as a line of
    /// another Instance's block, which puts it in that Instance.
    ParentLost,
    /// `if coins >= 1 { } else if coins >= 5 { }`: the second never runs.
    Covered,
    /// `list.remove(i)` inside `for x in list`, which then passes over the
    /// next item.
    Skipped,
    /// `let had = purse.coins`, a wait, then `purse.coins = had - price`: what
    /// changed it while the lines waited is lost (`stale.rs`).
    Stale,
    /// `next.body.lean = 2` after `let next = near.copy()`, whose body is
    /// still `near`'s.
    CopyShares,
    /// Two players' saves changed one after the other, one up and one down,
    /// which `trade` saves both or neither of.
    Untraded,
    /// `CharacterAutoLoads = false` where the server makes the world: a
    /// player with no character is sent little of it.
    Unseen,
    /// Two actions of one `input struct` with the same key or button, which
    /// one press does both of.
    SharedKey,
    /// `UIBlur()`, `camera.ProjectionType = .Orthographic`: a class or a
    /// property that only Studio has, with a beta feature on (`studio.rs`).
    StudioOnly,
}

impl Lint {
    pub fn name(self) -> &'static str {
        match self {
            Lint::Unused => "unused",
            Lint::NeverSet => "never_set",
            Lint::Uncalled => "uncalled",
            Lint::UnusedUse => "unused_use",
            Lint::Unreachable => "unreachable",
            Lint::DeadArm => "dead_arm",
            Lint::SameTest => "same_test",
            Lint::SameBranches => "same_branches",
            Lint::FixedTest => "fixed_test",
            Lint::Empty => "empty",
            Lint::SelfSet => "self_set",
            Lint::HalfSwap => "half_swap",
            Lint::Backward => "backward",
            Lint::Dropped => "dropped",
            Lint::ColorRange => "color_range",
            Lint::TwoNows => "two_nows",
            Lint::SortTie => "sort_tie",
            Lint::Compound => "compound",
            Lint::Joined => "joined_string",
            Lint::BoolCompare => "bool_compare",
            Lint::IfChain => "if_chain",
            Lint::OneCase => "one_case",
            Lint::ListWord => "list_word",
            Lint::TestThenForce => "test_then_force",
            Lint::WholeDivision => "whole_division",
            Lint::LerpByHand => "lerp_by_hand",
            Lint::LooseAnd => "loose_and",
            Lint::TaskCall => "task_call",
            Lint::RepeatByHand => "repeat_by_hand",
            Lint::DestroyedByHand => "destroyed_by_hand",
            Lint::TableCall => "table_call",
            Lint::WaitForChild => "wait_for_child",
            Lint::TagByHand => "tag_by_hand",
            Lint::PlayerMap => "player_map",
            Lint::LoadingPlayers => "loading_players",
            Lint::PlayerFromParent => "player_from_parent",
            Lint::ServerTime => "server_time",
            Lint::BareAlias => "bare_alias",
            Lint::Leaderstats => "leaderstats",
            Lint::AssetId => "asset_id",
            Lint::TreeByHand => "tree_by_hand",
            Lint::InputByHand => "input_by_hand",
            Lint::MouseAim => "mouse_aim",
            Lint::NotUploaded => "not_uploaded",
            Lint::NoCredit => "no_credit",
            Lint::ChangedSince => "changed_since",
            Lint::Refused => "refused",
            Lint::OverLimit => "over_limit",
            Lint::IndexLoop => "index_loop",
            Lint::EveryCase => "every_case",
            Lint::TagsInString => "tags_in_string",
            Lint::UntilBody => "until_body",
            Lint::SetOnce => "set_once",
            Lint::LastValue => "last_value",
            Lint::LostKey => "lost_key",
            Lint::TopLoop => "top_loop",
            Lint::SetTwice => "set_twice",
            Lint::ParentLost => "parent_lost",
            Lint::Covered => "covered",
            Lint::Skipped => "skipped",
            Lint::Stale => "stale",
            Lint::CopyShares => "copy_shares",
            Lint::Untraded => "untraded",
            Lint::Unseen => "unseen",
            Lint::SharedKey => "shared_key",
            Lint::StudioOnly => "studio_only",
        }
    }

    /// Whether it marks code that does nothing, which an editor fades.
    pub fn unnecessary(self) -> bool {
        matches!(
            self,
            Lint::Unused | Lint::Uncalled | Lint::UnusedUse | Lint::Unreachable | Lint::DeadArm
        )
    }
}

/// The warnings of a program that checked: the typed program, what each
/// name in it means, and its syntax tree. Sorted by where each is.
pub fn lint(tree: &Tree, p: &Program, names: &Names, file: &SourceFile) -> Vec<Diagnostic> {
    let mut l = Linter {
        tree,
        p,
        names,
        file,
        out: Vec::new(),
        asked: HashSet::default(),
        uses: HashMap::default(),
        sets: HashSet::default(),
        matches: HashMap::default(),
        else_ifs: HashSet::default(),
        joined: HashSet::default(),
        analysis: None,
        lets: HashMap::default(),
        blocks: OnceCell::new(),
        written: OnceCell::new(),
    };
    for &(span, sym) in &names.uses {
        l.uses.entry(sym).or_default().push(span);
    }
    l.tree_lints();
    l.names_lints();
    l.typed_lints();
    let mut out = l.out;
    out.extend(p.follow_warnings.iter().cloned());
    // How a package is written is its own matter; whether its files may be in
    // the game, and are on Roblox, is the game's.
    let of_files = |d: &Diagnostic| {
        use Lint::{ChangedSince, NoCredit, NotUploaded, OverLimit, Refused};
        matches!(
            d.lint,
            Some(ChangedSince | NoCredit | NotUploaded | OverLimit | Refused)
        )
    };
    out.retain(|d| of_files(d) || l_in_game(file, d.span));
    out.sort_by_key(|d| (d.span.start, d.span.end));
    out.dedup_by(|a, b| a.span == b.span && a.message == b.message);
    out
}

/// Whether a span is code of the game's own files, not a package's or Rivet's
/// framework's, and written in the source rather than made by the checker.
fn l_in_game(file: &SourceFile, span: Span) -> bool {
    if span.end <= span.start {
        return false;
    }
    let part = &file.parts[file.part_at(span.start)];
    part.root.is_empty() && !crate::framework::owns(&part.name)
}

struct Linter<'a> {
    tree: &'a Tree,
    p: &'a Program,
    names: &'a Names,
    file: &'a SourceFile,
    out: Vec<Diagnostic>,
    /// Each use of a name, by what it means.
    uses: HashMap<Sym, Vec<Span>>,
    /// Where a name is set, `x = v` or `x += v`: the name's span.
    sets: HashSet<(u32, u32)>,
    /// The uses of a list that a warning named already, one inside another.
    asked: HashSet<TExprId>,
    /// Each `match` of the tree, by its span.
    matches: HashMap<(u32, u32), ExprId>,
    /// The `if`s that are another's `else if`, which their chain's first
    /// `if` looks at.
    else_ifs: HashSet<ExprId>,
    /// The strings joined with `+` already said, by span.
    joined: HashSet<(u32, u32)>,
    /// What each block can change, and what the program's code changes
    /// anywhere, made when a lint first needs them.
    analysis: Option<(crate::effects::Analysis, crate::effects::Effects)>,
    /// The value each `let` names, for a lint that follows a name back to
    /// where its value came from.
    lets: HashMap<LocalId, TExprId>,
    /// Every block of the program, listed when a lint first asks.
    blocks: OnceCell<Rc<Vec<&'a Block>>>,
    /// Where each expression is written, listed when a lint first asks.
    written: OnceCell<Written>,
}

/// The expressions at each place of the source, first to last.
struct Written {
    first: HashMap<(u32, u32), TExprId>,
    /// The next expression at the same place, for each expression.
    next: Vec<Option<TExprId>>,
}

impl Written {
    fn new(p: &Program) -> Written {
        let mut first = HashMap::default();
        first.reserve(p.exprs.len());
        let mut next = vec![None; p.exprs.len()];
        for (i, x) in p.exprs.iter().enumerate().rev() {
            next[i] = first.insert((x.span.start, x.span.end), i as TExprId);
        }
        Written { first, next }
    }
}

impl<'a> Linter<'a> {
    /// The expressions the checker made of what is written at a span.
    fn exprs_at(&self, span: Span) -> impl Iterator<Item = &'a TExpr> {
        let p = self.p;
        let at = self.written.get_or_init(|| Written::new(p));
        let first = at.first.get(&(span.start, span.end)).copied();
        std::iter::successors(first, |&e| at.next[e as usize]).map(|e| p.expr(e))
    }

    fn text(&self, span: Span) -> &'a str {
        let (s, e) = (span.start as usize, span.end as usize);
        self.file.text.get(s..e).unwrap_or("")
    }

    fn line(&self, span: Span) -> u32 {
        self.file.line(span.start)
    }

    fn warn(&mut self, lint: Lint, span: Span, message: String, help: &str) {
        let mut d = Diagnostic::warning(lint, span, message);
        if !help.is_empty() {
            d = d.help(help);
        }
        self.out.push(d);
    }

    /// A warning whose help is one edit, offered as a quick fix.
    fn warn_fix(&mut self, lint: Lint, span: Span, message: String, help: &str, fix: Fix) {
        let mut d = Diagnostic::warning(lint, span, message).fix(fix);
        if !help.is_empty() {
            d = d.help(help);
        }
        self.out.push(d);
    }

    /// A warning whose fix is sure, which `rivet fix` makes too.
    fn warn_sure(&mut self, lint: Lint, span: Span, message: String, help: &str, fix: Fix) {
        let d = Diagnostic::warning(lint, span, message)
            .sure(fix)
            .help(help);
        self.out.push(d);
    }

    /// The `var` that declares the names from `at`, on the same line.
    fn var_before(&self, at: u32) -> Option<Span> {
        let text = &self.file.text[..at as usize];
        let line = text.rfind('\n').map_or(0, |i| i + 1);
        let i = text[line..].rfind("var")? + line;
        let word = |c: Option<char>| c.is_some_and(|c| c.is_alphanumeric() || c == '_');
        if word(text[..i].chars().next_back()) || word(text[i + 3..].chars().next()) {
            return None;
        }
        Some(Span {
            start: i as u32,
            end: i as u32 + 3,
        })
    }

    /// Takes a name out of a `use`'s braces, with its comma; the whole line
    /// when it is the only one.
    fn unuse_fix(&self, span: Span, name: &str) -> Fix {
        let text = &self.file.text;
        let (s, e) = (span.start as usize, span.end as usize);
        let title = format!("Take `{name}` out of the `use`");
        let after = &text[e..];
        let after_trim = after.trim_start_matches([' ', '\t']);
        if let Some(rest) = after_trim.strip_prefix(',') {
            let gap = rest.len() - rest.trim_start_matches([' ', '\t']).len();
            let end = text.len() - rest.len() + gap;
            return Fix::Replace {
                title,
                span: Span {
                    start: span.start,
                    end: end as u32,
                },
                text: String::new(),
            };
        }
        let before = text[..s].trim_end_matches([' ', '\t']);
        if let Some(b) = before.strip_suffix(',') {
            return Fix::Replace {
                title,
                span: Span {
                    start: b.len() as u32,
                    end: span.end,
                },
                text: String::new(),
            };
        }
        Fix::RemoveLine { title, span }
    }

    /// Each `@file` asset with no id in `assets.lock`, which plays or shows
    /// nothing until it is uploaded.
    fn not_uploaded(&mut self) {
        let p = self.p;
        let wanted = crate::assets::wanted_of(p);
        for item in p.assets.iter().flat_map(|d| d.items.iter()) {
            let Some(file) = &item.file else { continue };
            if !wanted.iter().any(|w| w.key == *file) {
                continue;
            }
            if !self.file.assets.contains_key(file) {
                let does = if item.model {
                    format!("`{}` is grey boxes", item.name)
                } else if item.image {
                    format!("`{}` shows nothing", item.name)
                } else {
                    format!("`{}` plays nothing", item.name)
                };
                self.warn(
                    Lint::NotUploaded,
                    item.at,
                    format!("`{file}` isn't on Roblox yet, so {does}"),
                    "`rivet assets <game> <place id>` uploads it and writes its id in assets.lock; `rivet publish` does too",
                );
            }
        }
    }

    /// Each asset's file whose maker or license nobody wrote down, that
    /// changed since its upload, or that costs more than the game's limits.
    fn asset_files(&mut self) {
        let p = self.p;
        let Some(found) = self.file.found.clone() else {
            return;
        };
        let wanted = crate::assets::wanted_of(p);
        let mut seen: Vec<&str> = Vec::new();
        let mut pictures: Vec<(u64, &str, Span)> = Vec::new();
        let mut nobodys: Vec<(&str, Span)> = Vec::new();
        for item in p.assets.iter().flat_map(|d| d.items.iter()) {
            let Some(key) = &item.file else { continue };
            let path = key.split_once('#').map_or(key.as_str(), |(p, _)| p);
            if let Some(w) = wanted.iter().find(|w| w.key == *key)
                && crate::assets::changed(&found, w)
            {
                self.warn(
                    Lint::ChangedSince,
                    item.at,
                    format!(
                        "`{path}` changed since it was uploaded, so players would get the old one"
                    ),
                    "`rivet assets <game> <place id>` uploads it again; `rivet publish` does too",
                );
            } else if let Some(l) = found.lock(key)
                && l.review.ends_it()
            {
                let (what, help) = match l.review {
                    crate::assets::Review::Gone => (
                        format!("Roblox no longer has `{path}`, so no player gets it"),
                        "`rivet assets <game> --check` says what to do",
                    ),
                    _ => (
                        format!("Roblox refused `{path}`, so no player gets it"),
                        crate::assets::AFTER_A_REFUSAL,
                    ),
                };
                self.warn(Lint::Refused, item.at, what, help);
            }
            if seen.contains(&path) {
                continue;
            }
            seen.push(path);
            match found.uncredited(path) {
                Some(Uncredited::Nowhere) => nobodys.push((path, item.at)),
                Some(Uncredited::Wrong(at, why)) => self.warn(
                    Lint::NoCredit,
                    item.at,
                    format!("`{path}` can't be in the game: its credit, {at}, {why}"),
                    "find out and write it there, or use another file",
                ),
                None => {}
            }
            let Some(file) = found.file(path) else {
                continue;
            };
            if file.picture_bytes() > 0 {
                pictures.push((file.picture_bytes(), path, item.at));
            }
            if let (Some(limit), Some(has)) = (found.limits.model, file.triangles(&found.meshes))
                && has > limit
            {
                self.warn(
                    Lint::OverLimit,
                    item.at,
                    format!(
                        "`{path}` has {} triangles, and a model of this game may have {}",
                        crate::tests::thousands(has),
                        crate::tests::thousands(limit)
                    ),
                    "the limit is this game's own, `model_triangles` under `[limits]` in rivet.toml: raise it if the model is worth it, or take triangles away in Blender with the Decimate modifier",
                );
            }
        }
        if let Some(((first, at), rest)) = nobodys.split_first() {
            let are = match rest.len() {
                0 => format!("`{first}` is, so nobody knows if the game may use it"),
                n => format!(
                    "{} are, so nobody knows if the game may use them",
                    match n {
                        1 => format!("`{first}` and `{}`", rest[0].0),
                        n => format!("`{first}` and {n} more files"),
                    }
                ),
            };
            let paths: Vec<&str> = nobodys.iter().map(|n| n.0).collect();
            self.warn(
                Lint::NoCredit,
                *at,
                format!("nobody says whose {are}"),
                &crate::assets::credit_help(&found, &paths),
            );
        }
        let sum: u64 = pictures.iter().map(|p| p.0).sum();
        if let Some(limit) = found.limits.pictures
            && sum > limit * 1024 * 1024
            && let Some((most, path, at)) = pictures.iter().max_by_key(|p| p.0)
        {
            let mb = |b: u64| format!("{:.1} MB", b as f64 / (1024.0 * 1024.0));
            self.warn(
                Lint::OverLimit,
                *at,
                format!(
                    "the game's pictures take {} of a phone's memory, and may take {limit} MB; `{path}` takes most, {}",
                    mb(sum),
                    mb(*most)
                ),
                "make the largest smaller: half as wide and half as high takes a quarter; or raise `picture_megabytes` under `[limits]` in rivet.toml",
            );
        }
    }

    // ---- The syntax tree: lints on how the code is written. ----

    fn tree_lints(&mut self) {
        let top = self.tree.top.clone();
        self.stmts(&top);
        self.player_maps();
        self.loose_ands();
    }

    /// `a and b` beside an `or` goes first. That is right, but whoever reads
    /// the line stops to be sure, so brackets say it.
    fn loose_ands(&mut self) {
        let tree = self.tree;
        let sides = tree.exprs.iter().flat_map(|e| match e.kind {
            ExprKind::Binary(TBinOp::Or, a, b) => vec![a, b],
            _ => Vec::new(),
        });

        for e in sides {
            let is_and = matches!(tree.expr(e).kind, ExprKind::Binary(TBinOp::And, ..));

            if !is_and || !tree.unbracketed.contains(&e) {
                continue;
            }

            let span = tree.expr(e).span;
            let new = format!("({})", self.text(span));
            let help = if new.len() > 60 || new.contains('\n') {
                "write brackets round it".to_string()
            } else {
                format!("write its brackets: `{new}`")
            };
            self.warn_sure(
                Lint::LooseAnd,
                span,
                "this `and` goes before the `or` beside it, which is easily misread".into(),
                &help,
                Fix::Replace {
                    title: "Write the brackets".into(),
                    span,
                    text: new,
                },
            );
        }
    }

    /// A block's lines: what never runs after a leave, and swaps that lose a
    /// value, then each line.
    fn stmts(&mut self, stmts: &[StmtId]) {
        if let Some(i) = stmts[..stmts.len().saturating_sub(1)]
            .iter()
            .position(|&s| self.leaves(s))
        {
            let next = self.tree.stmt(stmts[i + 1]).span;
            let last = self.tree.stmt(*stmts.last().unwrap()).span;
            let what = self.leave_word(stmts[i]);
            self.warn(
                Lint::Unreachable,
                Span {
                    start: next.start,
                    end: next.end.max(next.start + 1),
                },
                format!("this never runs: the line above {what}",),
                if last.start > next.start {
                    "remove the lines after it, or move them before it"
                } else {
                    "remove it, or move it before that line"
                },
            );
        }
        for w in stmts.windows(2) {
            self.half_swap(w[0], w[1]);
        }
        self.tree_by_hand(stmts);
        self.destroyed_by_hand(stmts);
        for &s in stmts {
            self.stmt(s);
        }
    }

    /// Whether a line always leaves its block: `return`, `break`,
    /// `continue`, `error(...)`, or an `if` or `match` each of whose
    /// branches does.
    fn leaves(&self, s: StmtId) -> bool {
        match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => self.expr_leaves(*e),
            _ => false,
        }
    }

    fn expr_leaves(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Return(_) | ExprKind::Break(_) | ExprKind::Continue(_) => true,
            ExprKind::Call(callee, _) => self.is_error_call(*callee),
            ExprKind::If {
                then,
                els: Some(els),
                ..
            } => {
                self.block_leaves(then)
                    && match els {
                        Else::Block(b) => self.block_leaves(b),
                        Else::If(e) => self.expr_leaves(*e),
                    }
            }
            ExprKind::Match { arms, .. } => {
                !arms.is_empty() && arms.iter().all(|a| self.leaves_or_is(a.body))
            }
            _ => false,
        }
    }

    /// A match arm's body: a line, or a block whose last line leaves.
    fn leaves_or_is(&self, s: StmtId) -> bool {
        match &self.tree.stmt(s).kind {
            StmtKind::Block(b) => self.block_leaves(b),
            _ => self.leaves(s),
        }
    }

    fn block_leaves(&self, b: &TBlock) -> bool {
        b.stmts.last().is_some_and(|&s| self.leaves(s))
    }

    /// `error` as Rivet's own, not a function of the game's named so.
    fn is_error_call(&self, callee: ExprId) -> bool {
        let c = self.tree.expr(callee);
        matches!(&c.kind, ExprKind::Name(n) if n == "error")
            && !self.names.uses.iter().any(|(s, _)| *s == c.span)
    }

    fn leave_word(&self, s: StmtId) -> &'static str {
        let StmtKind::Expr(e) = &self.tree.stmt(s).kind else {
            return "always leaves";
        };
        match &self.tree.expr(*e).kind {
            ExprKind::Return(_) => "returns",
            ExprKind::Break(None) => "breaks out of the loop",
            ExprKind::Continue(None) => "goes on to the loop's next turn",
            ExprKind::Break(Some(_)) => "breaks out of a loop",
            ExprKind::Continue(Some(_)) => "goes on to a loop's next turn",
            ExprKind::Call(..) => "stops with an error",
            _ => "always leaves",
        }
    }

    fn block(&mut self, b: &TBlock) {
        self.stmts(&b.stmts.clone());
    }

    fn stmt(&mut self, s: StmtId) {
        let span = self.tree.stmt(s).span;
        match &self.tree.stmt(s).kind {
            StmtKind::Expr(e) => self.expr(*e),
            StmtKind::Block(b) => self.block(b),
            StmtKind::Assign(op, target, value) => {
                if let ExprKind::Name(_) = &self.tree.expr(*target).kind {
                    let t = self.tree.expr(*target).span;
                    self.sets.insert((t.start, t.end));
                }
                self.compound(span, *op, *target, *value);
                if *op == tree::AssignOp::Set
                    && self.tree.sexp_expr(*target) == self.tree.sexp_expr(*value)
                    && self.is_place(*target)
                {
                    let what = self.text(self.tree.expr(*target).span).to_string();
                    self.warn_fix(
                        Lint::SelfSet,
                        span,
                        format!("this sets `{what}` to itself, which changes nothing"),
                        "remove the line, or set it to the value meant",
                        Fix::RemoveLine {
                            title: "Remove the line".to_string(),
                            span,
                        },
                    );
                }
                self.expr(*target);
                self.expr(*value);
            }
            StmtKind::Passed {
                callee,
                until,
                params: _,
                block,
            } => {
                self.expr(*callee);
                if let Some(u) = until {
                    self.expr(u.owner);
                }
                self.block(block);
            }
            StmtKind::Lasts(call, u) => {
                self.expr(*call);
                self.expr(u.owner);
            }
            StmtKind::On {
                signal,
                until,
                params: _,
                block,
            } => {
                self.expr(*signal);
                if let Some(u) = until {
                    self.expr(u.owner);
                }
                self.block(block);
            }
            StmtKind::While(cond, body) => {
                if let Cond::Expr(c) = cond
                    && let ExprKind::Bool(b) = self.tree.expr(*c).kind
                {
                    let at = self.tree.expr(*c).span;
                    if b {
                        self.warn(
                            Lint::FixedTest,
                            at,
                            "`while true` is a loop with no test".into(),
                            "write it `loop { ... }`",
                        );
                    } else {
                        self.warn(
                            Lint::FixedTest,
                            at,
                            "this loop never runs: its test is `false`".into(),
                            "remove it, or test what was meant",
                        );
                    }
                }
                self.empty_loop(body, span);
                self.cond(cond);
                self.block(body);
            }
            StmtKind::For(pat, iter, body) => {
                self.backward(*iter);
                self.enumerate_half(*pat, *iter);
                self.empty_loop(body, span);
                self.expr(*iter);
                self.block(body);
            }
            StmtKind::Loop(body) => {
                self.empty_loop(body, span);
                self.block(body);
            }
            StmtKind::Label(_, s) => self.stmt(*s),
            StmtKind::Decl { decl, .. } => self.decl(decl),
        }
    }

    fn decl(&mut self, decl: &DeclKind) {
        match decl {
            DeclKind::Let {
                value,
                children,
                until,
                ..
            } => {
                self.expr(*value);
                if let Some(u) = until {
                    self.expr(u.owner);
                }
                if let Some(b) = children {
                    self.block(b);
                }
            }
            DeclKind::Var { value, .. } => {
                if let Some(v) = value {
                    self.expr(*v);
                }
            }
            DeclKind::Fn(f) => self.fn_decl(f),
            DeclKind::Struct { members, .. } => {
                for m in members {
                    match m {
                        Member::Field { default, .. } => {
                            if let Some(d) = default {
                                self.expr(*d);
                            }
                        }
                        Member::Method(m) => self.fn_decl(&m.f),
                    }
                }
            }
            DeclKind::Enum { members, .. } => {
                for m in members {
                    if let tree::CaseMember::Method(m) = m {
                        self.fn_decl(&m.f);
                    }
                }
            }
            DeclKind::Trait { methods, .. } | DeclKind::Impl { methods, .. } => {
                for m in methods {
                    self.fn_decl(&m.f);
                }
            }
            DeclKind::Text { made, .. } => {
                if let Some(m) = made {
                    self.fn_decl(&m.f);
                }
            }
            DeclKind::TypeAlias {
                name,
                generics,
                ty,
                children: None,
                distinct: false,
            } if generics.is_empty() => {
                if let tree::TypeKind::Path(path, args) = &self.tree.ty(*ty).kind
                    && path.len() == 1
                    && args.is_empty()
                    && matches!(path[0].text.as_str(), "int" | "number" | "string")
                {
                    let base = &path[0].text;
                    self.warn(
                        Lint::BareAlias,
                        name.span,
                        format!(
                            "`{}` is another name for {base}, so any {base} passes for it",
                            name.text
                        ),
                        &format!(
                            "a type of its own keeps them apart: `type {}: {base}`",
                            name.text
                        ),
                    );
                }
            }
            DeclKind::TypeAlias { .. }
            | DeclKind::Use { .. }
            | DeclKind::UseLuau { .. }
            | DeclKind::RunLuau { .. } => {}
        }
    }

    fn fn_decl(&mut self, f: &tree::FnDecl) {
        for p in &f.params {
            if let Some(d) = p.default {
                self.expr(d);
            }
        }
        if let Some(b) = &f.body {
            self.block(b);
        }
    }

    fn cond(&mut self, c: &Cond) {
        match c {
            Cond::Expr(e) | Cond::Let(_, e) => self.expr(*e),
        }
    }

    fn expr(&mut self, e: ExprId) {
        let span = self.tree.expr(e).span;
        match &self.tree.expr(e).kind {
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
                    if let tree::Piece::Expr(x) = p {
                        self.expr(*x);
                    }
                }
            }
            ExprKind::Tuple(items) | ExprKind::List(items) => {
                for &x in items {
                    self.expr(x);
                }
            }
            ExprKind::Map(entries) => {
                for &(k, v) in entries {
                    self.expr(k);
                    self.expr(v);
                }
            }
            ExprKind::If { cond, then, els } => {
                self.if_chain(e);
                if !self.else_ifs.contains(&e) {
                    self.if_to_match(e);
                }
                if let Some(Else::If(next)) = els {
                    self.else_ifs.insert(*next);
                }
                self.tested_then_forced(e);
                self.cond(cond);
                self.block(then);
                match els {
                    Some(Else::Block(b)) => self.block(b),
                    Some(Else::If(x)) => self.expr(*x),
                    None => {}
                }
            }
            ExprKind::Match { scrutinee, arms } => {
                self.matches.insert((span.start, span.end), e);
                self.expr(*scrutinee);
                for a in arms {
                    if let Some(g) = a.guard {
                        self.expr(g);
                    }
                    self.stmt(a.body);
                }
            }
            ExprKind::Closure { params, body, .. } => {
                for p in params {
                    if let Some(d) = p.default {
                        self.expr(d);
                    }
                }
                match body {
                    ClosureBody::Expr(x) => self.expr(*x),
                    ClosureBody::Block(b) => self.block(b),
                }
            }
            ExprKind::Return(v) => {
                if let Some(v) = v {
                    self.expr(*v);
                }
            }
            ExprKind::Binary(op, a, b) => {
                self.two_nows(*op, *a, *b, span);
                let mut said = std::mem::take(&mut self.joined);
                self.joined(e, &mut said);
                self.joined = said;
                self.expr(*a);
                self.expr(*b);
            }
            ExprKind::Prefix(_, a)
            | ExprKind::Is(a, _, _)
            | ExprKind::IsCase(a, _, _)
            | ExprKind::As(a, _)
            | ExprKind::AsOpt(a, _)
            | ExprKind::Field(a, _)
            | ExprKind::OptField(a, _)
            | ExprKind::Unwrap(a) => self.expr(*a),
            ExprKind::Call(callee, args) => {
                self.color_range(*callee, args, span);
                self.expr(*callee);
                for a in args {
                    self.expr(a.value);
                }
            }
            ExprKind::Index(o, keys) => {
                self.expr(*o);
                for &k in keys {
                    self.expr(k);
                }
            }
        }
    }

    /// A name, a field or an index of one: a place a line can set.
    fn is_place(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Name(_) | ExprKind::SelfValue => true,
            ExprKind::Field(o, _) => self.is_place(*o),
            ExprKind::Index(o, keys) => {
                self.is_place(*o) && keys.iter().all(|&k| self.calls_nothing(k))
            }
            _ => false,
        }
    }

    /// Whether an expression calls nothing, so working it out twice gives
    /// the same value when nothing between changes what it reads.
    fn calls_nothing(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Call(..) | ExprKind::Closure { .. } | ExprKind::Match { .. } => false,
            ExprKind::If { .. } => false,
            ExprKind::Number(..)
            | ExprKind::String(_)
            | ExprKind::Bool(_)
            | ExprKind::Nil
            | ExprKind::Name(_)
            | ExprKind::SelfValue
            | ExprKind::Unit
            | ExprKind::Case(_)
            | ExprKind::Break(_)
            | ExprKind::Continue(_)
            | ExprKind::Return(None) => true,
            ExprKind::Return(Some(x)) => self.calls_nothing(*x),
            ExprKind::Interp(pieces) => pieces.iter().all(|p| match p {
                tree::Piece::Expr(x) => self.calls_nothing(*x),
                tree::Piece::Text(_) => true,
            }),
            ExprKind::Tuple(items) | ExprKind::List(items) => {
                items.iter().all(|&x| self.calls_nothing(x))
            }
            ExprKind::Map(entries) => entries
                .iter()
                .all(|&(k, v)| self.calls_nothing(k) && self.calls_nothing(v)),
            ExprKind::Binary(_, a, b) => self.calls_nothing(*a) && self.calls_nothing(*b),
            ExprKind::Prefix(_, a)
            | ExprKind::Is(a, _, _)
            | ExprKind::IsCase(a, _, _)
            | ExprKind::As(a, _)
            | ExprKind::AsOpt(a, _)
            | ExprKind::Field(a, _)
            | ExprKind::OptField(a, _)
            | ExprKind::Unwrap(a) => self.calls_nothing(*a),
            ExprKind::Index(o, keys) => {
                self.calls_nothing(*o) && keys.iter().all(|&k| self.calls_nothing(k))
            }
        }
    }

    /// An `if` and the `else if`s after it: a test that repeats one above,
    /// a test written as `true` or `false`, two branches that are the same,
    /// and an empty branch.
    fn if_chain(&mut self, e: ExprId) {
        let ExprKind::If { cond, then, els } = &self.tree.expr(e).kind else {
            return;
        };
        if let Cond::Expr(c) = cond
            && let ExprKind::Bool(b) = self.tree.expr(*c).kind
        {
            let at = self.tree.expr(*c).span;
            let (message, help) = if b {
                (
                    "this test is always `true`, so only its first branch runs",
                    "drop the `if` and keep the lines it runs",
                )
            } else {
                (
                    "this test is always `false`, so its first branch never runs",
                    "remove the branch, or test what was meant",
                )
            };
            self.warn(Lint::FixedTest, at, message.into(), help);
        }
        match els {
            Some(Else::Block(b)) => {
                if !then.stmts.is_empty() && self.tree.sexp_block(then) == self.tree.sexp_block(b) {
                    let at = self.tree.expr(e).span;
                    self.warn(
                        Lint::SameBranches,
                        Span {
                            start: at.start,
                            end: at.start + 2,
                        },
                        "both branches of this `if` do the same".into(),
                        "drop the `if` and keep one branch, or change the one that is wrong",
                    );
                }
                if b.stmts.is_empty() {
                    self.warn(
                        Lint::Empty,
                        b.span,
                        "this `else` is empty".into(),
                        "remove it",
                    );
                } else if then.stmts.is_empty() {
                    self.warn(
                        Lint::Empty,
                        then.span,
                        "this branch is empty, and only the `else` does something".into(),
                        "test the opposite with `not`, and drop the empty branch",
                    );
                }
            }
            None if then.stmts.is_empty() => {
                self.warn(
                    Lint::Empty,
                    then.span,
                    "this `if` does nothing: its block is empty".into(),
                    "remove it, or fill it in",
                );
            }
            _ => {}
        }
        // Only the first `if` of a chain looks at the whole chain.
        let mut tests: Vec<(String, Span)> = Vec::new();
        let mut at = e;
        while let ExprKind::If { cond, els, .. } = &self.tree.expr(at).kind {
            let (key, span, pure) = match cond {
                Cond::Expr(c) => (
                    self.tree.sexp_expr(*c),
                    self.tree.expr(*c).span,
                    self.calls_nothing(*c),
                ),
                Cond::Let(pat, c) => {
                    let mut key = String::from("let ");
                    self.tree.sx_pat(&mut key, *pat);
                    key.push(' ');
                    key.push_str(&self.tree.sexp_expr(*c));
                    (key, self.tree.expr(*c).span, self.calls_nothing(*c))
                }
            };
            if pure {
                if let Some((_, first)) = tests.iter().find(|(k, _)| *k == key) {
                    let line = self.line(*first);
                    self.warn(
                        Lint::SameTest,
                        span,
                        format!("this test is the one on line {line}, so this branch never runs"),
                        "test what this branch is for",
                    );
                }
                tests.push((key, span));
            }
            match els {
                Some(Else::If(next)) => at = *next,
                _ => break,
            }
        }
    }

    fn empty_loop(&mut self, body: &TBlock, at: Span) {
        if body.stmts.is_empty() {
            self.warn(
                Lint::Empty,
                Span {
                    start: at.start,
                    end: body.span.end,
                },
                "this loop's block is empty".into(),
                "remove it, or fill it in",
            );
        }
    }

    /// `for (_, item) in list.enumerate()`, which `for item in list` says,
    /// and `for (i, _) in list.enumerate()`, which `for i in 1..list.len()`
    /// says.
    fn enumerate_half(&mut self, pat: tree::PatId, iter: ExprId) {
        let ExprKind::Call(callee, args) = &self.tree.expr(iter).kind else {
            return;
        };
        let ExprKind::Field(list, m) = &self.tree.expr(*callee).kind else {
            return;
        };
        let tree::PatKind::Tuple(parts) = &self.tree.pat(pat).kind else {
            return;
        };
        if m.text != "enumerate" || !args.is_empty() || parts.len() != 2 {
            return;
        }
        let unnamed =
            |q: tree::PatId| matches!(&self.tree.pat(q).kind, tree::PatKind::Name(n) if n == "_");
        let list = self.text(self.tree.expr(*list).span).to_string();
        let span = self.tree.pat(pat).span;
        if unnamed(parts[0]) {
            let item = self.text(self.tree.pat(parts[1]).span).to_string();
            self.warn(
                Lint::IndexLoop,
                span,
                format!("the place is never read: `for {item} in {list}` walks the items"),
                &format!("write `for {item} in {list}`"),
            );
        } else if unnamed(parts[1]) {
            let place = self.text(self.tree.pat(parts[0]).span).to_string();
            self.warn(
                Lint::IndexLoop,
                span,
                format!(
                    "the item is never read: `for {place} in 1..{list}.len()` counts the places"
                ),
                &format!("write `for {place} in 1..{list}.len()`"),
            );
        }
    }

    /// `for i in 10..1`: written numbers, the first past the second.
    fn backward(&mut self, iter: ExprId) {
        let ExprKind::Binary(TBinOp::Range, a, b) = &self.tree.expr(iter).kind else {
            return;
        };
        let (Some(x), Some(y)) = (self.written_number(*a), self.written_number(*b)) else {
            return;
        };
        if x > y {
            let span = self.tree.expr(iter).span;
            let text = self.text(span).to_string();
            self.warn(
                Lint::Backward,
                span,
                format!("this loop never runs: `{text}` counts up, and starts past its end"),
                "a range counts up from its first end: write the smaller one first",
            );
        }
    }

    fn written_number(&self, e: ExprId) -> Option<f64> {
        match &self.tree.expr(e).kind {
            ExprKind::Number(n, _) => Some(*n),
            ExprKind::Prefix(PrefixOp::Neg, x) => self.written_number(*x).map(|n| -n),
            _ => None,
        }
    }

    /// `a = b` then `b = a`, with places that call nothing.
    fn half_swap(&mut self, first: StmtId, second: StmtId) {
        let (
            StmtKind::Assign(tree::AssignOp::Set, a1, b1),
            StmtKind::Assign(tree::AssignOp::Set, b2, a2),
        ) = (&self.tree.stmt(first).kind, &self.tree.stmt(second).kind)
        else {
            return;
        };
        let (sa1, sb1, sb2, sa2) = (
            self.tree.sexp_expr(*a1),
            self.tree.sexp_expr(*b1),
            self.tree.sexp_expr(*b2),
            self.tree.sexp_expr(*a2),
        );
        if sa1 == sa2 && sb1 == sb2 && sa1 != sb1 && self.is_place(*a1) && self.is_place(*b1) {
            let a = self.text(self.tree.expr(*a1).span).to_string();
            let b = self.text(self.tree.expr(*b1).span).to_string();
            let at = self.tree.stmt(second).span;
            self.warn(
                Lint::HalfSwap,
                at,
                format!(
                    "this doesn't swap `{a}` and `{b}`: the line above already set `{a}` to `{b}`, so both hold `{b}`"
                ),
                &format!("keep the old value first: `let old = {a}`, then `{a} = {b}` and `{b} = old`"),
            );
        }
    }

    /// `Moment.now() < (gift ?? Moment.now())`: on Roblox the server time
    /// moves within a frame, so two reads differ about one time in five when
    /// nothing runs between them (tests/standin/probe.luau), and the answer
    /// is a coin toss.
    fn two_nows(&mut self, op: TBinOp, a: ExprId, b: ExprId, span: Span) {
        let compares = matches!(
            op,
            TBinOp::Eq
                | TBinOp::Ne
                | TBinOp::Lt
                | TBinOp::Le
                | TBinOp::Gt
                | TBinOp::Ge
                | TBinOp::Sub
        );
        if compares && self.reads_now(a) && self.reads_now(b) {
            self.warn(
                Lint::TwoNows,
                span,
                "this reads `Moment.now()` on both sides, and on Roblox two reads may differ or not"
                    .into(),
                "read it once, into a `let`, and use that on both sides",
            );
        }
    }

    /// Whether an expression reads `Moment.now()`, outside any block or
    /// function in it.
    fn reads_now(&self, e: ExprId) -> bool {
        match &self.tree.expr(e).kind {
            ExprKind::Call(callee, args) => {
                let now = matches!(&self.tree.expr(*callee).kind,
                    ExprKind::Field(o, f) if f.text == "now"
                        && matches!(&self.tree.expr(*o).kind, ExprKind::Name(n) if n == "Moment"));
                now || self.reads_now(*callee) || args.iter().any(|a| self.reads_now(a.value))
            }
            ExprKind::Binary(_, a, b) => self.reads_now(*a) || self.reads_now(*b),
            ExprKind::Prefix(_, a)
            | ExprKind::Is(a, _, _)
            | ExprKind::IsCase(a, _, _)
            | ExprKind::As(a, _)
            | ExprKind::AsOpt(a, _)
            | ExprKind::Field(a, _)
            | ExprKind::OptField(a, _)
            | ExprKind::Unwrap(a) => self.reads_now(*a),
            ExprKind::Index(o, keys) => {
                self.reads_now(*o) || keys.iter().any(|&k| self.reads_now(k))
            }
            ExprKind::Tuple(xs) | ExprKind::List(xs) => xs.iter().any(|&x| self.reads_now(x)),
            _ => false,
        }
    }

    /// `Color3.new(255, 0, 0)`: Color3.new takes each part from 0 to 1.
    fn color_range(&mut self, callee: ExprId, args: &[tree::Arg], span: Span) {
        let is_new = match &self.tree.expr(callee).kind {
            ExprKind::Name(n) => n == "Color3",
            ExprKind::Field(o, f) => {
                f.text == "new"
                    && matches!(&self.tree.expr(*o).kind, ExprKind::Name(n) if n == "Color3")
            }
            _ => false,
        };
        if !is_new {
            return;
        }
        let past: Vec<f64> = args
            .iter()
            .filter_map(|a| self.written_number(a.value))
            .filter(|n| *n > 1.0)
            .collect();
        if let Some(n) = past.first() {
            let n = crate::syntax::print::number(*n, n.fract() == 0.0);
            let values: Vec<&str> = args
                .iter()
                .map(|a| self.text(self.tree.expr(a.value).span))
                .collect();
            let called = self.text(self.tree.expr(callee).span).to_string();
            self.warn(
                Lint::ColorRange,
                span,
                format!("`{called}` takes each part from 0 to 1, and {n} is past 1"),
                &format!(
                    "for parts from 0 to 255, write `Color3.fromRGB({})`",
                    values.join(", ")
                ),
            );
        }
    }

    // ---- Names: what is declared and never read, set or called. ----

    fn names_lints(&mut self) {
        self.unused_locals();
        self.unused_uses();
    }

    /// The locals the source declares, grouped by where: the checker may
    /// check a block twice, and make a local each time.
    fn declared(&self) -> HashMap<(u32, u32), Vec<LocalId>> {
        let mut by_span: HashMap<(u32, u32), Vec<LocalId>> = HashMap::default();
        for (i, l) in self.p.locals.iter().enumerate() {
            if l.made != Made::No || l.span.end <= l.span.start {
                continue;
            }
            // A local the checker made at a name's place, such as a synced
            // var's remote's value, has a name of its own.
            if self.text(l.span) != l.name {
                continue;
            }
            by_span
                .entry((l.span.start, l.span.end))
                .or_default()
                .push(i as LocalId);
        }
        by_span
    }

    fn unused_locals(&mut self) {
        let kinds = self.local_kinds();
        let mut decls: Vec<((u32, u32), Vec<LocalId>)> = self.declared().into_iter().collect();
        decls.sort();
        let synced: HashSet<LocalId> = self.p.synced.iter().map(|(l, _)| *l).collect();
        // What each declared name is: read, set again.
        let mut read_of: HashMap<(u32, u32), bool> = HashMap::default();
        let mut set_of: HashMap<(u32, u32), bool> = HashMap::default();
        for ((start, end), ids) in &decls {
            let span = Span {
                start: *start,
                end: *end,
            };
            let (mut read, mut set) = (false, false);
            for &id in ids {
                for u in self.uses.get(&Sym::Local(id)).into_iter().flatten() {
                    if *u == span {
                        continue;
                    }
                    if self.sets.contains(&(u.start, u.end)) {
                        set = true;
                    } else {
                        read = true;
                    }
                }
            }
            read_of.insert((*start, *end), read);
            set_of.insert((*start, *end), set);
        }
        let groups = self.var_tuples();
        let mut grouped_said: HashSet<usize> = HashSet::default();
        for ((start, end), ids) in decls {
            let span = Span { start, end };
            let local = &self.p.locals[ids[0] as usize];
            if local.name.starts_with('_') || local.name == "self" {
                continue;
            }
            let read = read_of[&(start, end)];
            let set = set_of[&(start, end)];
            let kind = ids
                .iter()
                .find_map(|id| kinds.get(id))
                .cloned()
                .unwrap_or(Kind::Name);
            let name = local.name.clone();
            if !read {
                let help = match &kind {
                    Kind::Forced => continue,
                    Kind::Param(f) => format!(
                        "take it out of `{f}` and its calls, or call it `_{name}` if `{f}` must take it"
                    ),
                    Kind::Handler(Some(all)) => {
                        // One warning for the handler's values together.
                        if all.span.start != start {
                            continue;
                        }
                        let message = match all.names.as_slice() {
                            [one] => format!("`{one}` is never read"),
                            [rest @ .., last] => format!(
                                "{} and `{last}` are never read",
                                rest.iter()
                                    .map(|n| format!("`{n}`"))
                                    .collect::<Vec<_>>()
                                    .join(", ")
                            ),
                            [] => continue,
                        };
                        let help = format!(
                            "leave out `|{}|`: a handler may take no values",
                            all.names.join(", ")
                        );
                        self.warn(Lint::Unused, all.span, message, &help);
                        continue;
                    }
                    Kind::Handler(None) => "write `_` in its place".to_string(),
                    Kind::Let(true) if !set => {
                        "keep the value on a line of its own, without the `let`".to_string()
                    }
                    Kind::Bind => "test the value with `!= nil` instead".to_string(),
                    Kind::Name => "write `_` in its place".to_string(),
                    Kind::Let(_) if set => "remove it, and the lines that set it".to_string(),
                    Kind::Let(_) => "remove it".to_string(),
                };
                let message = if set {
                    format!("`{name}` is set, and never read")
                } else {
                    format!("`{name}` is never read")
                };
                let fix = match &kind {
                    Kind::Param(_) => Some(Fix::Replace {
                        title: format!("Call it `_{name}`"),
                        span,
                        text: format!("_{name}"),
                    }),
                    Kind::Handler(None) | Kind::Name => Some(Fix::Replace {
                        title: "Write `_` in its place".to_string(),
                        span,
                        text: "_".to_string(),
                    }),
                    Kind::Let(true) if !set => Some(Fix::Unname(span)),
                    Kind::Let(_) if !set => Some(Fix::RemoveLine {
                        title: format!("Remove `{name}`"),
                        span,
                    }),
                    _ => None,
                };
                match fix {
                    Some(fix) => self.warn_fix(Lint::Unused, span, message, &help, fix),
                    None => self.warn(Lint::Unused, span, message, &help),
                }
                continue;
            }
            if !local.mutable
                || set
                || ids.iter().any(|id| synced.contains(id))
                || !self.plain(local.ty)
                || ids.iter().any(|&id| self.shown(id))
            {
                continue;
            }
            // `var (a, b) = f()`: the parts are vars together, so they are
            // `let`s together, when nothing sets any of them.
            if let Some(g) = groups.iter().position(|g| g.contains(&(start, end))) {
                if !grouped_said.insert(g) {
                    continue;
                }
                let group = &groups[g];
                if group
                    .iter()
                    .any(|k| set_of.get(k).copied().unwrap_or(false))
                {
                    continue;
                }
                let all: Vec<String> = group
                    .iter()
                    .map(|&(s, e)| format!("`{}`", self.text(Span { start: s, end: e })))
                    .collect();
                let first = group[0];
                let last = group[group.len() - 1];
                let span = Span {
                    start: first.0,
                    end: last.1,
                };
                let message = format!("these are `var`s, and nothing sets {} again", join_or(&all));
                match self.var_before(first.0) {
                    Some(var) => self.warn_fix(
                        Lint::NeverSet,
                        span,
                        message,
                        "declare them with `let`",
                        Fix::Replace {
                            title: "Declare them with `let`".to_string(),
                            span: var,
                            text: "let".to_string(),
                        },
                    ),
                    None => self.warn(Lint::NeverSet, span, message, "declare them with `let`"),
                }
                continue;
            }
            let message = format!("`{name}` is a `var`, and nothing sets it again");
            match self.var_before(span.start) {
                Some(var) => self.warn_fix(
                    Lint::NeverSet,
                    span,
                    message,
                    "declare it with `let`",
                    Fix::Replace {
                        title: "Declare it with `let`".to_string(),
                        span: var,
                        text: "let".to_string(),
                    },
                ),
                None => self.warn(Lint::NeverSet, span, message, "declare it with `let`"),
            }
        }
    }

    /// A type whose values have nothing inside to change: a `var` of one
    /// changes only when it is set again. A list, map, set or struct in a
    /// `var` is followed by the screens that read it as its items change,
    /// so `var` says something there even when the name is never set.
    fn plain(&self, ty: crate::types::TypeId) -> bool {
        match self.p.types.get(ty) {
            Ty::Bool
            | Ty::Int
            | Ty::Number
            | Ty::Moment
            | Ty::String
            | Ty::Rich
            | Ty::Class(_)
            | Ty::Tag(_)
            | Ty::Kids(_)
            | Ty::Data(..)
            | Ty::Enum(_) => true,
            Ty::OwnEnum(e, _) => !self.p.enums[*e as usize].has_data(),
            Ty::Optional(t) => self.plain(*t),
            _ => false,
        }
    }

    /// Whether a screen follows it: what it holds changes, as a foe's health
    /// does.
    fn shown(&self, l: LocalId) -> bool {
        self.p.shows.contains(&ShowKey::Local(l))
    }

    /// The names of each `var (a, b) = ...`, by their spans, in order.
    fn var_tuples(&self) -> Vec<Vec<(u32, u32)>> {
        let mut out = Vec::new();
        for st in &self.tree.stmts {
            if let StmtKind::Decl {
                decl: DeclKind::Let {
                    pat, mutable: true, ..
                },
                ..
            } = &st.kind
            {
                let mut names = Vec::new();
                self.pat_names(*pat, &mut names);
                if names.len() > 1 {
                    out.push(names);
                }
            }
        }
        out
    }

    fn pat_names(&self, pat: tree::PatId, out: &mut Vec<(u32, u32)>) {
        let p = self.tree.pat(pat);
        match &p.kind {
            tree::PatKind::Name(n) if n != "_" => out.push((p.span.start, p.span.end)),
            tree::PatKind::Tuple(items) => {
                for &i in items {
                    self.pat_names(i, out);
                }
            }
            _ => {}
        }
    }

    /// What declared each local, for whether and how its warning is given.
    fn local_kinds(&self) -> HashMap<LocalId, Kind> {
        let p = self.p;
        let mut kinds = HashMap::default();
        let values = self.fn_values();
        for (id, f) in p.fns.iter().enumerate() {
            // A function passed as a value, or one Roblox calls, takes the
            // values its caller gives.
            let forced = values.contains(&(id as FnId)) || f.product.is_some() || f.test.is_some();
            let short = f.name.rsplit('.').next().unwrap_or(&f.name).to_string();
            for (i, &l) in f.params.iter().enumerate() {
                let k = if forced || (i == 0 && f.remote == Remote::Server) {
                    Kind::Forced
                } else {
                    Kind::Param(short.clone())
                };
                kinds.insert(l, k);
            }
        }
        for &b in self.blocks().iter() {
            for s in &b.stmts {
                match s {
                    TStmt::Let { local, value, .. } => {
                        let k = match p.expr(*value).kind {
                            TExprKind::TupleGet(..) => Kind::Name,
                            _ => Kind::Let(self.does_something(*value)),
                        };
                        kinds.insert(*local, k);
                    }
                    TStmt::On { params, .. } => {
                        let all = !params.is_empty() && params.iter().all(|&l| self.unread(l));
                        let all = all.then(|| {
                            let first = p.locals[params[0] as usize].span;
                            let last = p.locals[params[params.len() - 1] as usize].span;
                            Rc::new(Unread {
                                names: params
                                    .iter()
                                    .map(|&l| p.locals[l as usize].name.clone())
                                    .collect(),
                                span: Span {
                                    start: first.start,
                                    end: last.end,
                                },
                            })
                        });
                        for &l in params {
                            kinds.insert(l, Kind::Handler(all.clone()));
                        }
                    }
                    _ => {}
                }
            }
        }
        for e in &p.exprs {
            match &e.kind {
                TExprKind::Closure { params, .. } => {
                    for &l in params {
                        kinds.insert(l, Kind::Forced);
                    }
                }
                TExprKind::If { bind: Some(l), .. } => {
                    kinds.insert(*l, Kind::Bind);
                }
                _ => {}
            }
        }
        kinds
    }

    /// Whether nothing reads a local, wherever the checker made it.
    fn unread(&self, l: LocalId) -> bool {
        let span = self.p.locals[l as usize].span;
        !self.p.locals.iter().enumerate().any(|(i, x)| {
            x.span == span
                && self
                    .uses
                    .get(&Sym::Local(i as LocalId))
                    .into_iter()
                    .flatten()
                    .any(|u| *u != span && !self.sets.contains(&(u.start, u.end)))
        })
    }

    /// The functions named as values, not called: passed, kept or given
    /// back. Their parameters are what their callers give.
    fn fn_values(&self) -> HashSet<FnId> {
        let p = self.p;
        let mut callees: HashSet<TExprId> = HashSet::default();
        let mut named: Vec<(TExprId, FnId)> = Vec::new();
        let mut see = |e: TExprId| match &p.expr(e).kind {
            TExprKind::Call(c, _) => {
                callees.insert(*c);
            }
            TExprKind::Fn(f) => named.push((e, *f)),
            _ => {}
        };
        p.each_expr_in_block(&p.body, &mut see);
        for f in &p.fns {
            p.each_expr_in_block(&f.body, &mut see);
        }
        named
            .into_iter()
            .filter(|(e, _)| !callees.contains(e))
            .map(|(_, f)| f)
            .collect()
    }

    /// Whether a value does something besides give itself: a call, a new
    /// Instance.
    fn does_something(&self, v: TExprId) -> bool {
        let mut any = false;
        self.p.each_expr(v, &mut |e| match &self.p.expr(e).kind {
            TExprKind::Call(..)
            | TExprKind::Method(..)
            | TExprKind::NewInstance(..)
            | TExprKind::Builtin(..)
            | TExprKind::Play(..)
            | TExprKind::TagAdd(..) => any = true,
            TExprKind::Static(path, _) if !pure(path) => any = true,
            _ => {}
        });
        any
    }

    /// Every block of the program: the top level, each function's body, and
    /// every block inside them, each once.
    fn blocks(&self) -> Rc<Vec<&'a Block>> {
        let p = self.p;
        let all = self.blocks.get_or_init(|| {
            let mut out = Vec::new();
            blocks_of(p, &p.body, &mut out);
            for f in &p.fns {
                blocks_of(p, &f.body, &mut out);
            }
            Rc::new(out)
        });
        all.clone()
    }

    /// `use shop.{price}`, where the file never uses `price`.
    fn unused_uses(&mut self) {
        let mut found: Vec<(Span, String)> = Vec::new();
        for &s in &self.tree.top {
            let StmtKind::Decl {
                decl:
                    DeclKind::Use {
                        kind: tree::UseKind::Names(names),
                        ..
                    },
                ..
            } = &self.tree.stmt(s).kind
            else {
                continue;
            };
            let part = self.file.part_at(self.tree.stmt(s).span.start);
            for n in names {
                let Some(&(_, sym)) = self.names.uses.iter().find(|(sp, _)| *sp == n.name.span)
                else {
                    continue;
                };
                let used = self.uses.get(&sym).into_iter().flatten().any(|u| {
                    *u != n.name.span && *u != n.here().span && self.file.part_at(u.start) == part
                }) || self.used_beyond_names(sym, part);
                if !used {
                    found.push((n.span(), n.text()));
                }
            }
        }
        for (span, name) in found {
            let fix = self.unuse_fix(span, &name);
            self.warn_fix(
                Lint::UnusedUse,
                span,
                format!("`{name}` is brought in, and this file never uses it"),
                &format!("take `{name}` out of the `use`"),
                fix,
            );
        }
    }

    /// Whether a struct, enum or function is used in a file in a way the
    /// names don't note: a struct's fields read off a value of it.
    fn used_beyond_names(&self, sym: Sym, part: usize) -> bool {
        match sym {
            Sym::Struct(s) => self.names.members.iter().any(|(sp, r)| {
                self.file.part_at(sp.start) == part
                    && matches!(r, crate::names::Recv::Struct(x) if *x == s)
            }),
            Sym::Enum(e) => self.names.members.iter().any(|(sp, r)| {
                self.file.part_at(sp.start) == part
                    && matches!(r, crate::names::Recv::OwnEnum(x) if *x == e)
            }),
            _ => false,
        }
    }

    // ---- The typed program: lints on what the code means. ----

    fn typed_lints(&mut self) {
        self.uncalled();
        self.not_uploaded();
        self.asset_files();
        self.copies();
        self.last_value();
        self.lost_keys();
        self.slips_run();
        self.slips_written();
        self.studio_only();
        let p = self.p;
        for &b in self.blocks().iter() {
            for s in &b.stmts {
                if let TStmt::Let { local, value, .. } = s
                    && !p.locals[*local as usize].mutable
                {
                    self.lets.insert(*local, *value);
                }
            }
        }
        for &b in self.blocks().iter() {
            for s in &b.stmts {
                if let TStmt::Expr { expr, .. } = s {
                    self.dropped(*expr);
                }
                self.older_in_stmt(s);
                for e in stmt_exprs(s) {
                    self.matches_in(e);
                    self.older_walk(e);
                }
            }
            if let Some(t) = b.tail {
                self.matches_in(t);
                self.older_walk(t);
            }
        }
        let _ = p;
    }

    /// The older forms in an expression, and a sort's function that puts
    /// a tie both ways, but not in the blocks inside it, which `blocks`
    /// gives on their own.
    fn older_walk(&mut self, e: TExprId) {
        self.older_in_expr(e);
        self.sort_tie(e);
        self.tags_in_string(e);
        for c in self.p.children(e) {
            self.older_walk(c);
        }
    }

    /// `"<b>{name}</b> joined"` as a plain string: Roblox shows its tags as
    /// written, since only a `Rich` turns a label's `RichText` on, and a
    /// value in it would be put in unescaped.
    fn tags_in_string(&mut self, e: TExprId) {
        let p = self.p;
        let x = p.expr(e);
        if !matches!(p.types.get(x.ty), Ty::String) {
            return;
        }
        let texts: Vec<&str> = match &x.kind {
            TExprKind::String(s) => vec![s.as_str()],
            TExprKind::Interp(pieces) => pieces
                .iter()
                .filter_map(|piece| match piece {
                    Piece::Text(t) => Some(t.as_str()),
                    Piece::Value(_) => None,
                })
                .collect(),
            _ => return,
        };
        const OPENS: &[&str] = &[
            "<b>",
            "<i>",
            "<u>",
            "<s>",
            "<br/>",
            "<br />",
            "<uc>",
            "<sc>",
            "<uppercase>",
            "<smallcaps>",
            "<font ",
            "<stroke ",
            "<mark ",
        ];
        let Some(tag) = texts
            .iter()
            .find_map(|t| OPENS.iter().find(|o| t.contains(*o)))
        else {
            return;
        };
        let tag = tag.trim_end();
        let tag = if tag.ends_with('>') {
            tag.to_string()
        } else {
            format!("{tag}>")
        };
        self.warn(
            Lint::TagsInString,
            x.span,
            format!("`{tag}` in a string shows as written: a string's tags are plain text"),
            "a `Rich` reads them, and shows a value put in it as itself: `let line: Rich = \"...\"`, `fn line() -> Rich`, or a label's `Text` with `RichText: true`",
        );
    }

    /// `list.sort(|a, b| a.score >= b.score)`: a function that says yes
    /// both ways for a tie, so Rivet's merge sort, which keeps in order
    /// what its function puts neither way, turns tied items around. Luau's
    /// `table.sort` stops on such a function. Only a function that is one
    /// `>=` or `<=`, written in place or named; `>` or `<` is what it means.
    fn sort_tie(&mut self, e: TExprId) {
        let p = self.p;
        let TExprKind::Sort(_, f) = &p.expr(e).kind else {
            return;
        };
        let body = match &p.expr(*f).kind {
            TExprKind::Closure { body, .. } => body,
            TExprKind::Fn(id) => &p.fns[*id as usize].body,
            _ => return,
        };
        let (true, Some(tail)) = (body.stmts.is_empty(), body.tail) else {
            return;
        };
        let TExprKind::Binary(op @ (BinOp::Ge | BinOp::Le), a, b) = &p.expr(tail).kind else {
            return;
        };
        let strict = if *op == BinOp::Ge { ">" } else { "<" };
        // The operator itself, between its two sides.
        let (from, to) = (p.expr(*a).span.end, p.expr(*b).span.start);
        let Some(at) = self
            .text(Span {
                start: from,
                end: to,
            })
            .find(op.symbol())
        else {
            return;
        };
        let span = Span {
            start: from + at as u32,
            end: from + at as u32 + 2,
        };
        let op = op.symbol();
        self.warn_sure(
            Lint::SortTie,
            span,
            format!("a sort's `{op}` puts a tie both ways, so the sort turns tied items around"),
            &format!("write `{strict}`: items it puts neither way keep the order they had"),
            Fix::Replace {
                title: format!("Write `{strict}`"),
                span,
                text: strict.to_string(),
            },
        );
    }

    /// The `match`es and lists in an expression, but not in the blocks inside it,
    /// which `blocks` gives on their own.
    fn matches_in(&mut self, e: TExprId) {
        let p = self.p;
        self.list_words(e);
        if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
            self.dead_arms(e);
            for arm in arms {
                if let Some(g) = arm.guard {
                    self.matches_in(g);
                }
            }
        }
        for c in p.children(e) {
            self.matches_in(c);
        }
    }

    /// A call on its own line that only gives back a value: Luau's math,
    /// string, bit32, utf8, vector and buffer reads, and Roblox's data
    /// types, whose values never change.
    fn dropped(&mut self, e: TExprId) {
        let p = self.p;
        let x = p.expr(e);
        let what = match &x.kind {
            // `string.gsub` runs the function it is given.
            TExprKind::Static(path, args) => {
                let runs = |&a: &TExprId| matches!(p.types.get(p.expr(a).ty), Ty::Fn(..) | Ty::Any);
                pure(path) && !(path == "string.gsub" && args.get(2).is_some_and(runs))
            }
            TExprKind::Method(o, _, _) => match p.types.get(p.expr(*o).ty) {
                Ty::Data(d, _) => {
                    PURE_DATA.contains(&crate::roblox::api().datatypes[*d as usize].name.as_str())
                }
                _ => false,
            },
            _ => false,
        };
        if !what {
            return;
        }
        let text = self.text(x.span);
        let callee = text.split('(').next().unwrap_or(text).trim().to_string();
        self.warn(
            Lint::Dropped,
            x.span,
            format!("`{callee}` only gives back a value, and nothing keeps it"),
            "keep the value in a name, or remove the line: the call changes nothing",
        );
    }

    /// Arms that never run: a case an arm above already takes, a value an
    /// arm above already matches, anything after `_`, and `_` itself when
    /// the arms above take every case.
    fn dead_arms(&mut self, m: TExprId) {
        let p = self.p;
        let TExprKind::Match { scrutinee, arms } = &p.expr(m).kind else {
            return;
        };
        let span = p.expr(m).span;
        let Some(&tm) = self.matches.get(&(span.start, span.end)) else {
            return;
        };
        let ExprKind::Match { arms: tarms, .. } = &self.tree.expr(tm).kind else {
            return;
        };
        if tarms.len() != arms.len() {
            return;
        }
        self.one_case(m, tm);
        let sty = p.types.get(p.expr(*scrutinee).ty).clone();
        let cases = match &sty {
            Ty::OwnEnum(e, _) => Some((
                p.enums[*e as usize].cases.len(),
                p.enums[*e as usize].name.clone(),
            )),
            _ => None,
        };
        // The name of a case of the value.
        let case_name = |c: u32| -> String {
            match &sty {
                Ty::OwnEnum(e, _) => p.enums[*e as usize].cases[c as usize].name.clone(),
                Ty::Result(..) => ["Ok", "Err"][c as usize].to_string(),
                _ => String::new(),
            }
        };
        let case_values = |c: u32| -> usize {
            match &sty {
                Ty::OwnEnum(e, _) => p.enums[*e as usize].cases[c as usize].fields.len(),
                _ => 1,
            }
        };
        // A case named among a case's values: `Err(TooPoor)`, `Hitting(_, Bow)`.
        let inner_name = |c: u32, w: &Within, k: u32| -> String {
            let named = &p.enums[w.of as usize].cases[k as usize].name;
            let values: Vec<&str> = (0..case_values(c))
                .map(|i| if i == w.slot { named.as_str() } else { "_" })
                .collect();
            format!("{}({})", case_name(c), values.join(", "))
        };
        // What the arms above take, each with the line of the arm; a case
        // all of whose cases in one value the arms above name has none.
        let mut taken_cases: HashMap<u32, Option<u32>> = HashMap::default();
        let mut taken_inner: HashMap<(u32, usize, u32), u32> = HashMap::default();
        let mut taken_values: Vec<(TExprKind, u32)> = Vec::new();
        let mut any: Option<u32> = None;
        let mut found: Vec<(Span, String, &'static str)> = Vec::new();
        for (arm, tarm) in arms.iter().zip(tarms) {
            let line = self.line(self.tree.pat(tarm.pats[0]).span);
            let pspan = {
                let first = self.tree.pat(tarm.pats[0]).span;
                let last = self.tree.pat(*tarm.pats.last().unwrap()).span;
                first.to(last)
            };
            if let Some(at) = any {
                found.push((
                    pspan,
                    format!("this arm never runs: the `_` arm on line {at} takes every value"),
                    "move it above the `_` arm, or remove it",
                ));
                continue;
            }
            let mut dead_parts = 0;
            let mut said: Option<String> = None;
            for pat in &arm.pats {
                match pat {
                    Pattern::Any => {
                        if let Some((n, name)) = &cases
                            && taken_cases.len() >= *n
                        {
                            said = Some(format!(
                                "this `_` never runs: the arms above take every case of `{name}`"
                            ));
                            dead_parts += 1;
                        }
                    }
                    Pattern::Case(c, _) => {
                        let case = case_name(*c);
                        if let Some(&at) = taken_cases.get(c) {
                            said = Some(match at {
                                Some(at) => format!(
                                    "this arm never runs: `{case}` is taken by the arm on line {at}"
                                ),
                                None => format!(
                                    "this arm never runs: the arms above take every `{case}`"
                                ),
                            });
                            dead_parts += 1;
                        } else if let Some(w) = &arm.within {
                            let lines: Vec<(String, u32)> = w
                                .cases
                                .iter()
                                .filter_map(|k| {
                                    let at = taken_inner.get(&(*c, w.slot, *k))?;
                                    Some((inner_name(*c, w, *k), *at))
                                })
                                .collect();
                            if lines.len() == w.cases.len() {
                                let (named, at) = &lines[0];
                                said = Some(if lines.iter().all(|(_, l)| l == at) {
                                    let all = lines
                                        .iter()
                                        .map(|(n, _)| format!("`{n}`"))
                                        .collect::<Vec<_>>()
                                        .join(" and ");
                                    let verb = if lines.len() == 1 { "is" } else { "are" };
                                    format!(
                                        "this arm never runs: {all} {verb} taken by the arm on line {at}"
                                    )
                                } else {
                                    let rest: Vec<String> = lines[1..]
                                        .iter()
                                        .map(|(n, l)| format!(", `{n}` by the arm on line {l}"))
                                        .collect();
                                    format!(
                                        "this arm never runs: `{named}` is taken by the arm on line {at}{}",
                                        rest.concat()
                                    )
                                });
                                dead_parts += 1;
                            }
                        }
                    }
                    Pattern::Value(v) => {
                        let k = p.expr(*v).kind.clone();
                        if let Some((_, at)) = taken_values.iter().find(|(x, _)| *x == k) {
                            let text = self.text(p.expr(*v).span).to_string();
                            said = Some(format!(
                                "this arm never runs: `{text}` is matched by the arm on line {at}"
                            ));
                            dead_parts += 1;
                        }
                    }
                }
            }
            if dead_parts == arm.pats.len()
                && let Some(message) = said
            {
                let help = if arm.pats.contains(&Pattern::Any) {
                    "remove it: then a case added later is an error until an arm takes it"
                } else {
                    "remove it, or match what was meant"
                };
                found.push((pspan, message, help));
            }
            if arm.guard.is_none() {
                for pat in &arm.pats {
                    match pat {
                        Pattern::Any => any = any.or(Some(line)),
                        Pattern::Case(c, _) => {
                            taken_cases.entry(*c).or_insert(Some(line));
                        }
                        Pattern::Value(v) => taken_values.push((p.expr(*v).kind.clone(), line)),
                    }
                }
            } else if let Some(w) = &arm.within
                && !w.guarded
            {
                for pat in &arm.pats {
                    if let Pattern::Case(c, _) = pat {
                        for k in &w.cases {
                            taken_inner.entry((*c, w.slot, *k)).or_insert(line);
                        }
                        let all = (0..p.enums[w.of as usize].cases.len() as u32)
                            .all(|k| taken_inner.contains_key(&(*c, w.slot, k)));
                        if all {
                            taken_cases.entry(*c).or_insert(None);
                        }
                    }
                }
            }
        }
        for (span, message, help) in found {
            self.warn(Lint::DeadArm, span, message, help);
        }
    }

    /// Functions, methods and remotes nothing calls, but where they are
    /// declared and inside themselves.
    fn uncalled(&mut self) {
        let p = self.p;
        let mut called: HashSet<FnId> = HashSet::default();
        let mut note = |e: TExprId, own: Option<FnId>| match &p.expr(e).kind {
            TExprKind::Fn(f) | TExprKind::FireAll(f, _) | TExprKind::SavedAsk(f, ..) => {
                if own != Some(*f) {
                    called.insert(*f);
                }
            }
            TExprKind::Play(Play::Call(f) | Play::Ask(f) | Play::Last(f), _) => {
                called.insert(*f);
            }
            _ => {}
        };
        p.each_expr_in_block(&p.body, &mut |e| note(e, None));
        for (i, f) in p.fns.iter().enumerate() {
            let own = Some(i as FnId);
            p.each_expr_in_block(&f.body, &mut |e| note(e, own));
            for d in f.defaults.iter().flatten() {
                p.each_expr(*d, &mut |e| note(e, own));
            }
        }
        for s in &p.structs {
            for (_, _, d) in &s.fields {
                if let Some(d) = d {
                    p.each_expr(*d, &mut |e| note(e, None));
                }
            }
            if let Some(fr) = s.fresh {
                p.each_expr(fr, &mut |e| note(e, None));
            }
        }
        let synced: HashSet<FnId> = p.synced.iter().map(|(_, f)| *f).collect();
        let dones: HashSet<FnId> = p.dones().collect();
        // A file's `pub` functions and its types' methods are Luau's to call
        // too, through the file's typed module.
        let luau: HashSet<FnId> = p
            .exports
            .iter()
            .flat_map(|e| {
                e.fns
                    .iter()
                    .chain(e.methods.iter().flat_map(|(_, ms)| ms.iter()))
                    .map(|(_, f)| *f)
            })
            .collect();
        for (i, f) in p.fns.iter().enumerate() {
            let id = i as FnId;
            if called.contains(&id)
                || luau.contains(&id)
                || f.test.is_some()
                || f.product.is_some()
                || synced.contains(&id)
                || dones.contains(&id)
                || f.name.starts_with('_')
                || f.span.end <= f.span.start
            {
                continue;
            }
            let short = f.name.rsplit('.').next().unwrap_or(&f.name);
            if self.text(f.span) != short {
                continue;
            }
            let (message, help) = match f.remote {
                Remote::Server => (
                    format!("no client calls the server remote `{short}`"),
                    "call it from a client, or remove it",
                ),
                Remote::Client => (
                    format!("the server never calls the client remote `{short}`"),
                    "call it from the server, or remove it",
                ),
                Remote::No => (format!("`{short}` is never called"), "remove it"),
            };
            self.warn(Lint::Uncalled, f.span, message, help);
        }
    }
}

/// What declared a local, for the help its warning gives.
#[derive(Clone, PartialEq, Eq)]
enum Kind {
    /// A parameter of the named function, whose caller is the game's own.
    Param(String),
    /// A parameter whose caller is Roblox, or code that wants a function of
    /// that shape: a closure's, a remote's player, a function passed as a
    /// value. It is never warned about.
    Forced,
    /// An `on` handler's parameter; with all of them when none is read.
    Handler(Option<Rc<Unread>>),
    /// A `let` or `var`, and whether its value does something.
    Let(bool),
    /// `if let x = ...`.
    Bind,
    /// Any other name: a `for`'s, a pattern's, a part of a tuple.
    Name,
}

/// A handler's values, when none of them is read: their names, and the
/// span from the first to the last.
#[derive(PartialEq, Eq)]
struct Unread {
    names: Vec<String>,
    span: Span,
}

/// `a`, `a or b`, `a, b or c`.
fn join_or(items: &[String]) -> String {
    match items {
        [] => String::new(),
        [one] => one.clone(),
        [rest @ .., last] => format!("{} or {last}", rest.join(", ")),
    }
}

/// Whether a library function or data type's constructor only gives back a
/// value: `math.max`, `string.upper`, `Vector3.new`; not `math.random`,
/// which moves the generator on, nor `buffer.writeu8`.
fn pure(path: &str) -> bool {
    let (lib, f) = path.split_once('.').unwrap_or((path, ""));
    match lib {
        "math" => !matches!(f, "random" | "randomseed"),
        "string" | "bit32" | "utf8" | "vector" | "os" => true,
        "buffer" => {
            matches!(f, "create" | "fromstring" | "tostring" | "len") || f.starts_with("read")
        }
        _ => {
            let api = crate::roblox::api();
            api.datatype_index
                .get(lib)
                .is_some_and(|&d| PURE_DATA.contains(&api.datatypes[d].name.as_str()))
        }
    }
}

/// Roblox's data types whose methods and constructors only give back a
/// value: none of them changes what it is called on.
const PURE_DATA: &[&str] = &[
    "Axes",
    "BrickColor",
    "CFrame",
    "Color3",
    "ColorSequence",
    "ColorSequenceKeypoint",
    "DateTime",
    "Faces",
    "NumberRange",
    "NumberSequence",
    "NumberSequenceKeypoint",
    "PathWaypoint",
    "PhysicalProperties",
    "Ray",
    "Rect",
    "Region3",
    "Region3int16",
    "TweenInfo",
    "UDim",
    "UDim2",
    "Vector2",
    "Vector2int16",
    "Vector3",
    "Vector3int16",
];

/// `b` and every block inside it, but not the bodies of the functions it
/// declares, which are blocks of their own.
fn blocks_of<'a>(p: &'a Program, b: &'a Block, out: &mut Vec<&'a Block>) {
    out.push(b);
    for s in &b.stmts {
        match s {
            TStmt::While { body, .. }
            | TStmt::Range { body, .. }
            | TStmt::Each { body, .. }
            | TStmt::On { body, .. }
            | TStmt::After { body, .. }
            | TStmt::Spawn { body, .. }
            | TStmt::Client { body, .. }
            | TStmt::Defer { body, .. } => blocks_of(p, body, out),
            _ => {}
        }
        for e in stmt_exprs(s) {
            expr_blocks(p, e, out);
        }
    }
    if let Some(t) = b.tail {
        expr_blocks(p, t, out);
    }
}

fn expr_blocks<'a>(p: &'a Program, e: TExprId, out: &mut Vec<&'a Block>) {
    for b in p.inner_blocks(e) {
        blocks_of(p, b, out);
    }
    if let TExprKind::Match { arms, .. } = &p.expr(e).kind {
        for arm in arms {
            if let Some(g) = arm.guard {
                expr_blocks(p, g, out);
            }
        }
    }
    for c in p.children(e) {
        expr_blocks(p, c, out);
    }
}

/// The expressions a statement holds itself, not inside its blocks.
fn stmt_exprs(s: &TStmt) -> Vec<TExprId> {
    match s {
        TStmt::Let { value, .. } => vec![*value],
        TStmt::Expr { expr, .. } => vec![*expr],
        TStmt::Assign { place, value, .. } => {
            let mut v = match place {
                Place::Local(_) => vec![],
                Place::Field(o, _) => vec![*o],
                Place::Index(o, k) | Place::ListIndex(o, k) => vec![*o, *k],
            };
            v.push(*value);
            v
        }
        TStmt::While { cond, .. } => vec![*cond],
        TStmt::Range { from, to, .. } => vec![*from, *to],
        TStmt::Each { list, .. } => vec![*list],
        TStmt::On { signal, until, .. } => std::iter::once(*signal).chain(*until).collect(),
        TStmt::After { delay, until, .. } => std::iter::once(*delay).chain(*until).collect(),
        TStmt::Spawn { until, .. } => until.iter().copied().collect(),
        TStmt::Client { .. } | TStmt::Defer { .. } | TStmt::Fn { .. } => vec![],
    }
}
