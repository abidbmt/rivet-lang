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
        "double" => Value::Float64(
            t.trim()
                .parse()
                .map_err(|_| format!("`{t}` is not a number"))?,
        ),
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
fn base64(text: &str) -> Result<Vec<u8>, String> {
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
}
