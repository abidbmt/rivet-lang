//! `rivet data`: a player's saved struct, read and changed from the command
//! line, as the game keeps it.
//!
//! The data store is read and written by a Luau execution task on a server of
//! the game, not by Open Cloud's data store API: the task honors the lock a
//! server holds on a player who is in the game (`runtime.rs` SAVED), in the
//! same `UpdateAsync` that writes, so a change never lands under a server that
//! would save over it. It needs only the key's Luau execution scope, which
//! `rivet test --roblox` needs too. What comes back is JSON as the game's
//! codec keeps it, shown here as Rivet writes the value; a change is a Rivet
//! value, checked against the field's type before anything is sent.
//!
//! API reference, read 2026-12-15:
//! <https://create.roblox.com/docs/cloud/reference/features/luau-execution>
//! <https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync>

use std::path::Path;

use crate::json::Json;
use crate::syntax::tree::{AssignOp, ExprKind, StmtKind, Tree};
use crate::typed::Program;
use crate::types::{Ty, TypeId};

/// A server's lock on a save it last touched this long ago, in seconds, is
/// still held: the same as a join's (`runtime.rs` SAVED, `STALE`).
const STALE: u32 = 180;

/// `rivet data <project> <place id> <struct> <user id> [<field> = <value>]`,
/// with `studio` the saves Studio's playtests keep, under the scope
/// "studio" (`runtime.rs` SAVED).
pub fn data(
    dir: &Path,
    place: u64,
    name: &str,
    user: u64,
    change: Option<&str>,
    studio: bool,
) -> Result<String, String> {
    let file = crate::project::load(dir)?;
    let program = crate::typed_program(&file).map_err(|d| {
        format!(
            "the game doesn't build:\n{}",
            crate::diag::render_all(&d, &file)
        )
    })?;
    let saved = saved_struct(&program, name)?;
    let set = match change {
        Some(text) => Some(parse_change(&program, saved, text)?),
        None => None,
    };
    let universe = crate::cloud::universe_of(place)?;
    let script = task_script(
        program.structs[saved].kept_name(),
        user,
        set.as_ref(),
        studio,
    );
    let said = crate::cloud::luau_task(universe, place, &script)?;
    let answer = said
        .rsplit_once("--rivet-data--")
        .map(|(_, a)| a.trim())
        .ok_or_else(|| format!("the task gave no answer; it printed:\n{said}"))?;
    let answer = Json::parse(answer).map_err(|e| format!("the task's answer: {e}"))?;
    let shown = show(&program, saved, user, set.is_some(), studio, &answer);
    // A change left alone fails, so a script that runs it hears.
    if set.is_some() && matches!(answer.get("held"), Some(Json::Bool(true))) {
        return Err(shown.trim_end().to_string());
    }
    Ok(shown)
}

/// The saved struct of that name, or of that old name (`@was`), or an error
/// naming the game's.
fn saved_struct(p: &Program, name: &str) -> Result<usize, String> {
    if let Some(i) = p
        .structs
        .iter()
        .position(|s| s.saved && (s.name == name || s.kept_name() == name))
    {
        return Ok(i);
    }
    let names: Vec<String> = p
        .structs
        .iter()
        .filter(|s| s.saved)
        .map(|s| format!("`{}`", s.name))
        .collect();
    Err(if names.is_empty() {
        "the game has no `saved struct`".into()
    } else {
        format!(
            "the game has no saved struct `{name}`: it saves {}",
            names.join(", ")
        )
    })
}

/// What a change writes: each field's new JSON, and the keys it takes out
/// (a field set to `nil`, and its `@was` name, which a load would read).
#[derive(Debug)]
pub struct Change {
    pub set: Vec<(String, Json)>,
    pub clear: Vec<String>,
}

