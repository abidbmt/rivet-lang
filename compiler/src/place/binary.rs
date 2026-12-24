//! Roblox's binary model format, read and written: `.rbxl` places and
//! `.rbxm` models. The layout is rbx-dom's description of it, docs/binary.md
//! of <https://github.com/rojo-rbx/rbx-dom> (read 2026-12-14), checked
//! against places Studio 0.750 saved; no code of theirs is used.
//!
//! A file is a header, then chunks: `META`, `SSTR`, one `INST` per class with
//! its instances' referents, one `PROP` per class and property with a value
//! for each of the class's instances, `PRNT` with each instance's parent, and
//! `END`. Values of a property are stored as columns, many of them with their
//! bytes interleaved.

use super::{Dom, Frame, Instance, Value, lz4, zstd};

const MAGIC: &[u8; 14] = b"<roblox!\x89\xff\r\n\x1a\n";

/// A chunk's bytes, read forward.
struct Bytes<'a> {
    data: &'a [u8],
    at: usize,
    chunk: &'static str,
}

impl<'a> Bytes<'a> {
    fn take(&mut self, n: usize) -> Result<&'a [u8], String> {
        let s = self
            .data
            .get(self.at..self.at + n)
            .ok_or_else(|| format!("the place file's {} chunk ends early", self.chunk))?;
        self.at += n;
        Ok(s)
    }
    fn u8(&mut self) -> Result<u8, String> {
        Ok(self.take(1)?[0])
    }
    fn u16(&mut self) -> Result<u16, String> {
        Ok(u16::from_le_bytes(self.take(2)?.try_into().unwrap()))
    }
    fn u32(&mut self) -> Result<u32, String> {
        Ok(u32::from_le_bytes(self.take(4)?.try_into().unwrap()))
    }
    fn f32(&mut self) -> Result<f32, String> {
        Ok(f32::from_le_bytes(self.take(4)?.try_into().unwrap()))
    }
    fn string(&mut self) -> Result<Vec<u8>, String> {
        let n = self.u32()? as usize;
        Ok(self.take(n)?.to_vec())
    }
    /// `n` values of `W` bytes each, interleaved: every value's first byte,
    /// then every value's second, and so on.
    fn interleaved<const W: usize>(&mut self, n: usize) -> Result<Vec<[u8; W]>, String> {
        let raw = self.take(n * W)?;
        Ok((0..n)
            .map(|i| std::array::from_fn(|j| raw[j * n + i]))
            .collect())
    }
    fn i32s(&mut self, n: usize) -> Result<Vec<i32>, String> {
        Ok(self
            .interleaved::<4>(n)?
            .into_iter()
            .map(|b| untransform32(u32::from_be_bytes(b)))
            .collect())
    }
    fn u32s(&mut self, n: usize) -> Result<Vec<u32>, String> {
        Ok(self
            .interleaved::<4>(n)?
            .into_iter()
            .map(u32::from_be_bytes)
            .collect())
    }
    fn i64s(&mut self, n: usize) -> Result<Vec<i64>, String> {
        Ok(self
            .interleaved::<8>(n)?
            .into_iter()
            .map(|b| untransform64(u64::from_be_bytes(b)))
            .collect())
    }
    fn floats(&mut self, n: usize) -> Result<Vec<f32>, String> {
        Ok(self
            .interleaved::<4>(n)?
            .into_iter()
            .map(|b| f32::from_bits(u32::from_be_bytes(b).rotate_right(1)))
            .collect())
    }
    /// Referents: Int32s, each the one before plus the value read.
    fn referents(&mut self, n: usize) -> Result<Vec<i32>, String> {
        let mut last = 0i32;
        Ok(self
            .i32s(n)?
            .into_iter()
            .map(|d| {
                last = last.wrapping_add(d);
                last
            })
            .collect())
    }
    fn cframes(&mut self, n: usize) -> Result<Vec<Frame>, String> {
        let mut rotations = Vec::with_capacity(n);
        for _ in 0..n {
            let id = self.u8()?;
            let rot = if id == 0 {
                let mut r = [0f32; 9];
                for x in r.iter_mut() {
                    *x = self.f32()?;
                }
                r
            } else {
                special_rotation(id).ok_or_else(|| format!("a CFrame with rotation id {id:#x}"))?
            };
            rotations.push((rot, id));
        }
        let (x, y, z) = (self.floats(n)?, self.floats(n)?, self.floats(n)?);
        Ok(rotations
            .into_iter()
            .enumerate()
            .map(|(i, (rot, id))| (rot, id, [x[i], y[i], z[i]]))
            .collect())
    }
}

fn untransform32(x: u32) -> i32 {
    ((x >> 1) as i32) ^ -((x & 1) as i32)
}
fn transform32(x: i32) -> u32 {
    ((x << 1) ^ (x >> 31)) as u32
}
fn untransform64(x: u64) -> i64 {
    ((x >> 1) as i64) ^ -((x & 1) as i64)
}
fn transform64(x: i64) -> u64 {
    ((x << 1) ^ (x >> 63)) as u64
}

