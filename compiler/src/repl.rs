//! `anvil repl`: type Anvil, see what it gives.
//!
//! A session is the entries kept so far, as one program, in the order typed.
//! Each new entry is checked with them all, and the program runs again from
//! the start, at `-O0`, on Anvil's stand-in server, which is where a test
//! that reaches Roblox runs off it: Luau's libraries, `task` on a clock that
//! jumps, and Instances, properties, services and Roblox's data types. Only
//! what the new entry prints is shown, and the stand-in starts its random
//! numbers and clock the same each run, so running again gives what the
//! first run gave. An entry that doesn't check, or stops, is not kept.
//!
//! An entry that is a value on its own, such as `add_up(10)`, is shown with
//! its type: `55: int`. A `let` or `var` shows the name's value. An entry
//! that declares a name an earlier one declared takes that one's place, so a
//! function or a number can be written again and what uses it sees the new
//! one.

use std::path::Path;

use crate::diag::Diagnostic;
use crate::luau::Luau;
use crate::source::SourceFile;
use crate::syntax::tree::{DeclKind, PatKind, StmtKind};
use crate::typed::Program;
use crate::types::{Ty, TypeId};

/// The name a value typed on its own is kept in.
const VALUE: &str = "repl_value";

/// Where the new entry's output starts, and where its value is shown.
const NEW: &str = "--anvil-repl--";
const SHOWN: &str = "--anvil-shown--";
const STOP: &str = "--anvil-stop--";

#[derive(Clone)]
struct Entry {
    /// As it was typed, for `:list` and `:save`.
    typed: String,
    /// As it goes into the program: a value on its own is kept in a name.
    written: String,
    /// The name it declares, when it is one declaration.
    declares: Option<String>,
}

#[derive(Default)]
pub struct Session {
    kept: Vec<Entry>,
    /// How many values typed on their own were kept, for their names.
    values: usize,
}

/// Whether `text` stops before it ends, as a line with a bracket open does:
/// the REPL reads another line onto it.
pub fn incomplete(text: &str) -> bool {
    match crate::syntax::parse(text) {
        Ok(_) => false,
        Err(d) => {
            d.message.contains("is never closed")
                || d.message.contains("the end of the file")
                || (d.message.contains("has no closing") && text.contains("\"\"\""))
        }
    }
}

/// How the entry is kept and shown.
enum Kind {
    /// A value on its own: kept as `let repl_value_N = (...)`, shown.
    Value,
    /// A `let` or `var` of one name: the name's value is shown.
    Named(String),
    /// A function, struct or enum: nothing is shown.
    Declares(String),
    /// Anything else.
    Lines,
}

fn kind(text: &str) -> Kind {
    let Ok(tree) = crate::syntax::parse(text) else {
        return Kind::Lines;
    };
    let [s] = tree.top.as_slice() else {
        return Kind::Lines;
    };
    match &tree.stmts[*s as usize].kind {
        StmtKind::Expr(_) => Kind::Value,
        StmtKind::Decl { decl, .. } => match decl {
            DeclKind::Let { pat, .. } => match &tree.pats[*pat as usize].kind {
                PatKind::Name(n) if n != "_" => Kind::Named(n.clone()),
                _ => Kind::Lines,
            },
            DeclKind::Var { name, .. } => Kind::Named(name.text.clone()),
            DeclKind::Fn(f) => Kind::Declares(f.name.text.clone()),
            DeclKind::Struct { name, .. } | DeclKind::Enum { name, .. } => {
                Kind::Declares(name.text.clone())
            }
            _ => Kind::Lines,
        },
        _ => Kind::Lines,
    }
}

/// One run of the session with a new entry: its program and what it gave.
struct Tried {
    file: SourceFile,
    result: Result<(Program, Luau), Vec<Diagnostic>>,
}

impl Session {
    pub fn new() -> Session {
        Session::default()
    }

    /// The entries kept, one after another, as they were typed, each line
    /// numbered as errors number it.
    pub fn list(&self) -> String {
        let mut out = String::new();
        let mut n = 1;
        for e in &self.kept {
            for line in e.typed.lines() {
                out.push_str(&format!("{n:>4} | {line}\n"));
                n += 1;
            }
        }
        out
    }

    /// The entries kept, as an Anvil file.
    pub fn text(&self) -> String {
        let mut out = String::new();
        for e in &self.kept {
            out.push_str(&e.typed);
            out.push('\n');
        }
        out
    }

    /// Forgets the last entry kept; false when there is none.
    pub fn drop_last(&mut self) -> bool {
        self.kept.pop().is_some()
    }