/// `coins = 50`, checked against the struct.
pub fn parse_change(p: &Program, saved: usize, text: &str) -> Result<Change, String> {
    let def = &p.structs[saved];
    let tree = crate::syntax::parse(text).map_err(|d| format!("`{text}`: {}", d.message))?;
    let wrong = || {
        format!(
            "a change is one field and its new value: `{} = ...`",
            def.fields.first().map(|f| f.0.as_str()).unwrap_or("coins")
        )
    };
    let [stmt] = tree.top.as_slice() else {
        return Err(wrong());
    };
    let StmtKind::Assign(AssignOp::Set, target, value) = &tree.stmts[*stmt as usize].kind else {
        return Err(wrong());
    };
    let ExprKind::Name(field) = &tree.exprs[*target as usize].kind else {
        return Err(wrong());
    };
    let Some(i) = def.fields.iter().position(|f| f.0 == *field) else {
        return Err(format!(
            "`{}` has no field `{field}`: it has {}",
            def.name,
            def.fields
                .iter()
                .map(|f| format!("`{}`", f.0))
                .collect::<Vec<_>>()
                .join(", ")
        ));
    };
    let ty = def.fields[i].1;
    let json = value_json(p, &tree, *value, ty)
        .map_err(|e| format!("`{field}: {}`, but {e}", p.types.name(ty)))?;
    let mut change = Change {
        set: Vec::new(),
        clear: Vec::new(),
    };
    match json {
        Json::Null => change.clear.push(field.clone()),
        j => change.set.push((field.clone(), j)),
    }
    if let Some(old) = def.was.get(i).cloned().flatten() {
        change.clear.push(old);
    }
    Ok(change)
}

/// A value of a case as it is written, with its name when it has one.
fn value_of(name: &str, value: &str) -> String {
    if name.is_empty() {
        value.to_string()
    } else {
        format!("{name}: {value}")
    }
}

/// How a case is written: `.Fit`, or `.Dying(left: number)` for one that
/// holds values.
fn written(p: &Program, case: &crate::typed::CaseDef) -> String {
    if case.fields.is_empty() {
        return format!(".{}", case.name);
    }
    let held: Vec<String> = case
        .fields
        .iter()
        .map(|(name, ty)| value_of(name, &p.types.name(*ty)))
        .collect();
    format!(".{}({})", case.name, held.join(", "))
}

