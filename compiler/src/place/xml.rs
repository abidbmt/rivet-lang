//! Roblox's XML model format, `.rbxmx`, read into a `Dom`: what a package
//! ships as a model in XML rather than binary.
//!
//! ```text
//! <roblox version="4">
//!   <Item class="Part" referent="RBX1">
//!     <Properties>
//!       <string name="Name">Lamp</string>
//!       <Vector3 name="size"><X>2</X><Y>1</Y><Z>2</Z></Vector3>
//!     </Properties>
//!     <Item class="PointLight" referent="RBX2">...</Item>
//!   </Item>
//! </roblox>
//! ```
//!
//! A property is kept under the name the file gives it, which is the name
//! the binary format uses too. A property of a type Rivet doesn't read is
//! left out and named.

use std::collections::HashMap;

use super::{Content, Dom, Instance, Value};

/// One XML element: its name, attributes, text and children.
#[derive(Debug, Default)]
struct El {
    name: String,
    attrs: Vec<(String, String)>,
    text: String,
    kids: Vec<El>,
}

impl El {
    fn attr(&self, n: &str) -> Option<&str> {
        self.attrs
            .iter()
            .find(|(k, _)| k == n)
            .map(|(_, v)| v.as_str())
    }

    fn kid(&self, n: &str) -> Option<&El> {
        self.kids.iter().find(|k| k.name == n)
    }

    fn num(&self, n: &str) -> Result<f32, String> {
        let k = self.kid(n).ok_or_else(|| format!("no `<{n}>`"))?;
        number(&k.text)
    }
}

fn number(s: &str) -> Result<f32, String> {
    match s.trim() {
        "INF" | "inf" => Ok(f32::INFINITY),
        "-INF" | "-inf" => Ok(f32::NEG_INFINITY),
        "NAN" | "nan" => Ok(f32::NAN),
        t => t.parse().map_err(|_| format!("`{t}` is not a number")),
    }
}

/// Reads an `.rbxmx` file. Gives the model and the properties left out.
pub fn read(text: &str) -> Result<(Dom, Vec<String>), String> {
    let root = parse(text)?;
    if root.name != "roblox" {
        return Err("not a Roblox XML model: its top is not `<roblox>`".into());
    }
    let mut dom = Dom::default();
    let mut refs: HashMap<String, usize> = HashMap::new();
    let mut pending: Vec<(usize, usize, String)> = Vec::new();
    let mut shared: HashMap<String, usize> = HashMap::new();
    if let Some(ss) = root.kid("SharedStrings") {
        for s in &ss.kids {
            let md5 = s.attr("md5").unwrap_or("").to_string();
            let bytes = base64(&s.text)?;
            let mut hash = [0u8; 16];
            let h = base64(&md5).unwrap_or_default();
            for (i, b) in h.iter().take(16).enumerate() {
                hash[i] = *b;
            }
            shared.insert(md5, dom.shared.len());
            dom.shared.push((hash, bytes));
        }
    }
    let mut left = Vec::new();
    for item in root.kids.iter().filter(|k| k.name == "Item") {
        add(
            &mut dom,
            item,
            None,
            &mut refs,
            &mut pending,
            &shared,
            &mut left,
        )?;
    }
    for (inst, prop, target) in pending {
        let r = refs.get(&target).copied();
        match &mut dom.instances[inst].props[prop].1 {
            Value::Ref(x) => *x = r,
            Value::Content(Content::Object(x)) => *x = r,
            _ => {}
        }
    }
    left.sort();
    left.dedup();
    Ok((dom, left))
}