/// The rotations a CFrame's id byte stands for: each column of the matrix is
/// one of +X, +Y, +Z, -X, -Y, -Z (0 to 5). The id is `6 * a + b + 1`, where
/// `a` and `b` name the first two columns; the third is their cross product.
/// The same rule as rbx-dom's `Matrix3::to_basic_rotation_id`.
pub(crate) fn special_rotation(id: u8) -> Option<[f32; 9]> {
    let n = id.checked_sub(1)? as usize;
    let (a, b) = (n / 6, n % 6);
    if a >= 6 || a % 3 == b % 3 {
        return None;
    }
    let axis = |k: usize| -> [f32; 3] {
        let mut v = [0f32; 3];
        v[k % 3] = if k < 3 { 1.0 } else { -1.0 };
        v
    };
    let (c0, c1) = (axis(a), axis(b));
    // `+ 0.0` turns a -0 into 0, as Roblox writes the matrix.
    let c2 = [
        c0[1] * c1[2] - c0[2] * c1[1] + 0.0,
        c0[2] * c1[0] - c0[0] * c1[2] + 0.0,
        c0[0] * c1[1] - c0[1] * c1[0] + 0.0,
    ];
    Some([
        c0[0], c1[0], c2[0], c0[1], c1[1], c2[1], c0[2], c1[2], c2[2],
    ])
}

/// Reads a place or model file.
pub fn read(data: &[u8]) -> Result<Dom, String> {
    if data.len() < 32 || &data[..14] != MAGIC {
        return Err(if data.starts_with(b"<roblox") {
            "an XML place (.rbxlx) can't be read yet: save it from Studio as .rbxl".into()
        } else {
            "not a Roblox place or model file".into()
        });
    }
    let mut dom = Dom::default();
    // Referent → instance index; class id → (class, its instances).
    let mut by_ref: std::collections::HashMap<i32, usize> = std::collections::HashMap::new();
    let mut classes: std::collections::HashMap<u32, Vec<usize>> = std::collections::HashMap::new();
    let mut props: Vec<(u32, String, u8, Vec<u8>)> = Vec::new();
    let mut parents: Option<Vec<(i32, i32)>> = None;
    let mut at = 32;
    loop {
        let header = data
            .get(at..at + 16)
            .ok_or("the place file ends before its END chunk")?;
        let name: [u8; 4] = header[..4].try_into().unwrap();
        let compressed = u32::from_le_bytes(header[4..8].try_into().unwrap()) as usize;
        let size = u32::from_le_bytes(header[8..12].try_into().unwrap()) as usize;
        at += 16;
        let stored = if compressed == 0 { size } else { compressed };
        let body = data
            .get(at..at + stored)
            .ok_or("a chunk of the place file ends early")?;
        at += stored;
        let body = if compressed == 0 {
            body.to_vec()
        } else if body.starts_with(&[0x28, 0xb5, 0x2f, 0xfd]) {
            let out = zstd::decompress(body)?;
            if out.len() != size {
                return Err("a ZSTD chunk holds another size than its header says".into());
            }
            out
        } else {
            lz4::decompress(body, size)?
        };
        match &name {
            b"META" => {
                let mut b = Bytes {
                    data: &body,
                    at: 0,
                    chunk: "META",
                };
                for _ in 0..b.u32()? {
                    let k = String::from_utf8_lossy(&b.string()?).into_owned();
                    let v = String::from_utf8_lossy(&b.string()?).into_owned();
                    dom.meta.push((k, v));
                }
            }
            b"SSTR" => {
                let mut b = Bytes {
                    data: &body,
                    at: 0,
                    chunk: "SSTR",
                };
                b.u32()?;
                for _ in 0..b.u32()? {
                    let hash: [u8; 16] = b.take(16)?.try_into().unwrap();
                    let text = b.string()?;
                    dom.shared.push((hash, text));
                }
            }
            b"INST" => {
                let mut b = Bytes {
                    data: &body,
                    at: 0,
                    chunk: "INST",
                };
                let id = b.u32()?;
                let class = String::from_utf8_lossy(&b.string()?).into_owned();
                let service = b.u8()? == 1;
                let n = b.u32()? as usize;
                let refs = b.referents(n)?;
                let mut list = Vec::with_capacity(n);
                for r in refs {
                    by_ref.insert(r, dom.instances.len());
                    list.push(dom.instances.len());
                    dom.instances.push(Instance {
                        class: class.clone(),
                        service,
                        props: Vec::new(),
                        parent: None,
                        children: Vec::new(),
                    });
                }
                classes.insert(id, list);
            }
            b"PROP" => {
                let mut b = Bytes {
                    data: &body,
                    at: 0,
                    chunk: "PROP",
                };
                let id = b.u32()?;
                let name = String::from_utf8_lossy(&b.string()?).into_owned();
                let ty = b.u8()?;
                props.push((id, name, ty, body[b.at..].to_vec()));
            }
            b"PRNT" => {
                let mut b = Bytes {
                    data: &body,
                    at: 0,
                    chunk: "PRNT",
                };
                b.u8()?;
                let n = b.u32()? as usize;
                let children = b.referents(n)?;
                let of = b.referents(n)?;
                parents = Some(children.into_iter().zip(of).collect());
            }
            b"END\0" => break,
            _ => {} // A chunk Rivet does not know, such as SIGN, is left out.
        }
    }
    let resolve = |r: i32| -> Option<usize> { by_ref.get(&r).copied() };
    for (id, name, ty, body) in props {
        let list = classes
            .get(&id)
            .ok_or_else(|| format!("property {name} names a class the file never gives"))?;
        let class = dom.instances[list[0]].class.clone();
        let mut b = Bytes {
            data: &body,
            at: 0,
            chunk: "PROP",
        };
        let values = read_values(&mut b, ty, list.len(), &resolve)
            .map_err(|e| format!("{class}.{name}: {e}"))?;
        for (&i, v) in list.iter().zip(values) {
            dom.instances[i].props.push((name.clone(), v));
        }
    }
    for (child, parent) in parents.ok_or("the place file has no PRNT chunk")? {
        let c = resolve(child).ok_or("PRNT names an instance the file never gives")?;
        match resolve(parent) {
            Some(p) => {
                dom.instances[c].parent = Some(p);
                dom.instances[p].children.push(c);
            }
            None => dom.roots.push(c),
        }
    }
    Ok(dom)
}