/// A Rivet value written out, as the game's codec keeps a value of type
/// `ty` (`runtime.rs` CODEC): JSON, with a case by its name and a Vector3 as
/// three numbers.
fn value_json(p: &Program, tree: &Tree, e: u32, ty: TypeId) -> Result<Json, String> {
    let kind = &tree.exprs[e as usize].kind;
    let api = crate::roblox::api();
    let num = |e: u32| -> Option<f64> {
        match &tree.exprs[e as usize].kind {
            ExprKind::Number(v, _) => Some(*v),
            ExprKind::Prefix(crate::syntax::tree::PrefixOp::Neg, x) => {
                match tree.exprs[*x as usize].kind {
                    ExprKind::Number(v, _) => Some(-v),
                    _ => None,
                }
            }
            _ => None,
        }
    };
    let number = |v: f64| Json::Num(crate::luau::number(v));
    match p.types.get(ty) {
        Ty::Optional(inner) => match kind {
            ExprKind::Nil => Ok(Json::Null),
            _ => value_json(p, tree, e, *inner),
        },
        Ty::Int => match num(e) {
            Some(v) if v.fract() == 0.0 && v.abs() <= 9_007_199_254_740_991.0 => Ok(number(v)),
            _ => Err("this is not a whole number".into()),
        },
        Ty::Number => num(e)
            .map(number)
            .ok_or_else(|| "this is not a number".into()),
        Ty::String | Ty::Rich => match kind {
            ExprKind::String(s) => Ok(Json::Str(s.clone())),
            _ => Err("this is not a string in quotes".into()),
        },
        Ty::Bool => match kind {
            ExprKind::Bool(b) => Ok(Json::Bool(*b)),
            _ => Err("this is not `true` or `false`".into()),
        },
        Ty::OwnEnum(en, _) => {
            let cases = &p.enums[*en as usize].cases;
            let (name, args): (_, &[_]) = match kind {
                ExprKind::Case(c) => (Some(c), &[]),
                ExprKind::Call(callee, args) => match &tree.exprs[*callee as usize].kind {
                    ExprKind::Case(c) => (Some(c), args),
                    _ => (None, &[]),
                },
                _ => (None, &[]),
            };
            match name.and_then(|n| cases.iter().find(|k| k.name == n.text)) {
                Some(case) if case.fields.is_empty() && args.is_empty() => {
                    Ok(Json::Str(case.name.clone()))
                }
                Some(case) if !case.fields.is_empty() => {
                    let mut held = Vec::new();
                    let known = |a: &crate::syntax::tree::Arg| {
                        let named = a.name.as_ref();
                        named.is_none_or(|n| case.fields.iter().any(|(f, _)| *f == n.text))
                    };
                    if args.len() != case.fields.len() || !args.iter().all(known) {
                        return Err(format!("this is not `{}`", written(p, case)));
                    }
                    let names = case.kept_names();
                    for (i, ((name, ty), kept)) in case.fields.iter().zip(names).enumerate() {
                        let given = args
                            .iter()
                            .find(|a| a.name.as_ref().is_some_and(|n| n.text == *name))
                            .or(args.get(i).filter(|a| a.name.is_none()))
                            .ok_or_else(|| format!("this is not `{}`", written(p, case)))?;
                        match value_json(p, tree, given.value, *ty)? {
                            Json::Null => {}
                            j => held.push((kept, j)),
                        }
                    }
                    Ok(Json::Obj(vec![(case.name.clone(), Json::Obj(held))]))
                }
                _ => Err(format!(
                    "this is not one of its cases: {}",
                    cases
                        .iter()
                        .map(|c| format!("`{}`", written(p, c)))
                        .collect::<Vec<_>>()
                        .join(", ")
                )),
            }
        }
        Ty::List(item) => match kind {
            ExprKind::List(items) => items
                .iter()
                .map(|&x| value_json(p, tree, x, *item))
                .collect::<Result<Vec<_>, _>>()
                .map(Json::Arr),
            _ => Err("this is not a list, `[...]`".into()),
        },
        Ty::Map(k, v) => {
            let pairs: &[(u32, u32)] = match kind {
                ExprKind::Map(pairs) => pairs,
                ExprKind::List(items) if items.is_empty() => &[],
                _ => return Err("this is not a map, `[key: value]`".into()),
            };
            let mut out = Vec::new();
            for &(key, value) in pairs {
                let key = match value_json(p, tree, key, *k)? {
                    Json::Str(s) => s,
                    Json::Num(n) => n,
                    _ => return Err("a key is a number, a string or a case".into()),
                };
                out.push((key, value_json(p, tree, value, *v)?));
            }
            Ok(Json::Obj(out))
        }
        // Kept as a map of each value to true.
        Ty::Set(item) => {
            let items: &[u32] = match kind {
                ExprKind::Call(callee, args)
                    if matches!(&tree.exprs[*callee as usize].kind, ExprKind::Name(n) if n == "Set")
                        && args.len() == 1
                        && args[0].name.is_none() =>
                {
                    match &tree.exprs[args[0].value as usize].kind {
                        ExprKind::List(items) => items,
                        _ => return Err("this is not a set, `Set([...])`".into()),
                    }
                }
                _ => return Err("this is not a set, `Set([...])`".into()),
            };
            let mut out: Vec<(String, Json)> = Vec::new();
            for &x in items {
                let key = match value_json(p, tree, x, *item)? {
                    Json::Str(s) => s,
                    Json::Num(n) => n,
                    _ => return Err("a set holds numbers, strings or cases".into()),
                };
                if !out.iter().any(|(k, _)| *k == key) {
                    out.push((key, Json::Bool(true)));
                }
            }
            Ok(Json::Obj(out))
        }
        Ty::Struct(s, _) => {
            let def = &p.structs[*s as usize];
            let ExprKind::Call(callee, args) = kind else {
                return Err(format!("this is not `{}(...)`", def.name));
            };
            if !matches!(&tree.exprs[*callee as usize].kind, ExprKind::Name(n) if *n == def.name) {
                return Err(format!("this is not `{}(...)`", def.name));
            }
            let mut out = Vec::new();
            for (name, fty, default) in &def.fields {
                match args
                    .iter()
                    .find(|a| a.name.as_ref().is_some_and(|n| n.text == *name))
                {
                    Some(a) => match value_json(p, tree, a.value, *fty)? {
                        Json::Null => {}
                        j => out.push((name.to_string(), j)),
                    },
                    None if default.is_some() || p.types.is_optional(*fty) => {}
                    None => {
                        return Err(format!("`{}(...)` needs `{name}:`", def.name));
                    }
                }
            }
            if let Some(a) = args.iter().find(|a| {
                a.name
                    .as_ref()
                    .is_none_or(|n| !def.fields.iter().any(|f| f.0 == n.text))
            }) {
                return Err(match &a.name {
                    Some(n) => format!("`{}` has no field `{}`", def.name, n.text),
                    None => format!("each of `{}`'s values is named: `field: value`", def.name),
                });
            }
            Ok(Json::Obj(out))
        }
        Ty::Data(d, _) => {
            let name = api.datatypes[*d as usize].name.as_str();
            let want = match name {
                "Vector3" | "Color3" => 3,
                "CFrame" => 3,
                _ => return Err(format!("`rivet data` can't write a `{name}` yet")),
            };
            let ExprKind::Call(callee, args) = kind else {
                return Err(format!("this is not `{name}(...)`"));
            };
            if !matches!(&tree.exprs[*callee as usize].kind, ExprKind::Name(n) if n == name) {
                return Err(format!("this is not `{name}(...)`"));
            }
            let values: Option<Vec<f64>> = args.iter().map(|a| num(a.value)).collect();
            match values {
                Some(v) if v.len() == want || (name == "CFrame" && v.len() == 12) => {
                    let mut v = v;
                    if name == "CFrame" && v.len() == 3 {
                        v.extend([1., 0., 0., 0., 1., 0., 0., 0., 1.]);
                    }
                    Ok(Json::Arr(v.into_iter().map(number).collect()))
                }
                _ => Err(format!("`{name}(...)` takes {want} numbers written out")),
            }
        }
        _ => Err(format!(
            "`rivet data` can't write a `{}` yet",
            p.types.name(ty)
        )),
    }
}