fn add(
    dom: &mut Dom,
    item: &El,
    parent: Option<usize>,
    refs: &mut HashMap<String, usize>,
    pending: &mut Vec<(usize, usize, String)>,
    shared: &HashMap<String, usize>,
    left: &mut Vec<String>,
) -> Result<(), String> {
    let class = item.attr("class").ok_or("an `<Item>` with no class")?;
    let mut inst = Instance::new(class, "");
    inst.props.clear();
    if let Some(props) = item.kid("Properties") {
        for p in &props.kids {
            let Some(name) = p.attr("name") else { continue };
            match value(p, shared) {
                Ok(Some(Prop::Plain(v))) => inst.props.push((name.to_string(), v)),
                Ok(Some(Prop::Ref(target))) => {
                    let v = if p.name == "Ref" {
                        Value::Ref(None)
                    } else {
                        Value::Content(Content::Object(None))
                    };
                    inst.props.push((name.to_string(), v));
                    if target != "null" {
                        pending.push((dom.instances.len(), inst.props.len() - 1, target));
                    }
                }
                Ok(None) => left.push(format!("{class}.{name}, a `{}`", p.name)),
                Err(e) => return Err(format!("{class}.{name}: {e}")),
            }
        }
    }
    let at = dom.add(inst, parent);
    if let Some(r) = item.attr("referent") {
        refs.insert(r.to_string(), at);
    }
    for k in item.kids.iter().filter(|k| k.name == "Item") {
        add(dom, k, Some(at), refs, pending, shared, left)?;
    }
    Ok(())
}

enum Prop {
    Plain(Value),
    /// A property naming another instance, by its referent.
    Ref(String),
}