fn read_values(
    b: &mut Bytes,
    ty: u8,
    n: usize,
    resolve: &dyn Fn(i32) -> Option<usize>,
) -> Result<Vec<Value>, String> {
    let mut out = Vec::with_capacity(n);
    match ty {
        0x01 => {
            for _ in 0..n {
                out.push(Value::String(b.string()?));
            }
        }
        0x02 => {
            for &x in b.take(n)? {
                out.push(Value::Bool(x != 0));
            }
        }
        0x03 => out.extend(b.i32s(n)?.into_iter().map(Value::Int32)),
        0x04 => out.extend(b.floats(n)?.into_iter().map(Value::Float32)),
        0x05 => {
            for _ in 0..n {
                out.push(Value::Float64(f64::from_le_bytes(
                    b.take(8)?.try_into().unwrap(),
                )));
            }
        }
        0x06 => {
            let (s, o) = (b.floats(n)?, b.i32s(n)?);
            out.extend((0..n).map(|i| Value::UDim(s[i], o[i])));
        }
        0x07 => {
            let (xs, ys, xo, yo) = (b.floats(n)?, b.floats(n)?, b.i32s(n)?, b.i32s(n)?);
            out.extend((0..n).map(|i| Value::UDim2([xs[i], ys[i]], [xo[i], yo[i]])));
        }
        0x08 => {
            for _ in 0..n {
                let mut r = [0f32; 6];
                for x in r.iter_mut() {
                    *x = b.f32()?;
                }
                out.push(Value::Ray(r));
            }
        }
        0x09 => out.extend(b.take(n)?.iter().map(|&x| Value::Faces(x))),
        0x0A => out.extend(b.take(n)?.iter().map(|&x| Value::Axes(x))),
        0x0B => out.extend(b.u32s(n)?.into_iter().map(Value::BrickColor)),
        0x0C => {
            let (r, g, bl) = (b.floats(n)?, b.floats(n)?, b.floats(n)?);
            out.extend((0..n).map(|i| Value::Color3([r[i], g[i], bl[i]])));
        }
        0x0D => {
            let (x, y) = (b.floats(n)?, b.floats(n)?);
            out.extend((0..n).map(|i| Value::Vector2([x[i], y[i]])));
        }
        0x0E => {
            let (x, y, z) = (b.floats(n)?, b.floats(n)?, b.floats(n)?);
            out.extend((0..n).map(|i| Value::Vector3([x[i], y[i], z[i]])));
        }
        0x10 => out.extend(
            b.cframes(n)?
                .into_iter()
                .map(|(rot, id, pos)| Value::CFrame { rot, id, pos }),
        ),
        0x12 => out.extend(b.u32s(n)?.into_iter().map(Value::Enum)),
        0x13 => out.extend(b.referents(n)?.into_iter().map(|r| Value::Ref(resolve(r)))),
        0x14 => {
            for _ in 0..n {
                let v = [b.u16()? as i16, b.u16()? as i16, b.u16()? as i16];
                out.push(Value::Vector3int16(v));
            }
        }
        0x15 | 0x16 => {
            let width = if ty == 0x15 { 3 } else { 5 };
            for _ in 0..n {
                let k = b.u32()? as usize;
                let mut keys = Vec::with_capacity(k * width);
                for _ in 0..k * width {
                    keys.push(b.f32()?);
                }
                out.push(if ty == 0x15 {
                    Value::NumberSequence(keys)
                } else {
                    Value::ColorSequence(keys)
                });
            }
        }
        0x17 => {
            for _ in 0..n {
                out.push(Value::NumberRange(b.f32()?, b.f32()?));
            }
        }
        0x18 => {
            let (a, c, d, e) = (b.floats(n)?, b.floats(n)?, b.floats(n)?, b.floats(n)?);
            out.extend((0..n).map(|i| Value::Rect([a[i], c[i], d[i], e[i]])));
        }
        0x19 => {
            for _ in 0..n {
                let flags = b.u8()?;
                let mut values = Vec::new();
                if flags & 1 != 0 {
                    let count = if flags & 2 != 0 { 6 } else { 5 };
                    for _ in 0..count {
                        values.push(b.f32()?);
                    }
                }
                out.push(Value::PhysicalProperties { flags, values });
            }
        }
        0x1A => {
            let (r, g, bl) = (b.take(n)?, b.take(n)?, b.take(n)?);
            out.extend((0..n).map(|i| Value::Color3uint8([r[i], g[i], bl[i]])));
        }
        0x1B => out.extend(b.i64s(n)?.into_iter().map(Value::Int64)),
        0x1C => out.extend(
            b.u32s(n)?
                .into_iter()
                .map(|i| Value::SharedString(i as usize)),
        ),
        0x1D => {
            for _ in 0..n {
                out.push(Value::Bytecode(b.string()?));
            }
        }
        0x1E => {
            if b.u8()? != 0x10 {
                return Err("an OptionalCoordinateFrame without its CFrame type".into());
            }
            let frames = b.cframes(n)?;
            if b.u8()? != 0x02 {
                return Err("an OptionalCoordinateFrame without its Bool type".into());
            }
            let set = b.take(n)?;
            out.extend(frames.into_iter().zip(set).map(|((rot, id, pos), &s)| {
                Value::OptionalCFrame((s != 0).then_some((rot, id, pos)))
            }));
        }
        0x1F => out.extend(b.interleaved::<16>(n)?.into_iter().map(Value::UniqueId)),
        0x20 => {
            for _ in 0..n {
                let family = b.string()?;
                let weight = b.u16()?;
                let style = b.u8()?;
                let cached = b.string()?;
                out.push(Value::Font {
                    family,
                    weight,
                    style,
                    cached,
                });
            }
        }
        0x21 => out.extend(b.i64s(n)?.into_iter().map(Value::SecurityCapabilities)),
        0x22 => {
            let kinds = b.i32s(n)?;
            let uris: Vec<Vec<u8>> = (0..b.u32()?)
                .map(|_| b.string())
                .collect::<Result<_, _>>()?;
            let count = b.u32()? as usize;
            let objects = b.referents(count)?;
            if b.u32()? != 0 {
                return Err("Content that points outside the file".into());
            }
            let (mut u, mut o) = (uris.into_iter(), objects.into_iter());
            for kind in kinds {
                out.push(Value::Content(match kind {
                    0 => super::Content::None,
                    1 => super::Content::Uri(u.next().ok_or("Content with too few URIs")?),
                    2 => super::Content::Object(resolve(
                        o.next().ok_or("Content with too few objects")?,
                    )),
                    k => return Err(format!("Content of kind {k}")),
                }));
            }
        }
        0x23 => {
            for _ in 0..n {
                let start = b.at;
                let flags = b.u8()?;
                if flags & 1 != 0 {
                    b.string()?;
                }
                if flags & 2 != 0 {
                    let count = i64::from_le_bytes(b.take(8)?.try_into().unwrap());
                    for _ in 0..count {
                        b.string()?;
                        b.string()?;
                    }
                }
                out.push(Value::AssetContentMap(b.data[start..b.at].to_vec()));
            }
        }
        0x82 => {
            for _ in 0..n {
                out.push(Value::Stored(b.string()?));
            }
        }
        t => return Err(format!("values of type {t:#x}, which Rivet can't read yet")),
    }
    Ok(out)
}