/// The task: reads the player's save, or changes it in one `UpdateAsync`
/// that leaves it alone while a server holds it. Prints its answer last,
/// after `--rivet-data--`.
fn task_script(store: &str, user: u64, change: Option<&Change>, studio: bool) -> String {
    let change = match change {
        None => "nil".to_string(),
        Some(c) => {
            let set = Json::Obj(c.set.clone());
            let clear = Json::Arr(c.clear.iter().map(|k| Json::Str(k.clone())).collect());
            let mut text = String::new();
            crate::luau::write_string(
                &mut text,
                &Json::Obj(vec![("set".into(), set), ("clear".into(), clear)]).write(),
            );
            text
        }
    };
    let mut name = String::new();
    crate::luau::write_string(&mut name, store);
    if studio {
        name.push_str(", \"studio\"");
    }
    format!(
        r#"local HttpService = game:GetService("HttpService")
local store = game:GetService("DataStoreService"):GetDataStore({name})
local key = "player_{user}"
local change = {change}
local function stamp(info)
	if info == nil then
		return nil
	end
	return DateTime.fromUnixTimestampMillis(info.UpdatedTime):ToIsoDate()
end
local function held(info)
	return info ~= nil
		and info:GetMetadata().rivet_lock ~= nil
		and DateTime.now().UnixTimestampMillis - info.UpdatedTime < {STALE} * 1000
end
local answer
if change == nil then
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local value, info = store:GetAsync(key, options)
	answer = {{ value = value, saved = stamp(info), held = held(info) }}
else
	change = HttpService:JSONDecode(change)
	local open = false
	local written, info = store:UpdateAsync(key, function(data, info)
		if held(info) then
			open = true
			return nil
		end
		local out = if type(data) == "table" then data else {{}}
		for k, v in change.set do
			out[k] = v
		end
		for _, k in change.clear do
			out[k] = nil
		end
		return out, if info then info:GetUserIds() else {{ {user} }}, if info then info:GetMetadata() else nil
	end)
	if open then
		local options = Instance.new("DataStoreGetOptions")
		options.UseCache = false
		written, info = store:GetAsync(key, options)
	end
	answer = {{ value = written, saved = stamp(info), held = open }}
end
print("--rivet-data--" .. HttpService:JSONEncode(answer))
"#
    )
}