/// A property's value, or none for a type Rivet doesn't read.
fn value(p: &El, shared: &HashMap<String, usize>) -> Result<Option<Prop>, String> {
    let t = p.text.as_str();
    let v3 = |e: &El| -> Result<[f32; 3], String> { Ok([e.num("X")?, e.num("Y")?, e.num("Z")?]) };
    let frame = |e: &El| -> Result<([f32; 9], [f32; 3]), String> {
        let mut rot = [0f32; 9];
        for (i, n) in [
            "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22",
        ]
        .iter()
        .enumerate()
        {
            rot[i] = e.num(n)?;
        }
        Ok((rot, v3(e)?))
    };
    let int = |s: &str| -> Result<i64, String> {
        s.trim()
            .parse::<i64>()
            .map_err(|_| format!("`{}` is not a whole number", s.trim()))
    };
    let v = match p.name.as_str() {
        "string" | "ProtectedString" => Value::String(t.as_bytes().to_vec()),
        "BinaryString" => Value::String(base64(t)?),
        "Content" if p.kid("uri").is_some() => Value::Content(Content::Uri(
            p.kid("uri")
                .map(|u| u.text.clone())
                .unwrap_or_default()
                .into_bytes(),
        )),
        "Content" if p.kid("null").is_some() => Value::Content(Content::None),
        "Content" if p.kid("Ref").is_some() => {
            let target = p
                .kid("Ref")
                .map(|r| r.text.trim().to_string())
                .unwrap_or_default();
            return Ok(Some(Prop::Ref(target)));
        }
        "AssetContentMap" => Value::AssetContentMap(base64(t)?),
        "Content" | "ContentId" => {
            let url = p
                .kid("url")
                .map(|u| u.text.clone())
                .unwrap_or_else(|| t.trim().to_string());
            Value::String(url.into_bytes())
        }
        "bool" => Value::Bool(t.trim() == "true"),
        "int" => Value::Int32(int(t)? as i32),
        "int64" => Value::Int64(int(t)?),
        "float" => Value::Float32(number(t)?),
        "double" => Value::Float64(match t.trim() {
            "INF" | "inf" => f64::INFINITY,
            "-INF" | "-inf" => f64::NEG_INFINITY,
            "NAN" | "nan" => f64::NAN,
            n => n.parse().map_err(|_| format!("`{t}` is not a number"))?,
        }),
        "token" => Value::Enum(int(t)? as u32),
        "BrickColor" => Value::BrickColor(int(t)? as u32),
        "Vector2" => Value::Vector2([p.num("X")?, p.num("Y")?]),
        "Vector3" => Value::Vector3(v3(p)?),
        "Vector3int16" => {
            let [x, y, z] = v3(p)?;
            Value::Vector3int16([x as i16, y as i16, z as i16])
        }
        "CoordinateFrame" => {
            let (rot, pos) = frame(p)?;
            Value::CFrame { rot, id: 0, pos }
        }
        "OptionalCoordinateFrame" => match p.kid("CFrame") {
            Some(c) => {
                let (rot, pos) = frame(c)?;
                Value::OptionalCFrame(Some((rot, 0, pos)))
            }
            None => Value::OptionalCFrame(None),
        },
        "Color3" => {
            if p.kid("R").is_some() {
                Value::Color3([p.num("R")?, p.num("G")?, p.num("B")?])
            } else {
                // Packed as 0xAARRGGBB.
                let n = int(t)? as u32;
                let c = |s: u32| ((n >> s) & 255) as f32 / 255.0;
                Value::Color3([c(16), c(8), c(0)])
            }
        }
        "Color3uint8" => {
            let n = int(t)? as u32;
            Value::Color3uint8([(n >> 16) as u8, (n >> 8) as u8, n as u8])
        }
        "UDim" => Value::UDim(p.num("S")?, p.num("O")? as i32),
        "UDim2" => Value::UDim2(
            [p.num("XS")?, p.num("YS")?],
            [p.num("XO")? as i32, p.num("YO")? as i32],
        ),
        "Rect2D" => {
            let min = p.kid("min").ok_or("no `<min>`")?;
            let max = p.kid("max").ok_or("no `<max>`")?;
            Value::Rect([min.num("X")?, min.num("Y")?, max.num("X")?, max.num("Y")?])
        }
        "Ray" => {
            let o = v3(p.kid("origin").ok_or("no `<origin>`")?)?;
            let d = v3(p.kid("direction").ok_or("no `<direction>`")?)?;
            Value::Ray([o[0], o[1], o[2], d[0], d[1], d[2]])
        }
        "NumberRange" => {
            let n: Vec<f32> = t.split_whitespace().map(number).collect::<Result<_, _>>()?;
            Value::NumberRange(
                n.first().copied().unwrap_or(0.),
                n.get(1).copied().unwrap_or(0.),
            )
        }
        "NumberSequence" => {
            Value::NumberSequence(t.split_whitespace().map(number).collect::<Result<_, _>>()?)
        }
        "ColorSequence" => {
            // Five numbers a keypoint: time, r, g, b, and an envelope of 0.
            Value::ColorSequence(t.split_whitespace().map(number).collect::<Result<_, _>>()?)
        }
        "Faces" | "Axes" => {
            let n = p
                .kid(if p.name == "Faces" { "faces" } else { "axes" })
                .map(|k| int(&k.text))
                .transpose()?
                .unwrap_or(0) as u8;
            if p.name == "Faces" {
                Value::Faces(n)
            } else {
                Value::Axes(n)
            }
        }
        "PhysicalProperties" => {
            let custom = p
                .kid("CustomPhysics")
                .is_some_and(|c| c.text.trim() == "true");
            if custom {
                let mut values = vec![
                    p.num("Density")?,
                    p.num("Friction")?,
                    p.num("Elasticity")?,
                    p.num("FrictionWeight")?,
                    p.num("ElasticityWeight")?,
                ];
                let mut flags = 1;
                if let Ok(a) = p.num("AcousticAbsorption") {
                    values.push(a);
                    flags |= 2;
                }
                Value::PhysicalProperties { flags, values }
            } else {
                Value::PhysicalProperties {
                    flags: 0,
                    values: Vec::new(),
                }
            }
        }
        "SharedString" => match shared.get(t.trim()) {
            Some(&i) => Value::SharedString(i),
            None => {
                return Err(format!(
                    "a shared string `{}` the file doesn't hold",
                    t.trim()
                ));
            }
        },
        "UniqueId" => {
            let hex = t.trim();
            let mut id = [0u8; 16];
            for (i, b) in id.iter_mut().enumerate() {
                *b = hex
                    .get(i * 2..i * 2 + 2)
                    .and_then(|h| u8::from_str_radix(h, 16).ok())
                    .ok_or("a UniqueId that is not 32 hex digits")?;
            }
            Value::UniqueId(id)
        }
        "SecurityCapabilities" => Value::SecurityCapabilities(int(t)?),
        "Font" => {
            let family = p
                .kid("Family")
                .and_then(|f| f.kid("url"))
                .map(|u| u.text.clone())
                .unwrap_or_default();
            let weight = p
                .kid("Weight")
                .map(|w| int(&w.text))
                .transpose()?
                .unwrap_or(400) as u16;
            let style = match p.kid("Style").map(|s| s.text.trim()) {
                Some("Italic") => 1,
                _ => 0,
            };
            let cached = p
                .kid("CachedFaceId")
                .and_then(|f| f.kid("url"))
                .map(|u| u.text.clone())
                .unwrap_or_default();
            Value::Font {
                family: family.into_bytes(),
                weight,
                style,
                cached: cached.into_bytes(),
            }
        }
        "Ref" => return Ok(Some(Prop::Ref(t.trim().to_string()))),
        _ => return Ok(None),
    };
    Ok(Some(Prop::Plain(v)))
}