    pub fn clear(&mut self) {
        self.kept.clear();
    }

    /// Checks and runs `typed` after what is kept, and says what it gave:
    /// what it printed, then its value; or its errors; or where it stopped.
    pub fn enter(&mut self, typed: &str, luau: &Path) -> String {
        let typed = typed.trim_end().to_string();
        if typed.trim().is_empty() {
            return String::new();
        }
        let kind = kind(&typed);
        let value_name = format!("{VALUE}_{}", self.values + 1);
        let declares = match &kind {
            Kind::Named(n) | Kind::Declares(n) => Some(n.clone()),
            _ => None,
        };
        // A name declared again takes the old one's place.
        let replaces = declares.as_ref().and_then(|n| {
            self.kept
                .iter()
                .position(|e| e.declares.as_ref() == Some(n))
        });
        let mut ways: Vec<(Entry, Option<String>)> = Vec::new();
        if let Kind::Value = kind {
            ways.push((
                Entry {
                    typed: typed.clone(),
                    written: format!("let {value_name} = {typed}"),
                    declares: None,
                },
                Some(value_name.clone()),
            ));
        }
        let shows = match &kind {
            Kind::Named(n) => Some(n.clone()),
            _ => None,
        };
        ways.push((
            Entry {
                typed: typed.clone(),
                written: typed.clone(),
                declares,
            },
            shows,
        ));
        let mut first_errors = None;
        for (entry, shows) in ways {
            let mut entries = self.kept.clone();
            let at = match replaces {
                Some(i) => {
                    entries[i] = entry.clone();
                    i
                }
                None => {
                    entries.push(entry.clone());
                    entries.len() - 1
                }
            };
            let tried = self.attempt(&entries, at);
            match tried.result {
                Err(d) => {
                    if first_errors.is_none() || entry.written == entry.typed {
                        first_errors = Some(crate::diag::render_all(&d, &tried.file));
                    }
                }
                Ok((program, module)) => {
                    let mut program = program;
                    let out = run(&mut program, &module, shows.as_deref(), luau);
                    return match out {
                        Ok((printed, shown)) => {
                            if entry.written != entry.typed {
                                self.values += 1;
                            }
                            self.kept = entries;
                            let mut reply = printed;
                            if let Some((value, ty)) = shown {
                                reply.push_str(&match &kind {
                                    Kind::Named(n) => format!("{n}: {ty} = {value}\n"),
                                    _ => format!("{value}: {ty}\n"),
                                });
                            }
                            reply
                        }
                        Err(stop) => stop,
                    };
                }
            }
        }
        first_errors.unwrap_or_default()
    }

    /// The program of `entries`, with a line before the `at`th's output.
    fn attempt(&self, entries: &[Entry], at: usize) -> Tried {
        let mut text = String::new();
        let mut start = 0;
        for (i, e) in entries.iter().enumerate() {
            if i == at {
                start = text.len();
            }
            text.push_str(&e.written);
            text.push('\n');
        }
        let file = SourceFile::alone("repl", text);
        // The prelude, when the entries name it, comes before them.
        let before = file.parts.last().map_or(0, |p| p.start);
        let first_line = file.text_line(start as u32 + before);
        let result = crate::compile_repl(&file).map(|(p, mut m)| {
            mark(&mut m, first_line);
            (p, m)
        });
        Tried { file, result }
    }
}

/// Prints `NEW` where the program's top level reaches the new entry's first
/// line, on the same Luau line so that the line map still holds; at its end
/// when the entry runs nothing at the top level.
fn mark(module: &mut Luau, first: u32) {
    let lines: Vec<&str> = module.text.split('\n').collect();
    let starts = |l: &str| {
        !l.is_empty()
            && !l.starts_with([' ', '\t', '-', ')', '}'])
            && !["end", "else", "elseif", "until", "return nil"]
                .iter()
                .any(|w| l == *w || l.starts_with(&format!("{w} ")))
    };
    let at = lines.iter().enumerate().position(|(i, l)| {
        starts(l)
            && module
                .map
                .lines
                .get(i)
                .is_some_and(|&r| r != 0 && r >= first)
    });
    let print = format!("print(\"{NEW}\") ");
    let mut out: Vec<String> = lines.iter().map(|l| l.to_string()).collect();
    match at {
        Some(i) => out[i] = format!("{print}{}", out[i]),
        None => {
            let last = out
                .iter()
                .rposition(|l| l == "return nil")
                .unwrap_or(out.len() - 1);
            out[last] = format!("{print}{}", out[last]);
        }
    }
    // A stop anywhere is said, after a line of its own.
    out[0] = format!(
        "game:GetService(\"ScriptContext\").Error:Connect(function(m) print(\"{STOP}\") print(m) end) {}",
        out[0]
    );
    module.text = out.join("\n");
}