/// What the task said, as Rivet writes the save: the struct with one field a
/// line, and a line on whether a server holds it.
pub fn show(
    p: &Program,
    saved: usize,
    user: u64,
    changing: bool,
    studio: bool,
    answer: &Json,
) -> String {
    let def = &p.structs[saved];
    let kept = if studio { " in Studio" } else { "" };
    let value = answer.get("value").unwrap_or(&Json::Null);
    let held = matches!(answer.get("held"), Some(Json::Bool(true)));
    let when = answer
        .get_str("saved")
        .map(|s| {
            format!(
                ", saved {} UTC",
                s.replace('T', " ")
                    .trim_end_matches('Z')
                    .split('.')
                    .next()
                    .unwrap_or(s)
            )
        })
        .unwrap_or_default();
    let mut out = String::new();
    if changing && held {
        out.push_str(&format!(
            "not changed: player {user} is in a server of the game, which would save over it. \
             Change it once they have left, or {} minutes after their server last saved.\n",
            STALE / 60
        ));
    }
    if value.is_null() {
        out.push_str(&format!(
            "player {user} has no saved {}{kept}: the game gives them a fresh one when they join\n",
            def.name
        ));
        return out;
    }
    out.push_str(&format!("-- player {user}'s {}{kept}{when}\n", def.name));
    out.push_str(&format!("{}(\n", def.name));
    for (i, (name, ty, _)) in def.fields.iter().enumerate() {
        let mut raw = value.get(name);
        if raw.is_none()
            && let Some(old) = def.was.get(i).cloned().flatten()
        {
            raw = value.get(&old);
        }
        let shown = match raw {
            None if !p.types.is_optional(*ty) => "-- not saved: the game gives its default".into(),
            None => "nil".into(),
            Some(raw) => match rivet_value(p, raw, *ty) {
                Some(v) => v,
                None => format!(
                    "{}  -- not a `{}`: the game has its default, and this stays until it sets another",
                    raw.write(),
                    p.types.name(*ty)
                ),
            },
        };
        out.push_str(&format!("    {name}: {shown}\n"));
    }
    out.push_str(")\n");
    if held && !changing {
        out.push_str(&format!(
            "player {user} is in a server of the game now, so this may be behind what they have\n"
        ));
    }
    out
}