/// A chunk's bytes, written forward.
#[derive(Default)]
struct Out(Vec<u8>);

impl Out {
    fn u8(&mut self, x: u8) {
        self.0.push(x);
    }
    fn u16(&mut self, x: u16) {
        self.0.extend_from_slice(&x.to_le_bytes());
    }
    fn u32(&mut self, x: u32) {
        self.0.extend_from_slice(&x.to_le_bytes());
    }
    fn f32(&mut self, x: f32) {
        self.0.extend_from_slice(&x.to_le_bytes());
    }
    fn string(&mut self, s: &[u8]) {
        self.u32(s.len() as u32);
        self.0.extend_from_slice(s);
    }
    fn interleaved<const W: usize>(&mut self, values: &[[u8; W]]) {
        for j in 0..W {
            for v in values {
                self.0.push(v[j]);
            }
        }
    }
    fn i32s(&mut self, values: impl Iterator<Item = i32>) {
        let v: Vec<[u8; 4]> = values.map(|x| transform32(x).to_be_bytes()).collect();
        self.interleaved(&v);
    }
    fn u32s(&mut self, values: impl Iterator<Item = u32>) {
        let v: Vec<[u8; 4]> = values.map(|x| x.to_be_bytes()).collect();
        self.interleaved(&v);
    }
    fn i64s(&mut self, values: impl Iterator<Item = i64>) {
        let v: Vec<[u8; 8]> = values.map(|x| transform64(x).to_be_bytes()).collect();
        self.interleaved(&v);
    }
    fn floats(&mut self, values: impl Iterator<Item = f32>) {
        let v: Vec<[u8; 4]> = values
            .map(|x| x.to_bits().rotate_left(1).to_be_bytes())
            .collect();
        self.interleaved(&v);
    }
    fn referents(&mut self, values: &[i32]) {
        let mut last = 0i32;
        self.i32s(values.iter().map(|&r| {
            let d = r.wrapping_sub(last);
            last = r;
            d
        }));
    }
    fn cframes(&mut self, values: &[Frame]) {
        for (rot, id, _) in values {
            self.u8(*id);
            if *id == 0 {
                for &x in rot {
                    self.f32(x);
                }
            }
        }
        for k in 0..3 {
            self.floats(values.iter().map(|v| v.2[k]));
        }
    }
}

