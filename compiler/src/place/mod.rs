//! Roblox place and model files, read and written by Rivet itself: the
//! binary format (`binary.rs`) with its LZ4 (`lz4.rs`) and Zstandard
//! (`zstd.rs`) chunks, and the tree of instances they hold (`Dom`).
//!
//! `rivet place` builds its place and model with this, and puts Rivet's
//! folders into a template place saved by Studio (`project.rs`).

pub mod binary;
pub mod lz4;
pub mod rojo;
pub mod xml;
pub mod zstd;

/// The instances of one file, as a tree.
#[derive(Default, Clone)]
pub struct Dom {
    pub instances: Vec<Instance>,
    /// Instances with no parent: in a place, the services and other children
    /// of the DataModel; in a model, the instances it holds.
    pub roots: Vec<usize>,
    pub meta: Vec<(String, String)>,
    /// The file's shared strings: an MD5 hash, kept as read, and the bytes.
    pub shared: Vec<([u8; 16], Vec<u8>)>,
}

#[derive(Clone)]
pub struct Instance {
    pub class: String,
    /// Marked as a service in the file, so Roblox makes no second copy.
    pub service: bool,
    /// Properties by the name the file gives them, which is not always the
    /// name a script reads: `BasePart.Size` is saved as `size`.
    pub props: Vec<(String, Value)>,
    pub parent: Option<usize>,
    pub children: Vec<usize>,
}

/// A CFrame as the file holds it: the rotation's nine numbers row by row,
/// the id byte it was saved with (0 for nine numbers), and the position.
pub type Frame = ([f32; 9], u8, [f32; 3]);

/// A property's value, one case per type the format has. Floats are kept as
/// the file holds them, so a file read and written again keeps every bit.
#[derive(Clone, Debug, PartialEq)]
pub enum Value {
    String(Vec<u8>),
    Bool(bool),
    Int32(i32),
    Float32(f32),
    Float64(f64),
    UDim(f32, i32),
    UDim2([f32; 2], [i32; 2]),
    Ray([f32; 6]),
    Faces(u8),
    Axes(u8),
    BrickColor(u32),
    Color3([f32; 3]),
    Vector2([f32; 2]),
    Vector3([f32; 3]),
    /// The rotation's nine numbers, row by row, the id byte it was saved
    /// with (0 for nine numbers), and the position.
    CFrame {
        rot: [f32; 9],
        id: u8,
        pos: [f32; 3],
    },
    Enum(u32),
    /// Another instance of the file, by index; `None` is no instance.
    Ref(Option<usize>),
    Vector3int16([i16; 3]),
    /// Keypoints, three numbers each: time, value, envelope.
    NumberSequence(Vec<f32>),
    /// Keypoints, five numbers each: time, r, g, b, envelope.
    ColorSequence(Vec<f32>),
    NumberRange(f32, f32),
    Rect([f32; 4]),
    PhysicalProperties {
        flags: u8,
        values: Vec<f32>,
    },
    Color3uint8([u8; 3]),
    Int64(i64),
    /// An index into `Dom::shared`.
    SharedString(usize),
    Bytecode(Vec<u8>),
    OptionalCFrame(Option<Frame>),
    UniqueId([u8; 16]),
    Font {
        family: Vec<u8>,
        weight: u16,
        style: u8,
        cached: Vec<u8>,
    },
    SecurityCapabilities(i64),
    Content(Content),
    /// Kept as the file's bytes: Rivet never reads inside one.
    AssetContentMap(Vec<u8>),
    /// Type 0x82: a value kept outside the place, such as a script's
    /// `Source` in a Roblox Archive, named by a digest. Kept as its bytes.
    Stored(Vec<u8>),
}

#[derive(Clone, Debug, PartialEq)]
pub enum Content {
    None,
    Uri(Vec<u8>),
    Object(Option<usize>),
}