/// A value the codec keeps, as Rivet writes it; `None` when it doesn't fit
/// the type, as the game's `rivet_decode` would find.
fn rivet_value(p: &Program, raw: &Json, ty: TypeId) -> Option<String> {
    let api = crate::roblox::api();
    let numbers = |n: usize| -> Option<Vec<String>> {
        let items = raw.arr();
        (items.len() == n && items.iter().all(|i| i.num().is_some())).then(|| {
            items
                .iter()
                .map(|i| crate::luau::number(i.num().unwrap()))
                .collect()
        })
    };
    match p.types.get(ty) {
        Ty::Optional(inner) => match raw {
            Json::Null => Some("nil".into()),
            _ => rivet_value(p, raw, *inner),
        },
        Ty::Int => raw
            .num()
            .filter(|v| v.fract() == 0.0)
            .map(crate::luau::number),
        Ty::Number => raw.num().map(crate::luau::number),
        Ty::String | Ty::Rich => raw.str().map(|s| {
            let mut out = String::new();
            crate::luau::write_string(&mut out, s);
            out
        }),
        Ty::Bool => match raw {
            Json::Bool(b) => Some(b.to_string()),
            _ => None,
        },
        // A case by its name, or its values by name under it.
        Ty::OwnEnum(en, _) => {
            let (name, values) = match raw {
                Json::Obj(pairs) => (pairs.first()?.0.as_str(), Some(&pairs.first()?.1)),
                _ => (raw.str()?, None),
            };
            let cases = &p.enums[*en as usize].cases;
            let case = cases.iter().find(|c| c.name == name)?;
            let mut held = Vec::new();
            for ((field, ty), kept) in case.fields.iter().zip(case.kept_names()) {
                let v = values.and_then(|v| v.get(&kept)).unwrap_or(&Json::Null);
                held.push(value_of(field, &rivet_value(p, v, *ty)?));
            }
            Some(if held.is_empty() {
                format!(".{name}")
            } else {
                format!(".{name}({})", held.join(", "))
            })
        }
        Ty::List(item) => {
            let Json::Arr(items) = raw else {
                return None;
            };
            let items: Option<Vec<String>> =
                items.iter().map(|i| rivet_value(p, i, *item)).collect();
            Some(format!("[{}]", items?.join(", ")))
        }
        Ty::Map(k, v) => {
            let Json::Obj(pairs) = raw else {
                // An empty table comes back from JSON as `[]`.
                return raw.arr().is_empty().then(|| "[:]".into());
            };
            if pairs.is_empty() {
                return Some("[:]".into());
            }
            let mut out = Vec::new();
            for (key, value) in pairs {
                let key = match p.types.get(*k) {
                    Ty::OwnEnum(..) => rivet_value(p, &Json::Str(key.clone()), *k)?,
                    Ty::String => rivet_value(p, &Json::Str(key.clone()), *k)?,
                    _ => rivet_value(p, &Json::Num(key.clone()), *k)?,
                };
                out.push(format!("{key}: {}", rivet_value(p, value, *v)?));
            }
            Some(format!("[{}]", out.join(", ")))
        }
        // A map to true; a map to bools an older save kept holds the keys
        // set to true, and a list its items.
        Ty::Set(item) => {
            let key = |k: &str| match p.types.get(*item) {
                Ty::Int => rivet_value(p, &Json::Num(k.to_string()), *item),
                _ => rivet_value(p, &Json::Str(k.to_string()), *item),
            };
            let mut out = Vec::new();
            match raw {
                Json::Obj(pairs) => {
                    for (k, v) in pairs {
                        match v {
                            Json::Bool(true) => out.push(key(k)?),
                            Json::Bool(false) => {}
                            v => out.push(rivet_value(p, v, *item)?),
                        }
                    }
                }
                Json::Arr(items) => {
                    for v in items {
                        out.push(rivet_value(p, v, *item)?);
                    }
                }
                _ => return None,
            }
            Some(format!("Set([{}])", out.join(", ")))
        }
        Ty::Struct(s, _) => {
            let def = &p.structs[*s as usize];
            let mut out = Vec::new();
            for (i, (name, fty, _)) in def.fields.iter().enumerate() {
                let mut v = raw.get(name);
                if v.is_none()
                    && let Some(old) = def.was.get(i).cloned().flatten()
                {
                    v = raw.get(&old);
                }
                if let Some(v) = v {
                    out.push(format!("{name}: {}", rivet_value(p, v, *fty)?));
                }
            }
            Some(format!("{}({})", def.name, out.join(", ")))
        }
        Ty::Data(d, _) => match api.datatypes[*d as usize].name.as_str() {
            "Vector3" => Some(format!("Vector3({})", numbers(3)?.join(", "))),
            // Roblox keeps a Color3 in 32-bit floats: shown as one reads.
            "Color3" => {
                numbers(3)?;
                let v: Vec<String> = raw
                    .arr()
                    .iter()
                    .map(|n| format!("{}", n.num().unwrap() as f32))
                    .collect();
                Some(format!("Color3({})", v.join(", ")))
            }
            "CFrame" => {
                let v = numbers(12)?;
                let still = v[3..] == ["1", "0", "0", "0", "1", "0", "0", "0", "1"];
                Some(format!(
                    "CFrame({})",
                    if still {
                        v[..3].join(", ")
                    } else {
                        v.join(", ")
                    }
                ))
            }
            _ => None,
        },
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn program(text: &str) -> Program {
        let file = crate::source::SourceFile::new("data.rivet", text);
        crate::deep(|| crate::typed_program(&file).unwrap())
    }

    const GARDEN: &str = r#"enum Seed {
    Carrot
    Pumpkin
}

struct Plant {
    seed: Seed
    spot: Vector3
    planted: number = 0
}

saved struct Garden {
    @was(gold)
    coins: int = 10

    seeds: [Seed: int] = [.Carrot: 5]
    plants: [Plant] = []
    best: number? = nil
}
"#;

    #[test]
    fn shows_a_save_as_rivet() {
        let p = program(GARDEN);
        let saved = saved_struct(&p, "Garden").unwrap();
        let answer = Json::parse(
            r#"{"value":{"gold":14,"seeds":{"Carrot":4,"Pumpkin":1},"plants":[{"seed":"Carrot","spot":[4,0.5,4],"planted":12.5}]},"saved":"2026-12-15T14:02:11.123Z","held":false}"#,
        )
        .unwrap();
        assert_eq!(
            show(&p, saved, 9101, false, false, &answer),
            "-- player 9101's Garden, saved 2026-12-15 14:02:11 UTC
Garden(
    coins: 14
    seeds: [.Carrot: 4, .Pumpkin: 1]
    plants: [Plant(seed: .Carrot, spot: Vector3(4, 0.5, 4), planted: 12.5)]
    best: nil
)
"
        );
        assert!(
            saved_struct(&p, "Plant")
                .unwrap_err()
                .contains("it saves `Garden`")
        );
    }

    #[test]
    fn a_change_is_checked_against_the_field() {
        let p = program(GARDEN);
        let saved = saved_struct(&p, "Garden").unwrap();
        let c = parse_change(&p, saved, "coins = 50").unwrap();
        assert_eq!(c.set, [("coins".to_string(), Json::Num("50".into()))]);
        assert_eq!(c.clear, ["gold"]);
        let c = parse_change(
            &p,
            saved,
            "plants = [Plant(seed: .Pumpkin, spot: Vector3(1, -2, 3))]",
        )
        .unwrap();
        assert_eq!(
            c.set[0].1.write(),
            r#"[{"seed":"Pumpkin","spot":[1,-2,3]}]"#
        );
        let c = parse_change(&p, saved, "best = nil").unwrap();
        assert_eq!(c.clear, ["best"]);
        let e = parse_change(&p, saved, "coins = 2.5").unwrap_err();
        assert_eq!(e, "`coins: int`, but this is not a whole number");
        let e = parse_change(&p, saved, "seeds = [.Melon: 1]").unwrap_err();
        assert!(e.contains("`.Carrot`, `.Pumpkin`"), "{e}");
        let e = parse_change(&p, saved, "silver = 1").unwrap_err();
        assert!(e.contains("has no field `silver`"), "{e}");
    }

    const SOLDIER: &str = r#"enum Hold {
    Fit
    Down(left: number, by: string?)
    Told(string, int)
}