/// Writes the instances reachable from the roots, as a place or a model.
pub fn write(dom: &Dom) -> Result<Vec<u8>, String> {
    // A property Roblox once saved as a string and now saves as a shared
    // one, as `Tags` is, can meet both ways in one place: a 2019 world put
    // into today's template. One column holds one type, so the fewer take
    // the type of the more; the bytes are the same either way.
    if let Some(fixed) = one_string_type(dom) {
        return write(&fixed);
    }
    // Referents in depth-first order from the roots.
    let mut order = Vec::new();
    let mut stack: Vec<usize> = dom.roots.iter().rev().copied().collect();
    while let Some(i) = stack.pop() {
        order.push(i);
        stack.extend(dom.instances[i].children.iter().rev());
    }
    let mut referent = vec![-1i32; dom.instances.len()];
    for (r, &i) in order.iter().enumerate() {
        referent[i] = r as i32;
    }
    let ref_of = |i: Option<usize>| i.map_or(-1, |i| referent[i]);

    // Classes, sorted by name, each with its instances in referent order.
    let mut classes: Vec<(String, Vec<usize>)> = Vec::new();
    {
        let mut by: std::collections::BTreeMap<&str, Vec<usize>> = Default::default();
        for &i in &order {
            by.entry(&dom.instances[i].class).or_default().push(i);
        }
        for (k, v) in by {
            classes.push((k.to_string(), v));
        }
    }

    // Shared strings in the order first used.
    let mut shared: Vec<usize> = Vec::new();
    let mut shared_at: std::collections::HashMap<usize, u32> = Default::default();
    for &i in &order {
        for (_, v) in &dom.instances[i].props {
            if let Value::SharedString(s) = v
                && !shared_at.contains_key(s)
            {
                shared_at.insert(*s, shared.len() as u32);
                shared.push(*s);
            }
        }
    }

    // An instance that sets no SharedString its class has gives the empty
    // string: one the file holds already, or a new one.
    if !shared.is_empty() {
        let empty = shared
            .iter()
            .position(|&s| dom.shared.get(s).is_some_and(|(_, t)| t.is_empty()));
        let at = empty.unwrap_or_else(|| {
            shared.push(usize::MAX);
            shared.len() - 1
        });
        shared_at.insert(usize::MAX, at as u32);
    }

    let mut file = Vec::new();
    file.extend_from_slice(MAGIC);
    file.extend_from_slice(&0u16.to_le_bytes());
    file.extend_from_slice(&(classes.len() as i32).to_le_bytes());
    file.extend_from_slice(&(order.len() as i32).to_le_bytes());
    file.extend_from_slice(&[0; 8]);

    if !dom.meta.is_empty() {
        let mut c = Out::default();
        c.u32(dom.meta.len() as u32);
        for (k, v) in &dom.meta {
            c.string(k.as_bytes());
            c.string(v.as_bytes());
        }
        chunk(&mut file, b"META", &c.0);
    }
    if !shared.is_empty() {
        let mut c = Out::default();
        c.u32(0);
        c.u32(shared.len() as u32);
        for &s in &shared {
            // A SharedString an instance did not set is the empty string,
            // whose MD5 is d41d8cd9...
            const EMPTY: [u8; 16] = [
                0xd4, 0x1d, 0x8c, 0xd9, 0x8f, 0x00, 0xb2, 0x04, 0xe9, 0x80, 0x09, 0x98, 0xec, 0xf8,
                0x42, 0x7e,
            ];
            match dom.shared.get(s) {
                Some((hash, text)) => {
                    c.0.extend_from_slice(hash);
                    c.string(text);
                }
                None => {
                    c.0.extend_from_slice(&EMPTY);
                    c.string(b"");
                }
            }
        }
        chunk(&mut file, b"SSTR", &c.0);
    }
    for (id, (class, list)) in classes.iter().enumerate() {
        let service = list.iter().any(|&i| dom.instances[i].service);
        let mut c = Out::default();
        c.u32(id as u32);
        c.string(class.as_bytes());
        c.u8(service as u8);
        c.u32(list.len() as u32);
        let refs: Vec<i32> = list.iter().map(|&i| referent[i]).collect();
        c.referents(&refs);
        if service {
            for _ in list {
                c.u8(1);
            }
        }
        chunk(&mut file, b"INST", &c.0);
    }
    for (id, (class, list)) in classes.iter().enumerate() {
        // Every instance of a class gives every property any of them has;
        // one that has none gives the type's plain value.
        let mut names: Vec<(&str, u8)> = Vec::new();
        for &i in list {
            for (name, v) in &dom.instances[i].props {
                match names.iter().find(|(n, _)| n == name) {
                    Some((_, t)) if *t != v.type_id() => {
                        return Err(format!(
                            "{class}.{name} holds values of two types in one file"
                        ));
                    }
                    Some(_) => {}
                    None => names.push((name, v.type_id())),
                }
            }
        }
        for (name, ty) in names {
            let plain = Value::plain_for(name, ty);
            let values: Vec<&Value> = list
                .iter()
                .map(|&i| {
                    dom.instances[i]
                        .props
                        .iter()
                        .find(|(n, _)| n == name)
                        .map_or(&plain, |(_, v)| v)
                })
                .collect();
            let mut c = Out::default();
            c.u32(id as u32);
            c.string(name.as_bytes());
            c.u8(ty);
            write_values(&mut c, ty, &values, &ref_of, &shared_at);
            chunk(&mut file, b"PROP", &c.0);
        }
    }
    // Parents, each instance after its children, as Studio writes them.
    let mut c = Out::default();
    c.u8(0);
    c.u32(order.len() as u32);
    let mut pairs: Vec<(i32, i32)> = Vec::with_capacity(order.len());
    fn post(dom: &Dom, i: usize, referent: &[i32], out: &mut Vec<(i32, i32)>) {
        for &child in &dom.instances[i].children {
            post(dom, child, referent, out);
        }
        out.push((
            referent[i],
            dom.instances[i].parent.map_or(-1, |p| referent[p]),
        ));
    }
    for &r in &dom.roots {
        post(dom, r, &referent, &mut pairs);
        // A root's parent is no instance, whatever its `parent` says.
        let last = pairs.len() - 1;
        pairs[last].1 = -1;
    }
    let children: Vec<i32> = pairs.iter().map(|p| p.0).collect();
    let parents: Vec<i32> = pairs.iter().map(|p| p.1).collect();
    c.referents(&children);
    c.referents(&parents);
    chunk(&mut file, b"PRNT", &c.0);
    // END is never compressed.
    file.extend_from_slice(b"END\0");
    file.extend_from_slice(&0u32.to_le_bytes());
    file.extend_from_slice(&9u32.to_le_bytes());
    file.extend_from_slice(&[0; 4]);
    file.extend_from_slice(b"</roblox>");
    Ok(file)
}