/// Runs the program on the stand-in: what the new entry printed, and the
/// value of `shows` as Anvil writes it, after its type; or where it stopped.
fn run(
    program: &mut Program,
    module: &Luau,
    shows: Option<&str>,
    luau: &Path,
) -> Result<(String, Option<(String, String)>), String> {
    let mut text = module.text.clone();
    if let Some(name) = shows
        && let Some(l) = program.locals.iter().rposition(|l| l.name == name)
    {
        let ty = program.locals[l].ty;
        let luau_name = if text.contains(&format!("local {name}"))
            || text.contains(&format!("local function {name}"))
        {
            name.to_string()
        } else {
            format!("anvil_top.{name}")
        };
        let defs = Defs {
            structs: &program.structs,
            enums: &program.enums,
        };
        let types = &mut program.types;
        let desc = describe(&defs, types, ty, &mut Vec::new());
        let show = format!(
            "{SHOW}\nprint(\"{SHOWN}\")\nprint(anvil_show({luau_name}, {desc}))\nprint(\"{}\")\n",
            types.name(ty).replace('"', "\\\"")
        );
        if let Some(at) = text.rfind("return nil") {
            text.insert_str(at, &show);
        }
    }
    let out = crate::standin::run_file(&text, luau)?;
    let out = module.map.translate(&out, "./task.luau");
    let after = match out.split_once(&format!("{NEW}\n")) {
        Some((_, after)) => after.to_string(),
        None => out.clone(),
    };
    if let Some((_, gap)) = out.rsplit_once("--anvil-gap--\n") {
        let mut lines = gap.lines();
        let what = lines.next().unwrap_or("");
        let at = lines
            .next()
            .map(|a| format!(", at {a}"))
            .unwrap_or_default();
        return Err(format!(
            "not kept: the stand-in server {what}{at}; this runs only on Roblox\n"
        ));
    }
    if let Some((before, stop)) = after.split_once(&format!("{STOP}\n")) {
        let stop = stop.lines().next().unwrap_or("").trim();
        return Err(format!("{before}stopped: {stop}\nnot kept\n"));
    }
    let (printed, shown) = match after.split_once(&format!("{SHOWN}\n")) {
        Some((p, s)) => {
            let (value, ty) = s.trim_end().rsplit_once('\n').unwrap_or((s.trim_end(), ""));
            (p.to_string(), Some((value.to_string(), ty.to_string())))
        }
        None => (after, None),
    };
    Ok((printed, shown))
}

/// The type `ty` as `anvil_show` reads it: a word for a plain value, or a
/// table naming what holds what.
struct Defs<'a> {
    structs: &'a [crate::typed::StructDef],
    enums: &'a [crate::typed::EnumDef],
}