impl Value {
    /// The format's id for this value's type.
    pub fn type_id(&self) -> u8 {
        match self {
            Value::String(_) => 0x01,
            Value::Bool(_) => 0x02,
            Value::Int32(_) => 0x03,
            Value::Float32(_) => 0x04,
            Value::Float64(_) => 0x05,
            Value::UDim(..) => 0x06,
            Value::UDim2(..) => 0x07,
            Value::Ray(_) => 0x08,
            Value::Faces(_) => 0x09,
            Value::Axes(_) => 0x0A,
            Value::BrickColor(_) => 0x0B,
            Value::Color3(_) => 0x0C,
            Value::Vector2(_) => 0x0D,
            Value::Vector3(_) => 0x0E,
            Value::CFrame { .. } => 0x10,
            Value::Enum(_) => 0x12,
            Value::Ref(_) => 0x13,
            Value::Vector3int16(_) => 0x14,
            Value::NumberSequence(_) => 0x15,
            Value::ColorSequence(_) => 0x16,
            Value::NumberRange(..) => 0x17,
            Value::Rect(_) => 0x18,
            Value::PhysicalProperties { .. } => 0x19,
            Value::Color3uint8(_) => 0x1A,
            Value::Int64(_) => 0x1B,
            Value::SharedString(_) => 0x1C,
            Value::Bytecode(_) => 0x1D,
            Value::OptionalCFrame(_) => 0x1E,
            Value::UniqueId(_) => 0x1F,
            Value::Font { .. } => 0x20,
            Value::SecurityCapabilities(_) => 0x21,
            Value::Content(_) => 0x22,
            Value::AssetContentMap(_) => 0x23,
            Value::Stored(_) => 0x82,
        }
    }

    /// What an instance gives for a property it does not set: Roblox's
    /// default where it is not the type's plain value, as rbx-dom's
    /// reflection database has it, otherwise the plain value.
    pub fn plain_for(name: &str, type_id: u8) -> Value {
        match (name, type_id) {
            ("SourceAssetId", 0x1B) => Value::Int64(-1),
            _ => Value::plain(type_id),
        }
    }

    /// The plain value of a type: what an instance gives for a property it
    /// does not set, when others of its class in the file do. Zero, empty,
    /// false or nothing.
    pub fn plain(type_id: u8) -> Value {
        const IDENTITY: [f32; 9] = [1., 0., 0., 0., 1., 0., 0., 0., 1.];
        match type_id {
            0x01 => Value::String(Vec::new()),
            0x02 => Value::Bool(false),
            0x03 => Value::Int32(0),
            0x04 => Value::Float32(0.),
            0x05 => Value::Float64(0.),
            0x06 => Value::UDim(0., 0),
            0x07 => Value::UDim2([0.; 2], [0; 2]),
            0x08 => Value::Ray([0.; 6]),
            0x09 => Value::Faces(0),
            0x0A => Value::Axes(0),
            0x0B => Value::BrickColor(194),
            0x0C => Value::Color3([0.; 3]),
            0x0D => Value::Vector2([0.; 2]),
            0x0E => Value::Vector3([0.; 3]),
            0x10 => Value::CFrame {
                rot: IDENTITY,
                id: 2,
                pos: [0.; 3],
            },
            0x12 => Value::Enum(0),
            0x13 => Value::Ref(None),
            0x14 => Value::Vector3int16([0; 3]),
            0x15 => Value::NumberSequence(vec![0., 0., 0., 1., 0., 0.]),
            0x16 => Value::ColorSequence(vec![0., 1., 1., 1., 0., 1., 1., 1., 1., 0.]),
            0x17 => Value::NumberRange(0., 0.),
            0x18 => Value::Rect([0.; 4]),
            0x19 => Value::PhysicalProperties {
                flags: 0,
                values: Vec::new(),
            },
            0x1A => Value::Color3uint8([0; 3]),
            0x1B => Value::Int64(0),
            0x1C => Value::SharedString(usize::MAX),
            0x1D => Value::Bytecode(Vec::new()),
            0x1E => Value::OptionalCFrame(None),
            0x1F => Value::UniqueId([0; 16]),
            0x20 => Value::Font {
                family: b"rbxasset://fonts/families/SourceSansPro.json".to_vec(),
                weight: 400,
                style: 0,
                cached: Vec::new(),
            },
            0x21 => Value::SecurityCapabilities(0),
            0x22 => Value::Content(Content::None),
            0x23 => Value::AssetContentMap(vec![2, 0, 0, 0, 0, 0, 0, 0, 0]),
            _ => Value::Stored(Vec::new()),
        }
    }
}