fn chunk(file: &mut Vec<u8>, name: &[u8; 4], body: &[u8]) {
    let packed = lz4::compress(body);
    file.extend_from_slice(name);
    if packed.len() < body.len() {
        file.extend_from_slice(&(packed.len() as u32).to_le_bytes());
        file.extend_from_slice(&(body.len() as u32).to_le_bytes());
        file.extend_from_slice(&[0; 4]);
        file.extend_from_slice(&packed);
    } else {
        file.extend_from_slice(&0u32.to_le_bytes());
        file.extend_from_slice(&(body.len() as u32).to_le_bytes());
        file.extend_from_slice(&[0; 4]);
        file.extend_from_slice(body);
    }
}

fn write_values(
    c: &mut Out,
    ty: u8,
    values: &[&Value],
    ref_of: &dyn Fn(Option<usize>) -> i32,
    shared_at: &std::collections::HashMap<usize, u32>,
) {
    use Value as V;
    // Each arm reads the values of its own type; `plain` gave the rest.
    macro_rules! each {
        ($p:pat => $e:expr) => {
            values.iter().map(|v| match v {
                $p => $e,
                _ => unreachable!("one type per property"),
            })
        };
    }
    match ty {
        0x01 | 0x1D | 0x82 => {
            for v in values {
                match v {
                    V::String(s) | V::Bytecode(s) | V::Stored(s) => c.string(s),
                    _ => unreachable!(),
                }
            }
        }
        0x02 => c.0.extend(each!(V::Bool(b) => *b as u8)),
        0x03 => c.i32s(each!(V::Int32(x) => *x)),
        0x04 => c.floats(each!(V::Float32(x) => *x)),
        0x05 => {
            for x in each!(V::Float64(x) => *x) {
                c.0.extend_from_slice(&x.to_le_bytes());
            }
        }
        0x06 => {
            c.floats(each!(V::UDim(s, _) => *s));
            c.i32s(each!(V::UDim(_, o) => *o));
        }
        0x07 => {
            c.floats(each!(V::UDim2(s, _) => s[0]));
            c.floats(each!(V::UDim2(s, _) => s[1]));
            c.i32s(each!(V::UDim2(_, o) => o[0]));
            c.i32s(each!(V::UDim2(_, o) => o[1]));
        }
        0x08 => {
            for r in each!(V::Ray(r) => r) {
                for &x in r {
                    c.f32(x);
                }
            }
        }
        0x09 => c.0.extend(each!(V::Faces(x) => *x)),
        0x0A => c.0.extend(each!(V::Axes(x) => *x)),
        0x0B => c.u32s(each!(V::BrickColor(x) => *x)),
        0x0C => {
            for k in 0..3 {
                c.floats(each!(V::Color3(x) => x[k]));
            }
        }
        0x0D => {
            for k in 0..2 {
                c.floats(each!(V::Vector2(x) => x[k]));
            }
        }
        0x0E => {
            for k in 0..3 {
                c.floats(each!(V::Vector3(x) => x[k]));
            }
        }
        0x10 => {
            let frames: Vec<_> = each!(V::CFrame { rot, id, pos } => (*rot, *id, *pos)).collect();
            c.cframes(&frames);
        }
        0x12 => c.u32s(each!(V::Enum(x) => *x)),
        0x13 => {
            let refs: Vec<i32> = each!(V::Ref(r) => ref_of(*r)).collect();
            c.referents(&refs);
        }
        0x14 => {
            for v in each!(V::Vector3int16(v) => v) {
                for &x in v {
                    c.u16(x as u16);
                }
            }
        }
        0x15 | 0x16 => {
            let width = if ty == 0x15 { 3 } else { 5 };
            for keys in each!(V::NumberSequence(k) | V::ColorSequence(k) => k) {
                c.u32((keys.len() / width) as u32);
                for &x in keys {
                    c.f32(x);
                }
            }
        }
        0x17 => {
            for (a, b) in each!(V::NumberRange(a, b) => (*a, *b)) {
                c.f32(a);
                c.f32(b);
            }
        }
        0x18 => {
            for k in 0..4 {
                c.floats(each!(V::Rect(x) => x[k]));
            }
        }
        0x19 => {
            for (flags, vals) in each!(V::PhysicalProperties { flags, values } => (*flags, values))
            {
                c.u8(flags);
                for &x in vals {
                    c.f32(x);
                }
            }
        }
        0x1A => {
            for k in 0..3 {
                c.0.extend(each!(V::Color3uint8(x) => x[k]));
            }
        }
        0x1B => c.i64s(each!(V::Int64(x) => *x)),
        0x1C => c.u32s(each!(V::SharedString(s) => shared_at[s])),
        0x1E => {
            c.u8(0x10);
            let identity = ([1., 0., 0., 0., 1., 0., 0., 0., 1.], 2u8, [0f32; 3]);
            let frames: Vec<_> = each!(V::OptionalCFrame(f) => f.unwrap_or(identity)).collect();
            c.cframes(&frames);
            c.u8(0x02);
            c.0.extend(each!(V::OptionalCFrame(f) => f.is_some() as u8));
        }
        0x1F => {
            let ids: Vec<[u8; 16]> = each!(V::UniqueId(x) => *x).collect();
            c.interleaved(&ids);
        }
        0x20 => {
            for (family, weight, style, cached) in each!(V::Font { family, weight, style, cached } => (family, *weight, *style, cached))
            {
                c.string(family);
                c.u16(weight);
                c.u8(style);
                c.string(cached);
            }
        }
        0x21 => c.i64s(each!(V::SecurityCapabilities(x) => *x)),
        0x22 => {
            use super::Content as C;
            c.i32s(
                each!(V::Content(x) => match x { C::None => 0, C::Uri(_) => 1, C::Object(_) => 2 }),
            );
            let uris: Vec<&Vec<u8>> = values
                .iter()
                .filter_map(|v| match v {
                    V::Content(C::Uri(u)) => Some(u),
                    _ => None,
                })
                .collect();
            c.u32(uris.len() as u32);
            for u in uris {
                c.string(u);
            }
            let objects: Vec<i32> = values
                .iter()
                .filter_map(|v| match v {
                    V::Content(C::Object(o)) => Some(ref_of(*o)),
                    _ => None,
                })
                .collect();
            c.u32(objects.len() as u32);
            c.referents(&objects);
            c.u32(0);
        }
        0x23 => {
            for raw in each!(V::AssetContentMap(raw) => raw) {
                c.0.extend_from_slice(raw);
            }
        }
        _ => unreachable!("type_id gives only the types above"),
    }
}