/// Base64, skipping white space, as XML wraps it.
pub(crate) fn base64(text: &str) -> Result<Vec<u8>, String> {
    let mut out = Vec::new();
    let mut acc = 0u32;
    let mut bits = 0;
    for c in text.bytes() {
        let v = match c {
            b'A'..=b'Z' => c - b'A',
            b'a'..=b'z' => c - b'a' + 26,
            b'0'..=b'9' => c - b'0' + 52,
            b'+' => 62,
            b'/' => 63,
            b'=' => break,
            c if c.is_ascii_whitespace() => continue,
            _ => return Err("base64 with a character it doesn't have".into()),
        };
        acc = (acc << 6) | v as u32;
        bits += 6;
        if bits >= 8 {
            bits -= 8;
            out.push((acc >> bits) as u8);
            acc &= (1 << bits) - 1;
        }
    }
    Ok(out)
}

/// XML as Roblox writes it: elements, attributes, text with entities,
/// CDATA, comments and a declaration at the top.
fn parse(text: &str) -> Result<El, String> {
    let mut stack: Vec<El> = vec![El::default()];
    let mut rest = text;
    while !rest.is_empty() {
        if let Some(r) = rest.strip_prefix("<!--") {
            let end = r.find("-->").ok_or("a comment with no end")?;
            rest = &r[end + 3..];
        } else if let Some(r) = rest.strip_prefix("<![CDATA[") {
            let end = r.find("]]>").ok_or("CDATA with no end")?;
            stack.last_mut().unwrap().text.push_str(&r[..end]);
            rest = &r[end + 3..];
        } else if rest.starts_with("<?") || rest.starts_with("<!") {
            let end = rest.find('>').ok_or("a tag with no end")?;
            rest = &rest[end + 1..];
        } else if let Some(r) = rest.strip_prefix("</") {
            let end = r.find('>').ok_or("a tag with no end")?;
            let name = r[..end].trim();
            let el = stack.pop().ok_or("a closing tag with nothing open")?;
            if el.name != name {
                return Err(format!("`</{name}>` closes `<{}>`", el.name));
            }
            stack
                .last_mut()
                .ok_or("a closing tag with nothing open")?
                .kids
                .push(el);
            rest = &r[end + 1..];
        } else if let Some(r) = rest.strip_prefix('<') {
            let end = tag_end(r).ok_or("a tag with no end")?;
            let inner = &r[..end];
            let closed = inner.ends_with('/');
            let inner = inner.trim_end_matches('/');
            let (name, attrs) = match inner.find(|c: char| c.is_whitespace()) {
                Some(i) => (&inner[..i], &inner[i..]),
                None => (inner, ""),
            };
            let el = El {
                name: name.to_string(),
                attrs: attributes(attrs)?,
                ..El::default()
            };
            if closed {
                stack.last_mut().unwrap().kids.push(el);
            } else {
                stack.push(el);
            }
            rest = &r[end + 1..];
        } else {
            let end = rest.find('<').unwrap_or(rest.len());
            let t = unescape(&rest[..end])?;
            stack.last_mut().unwrap().text.push_str(&t);
            rest = &rest[end..];
        }
    }
    if stack.len() != 1 {
        return Err(format!("`<{}>` has no end", stack.last().unwrap().name));
    }
    let mut top = stack.pop().unwrap();
    top.kids.pop().ok_or_else(|| "no element".to_string())
}