impl Instance {
    pub fn new(class: &str, name: &str) -> Instance {
        Instance {
            class: class.to_string(),
            service: false,
            props: vec![("Name".into(), Value::String(name.as_bytes().to_vec()))],
            parent: None,
            children: Vec::new(),
        }
    }

    pub fn get(&self, prop: &str) -> Option<&Value> {
        self.props.iter().find(|(n, _)| n == prop).map(|(_, v)| v)
    }

    pub fn set(&mut self, prop: &str, value: Value) {
        match self.props.iter_mut().find(|(n, _)| n == prop) {
            Some(slot) => slot.1 = value,
            None => self.props.push((prop.to_string(), value)),
        }
    }

    pub fn name(&self) -> String {
        match self.get("Name") {
            Some(Value::String(s)) => String::from_utf8_lossy(s).into_owned(),
            _ => self.class.clone(),
        }
    }
}

/// The older names a file may hold an asset's `Content` property under, whose
/// value is the asset's link alone: `MeshId` for `MeshContent`. Asked of Roblox
/// 0.751.0.7511598 on 2026-12-24: setting the older sets the newer.
fn older_names(new: &str) -> Vec<String> {
    let odd = match new {
        "AudioContent" => &["SoundId", "Asset"][..],
        "HSRContent" => &["HSRAssetId"],
        "SkyboxBackContent" => &["SkyboxBk"],
        "SkyboxDownContent" => &["SkyboxDn"],
        "SkyboxFrontContent" => &["SkyboxFt"],
        "SkyboxLeftContent" => &["SkyboxLf"],
        "SkyboxRightContent" => &["SkyboxRt"],
        // A ShirtGraphic's.
        "TextureContent" => &["Graphic"],
        _ => &[],
    };
    let base = new.strip_suffix("Content").unwrap_or(new);
    ["", "Id", "ID"]
        .iter()
        .map(|end| format!("{base}{end}"))
        .chain(odd.iter().map(|o| o.to_string()))
        .filter(|o| rojo::is_link(o))
        .collect()
}

impl Dom {
    /// Reads a binary place or model file.
    pub fn read(data: &[u8]) -> Result<Dom, String> {
        binary::read(data)
    }

    /// Writes the instances reachable from the roots as a binary file.
    pub fn write(&self) -> Result<Vec<u8>, String> {
        let typed = self.one_string_type();
        let dom = typed.as_ref().unwrap_or(self);
        let named = dom.one_content_name();
        binary::write(named.as_ref().unwrap_or(dom))
    }

    /// A copy whose instances of one class name an asset one way, when they
    /// don't: a model saved by an older Studio holds a mesh part's mesh as
    /// `MeshId`, a string, and one by a newer Studio as `MeshContent`. A place
    /// file holds each property for all of a class, so each part would hold
    /// both, the other one empty, and Studio opens no file whose two differ.
    /// The newer name holds all the older one can.
    fn one_content_name(&self) -> Option<Dom> {
        type Names<'a> = std::collections::HashSet<(&'a str, &'a str)>;
        let (mut new, mut old): (Names, Names) = Default::default();
        for i in &self.instances {
            for (n, v) in &i.props {
                match v {
                    Value::Content(_) => new.insert((&i.class, n)),
                    Value::String(_) => old.insert((&i.class, n)),
                    _ => continue,
                };
            }
        }
        // Each class's older name with the newer one that stands for it.
        let both: std::collections::HashMap<(String, String), String> = new
            .iter()
            .flat_map(|&(class, n)| older_names(n).into_iter().map(move |o| (class, o, n)))
            .filter(|(class, o, _)| old.contains(&(*class, o.as_str())))
            .map(|(class, o, n)| ((class.to_string(), o), n.to_string()))
            .collect();
        if both.is_empty() {
            return None;
        }
        let mut out = self.clone();
        for i in &mut out.instances {
            for k in (0..i.props.len()).rev() {
                let Value::String(link) = &i.props[k].1 else {
                    continue;
                };
                let Some(n) = both.get(&(i.class.clone(), i.props[k].0.clone())) else {
                    continue;
                };
                let link = if link.is_empty() {
                    Value::Content(Content::None)
                } else {
                    Value::Content(Content::Uri(link.clone()))
                };
                match i.get(n) {
                    None => i.props[k] = (n.clone(), link),
                    Some(Value::Content(Content::None)) => {
                        i.props.remove(k);
                        i.set(n, link);
                    }
                    Some(_) => {
                        i.props.remove(k);
                    }
                }
            }
        }
        Some(out)
    }