/// The place with each property that holds both strings and shared strings
/// across one class's instances given one of the two, the one more of them
/// hold; `None` when none does.
fn one_string_type(dom: &Dom) -> Option<Dom> {
    use std::collections::HashMap;
    let mut counts: HashMap<(&str, &str), (usize, usize)> = HashMap::new();
    for inst in &dom.instances {
        for (name, v) in &inst.props {
            let c = counts.entry((&inst.class, name)).or_default();
            match v {
                Value::String(_) => c.0 += 1,
                Value::SharedString(_) => c.1 += 1,
                _ => {}
            }
        }
    }
    let mixed: HashMap<(String, String), bool> = counts
        .into_iter()
        .filter(|(_, (a, b))| *a > 0 && *b > 0)
        .map(|((class, name), (a, b))| ((class.to_string(), name.to_string()), b > a))
        .collect();
    if mixed.is_empty() {
        return None;
    }
    let mut out = dom.clone();
    for i in 0..out.instances.len() {
        let class = out.instances[i].class.clone();
        for p in 0..out.instances[i].props.len() {
            let name = out.instances[i].props[p].0.clone();
            let Some(&shared) = mixed.get(&(class.clone(), name)) else {
                continue;
            };
            let value = match &out.instances[i].props[p].1 {
                Value::String(bytes) if shared => {
                    // Hashed as rbx-dom hashes a shared string, the first 16
                    // bytes of its BLAKE3, which Roblox reads from Rojo's files.
                    let hash: [u8; 16] = crate::archive::blake3(bytes)[..16].try_into().unwrap();
                    out.shared.push((hash, bytes.clone()));
                    Value::SharedString(out.shared.len() - 1)
                }
                Value::SharedString(s) if !shared => Value::String(out.shared[*s].1.clone()),
                _ => continue,
            };
            out.instances[i].props[p].1 = value;
        }
    }
    Some(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_spec_examples() {
        // binary.md's own examples, one per encoding.
        let mut c = Out::default();
        c.floats([1.0f32, 3.0].into_iter());
        c.i32s([2, 4].into_iter());
        assert_eq!(
            c.0,
            [0x7f, 0x80, 0x00, 0x80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 8]
        );
        let mut c = Out::default();
        c.floats([1f32, -1.].into_iter());
        c.floats([2f32, -2.].into_iter());
        c.floats([3f32, -3.].into_iter());
        assert_eq!(
            c.0,
            [
                0x7F, 0x7F, 0, 0, 0, 0, 0, 1, 0x80, 0x80, 0, 0, 0, 0, 0, 1, 0x80, 0x80, 0x80, 0x80,
                0, 0, 0, 1
            ]
        );
        let mut c = Out::default();
        c.u32s([1004u32, 37, 1010].into_iter());
        assert_eq!(c.0, [0, 0, 0, 0, 0, 0, 3, 0, 3, 0xEC, 0x25, 0xF2]);
        let mut c = Out::default();
        c.floats([-0.15625f32].into_iter());
        assert_eq!(c.0, [0x7c, 0x40, 0x00, 0x01]);
        let mut c = Out::default();
        c.referents(&[1619, 1620, 1624]);
        let mut b = Bytes {
            data: &c.0,
            at: 0,
            chunk: "test",
        };
        assert_eq!(b.referents(3).unwrap(), [1619, 1620, 1624]);
    }

    #[test]
    fn special_rotations() {
        // 0x02 is no turn; 0x14 is 180 degrees about Y; 0x0a is 90 about Z.
        assert_eq!(
            special_rotation(0x02).unwrap(),
            [1., 0., 0., 0., 1., 0., 0., 0., 1.]
        );
        assert_eq!(
            special_rotation(0x14).unwrap(),
            [-1., 0., 0., 0., 1., 0., 0., 0., -1.]
        );
        assert_eq!(
            special_rotation(0x0a).unwrap(),
            [0., -1., 0., 1., 0., 0., 0., 0., 1.]
        );
        let ids: Vec<u8> = (0..=0x24)
            .filter(|&i| special_rotation(i).is_some())
            .collect();
        assert_eq!(ids.len(), 24);
    }

    #[test]
    fn one_property_one_string_type() {
        // A 2019 world's Camera.Tags is a String, today's template's a
        // SharedString: in one file, the one more of them hold.
        let mut dom = Dom::default();
        for (name, shared) in [("A", false), ("B", true), ("C", true)] {
            let mut cam = Instance::new("Camera", name);
            let tags = if shared {
                dom.shared.push(([0; 16], b"x".to_vec()));
                Value::SharedString(dom.shared.len() - 1)
            } else {
                Value::String(b"y".to_vec())
            };
            cam.set("Tags", tags);
            dom.add(cam, None);
        }
        let back = Dom::read(&write(&dom).unwrap()).unwrap();
        let tags: Vec<_> = back
            .instances
            .iter()
            .map(|i| match i.get("Tags") {
                Some(Value::SharedString(s)) => back.shared[*s].1.clone(),
                _ => panic!("not one type"),
            })
            .collect();
        assert_eq!(tags, [b"y".to_vec(), b"x".to_vec(), b"x".to_vec()]);
    }

    #[test]
    fn one_name_for_an_asset() {
        // An older model's MeshPart holds `MeshId`, a newer one's
        // `MeshContent`, and Studio opens no file whose two differ.
        let link = |s: &str| Value::Content(crate::place::Content::Uri(s.into()));
        let mut dom = Dom::default();
        let mut old = Instance::new("MeshPart", "Old");
        old.set("MeshId", Value::String(b"rbxassetid://1".to_vec()));
        old.set("TextureID", Value::String(Vec::new()));
        let mut new = Instance::new("MeshPart", "New");
        new.set("MeshContent", link("rbxassetid://2"));
        new.set("TextureContent", link("rbxassetid://3"));
        // One that holds both keeps the one that says something.
        let mut both = Instance::new("MeshPart", "Both");
        both.set("MeshId", Value::String(b"rbxassetid://4".to_vec()));
        both.set("MeshContent", Value::Content(crate::place::Content::None));
        // A class that holds the older name alone keeps it.
        let mut sound = Instance::new("Sound", "Sound");
        sound.set("SoundId", Value::String(b"rbxassetid://5".to_vec()));
        for i in [old, new, both, sound] {
            dom.add(i, None);
        }
        let back = Dom::read(&dom.write().unwrap()).unwrap();
        let get = |k: usize, n: &str| back.instances[k].get(n).cloned();
        for (k, mesh) in ["1", "2", "4"].iter().enumerate() {
            assert_eq!(
                get(k, "MeshContent"),
                Some(link(&format!("rbxassetid://{mesh}")))
            );
            assert_eq!(get(k, "MeshId"), None);
            assert_eq!(get(k, "TextureID"), None);
        }
        assert_eq!(get(1, "TextureContent"), Some(link("rbxassetid://3")));
        assert_eq!(
            get(3, "SoundId"),
            Some(Value::String(b"rbxassetid://5".to_vec()))
        );
    }
}