/// Where a tag's `>` is, minding quotes.
fn tag_end(s: &str) -> Option<usize> {
    let mut quote = None;
    for (i, c) in s.char_indices() {
        match quote {
            Some(q) if c == q => quote = None,
            Some(_) => {}
            None if c == '"' || c == '\'' => quote = Some(c),
            None if c == '>' => return Some(i),
            None => {}
        }
    }
    None
}

fn attributes(mut s: &str) -> Result<Vec<(String, String)>, String> {
    let mut out = Vec::new();
    loop {
        s = s.trim_start();
        if s.is_empty() {
            return Ok(out);
        }
        let eq = s.find('=').ok_or("an attribute with no `=`")?;
        let name = s[..eq].trim().to_string();
        let r = s[eq + 1..].trim_start();
        let q = r.chars().next().ok_or("an attribute with no value")?;
        let end = r[1..].find(q).ok_or("an attribute with no end")?;
        out.push((name, unescape(&r[1..1 + end])?));
        s = &r[end + 2..];
    }
}

fn unescape(s: &str) -> Result<String, String> {
    if !s.contains('&') {
        return Ok(s.to_string());
    }
    let mut out = String::new();
    let mut rest = s;
    while let Some(i) = rest.find('&') {
        out.push_str(&rest[..i]);
        let r = &rest[i + 1..];
        let end = r.find(';').ok_or("an `&` with no `;`")?;
        let e = &r[..end];
        let c = match e {
            "amp" => '&',
            "lt" => '<',
            "gt" => '>',
            "quot" => '"',
            "apos" => '\'',
            _ => {
                let n = if let Some(h) = e.strip_prefix("#x") {
                    u32::from_str_radix(h, 16).ok()
                } else if let Some(d) = e.strip_prefix('#') {
                    d.parse().ok()
                } else {
                    None
                };
                n.and_then(char::from_u32)
                    .ok_or_else(|| format!("`&{e};`, an entity XML doesn't have"))?
            }
        };
        out.push(c);
        rest = &r[end + 1..];
    }
    out.push_str(rest);
    Ok(out)
}

/// Writes instances as an `.rbxmx` file: the format Studio saves a model in
/// and opens, as text, so a change to one property is one changed line in a
/// diff. Each instance's properties are sorted by name, `Name` first, and
/// every value reads back to the same bits (`read`). A `Content` value is
/// written as rbx-dom writes Roblox's newer Content type, `<uri>`, `<Ref>` or
/// `<null>`, so a legacy content id, which `<url>` holds, stays a string.
pub fn write(dom: &Dom) -> String {
    let mut w = Writer {
        dom,
        out: String::new(),
        ids: HashMap::new(),
    };
    w.out.push_str("<roblox version=\"4\">\n");
    for &r in &dom.roots {
        w.item(r, 1);
    }
    let used: Vec<usize> = {
        let mut u = Vec::new();
        w.shared_used(&mut u);
        u
    };
    if !used.is_empty() {
        w.out.push_str("  <SharedStrings>\n");
        for i in used {
            let (hash, bytes) = &dom.shared[i];
            w.out.push_str(&format!(
                "    <SharedString md5=\"{}\">{}</SharedString>\n",
                to_base64(hash),
                to_base64(bytes)
            ));
        }
        w.out.push_str("  </SharedStrings>\n");
    }
    w.out.push_str("</roblox>\n");
    w.out
}

struct Writer<'a> {
    dom: &'a Dom,
    out: String,
    /// Each instance written, by its referent.
    ids: HashMap<usize, String>,
}

