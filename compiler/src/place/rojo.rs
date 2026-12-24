//! Rojo's JSON files, as `rivet convert` reads a Rojo game: a `.model.json`,
//! an instance and its children written as JSON, and a `.meta.json`, the
//! class and properties of the instance a folder or script makes. Rojo
//! 7.7.1's rules (`src/snapshot_middleware/json_model.rs` and `meta_file.rs`
//! at `1b7c43d`, read 2026-12-15): `className`, `name`, `properties`,
//! `attributes` and `children` in a model; `className`, `properties`,
//! `attributes` and `ignoreUnknownInstances` in a meta file.
//!
//! A property's value is written either plainly, its type known from the
//! property (`"Volume": 1`, `"CameraMode": "LockFirstPerson"`), or with its
//! type named (`{"Enum": 2}`, `{"Bool": false}`). Each is turned into the
//! value a place file holds, of the type Roblox saves that property as
//! (`roblox/saved.txt`, from Roblox's API dump).

use super::{Dom, Instance, Value};
use crate::json::Json;
use std::collections::HashMap;
use std::sync::OnceLock;

const SAVED: &str = include_str!("../../roblox/saved.txt");

/// Each property a place file holds, by class and then name: the name and
/// the type it is saved as, as the API dump names it (`float`, `int64`,
/// `ContentId`, `Enum.CameraMode`).
type Saved = HashMap<&'static str, HashMap<&'static str, (&'static str, &'static str)>>;

fn saved() -> &'static Saved {
    static SAVED_TYPES: OnceLock<Saved> = OnceLock::new();
    SAVED_TYPES.get_or_init(|| {
        let mut out: Saved = HashMap::new();
        for l in SAVED.lines().filter(|l| !l.starts_with("--")) {
            let mut p = l.split(' ');
            if let (Some(c), Some(n), Some(t)) = (p.next(), p.next(), p.next()) {
                out.entry(c).or_default().insert(n, (n, t));
            }
        }
        out
    })
}

/// Whether some class saves a property of this name as an asset's link.
pub fn is_link(name: &str) -> bool {
    saved()
        .values()
        .any(|props| props.get(name).is_some_and(|(_, t)| *t == "ContentId"))
}

/// Properties a place file saves that the API dump doesn't list as saved,
/// or lists by another name: the name and type the file holds. From the
/// owner's test place as Studio saved it (version 17, read 2026-12-15),
/// whose Workspace holds `SignalBehavior2` and Players `MaxPlayersInternal`.
const RENAMED: &[(&str, &str, &str, &str)] = &[
    (
        "Workspace",
        "SignalBehavior",
        "SignalBehavior2",
        "Enum.SignalBehavior",
    ),
    (
        "Workspace",
        "CollisionGroupData",
        "CollisionGroupData",
        "BinaryString",
    ),
    (
        "StarterPlayer",
        "LoadCharacterLayeredClothing",
        "LoadCharacterLayeredClothing",
        "Enum.LoadCharacterLayeredClothing",
    ),
    (
        "StarterPlayer",
        "AvatarJointUpgrade_SerializedRollout",
        "AvatarJointUpgrade_SerializedRollout",
        "Enum.RolloutState",
    ),
    ("Players", "MaxPlayers", "MaxPlayersInternal", "int"),
    (
        "Players",
        "PreferredPlayers",
        "PreferredPlayersInternal",
        "int",
    ),
];

/// The name and type a place file saves a class's property as, looked for
/// in the class and then up its superclasses.
pub fn saved_as(class: &str, prop: &str) -> Option<(&'static str, &'static str)> {
    if let Some(&(_, _, name, ty)) = RENAMED.iter().find(|r| r.0 == class && r.1 == prop) {
        return Some((name, ty));
    }
    let api = crate::roblox::base_for(true);
    let mut at = api.class(class);
    let mut name = class;
    loop {
        if let Some(&found) = saved().get(name).and_then(|ps| ps.get(prop)) {
            return Some(found);
        }
        let i = at?;
        at = api.classes[i].superclass;
        name = api.classes[at?].name.as_str();
    }
}

/// One property's JSON value as the value a place file holds.
pub fn value(class: &str, prop: &str, json: &Json) -> Result<(String, Value), String> {
    let (name, ty) = saved_as(class, prop)
        .ok_or_else(|| format!("`{class}.{prop}`, a property no place file holds"))?;
    // `{"Enum": 2}`: its type named, as Rojo writes what it can't tell.
    if let Json::Obj(fields) = json
        && fields.len() == 1
        && ty != "Font"
    {
        let (kind, v) = &fields[0];
        return Ok((name.to_string(), explicit(kind, v)?));
    }
    Ok((name.to_string(), plain(ty, json)?))
}