fn describe(
    p: &Defs,
    types: &mut crate::types::Types,
    ty: TypeId,
    path: &mut Vec<TypeId>,
) -> String {
    let words = |s: &[String]| {
        s.iter()
            .map(|w| format!("\"{w}\""))
            .collect::<Vec<_>>()
            .join(", ")
    };
    match types.get(ty).clone() {
        Ty::Int => "\"int\"".into(),
        Ty::Number => "\"number\"".into(),
        Ty::String | Ty::Rich => "\"string\"".into(),
        Ty::Bool => "\"bool\"".into(),
        Ty::Nil => "\"nil\"".into(),
        Ty::Class(_) | Ty::Tag(_) | Ty::Kids(_) => "\"instance\"".into(),
        Ty::Fn(..) => "\"fn\"".into(),
        Ty::Data(..) => format!("{{\"data\", \"{}\"}}", types.name(ty)),
        Ty::Optional(t) => format!("{{\"opt\", {}}}", describe(p, types, t, path)),
        Ty::List(t) => format!("{{\"list\", {}}}", describe(p, types, t, path)),
        Ty::Set(t) => format!("{{\"set\", {}}}", describe(p, types, t, path)),
        Ty::Map(k, v) => {
            let k = describe(p, types, k, path);
            let v = describe(p, types, v, path);
            format!("{{\"map\", {k}, {v}}}")
        }
        Ty::Tuple(ts) => {
            let parts: Vec<String> = ts.iter().map(|&t| describe(p, types, t, path)).collect();
            format!("{{\"tuple\", {{{}}}}}", parts.join(", "))
        }
        Ty::Result(t, e) => {
            let t = describe(p, types, t, path);
            let e = describe(p, types, e, path);
            format!("{{\"result\", {t}, {e}}}")
        }
        Ty::Struct(s, args) if !path.contains(&ty) => {
            let def = &p.structs[s as usize];
            let found = params(&def.params, &args);
            path.push(ty);
            let fields: Vec<String> = def
                .fields
                .iter()
                .map(|(name, fty, _)| {
                    let fty = types.subst(*fty, &found);
                    format!("{{\"{name}\", {}}}", describe(p, types, fty, path))
                })
                .collect();
            path.pop();
            format!(
                "{{\"struct\", \"{}\", {{{}}}}}",
                types.name(ty),
                fields.join(", ")
            )
        }
        Ty::OwnEnum(e, args) if !path.contains(&ty) => {
            let def = &p.enums[e as usize];
            let name = types.name(ty);
            if !def.has_data() {
                let cases: Vec<String> = def.cases.iter().map(|c| c.name.clone()).collect();
                return format!("{{\"enum\", \"{name}\", {{{}}}}}", words(&cases));
            }
            let found = params(&def.params, &args);
            path.push(ty);
            let cases: Vec<String> = def
                .cases
                .iter()
                .map(|c| {
                    let values: Vec<String> = c
                        .fields
                        .iter()
                        .map(|f| {
                            let t = types.subst(f.1, &found);
                            describe(p, types, t, path)
                        })
                        .collect();
                    format!("[\"{}\"] = {{{}}}", c.name, values.join(", "))
                })
                .collect();
            path.pop();
            format!("{{\"cases\", \"{name}\", {{{}}}}}", cases.join(", "))
        }
        _ => "\"other\"".into(),
    }
}

fn params(params: &[TypeId], args: &[TypeId]) -> std::collections::HashMap<TypeId, TypeId> {
    params.iter().copied().zip(args.iter().copied()).collect()
}

/// Shows a value as Anvil writes it, by what `describe` says it holds.
const SHOW: &str = r#"local function anvil_quote(s: string): string
	return '"' .. s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"'
end
local anvil_show
function anvil_show(v: any, d: any): string
	if type(d) == "string" then
		if v == nil then
			return "nil"
		elseif d == "int" then
			return if math.abs(v) < 2 ^ 53 then string.format("%d", v) else tostring(v)
		elseif d == "string" then
			return anvil_quote(v)
		elseif d == "instance" then
			return `{v.ClassName}(Name: {anvil_quote(v.Name)})`
		elseif d == "fn" then
			return "a function"
		end
		return tostring(v)
	end
	local k = d[1]
	if k == "data" then
		return `{d[2]}({tostring(v)})`
	elseif k == "opt" then
		return if v == nil then "nil" else anvil_show(v, d[2])
	elseif k == "list" or k == "tuple" then
		local parts = {}
		for i, x in v do
			table.insert(parts, anvil_show(x, if k == "list" then d[2] else d[2][i]))
		end
		local inside = table.concat(parts, ", ")
		return if k == "list" then `[{inside}]` else `({inside})`
	elseif k == "set" or k == "map" then
		local parts = {}
		for key, x in v do
			table.insert(parts, if k == "set" then anvil_show(key, d[2]) else `{anvil_show(key, d[2])}: {anvil_show(x, d[3])}`)
		end
		table.sort(parts)
		if k == "set" then
			return `Set([{table.concat(parts, ", ")}])`
		end
		return if #parts == 0 then "[:]" else `[{table.concat(parts, ", ")}]`
	elseif k == "result" then
		if type(v) == "table" and v[1] == anvil_err then
			return `Err({anvil_show(v[2], d[3])})`
		end
		return `Ok({anvil_show(v, d[2])})`
	elseif k == "struct" then
		local parts = {}
		for _, f in d[3] do
			table.insert(parts, `{f[1]}: {anvil_show(v[f[1]], f[2])}`)
		end
		return `{d[2]}({table.concat(parts, ", ")})`
	elseif k == "enum" then
		return `{d[2]}.{d[3][v + 1]}`
	elseif k == "cases" then
		local values = d[3][v[1]]
		if #values == 0 then
			return `{d[2]}.{v[1]}`
		end
		local parts = {}
		for i, t in values do
			table.insert(parts, anvil_show(v[i + 1], t))
		end
		return `{d[2]}.{v[1]}({table.concat(parts, ", ")})`
	end
	return tostring(v)
end"#;