impl Writer<'_> {
    fn id(&mut self, i: usize) -> String {
        let n = self.ids.len();
        self.ids
            .entry(i)
            .or_insert_with(|| format!("RBX{n}"))
            .clone()
    }

    /// The shared strings the written instances name, in the order first
    /// named.
    fn shared_used(&self, out: &mut Vec<usize>) {
        let mut stack: Vec<usize> = self.dom.roots.clone();
        while let Some(i) = stack.pop() {
            for (_, v) in &self.dom.instances[i].props {
                if let Value::SharedString(s) = v
                    && *s < self.dom.shared.len()
                    && !out.contains(s)
                {
                    out.push(*s);
                }
            }
            stack.extend(self.dom.instances[i].children.iter().rev());
        }
        out.sort();
    }

    /// Whether an instance is among those written.
    fn written(&self, i: usize) -> bool {
        let mut at = Some(i);
        while let Some(a) = at {
            if self.dom.roots.contains(&a) {
                return true;
            }
            at = self.dom.instances[a].parent;
        }
        false
    }

    fn item(&mut self, i: usize, depth: usize) {
        let pad = "  ".repeat(depth);
        let inst = &self.dom.instances[i];
        let id = self.id(i);
        self.out.push_str(&format!(
            "{pad}<Item class=\"{}\" referent=\"{id}\">\n{pad}  <Properties>\n",
            escape(&inst.class)
        ));
        let mut props: Vec<&(String, Value)> = inst.props.iter().collect();
        props.sort_by(|a, b| (a.0 != "Name", &a.0).cmp(&(b.0 != "Name", &b.0)));
        for (name, v) in props {
            if let Some(line) = self.value(name, v) {
                self.out.push_str(&format!("{pad}    {line}\n"));
            }
        }
        self.out.push_str(&format!("{pad}  </Properties>\n"));
        for &c in &inst.children {
            self.item(c, depth + 1);
        }
        self.out.push_str(&format!("{pad}</Item>\n"));
    }

    fn reference(&mut self, r: Option<usize>) -> String {
        match r {
            Some(r) if self.written(r) => self.id(r),
            _ => "null".into(),
        }
    }

    /// One property as one line, or none for a value only a place file
    /// holds (a script's bytecode, a value kept outside the place).
    fn value(&mut self, name: &str, v: &Value) -> Option<String> {
        let n = escape(name);
        let el = |tag: &str, body: String| format!("<{tag} name=\"{n}\">{body}</{tag}>");
        let xyz = |v: &[f32]| format!("<X>{}</X><Y>{}</Y><Z>{}</Z>", f(v[0]), f(v[1]), f(v[2]));
        let frame = |rot: &[f32; 9], pos: &[f32; 3]| {
            let mut s = xyz(pos);
            for (k, r) in [
                "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22",
            ]
            .iter()
            .zip(rot)
            {
                s.push_str(&format!("<{k}>{}</{k}>", f(*r)));
            }
            s
        };
        let list = |v: &[f32]| v.iter().map(|x| format!("{} ", f(*x))).collect::<String>();
        Some(match v {
            Value::String(bytes) => match std::str::from_utf8(bytes) {
                Ok(text) if text.chars().all(|c| c >= ' ' || c == '\n' || c == '\t') => {
                    el("string", escape(text))
                }
                _ => el("BinaryString", to_base64(bytes)),
            },
            Value::Bool(b) => el("bool", b.to_string()),
            Value::Int32(i) => el("int", i.to_string()),
            Value::Int64(i) => el("int64", i.to_string()),
            Value::Float32(x) => el("float", f(*x)),
            Value::Float64(x) => el("double", f64s(*x)),
            Value::Enum(e) => el("token", e.to_string()),
            Value::BrickColor(b) => el("BrickColor", b.to_string()),
            Value::Vector2(v) => el("Vector2", format!("<X>{}</X><Y>{}</Y>", f(v[0]), f(v[1]))),
            Value::Vector3(v) => el("Vector3", xyz(v)),
            Value::Vector3int16(v) => el(
                "Vector3int16",
                format!("<X>{}</X><Y>{}</Y><Z>{}</Z>", v[0], v[1], v[2]),
            ),
            Value::CFrame { rot, pos, .. } => el("CoordinateFrame", frame(rot, pos)),
            Value::OptionalCFrame(None) => el("OptionalCoordinateFrame", String::new()),
            Value::OptionalCFrame(Some((rot, _, pos))) => el(
                "OptionalCoordinateFrame",
                format!("<CFrame>{}</CFrame>", frame(rot, pos)),
            ),
            Value::Color3(c) => el(
                "Color3",
                format!("<R>{}</R><G>{}</G><B>{}</B>", f(c[0]), f(c[1]), f(c[2])),
            ),
            Value::Color3uint8(c) => el(
                "Color3uint8",
                (0xFF00_0000u32 | (c[0] as u32) << 16 | (c[1] as u32) << 8 | c[2] as u32)
                    .to_string(),
            ),
            Value::UDim(s, o) => el("UDim", format!("<S>{}</S><O>{o}</O>", f(*s))),
            Value::UDim2(s, o) => el(
                "UDim2",
                format!(
                    "<XS>{}</XS><XO>{}</XO><YS>{}</YS><YO>{}</YO>",
                    f(s[0]),
                    o[0],
                    f(s[1]),
                    o[1]
                ),
            ),
            Value::Rect(r) => el(
                "Rect2D",
                format!(
                    "<min><X>{}</X><Y>{}</Y></min><max><X>{}</X><Y>{}</Y></max>",
                    f(r[0]),
                    f(r[1]),
                    f(r[2]),
                    f(r[3])
                ),
            ),
            Value::Ray(r) => el(
                "Ray",
                format!(
                    "<origin>{}</origin><direction>{}</direction>",
                    xyz(&r[..3]),
                    xyz(&r[3..])
                ),
            ),
            Value::NumberRange(a, b) => el("NumberRange", format!("{} {} ", f(*a), f(*b))),
            Value::NumberSequence(v) => el("NumberSequence", list(v)),
            Value::ColorSequence(v) => el("ColorSequence", list(v)),
            Value::Faces(x) => el("Faces", format!("<faces>{x}</faces>")),
            Value::Axes(x) => el("Axes", format!("<axes>{x}</axes>")),
            Value::PhysicalProperties { flags, values } if flags & 1 != 0 && values.len() >= 5 => {
                let mut s = format!(
                    "<CustomPhysics>true</CustomPhysics><Density>{}</Density><Friction>{}</Friction><Elasticity>{}</Elasticity><FrictionWeight>{}</FrictionWeight><ElasticityWeight>{}</ElasticityWeight>",
                    f(values[0]),
                    f(values[1]),
                    f(values[2]),
                    f(values[3]),
                    f(values[4])
                );
                if flags & 2 != 0
                    && let Some(a) = values.get(5)
                {
                    s.push_str(&format!(
                        "<AcousticAbsorption>{}</AcousticAbsorption>",
                        f(*a)
                    ));
                }
                el("PhysicalProperties", s)
            }
            Value::PhysicalProperties { .. } => el(
                "PhysicalProperties",
                "<CustomPhysics>false</CustomPhysics>".into(),
            ),
            Value::SharedString(i) => {
                let (hash, _) = self.dom.shared.get(*i)?;
                el("SharedString", to_base64(hash))
            }
            Value::UniqueId(id) => el("UniqueId", id.iter().map(|b| format!("{b:02x}")).collect()),
            Value::SecurityCapabilities(c) => el("SecurityCapabilities", c.to_string()),
            Value::Font {
                family,
                weight,
                style,
                cached,
            } => el(
                "Font",
                format!(
                    "<Family><url>{}</url></Family><Weight>{weight}</Weight><Style>{}</Style><CachedFaceId><url>{}</url></CachedFaceId>",
                    escape(&String::from_utf8_lossy(family)),
                    if *style == 1 { "Italic" } else { "Normal" },
                    escape(&String::from_utf8_lossy(cached))
                ),
            ),
            Value::Ref(r) => el("Ref", self.reference(*r)),
            Value::Content(Content::None) => el("Content", "<null></null>".into()),
            Value::Content(Content::Uri(u)) => el(
                "Content",
                format!("<uri>{}</uri>", escape(&String::from_utf8_lossy(u))),
            ),
            Value::Content(Content::Object(r)) => {
                let target = self.reference(*r);
                el("Content", format!("<Ref>{target}</Ref>"))
            }
            Value::AssetContentMap(bytes) => el("AssetContentMap", to_base64(bytes)),
            Value::Bytecode(_) | Value::Stored(_) => return None,
        })
    }
}