fn num(j: &Json) -> Result<f64, String> {
    j.num().ok_or_else(|| "a number expected".to_string())
}

fn nums<const N: usize>(j: &Json) -> Result<[f32; N], String> {
    let a = j.arr();
    if a.len() != N {
        return Err(format!("{N} numbers expected"));
    }
    let mut out = [0f32; N];
    for (o, v) in out.iter_mut().zip(a) {
        *o = num(v)? as f32;
    }
    Ok(out)
}

/// A value written plainly, as the type `ty` the file saves it as.
fn plain(ty: &str, j: &Json) -> Result<Value, String> {
    if let Some(e) = ty.strip_prefix("Enum.") {
        return match j {
            Json::Str(item) => enum_item(e, item).map(Value::Enum),
            _ => Ok(Value::Enum(num(j)? as u32)),
        };
    }
    Ok(match ty {
        "bool" => Value::Bool(match j {
            Json::Bool(b) => *b,
            _ => return Err("true or false expected".into()),
        }),
        "float" => Value::Float32(num(j)? as f32),
        "double" => Value::Float64(num(j)?),
        "int" => Value::Int32(num(j)? as i32),
        "int64" => Value::Int64(num(j)? as i64),
        "string" | "ContentId" | "ProtectedString" => {
            Value::String(j.str().ok_or("a string expected")?.as_bytes().to_vec())
        }
        "BinaryString" => Value::String(super::xml::base64(j.str().ok_or("base64 expected")?)?),
        "Color3" => Value::Color3(nums::<3>(j)?),
        "Vector3" => Value::Vector3(nums::<3>(j)?),
        "Vector2" => Value::Vector2(nums::<2>(j)?),
        "NumberRange" => {
            let [a, b] = nums::<2>(j)?;
            Value::NumberRange(a, b)
        }
        "UDim" => {
            let a = j.arr();
            if a.len() != 2 {
                return Err("a scale and an offset expected".into());
            }
            Value::UDim(num(&a[0])? as f32, num(&a[1])? as i32)
        }
        "UDim2" => {
            let a = j.arr();
            if a.len() != 2 || a[0].arr().len() != 2 || a[1].arr().len() != 2 {
                return Err("two UDims expected".into());
            }
            Value::UDim2(
                [num(&a[0].arr()[0])? as f32, num(&a[1].arr()[0])? as f32],
                [num(&a[0].arr()[1])? as i32, num(&a[1].arr()[1])? as i32],
            )
        }
        "Font" => {
            let family = j.get_str("family").ok_or("a font's `family` expected")?;
            let weight = match j.get("weight") {
                Some(Json::Str(w)) => enum_item("FontWeight", w)? as u16,
                Some(w) => num(w)? as u16,
                None => 400,
            };
            let style = match j.get("style") {
                Some(Json::Str(s)) => enum_item("FontStyle", s)? as u8,
                Some(s) => num(s)? as u8,
                None => 0,
            };
            Value::Font {
                family: family.as_bytes().to_vec(),
                weight,
                style,
                cached: Vec::new(),
            }
        }
        other => return Err(format!("a {other}, which Rivet doesn't read from JSON yet")),
    })
}

/// A value with its type named: `{"Enum": 2}`, `{"Float64": 0.5}`.
fn explicit(kind: &str, j: &Json) -> Result<Value, String> {
    Ok(match kind {
        "Enum" => Value::Enum(num(j)? as u32),
        "Bool" => plain("bool", j)?,
        "Float32" => plain("float", j)?,
        "Float64" => plain("double", j)?,
        "Int32" => plain("int", j)?,
        "Int64" => plain("int64", j)?,
        "String" | "Content" | "ContentId" => plain("string", j)?,
        "BinaryString" => plain("BinaryString", j)?,
        "Color3" | "Vector3" | "Vector2" | "UDim" | "UDim2" | "NumberRange" | "Font" => {
            plain(kind, j)?
        }
        other => return Err(format!("a {other}, which Rivet doesn't read from JSON yet")),
    })
}

/// An enum's item by name: its value.
fn enum_item(e: &str, item: &str) -> Result<u32, String> {
    let api = crate::roblox::base_for(true);
    let found = api
        .enum_index
        .get(e)
        .and_then(|&i| api.enums[i].items.iter().find(|(n, _)| n == item));
    match found {
        Some(&(_, v)) => Ok(v as u32),
        None => Err(format!("`Enum.{e}.{item}`, which Roblox doesn't have")),
    }
}