    /// A copy whose properties of one class hold strings of one type, when
    /// they don't: models saved by different Studios hold `Tags` as a string
    /// or as a shared string, and a place file holds one type a property.
    /// Each shared string goes in as a plain string where any of the class's
    /// is one, the older form, which Roblox still reads.
    fn one_string_type(&self) -> Option<Dom> {
        let mut plain: std::collections::HashSet<(&str, &str)> = Default::default();
        for i in &self.instances {
            for (n, v) in &i.props {
                if matches!(v, Value::String(_)) {
                    plain.insert((i.class.as_str(), n.as_str()));
                }
            }
        }
        let mixed = self.instances.iter().any(|i| {
            i.props.iter().any(|(n, v)| {
                matches!(v, Value::SharedString(_))
                    && plain.contains(&(i.class.as_str(), n.as_str()))
            })
        });
        if !mixed {
            return None;
        }
        let shared: std::collections::HashSet<(String, String)> = plain
            .into_iter()
            .map(|(c, n)| (c.to_string(), n.to_string()))
            .collect();
        let mut out = self.clone();
        for k in 0..out.instances.len() {
            for j in 0..out.instances[k].props.len() {
                let (n, v) = &out.instances[k].props[j];
                if let Value::SharedString(at) = v
                    && shared.contains(&(out.instances[k].class.clone(), n.clone()))
                {
                    let bytes = out
                        .shared
                        .get(*at)
                        .map(|(_, b)| b.clone())
                        .unwrap_or_default();
                    out.instances[k].props[j].1 = Value::String(bytes);
                }
            }
        }
        Some(out)
    }

    /// Adds an instance under `parent`, or as a root, after its siblings.
    pub fn add(&mut self, mut instance: Instance, parent: Option<usize>) -> usize {
        let i = self.instances.len();
        instance.parent = parent;
        self.instances.push(instance);
        match parent {
            Some(p) => self.instances[p].children.push(i),
            None => self.roots.push(i),
        }
        i
    }

    /// Takes an instance and everything in it out of the tree. Their slots
    /// stay, unreachable, so no index changes; a writer leaves them out, and
    /// any property naming one of them is written as no instance.
    pub fn remove(&mut self, i: usize) {
        match self.instances[i].parent.take() {
            Some(p) => self.instances[p].children.retain(|&c| c != i),
            None => self.roots.retain(|&r| r != i),
        }
        let mut stack = vec![i];
        let mut gone = std::collections::HashSet::new();
        while let Some(at) = stack.pop() {
            gone.insert(at);
            stack.extend(self.instances[at].children.iter().copied());
        }
        for inst in self.instances.iter_mut() {
            for (_, v) in inst.props.iter_mut() {
                match v {
                    Value::Ref(Some(r)) | Value::Content(Content::Object(Some(r)))
                        if gone.contains(r) =>
                    {
                        *v = if matches!(v, Value::Ref(_)) {
                            Value::Ref(None)
                        } else {
                            Value::Content(Content::Object(None))
                        };
                    }
                    _ => {}
                }
            }
        }
    }

    /// Takes several instances, and everything in each, out of the tree at
    /// once, as `remove` does one: a single pass over the properties, where
    /// `remove` makes one for each.
    pub fn remove_all(&mut self, these: &[usize]) {
        let mut gone = std::collections::HashSet::new();
        for &i in these {
            if gone.contains(&i) {
                continue;
            }
            match self.instances[i].parent.take() {
                Some(p) => self.instances[p].children.retain(|&c| c != i),
                None => self.roots.retain(|&r| r != i),
            }
            let mut stack = vec![i];
            while let Some(at) = stack.pop() {
                gone.insert(at);
                stack.extend(self.instances[at].children.iter().copied());
            }
        }
        for inst in self.instances.iter_mut() {
            for (_, v) in inst.props.iter_mut() {
                match v {
                    Value::Ref(Some(r)) if gone.contains(r) => *v = Value::Ref(None),
                    Value::Content(Content::Object(Some(r))) if gone.contains(r) => {
                        *v = Value::Content(Content::Object(None))
                    }
                    _ => {}
                }
            }
        }
    }