saved struct Soldier {
    hold: Hold = .Fit
    before: [Hold] = []
}
"#;

    #[test]
    fn a_case_that_holds_values_is_kept_with_them_by_name() {
        let p = program(SOLDIER);
        let saved = saved_struct(&p, "Soldier").unwrap();
        let answer = Json::parse(
            r#"{"value":{"hold":{"Down":{"left":4}},"before":["Fit",{"Told":{"1":"ran","2":3}}]},"held":false}"#,
        )
        .unwrap();
        let shown = show(&p, saved, 9101, false, false, &answer);
        assert!(
            shown.contains(
                "    hold: .Down(left: 4, by: nil)\n    before: [.Fit, .Told(\"ran\", 3)]\n"
            ),
            "{shown}"
        );
        for (written, kept) in [
            ("hold = .Fit", r#""Fit""#),
            (
                "hold = .Down(left: 4, by: \"Ivan\")",
                r#"{"Down":{"left":4,"by":"Ivan"}}"#,
            ),
            ("hold = .Down(4, nil)", r#"{"Down":{"left":4}}"#),
            (
                "before = [.Told(\"ran\", 3)]",
                r#"[{"Told":{"1":"ran","2":3}}]"#,
            ),
        ] {
            let c = parse_change(&p, saved, written).unwrap();
            assert_eq!(c.set[0].1.write(), kept);
        }
        for (written, says) in [
            (
                "hold = .Down(4)",
                "this is not `.Down(left: number, by: string?)`",
            ),
            (
                "hold = .Down(since: 4, by: nil)",
                "this is not `.Down(left: number, by: string?)`",
            ),
            (
                "hold = .Lost",
                "not one of its cases: `.Fit`, `.Down(left: number, by: string?)`, `.Told(string, int)`",
            ),
            ("hold = .Down(left: \"4\", by: nil)", "this is not a number"),
        ] {
            let e = parse_change(&p, saved, written).unwrap_err();
            assert!(e.contains(says), "{e}");
        }
    }

    const FIGHTER: &str = r#"enum Ability {
    Dash
    Shield
}

saved struct Fighter {
    powers: Set[Ability] = Set([.Dash])
    rooms: Set[int] = Set([])
}
"#;

    #[test]
    fn a_set_is_kept_as_a_map_to_true() {
        let p = program(FIGHTER);
        let saved = saved_struct(&p, "Fighter").unwrap();
        // A set as the game saves it, and as an older save kept it: a map to
        // bools, or a list.
        for (raw, rooms) in [
            (r#"{"Dash":true,"Shield":true}"#, r#"{"4":true,"12":true}"#),
            (r#"{"Dash":true,"Shield":true}"#, "[4,12]"),
            (r#"{"Dash":true,"Shield":true,"Turret":false}"#, "[4,12]"),
        ] {
            let answer = Json::parse(&format!(
                r#"{{"value":{{"powers":{raw},"rooms":{rooms}}},"held":false}}"#
            ))
            .unwrap();
            let shown = show(&p, saved, 9101, false, false, &answer);
            assert!(
                shown.contains("    powers: Set([.Dash, .Shield])\n    rooms: Set([4, 12])\n"),
                "{shown}"
            );
        }
        let c = parse_change(&p, saved, "powers = Set([.Shield, .Dash, .Shield])").unwrap();
        assert_eq!(c.set[0].1.write(), r#"{"Shield":true,"Dash":true}"#);
        let c = parse_change(&p, saved, "rooms = Set([3])").unwrap();
        assert_eq!(c.set[0].1.write(), r#"{"3":true}"#);
        let e = parse_change(&p, saved, "powers = [.Dash]").unwrap_err();
        assert_eq!(
            e,
            "`powers: Set[Ability]`, but this is not a set, `Set([...])`"
        );
    }
}