/// A `.meta.json`: the class it names, if any, and its properties, each as
/// a place file holds it. What Rivet can't read is named in `left`.
pub struct Meta {
    pub class: Option<String>,
    pub props: Vec<(String, Value)>,
}

/// Reads a `.meta.json` for an instance of `class`, unless the file names
/// another.
pub fn meta(text: &str, class: &str, left: &mut Vec<String>) -> Result<Meta, String> {
    let json = Json::parse(text)?;
    let named = json.get_str("className").map(str::to_string);
    let class = named.as_deref().unwrap_or(class);
    Ok(Meta {
        props: props(class, &json, left),
        class: named,
    })
}

/// The `properties` of a model or meta file, as a place file holds them,
/// and its `attributes` named in `left`: Rojo's own (`__Rojo...`) are left
/// out without a word.
fn props(class: &str, json: &Json, left: &mut Vec<String>) -> Vec<(String, Value)> {
    let mut out = Vec::new();
    if let Some(Json::Obj(fields)) = json.get("properties") {
        for (prop, v) in fields {
            if prop == "Attributes" {
                attributes(v, left);
                continue;
            }
            match value(class, prop, v) {
                Ok(pv) => out.push(pv),
                Err(e) => left.push(format!("`{class}.{prop}`: {e}")),
            }
        }
    }
    if let Some(v) = json.get("attributes") {
        attributes(v, left);
    }
    out
}

fn attributes(v: &Json, left: &mut Vec<String>) {
    if let Json::Obj(fields) = v {
        for (name, _) in fields {
            if !name.starts_with("__Rojo") {
                left.push(format!(
                    "attribute `{name}`, which Rivet doesn't read from JSON yet"
                ));
            }
        }
    }
}

/// A `.model.json`: one instance, named `name`, and its children.
pub fn model(text: &str, name: &str, left: &mut Vec<String>) -> Result<Dom, String> {
    let json = Json::parse(text)?;
    let mut dom = Dom::default();
    add(&mut dom, &json, name, None, left)?;
    Ok(dom)
}

fn add(
    dom: &mut Dom,
    json: &Json,
    name: &str,
    parent: Option<usize>,
    left: &mut Vec<String>,
) -> Result<(), String> {
    let class = json
        .get_str("className")
        .ok_or("a model's `className` expected")?;
    let name = json.get_str("name").unwrap_or(name);
    let mut instance = Instance::new(class, name);
    for (p, v) in props(class, json, left) {
        instance.set(&p, v);
    }
    let at = dom.add(instance, parent);
    for c in json.get("children").map(Json::arr).unwrap_or_default() {
        let child = c.get_str("name").unwrap_or(class).to_string();
        add(dom, c, &child, Some(at), left)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_traitors_json_as_a_place_file_holds_it() {
        let mut left = Vec::new();
        let dom = model(
            r#"{"className": "ChatWindowConfiguration", "properties": {
                "FontFace": {"family": "rbxasset://fonts/families/BuilderSans.json", "weight": "Regular", "style": "Normal"},
                "TextSize": 18, "Enabled": false}}"#,
            "ChatWindowConfiguration",
            &mut left,
        )
        .unwrap();
        assert!(left.is_empty(), "{left:?}");
        let i = &dom.instances[0];
        assert_eq!(i.get("TextSize"), Some(&Value::Int64(18)));
        assert_eq!(i.get("Enabled"), Some(&Value::Bool(false)));
        assert!(matches!(
            i.get("FontFace"),
            Some(Value::Font {
                weight: 400,
                style: 0,
                ..
            })
        ));

        let m = meta(
            r#"{"className": "Workspace", "properties": {"Gravity": 50, "SignalBehavior": "Deferred",
                "NextGenerationReplication": {"Enum": 2}, "Attributes": {"__Rojo_ProjectName": {"String": "Traitor!"}}}}"#,
            "Folder",
            &mut left,
        )
        .unwrap();
        assert!(left.is_empty(), "{left:?}");
        assert_eq!(m.class.as_deref(), Some("Workspace"));
        assert_eq!(
            m.props,
            vec![
                ("Gravity".to_string(), Value::Float32(50.0)),
                ("SignalBehavior2".to_string(), Value::Enum(2)),
                ("NextGenerationReplication".to_string(), Value::Enum(2)),
            ]
        );
        let s = model(
            r#"{"className": "Sound", "properties": {"SoundId": "rbxassetid://1", "Volume": 0.5}}"#,
            "Hit",
            &mut left,
        )
        .unwrap();
        assert_eq!(
            s.instances[0].get("SoundId"),
            Some(&Value::String(b"rbxassetid://1".to_vec()))
        );
        assert_eq!(s.instances[0].get("Volume"), Some(&Value::Float32(0.5)));
    }
}