    /// Moves an instance, and everything in it, under `parent`, after its
    /// new siblings.
    pub fn move_to(&mut self, i: usize, parent: usize) {
        match self.instances[i].parent.take() {
            Some(p) => self.instances[p].children.retain(|&c| c != i),
            None => self.roots.retain(|&r| r != i),
        }
        self.instances[i].parent = Some(parent);
        self.instances[parent].children.push(i);
    }

    /// The first child of `parent` (or root) with this name.
    pub fn child(&self, parent: Option<usize>, name: &str) -> Option<usize> {
        let list = match parent {
            Some(p) => &self.instances[p].children,
            None => &self.roots,
        };
        list.iter()
            .copied()
            .find(|&c| self.instances[c].name() == name)
    }

    /// The first child of `parent` (or root) of this class.
    pub fn child_of_class(&self, parent: Option<usize>, class: &str) -> Option<usize> {
        let list = match parent {
            Some(p) => &self.instances[p].children,
            None => &self.roots,
        };
        list.iter()
            .copied()
            .find(|&c| self.instances[c].class == class)
    }

    /// The service of this class at the top of a place, made if missing.
    pub fn service(&mut self, class: &str) -> usize {
        match self.child_of_class(None, class) {
            Some(s) => s,
            None => {
                let mut inst = Instance::new(class, class);
                inst.service = true;
                self.add(inst, None)
            }
        }
    }

    /// Copies `from`'s instance `i`, and everything in it, under `parent`.
    /// A property naming an instance inside the copy names the copy's own;
    /// one naming anything else is written as no instance. Shared strings
    /// come along.
    pub fn graft(&mut self, from: &Dom, i: usize, parent: Option<usize>) -> usize {
        let mut map = std::collections::HashMap::new();
        let mut stack = vec![(i, parent)];
        let mut made = Vec::new();
        while let Some((at, under)) = stack.pop() {
            let mut inst = from.instances[at].clone();
            inst.children.clear();
            let new = self.add(inst, under);
            map.insert(at, new);
            made.push(new);
            for &c in from.instances[at].children.iter().rev() {
                stack.push((c, Some(new)));
            }
        }
        let mut shared = std::collections::HashMap::new();
        for &m in &made {
            for (_, v) in self.instances[m].props.iter_mut() {
                match v {
                    Value::Ref(r) | Value::Content(Content::Object(r)) => {
                        *r = r.and_then(|r| map.get(&r).copied());
                    }
                    Value::SharedString(s) => {
                        let at = *shared.entry(*s).or_insert_with(|| {
                            self.shared.push(from.shared[*s].clone());
                            self.shared.len() - 1
                        });
                        *s = at;
                    }
                    _ => {}
                }
            }
        }
        map[&i]
    }

    /// The tree as text, one instance a line with its properties, for tests
    /// and for reading a file by eye.
    pub fn dump(&self) -> String {
        let mut out = String::new();
        for (k, v) in &self.meta {
            out.push_str(&format!("META {k}={v}\n"));
        }
        let mut stack: Vec<(usize, usize)> = self.roots.iter().rev().map(|&r| (r, 0)).collect();
        while let Some((i, depth)) = stack.pop() {
            let inst = &self.instances[i];
            let mut props: Vec<String> = inst
                .props
                .iter()
                .filter(|(n, _)| n != "Name")
                .map(|(n, v)| match v {
                    Value::String(s) if s.len() > 60 => format!("{n}=<{} bytes>", s.len()),
                    Value::String(s) => format!("{n}={:?}", String::from_utf8_lossy(s)),
                    Value::Ref(r) => format!(
                        "{n}=Ref({})",
                        r.map_or("none".into(), |r| self.instances[r].name())
                    ),
                    Value::SharedString(s) => format!(
                        "{n}=<shared {} bytes>",
                        self.shared.get(*s).map_or(0, |x| x.1.len())
                    ),
                    v => format!("{n}={v:?}"),
                })
                .collect();
            props.sort();
            out.push_str(&format!(
                "{}{} ({}{}) {}\n",
                "  ".repeat(depth),
                inst.name(),
                inst.class,
                if inst.service { ", service" } else { "" },
                props.join(" ")
            ));
            for &c in inst.children.iter().rev() {
                stack.push((c, depth + 1));
            }
        }
        out
    }
}