/// A 32-bit number as the shortest text that reads back to it.
fn f(x: f32) -> String {
    if x.is_nan() {
        "NAN".into()
    } else if x.is_infinite() {
        if x > 0. { "INF".into() } else { "-INF".into() }
    } else {
        format!("{x}")
    }
}

fn f64s(x: f64) -> String {
    if x.is_nan() {
        "NAN".into()
    } else if x.is_infinite() {
        if x > 0. { "INF".into() } else { "-INF".into() }
    } else {
        format!("{x}")
    }
}

fn escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '&' => out.push_str("&amp;"),
            '<' => out.push_str("&lt;"),
            '>' => out.push_str("&gt;"),
            '"' => out.push_str("&quot;"),
            '\r' => out.push_str("&#13;"),
            c => out.push(c),
        }
    }
    out
}

fn to_base64(bytes: &[u8]) -> String {
    crate::sync::base64(bytes)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_a_model() {
        let (dom, left) = read(
            r#"<?xml version="1.0"?>
<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">
  <Item class="Part" referent="RBX1">
    <Properties>
      <string name="Name">Lamp &amp; post</string>
      <bool name="Anchored">true</bool>
      <Vector3 name="size"><X>2</X><Y>1</Y><Z>2.5</Z></Vector3>
      <CoordinateFrame name="CFrame"><X>1</X><Y>2</Y><Z>3</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>
      <Color3uint8 name="Color3uint8">4294901760</Color3uint8>
      <token name="Material">256</token>
      <Ref name="Target">RBX2</Ref>
      <MysteryType name="Odd">1</MysteryType>
    </Properties>
    <Item class="PointLight" referent="RBX2">
      <Properties><string name="Name"><![CDATA[Glow]]></string><float name="Range">8</float></Properties>
    </Item>
  </Item>
</roblox>"#,
        )
        .unwrap();
        assert_eq!(dom.roots.len(), 1);
        let part = &dom.instances[dom.roots[0]];
        assert_eq!(part.class, "Part");
        assert_eq!(part.name(), "Lamp & post");
        assert_eq!(part.get("size"), Some(&Value::Vector3([2., 1., 2.5])));
        assert_eq!(
            part.get("Color3uint8"),
            Some(&Value::Color3uint8([255, 0, 0]))
        );
        let light = part.children[0];
        assert_eq!(part.get("Target"), Some(&Value::Ref(Some(light))));
        assert_eq!(dom.instances[light].name(), "Glow");
        assert_eq!(left, ["Part.Odd, a `MysteryType`"]);
    }

    #[test]
    fn writes_what_it_reads() {
        let (dom, _) = read(
            r#"<roblox version="4">
  <Item class="Model" referent="A">
    <Properties>
      <string name="Name">Map &lt;1&gt;</string>
      <Ref name="PrimaryPart">B</Ref>
    </Properties>
    <Item class="Part" referent="B">
      <Properties>
        <string name="Name">Floor</string>
        <CoordinateFrame name="CFrame"><X>12</X><Y>0.5</Y><Z>0</Z><R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>
        <Vector3 name="size"><X>0.1</X><Y>1</Y><Z>2.5</Z></Vector3>
        <Color3uint8 name="Color3uint8">4294901760</Color3uint8>
        <token name="Material">256</token>
        <Content name="TextureId"><uri>rbxassetid://5</uri></Content>
        <double name="Far">INF</double>
      </Properties>
    </Item>
  </Item>
</roblox>"#,
        )
        .unwrap();
        let text = write(&dom);
        let (again, left) = read(&text).unwrap();
        assert!(left.is_empty(), "{left:?}");
        assert_eq!(write(&again), text);
        let map = &again.instances[again.roots[0]];
        assert_eq!(map.name(), "Map <1>");
        let floor = map.children[0];
        assert_eq!(map.get("PrimaryPart"), Some(&Value::Ref(Some(floor))));
        let floor = &again.instances[floor];
        assert_eq!(floor.get("size"), Some(&Value::Vector3([0.1, 1., 2.5])));
        assert_eq!(floor.get("Far"), Some(&Value::Float64(f64::INFINITY)));
    }
}
