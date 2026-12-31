//! A `.glb` file, glTF 2.0 with everything in one file, as far as Rivet reads
//! it: its nodes, how many triangles each shape has and how big it is, its
//! pictures, and its animations with their moments. The format:
//! <https://registry.khronos.org/glTF/specs/2.0/glTF-2.0.html>.

use crate::json::Json;

/// Four rows of four, as a point is multiplied: `m[row][column]`.
pub type Mat = [[f64; 4]; 4];

pub const SAME: Mat = [
    [1.0, 0.0, 0.0, 0.0],
    [0.0, 1.0, 0.0, 0.0],
    [0.0, 0.0, 1.0, 0.0],
    [0.0, 0.0, 0.0, 1.0],
];

pub fn times(a: &Mat, b: &Mat) -> Mat {
    let mut out = [[0.0; 4]; 4];
    for (r, row) in out.iter_mut().enumerate() {
        for (c, v) in row.iter_mut().enumerate() {
            *v = (0..4).map(|k| a[r][k] * b[k][c]).sum();
        }
    }
    out
}

/// The place, turn (x, y, z, w) and size of a node or a key, as one matrix.
pub fn placed(at: [f64; 3], turn: [f64; 4], size: [f64; 3]) -> Mat {
    let [x, y, z, w] = turn;
    let r = [
        [
            1.0 - 2.0 * (y * y + z * z),
            2.0 * (x * y - z * w),
            2.0 * (x * z + y * w),
        ],
        [
            2.0 * (x * y + z * w),
            1.0 - 2.0 * (x * x + z * z),
            2.0 * (y * z - x * w),
        ],
        [
            2.0 * (x * z - y * w),
            2.0 * (y * z + x * w),
            1.0 - 2.0 * (x * x + y * y),
        ],
    ];
    let mut m = SAME;
    for i in 0..3 {
        for k in 0..3 {
            m[i][k] = r[i][k] * size[k];
        }
        m[i][3] = at[i];
    }
    m
}

pub struct Node {
    pub name: String,
    pub children: Vec<usize>,
    pub at: [f64; 3],
    pub turn: [f64; 4],
    pub size: [f64; 3],
    /// Its place in its parent.
    pub local: Mat,
    pub mesh: Option<usize>,
    pub skin: Option<usize>,
    /// A camera or a light, which a model leaves out.
    pub other: bool,
}

/// One shape of a mesh, drawn with one material: one `MeshPart`.
#[derive(Clone)]
pub struct Shape {
    pub triangles: u64,
    pub low: [f64; 3],
    pub high: [f64; 3],
    pub material: Option<usize>,
    positions: usize,
    normals: Option<usize>,
    corners: Option<usize>,
}

/// A shape where it stands in the file, with all its faces.
pub struct Drawn {
    pub name: String,
    /// Which mesh it is of, and which of that mesh's shapes.
    pub shape: (usize, usize),
    pub material: Option<usize>,
    /// Each face's corners, counted against the clock from its front.
    pub faces: Vec<[[f64; 3]; 3]>,
    /// The way each face is lit, whichever way it looks: none when the file
    /// doesn't say.
    pub lit: Vec<[f64; 3]>,
}

/// A shape as it is uploaded: by itself, and turned and sized as `turned`
/// says where a part on Roblox can't be, such as one mirrored.
#[derive(Clone, PartialEq)]
pub struct Alone {
    pub mesh: usize,
    pub shape: usize,
    pub turned: Mat,
    pub skin: Option<usize>,
}

pub struct Mesh {
    pub name: String,
    pub shapes: Vec<Shape>,
}

pub struct Material {
    pub name: String,
    /// Its colour as a screen shows it, 0 to 1: a picture's tint, which few
    /// have.
    pub color: Option<[f64; 3]>,
    /// How much is seen through it, 0 to 1.
    pub clear: f64,
    /// Whether its picture has holes, as leaves on a card do.
    pub holes: bool,
    /// Whether the file wants its faces drawn from behind too.
    pub both_sides: bool,
    /// The pictures it shows, by their place in the file.
    pub pictures: Vec<usize>,
}

/// An animation: what each of its nodes does, and its moments.
pub struct Move {
    pub name: String,
    pub length: f64,
    /// Each named moment and when it comes, in seconds, in order.
    pub moments: Vec<(String, f64)>,
    channels: Vec<Channel>,
}

struct Channel {
    node: usize,
    path: Path,
    times: Vec<f64>,
    values: Vec<f64>,
    step: bool,
}

#[derive(Clone, Copy, PartialEq)]
enum Path {
    At,
    Turn,
    Size,
}

pub struct Glb {
    pub nodes: Vec<Node>,
    /// The nodes at the top of the scene.
    pub top: Vec<usize>,
    pub meshes: Vec<Mesh>,
    pub materials: Vec<Material>,
    /// Each picture's width and height; `None` for one that can't be read.
    pub pictures: Vec<Option<(u64, u64)>>,
    pub moves: Vec<Move>,
    /// Each skin's joints, as nodes.
    pub skins: Vec<Vec<usize>>,
    json: Json,
    bin: Vec<u8>,
}

fn int(j: Option<&Json>) -> Option<usize> {
    j.and_then(Json::num)
        .filter(|n| *n >= 0.0 && n.fract() == 0.0)
        .map(|n| n as usize)
}

fn floats<const N: usize>(j: Option<&Json>, usual: [f64; N]) -> [f64; N] {
    let Some(j) = j else { return usual };
    let mut out = usual;
    for (o, v) in out.iter_mut().zip(j.arr()) {
        *o = v.num().unwrap_or(*o);
    }
    out
}

impl Glb {
    pub fn read(bytes: &[u8]) -> Result<Glb, String> {
        let word = |at: usize| {
            bytes
                .get(at..at + 4)
                .map(|b| u32::from_le_bytes(b.try_into().unwrap()) as usize)
        };
        if bytes.get(..4) != Some(b"glTF") {
            return Err("it isn't a .glb file, whatever its name says".into());
        }
        if word(4) != Some(2) {
            return Err("it is an old kind of .glb; export it again as glTF 2.0".into());
        }
        let (mut json, mut bin) = (None, Vec::new());
        let mut at = 12;
        while let (Some(size), Some(kind)) = (word(at), word(at + 4)) {
            let data = bytes
                .get(at + 8..at + 8 + size)
                .ok_or("the file ends before it should: export or download it again")?;
            match kind {
                0x4E4F534A => {
                    let text = std::str::from_utf8(data).map_err(|e| e.to_string())?;
                    json = Some(crate::json::parse(text.trim_end())?);
                }
                0x004E4942 => bin = data.to_vec(),
                _ => {}
            }
            at += 8 + size;
        }
        let json = json.ok_or("the file ends before it should: export or download it again")?;
        for need in json.at("extensionsRequired").arr() {
            let need = need.str().unwrap_or("");
            // These change only how a surface looks, which Roblox does its own way.
            if !need.starts_with("KHR_materials_") && need != "KHR_texture_transform" {
                return Err(format!(
                    "it is packed with `{need}`, which Roblox can't open: export it again with compression off"
                ));
            }
        }
        let mut g = Glb {
            nodes: Vec::new(),
            top: Vec::new(),
            meshes: Vec::new(),
            materials: Vec::new(),
            pictures: Vec::new(),
            moves: Vec::new(),
            skins: Vec::new(),
            json,
            bin,
        };
        g.nodes()?;
        g.surfaces();
        g.shapes()?;
        g.skins = g
            .json
            .at("skins")
            .arr()
            .iter()
            .map(|s| {
                s.at("joints")
                    .arr()
                    .iter()
                    .filter_map(|j| int(Some(j)))
                    .filter(|j| *j < g.nodes.len())
                    .collect()
            })
            .collect();
        g.moves = g.read_moves()?;
        Ok(g)
    }

    fn nodes(&mut self) -> Result<(), String> {
        let count = self.json.at("nodes").arr().len();
        for (i, n) in self.json.at("nodes").arr().iter().enumerate() {
            let (at, turn, size, local) = match n.get("matrix") {
                Some(m) => {
                    // Column by column in the file.
                    let v: [f64; 16] = floats(Some(m), [0.0; 16]);
                    let mut local = SAME;
                    for (r, row) in local.iter_mut().enumerate() {
                        for (c, x) in row.iter_mut().enumerate() {
                            *x = v[c * 4 + r];
                        }
                    }
                    ([v[12], v[13], v[14]], [0.0, 0.0, 0.0, 1.0], [1.0; 3], local)
                }
                None => {
                    let at = floats(n.get("translation"), [0.0; 3]);
                    let turn = floats(n.get("rotation"), [0.0, 0.0, 0.0, 1.0]);
                    let size = floats(n.get("scale"), [1.0; 3]);
                    (at, turn, size, placed(at, turn, size))
                }
            };
            self.nodes.push(Node {
                name: n
                    .get_str("name")
                    .filter(|n| !n.is_empty())
                    .map_or_else(|| format!("Node{}", i + 1), str::to_string),
                children: n
                    .at("children")
                    .arr()
                    .iter()
                    .filter_map(|c| int(Some(c)))
                    .filter(|c| *c < count)
                    .collect(),
                at,
                turn,
                size,
                local,
                mesh: int(n.get("mesh")),
                skin: int(n.get("skin")),
                other: n.get("camera").is_some()
                    || n.at("extensions").get("KHR_lights_punctual").is_some(),
            });
        }
        let scene = int(self.json.get("scene")).unwrap_or(0);
        self.top = match self.json.at("scenes").arr().get(scene) {
            Some(s) => s
                .at("nodes")
                .arr()
                .iter()
                .filter_map(|c| int(Some(c)))
                .filter(|c| *c < count)
                .collect(),
            None => (0..count)
                .filter(|i| !self.nodes.iter().any(|n| n.children.contains(i)))
                .collect(),
        };
        // Each node under one parent at most, so walking them ends.
        let mut seen = vec![false; count];
        let mut stack = self.top.clone();
        while let Some(i) = stack.pop() {
            if std::mem::replace(&mut seen[i], true) {
                return Err(format!("`{}` is in it twice over", self.nodes[i].name));
            }
            stack.extend(&self.nodes[i].children);
        }
        Ok(())
    }

    fn surfaces(&mut self) {
        for (i, m) in self.json.at("materials").arr().iter().enumerate() {
            let pbr = m.at("pbrMetallicRoughness");
            let shown: Vec<usize> = [
                pbr.get("baseColorTexture"),
                pbr.get("metallicRoughnessTexture"),
                m.get("normalTexture"),
                m.get("emissiveTexture"),
            ]
            .into_iter()
            .flatten()
            .filter_map(|t| int(t.get("index")))
            .filter_map(|t| int(self.json.at("textures").arr().get(t)?.get("source")))
            .collect();
            // Kept in the file as light adds up; a screen's numbers are a curve of it.
            let factor = pbr.get("baseColorFactor");
            let [r, g, b, solid] = floats(factor, [1.0; 4]);
            let color = (pbr.get("baseColorTexture").is_none() || factor.is_some()).then(|| {
                [r, g, b].map(|c: f64| {
                    if c <= 0.0031308 {
                        c * 12.92
                    } else {
                        1.055 * c.powf(1.0 / 2.4) - 0.055
                    }
                })
            });
            self.materials.push(Material {
                name: m
                    .get_str("name")
                    .filter(|n| !n.is_empty())
                    .map_or_else(|| format!("Material{}", i + 1), str::to_string),
                color,
                clear: match m.get_str("alphaMode") {
                    Some("BLEND") => 1.0 - solid,
                    _ => 0.0,
                },
                holes: !shown.is_empty()
                    && matches!(m.get_str("alphaMode"), Some("BLEND" | "MASK")),
                both_sides: matches!(m.get("doubleSided"), Some(Json::Bool(true))),
                pictures: shown,
            });
        }
        let pictures = self.json.at("images").arr().iter().map(|p| {
            let view = int(p.get("bufferView"))?;
            super::picture_size(self.view(view)?)
        });
        self.pictures = pictures.collect();
    }

    fn shapes(&mut self) -> Result<(), String> {
        let mut meshes = Vec::new();
        for (i, m) in self.json.at("meshes").arr().iter().enumerate() {
            let name = m
                .get_str("name")
                .filter(|n| !n.is_empty())
                .map_or_else(|| format!("Mesh{}", i + 1), str::to_string);
            let mut shapes = Vec::new();
            for p in m.at("primitives").arr() {
                // Lines and points are nothing Roblox draws.
                if !matches!(int(p.get("mode")), None | Some(4)) {
                    continue;
                }
                let positions = int(p.at("attributes").get("POSITION"))
                    .ok_or_else(|| format!("its shape `{name}` has no points"))?;
                let accessors = self.json.at("accessors").arr();
                let points = accessors
                    .get(positions)
                    .ok_or_else(|| format!("its shape `{name}` has no points"))?;
                let corners = int(p.get("indices"))
                    .and_then(|a| accessors.get(a))
                    .unwrap_or(points);
                shapes.push(Shape {
                    triangles: int(corners.get("count")).unwrap_or(0) as u64 / 3,
                    low: floats(points.get("min"), [0.0; 3]),
                    high: floats(points.get("max"), [0.0; 3]),
                    material: int(p.get("material")).filter(|m| *m < self.materials.len()),
                    positions,
                    normals: int(p.at("attributes").get("NORMAL")),
                    corners: int(p.get("indices")),
                });
            }
            meshes.push(Mesh { name, shapes });
        }
        for n in &mut self.nodes {
            n.mesh = n
                .mesh
                .filter(|m| meshes.get(*m).is_some_and(|m| !m.shapes.is_empty()));
        }
        self.meshes = meshes;
        Ok(())
    }

    fn view(&self, i: usize) -> Option<&[u8]> {
        let v = self.json.at("bufferViews").arr().get(i)?;
        let from = int(v.get("byteOffset")).unwrap_or(0);
        self.bin.get(from..from + int(v.get("byteLength"))?)
    }

    /// Each picture that lies in the file, with its name.
    pub fn images(&self) -> Vec<(Option<String>, &[u8])> {
        let all = self.json.at("images").arr().iter();
        all.filter_map(|p| {
            let name = p.get_str("name").filter(|n| !n.is_empty());
            Some((
                name.map(str::to_string),
                self.view(int(p.get("bufferView"))?)?,
            ))
        })
        .collect()
    }

    /// An accessor's numbers, one after another: `None` when the file doesn't
    /// hold them.
    fn numbers(&self, accessor: usize) -> Option<Vec<f64>> {
        let a = self.json.at("accessors").arr().get(accessor)?;
        let view = int(a.get("bufferView"))?;
        let v = self.json.at("bufferViews").arr().get(view)?;
        let bytes = self.view(view)?;
        let each = match a.get_str("type")? {
            "SCALAR" => 1,
            "VEC2" => 2,
            "VEC3" => 3,
            "VEC4" => 4,
            "MAT4" => 16,
            _ => return None,
        };
        let kind = int(a.get("componentType"))?;
        let wide = match kind {
            5120 | 5121 => 1,
            5122 | 5123 => 2,
            5125 | 5126 => 4,
            _ => return None,
        };
        let stride = int(v.get("byteStride")).unwrap_or(each * wide);
        let from = int(a.get("byteOffset")).unwrap_or(0);
        let mut out = Vec::new();
        for i in 0..int(a.get("count"))? {
            for k in 0..each {
                let at = from + i * stride + k * wide;
                let b = bytes.get(at..at + wide)?;
                // Whole numbers here are shares of one, as the format has it.
                out.push(match kind {
                    5120 => (b[0] as i8 as f64 / 127.0).max(-1.0),
                    5121 => b[0] as f64 / 255.0,
                    5122 => (i16::from_le_bytes([b[0], b[1]]) as f64 / 32767.0).max(-1.0),
                    5123 => u16::from_le_bytes([b[0], b[1]]) as f64 / 65535.0,
                    5125 => u32::from_le_bytes(b.try_into().ok()?) as f64,
                    _ => f32::from_le_bytes(b.try_into().ok()?) as f64,
                });
            }
        }
        Some(out)
    }

    /// The box around a shape once `m` has moved it.
    pub fn bounds(&self, shape: &Shape, m: &Mat) -> ([f64; 3], [f64; 3]) {
        let mut low = [f64::INFINITY; 3];
        let mut high = [f64::NEG_INFINITY; 3];
        let mut take = |p: &[f64]| {
            for r in 0..3 {
                let v = m[r][0] * p[0] + m[r][1] * p[1] + m[r][2] * p[2] + m[r][3];
                low[r] = low[r].min(v);
                high[r] = high[r].max(v);
            }
        };
        match self.numbers(shape.positions) {
            Some(points) if points.len() >= 3 => {
                points.as_chunks::<3>().0.iter().for_each(|p| take(p))
            }
            _ => {
                take(&shape.low);
                take(&shape.high);
            }
        }
        (low, high)
    }

    /// Every shape of the file where it stands, face by face. A body with
    /// bones stands as it was made.
    pub fn drawn(&self) -> Vec<Drawn> {
        let mut out = Vec::new();
        let mut stack: Vec<(usize, Mat)> = self.top.iter().rev().map(|n| (*n, SAME)).collect();
        while let Some((i, under)) = stack.pop() {
            let node = &self.nodes[i];
            let world = times(&under, &node.local);
            stack.extend(node.children.iter().rev().map(|c| (*c, world)));
            let Some(mesh) = node.mesh else { continue };
            let m = if node.skin.is_some() { SAME } else { world };
            for (k, s) in self.meshes[mesh].shapes.iter().enumerate() {
                let Some((faces, lit)) = self.faces(s, &m) else {
                    continue;
                };
                out.push(Drawn {
                    name: node.name.clone(),
                    shape: (mesh, k),
                    material: s.material,
                    faces,
                    lit,
                });
            }
        }
        out
    }

    /// A shape's faces once `m` has moved it, and the way each is lit: `None`
    /// when the file doesn't hold them.
    #[allow(clippy::type_complexity)]
    fn faces(&self, s: &Shape, m: &Mat) -> Option<(Vec<[[f64; 3]; 3]>, Vec<[f64; 3]>)> {
        let points = self.numbers(s.positions)?;
        let points = points.as_chunks::<3>().0;
        let moved: Vec<[f64; 3]> = points
            .iter()
            .map(|p| [0, 1, 2].map(|r| m[r][0] * p[0] + m[r][1] * p[1] + m[r][2] * p[2] + m[r][3]))
            .collect();
        let order: Vec<usize> = match s.corners {
            Some(a) => {
                // `numbers` gives whole ones as shares of their most.
                let kind = int(self.json.at("accessors").arr().get(a)?.get("componentType"));
                let most = match kind {
                    Some(5121) => 255.0,
                    Some(5123) => 65535.0,
                    _ => 1.0,
                };
                let shares = self.numbers(a)?;
                shares.iter().map(|n| (n * most).round() as usize).collect()
            }
            None => (0..moved.len()).collect(),
        };
        // In a mirror the front is the back.
        let a = |r: usize, c: usize| m[r % 3][c % 3];
        let mirrored = (0..3)
            .map(|c| a(0, c) * (a(1, c + 1) * a(2, c + 2) - a(2, c + 1) * a(1, c + 2)))
            .sum::<f64>()
            < 0.0;
        let normals = s.normals.and_then(|a| self.numbers(a)).unwrap_or_default();
        let normals = normals.as_chunks::<3>().0;
        let mut faces = Vec::with_capacity(order.len() / 3);
        let mut lit = Vec::new();
        for t in order.as_chunks::<3>().0 {
            let t = if mirrored { [t[0], t[2], t[1]] } else { *t };
            if t.iter().any(|i| *i >= moved.len()) {
                return None;
            }
            faces.push(t.map(|i| moved[i]));
            if normals.len() == moved.len() {
                let n = [0, 1, 2].map(|k| t.iter().map(|i| normals[*i][k]).sum::<f64>());
                lit.push([0, 1, 2].map(|r| m[r][0] * n[0] + m[r][1] * n[1] + m[r][2] * n[2]));
            }
        }
        Some((faces, lit))
    }

    fn read_moves(&self) -> Result<Vec<Move>, String> {
        let mut out = Vec::new();
        for (i, a) in self.json.at("animations").arr().iter().enumerate() {
            let name = a
                .get_str("name")
                .filter(|n| !n.is_empty())
                .map_or_else(|| format!("Animation{}", i + 1), str::to_string);
            let bad = || format!("its animation `{name}` can't be read");
            let mut channels = Vec::new();
            let mut length = 0.0f64;
            for c in a.at("channels").arr() {
                let path = match c.at("target.path").str() {
                    Some("translation") => Path::At,
                    Some("rotation") => Path::Turn,
                    Some("scale") => Path::Size,
                    _ => continue,
                };
                let Some(node) = int(c.at("target").get("node")).filter(|n| *n < self.nodes.len())
                else {
                    continue;
                };
                let s = int(c.get("sampler"))
                    .and_then(|s| a.at("samplers").arr().get(s))
                    .ok_or_else(bad)?;
                let times = int(s.get("input"))
                    .and_then(|t| self.numbers(t))
                    .ok_or_else(bad)?;
                let mut values = int(s.get("output"))
                    .and_then(|v| self.numbers(v))
                    .ok_or_else(bad)?;
                let each = if path == Path::Turn { 4 } else { 3 };
                // A curve's key is three values, the middle one the key itself.
                if s.get_str("interpolation") == Some("CUBICSPLINE") {
                    values = values
                        .chunks_exact(each * 3)
                        .flat_map(|k| k[each..each * 2].to_vec())
                        .collect();
                }
                if times.is_empty() || values.len() < times.len() * each {
                    return Err(bad());
                }
                length = length.max(*times.last().unwrap());
                channels.push(Channel {
                    node,
                    path,
                    times,
                    values,
                    step: s.get_str("interpolation") == Some("STEP"),
                });
            }
            out.push(Move {
                moments: moments(a.at("extras"))
                    .map_err(|e| format!("its animation `{name}`: {e}"))?,
                name,
                length,
                channels,
            });
        }
        Ok(out)
    }

    /// Where each node an animation moves is at a time, in its parent.
    pub fn at(&self, m: &Move, time: f64) -> Vec<(usize, Mat)> {
        /// A node, and its place, turn and size.
        type Moved = (usize, [f64; 3], [f64; 4], [f64; 3]);
        let mut out: Vec<Moved> = Vec::new();
        for c in &m.channels {
            let n = &self.nodes[c.node];
            let k = match out.iter().position(|o| o.0 == c.node) {
                Some(k) => k,
                None => {
                    out.push((c.node, n.at, n.turn, n.size));
                    out.len() - 1
                }
            };
            let next = c.times.partition_point(|t| *t <= time);
            let (a, b) = (next.max(1) - 1, next.min(c.times.len() - 1));
            let share = if a == b || c.step || next == 0 {
                0.0
            } else {
                (time - c.times[a]) / (c.times[b] - c.times[a])
            };
            let each = if c.path == Path::Turn { 4 } else { 3 };
            let from = &c.values[a * each..a * each + each];
            let to = &c.values[b * each..b * each + each];
            if c.path == Path::Turn {
                out[k].2 = turned(from, to, share);
            } else {
                let v = [0, 1, 2].map(|i| from[i] + (to[i] - from[i]) * share);
                if c.path == Path::At {
                    out[k].1 = v;
                } else {
                    out[k].3 = v;
                }
            }
        }
        out.into_iter()
            .map(|(n, at, turn, size)| (n, placed(at, turn, size)))
            .collect()
    }

    /// The times an animation has a key at, each once.
    pub fn keys(&self, m: &Move) -> Vec<f64> {
        let mut all: Vec<f64> = m.channels.iter().flat_map(|c| c.times.clone()).collect();
        all.sort_by(f64::total_cmp);
        all.dedup_by(|a, b| (*a - *b).abs() < 1e-4);
        all
    }

    /// A `.glb` that holds each of `shapes` once, alone and named `s1`, `s2`
    /// and on: what is uploaded, so a shape a model shows ten times is one
    /// shape on Roblox. One on a skeleton brings the skeleton along.
    pub fn kit(&self, shapes: &[Alone]) -> Vec<u8> {
        let mut meshes = Vec::new();
        let mut nodes = Vec::new();
        let mut top = Vec::new();
        if shapes.iter().any(|s| s.skin.is_some()) {
            for n in self.json.at("nodes").arr() {
                let mut n = n.clone();
                if let Json::Obj(fields) = &mut n {
                    fields.retain(|(k, _)| {
                        matches!(
                            k.as_str(),
                            "name" | "children" | "translation" | "rotation" | "scale" | "matrix"
                        )
                    });
                }
                nodes.push(n);
            }
            top = self.top.clone();
        }
        for (i, s) in shapes.iter().enumerate() {
            let name = Json::Str(format!("s{}", i + 1));
            let prim = self.json.at("meshes").arr()[s.mesh]
                .at("primitives")
                .arr()
                .iter()
                .filter(|p| matches!(int(p.get("mode")), None | Some(4)))
                .nth(s.shape)
                .cloned()
                .unwrap_or(Json::Null);
            meshes.push(Json::Obj(vec![
                ("name".into(), name.clone()),
                ("primitives".into(), Json::Arr(vec![prim])),
            ]));
            let mut node = vec![("name".into(), name), ("mesh".into(), num(i))];
            if let Some(skin) = s.skin {
                node.push(("skin".into(), num(skin)));
            } else if s.turned != SAME {
                let cells = (0..4).flat_map(|c| (0..4).map(move |r| (r, c)));
                node.push((
                    "matrix".into(),
                    Json::Arr(
                        cells
                            .map(|(r, c)| Json::Num(s.turned[r][c].to_string()))
                            .collect(),
                    ),
                ));
            }
            top.push(nodes.len());
            nodes.push(Json::Obj(node));
        }
        let skinned = shapes.iter().any(|s| s.skin.is_some());
        let mut json = self.json.clone();
        if let Json::Obj(fields) = &mut json {
            fields.retain(|(k, _)| match k.as_str() {
                "animations" | "cameras" | "extras" => false,
                "skins" => skinned,
                _ => true,
            });
        }
        json.set("meshes", Json::Arr(meshes));
        json.set("nodes", Json::Arr(nodes));
        json.set("scene", num(0));
        let top = Json::Arr(top.into_iter().map(num).collect());
        json.set(
            "scenes",
            Json::Arr(vec![Json::Obj(vec![("nodes".into(), top)])]),
        );
        self.packed(json)
    }

    /// Where a skin's joints are when its shapes are as they were made: each
    /// joint's own matrix, by its place in the skin.
    pub fn bound(&self, skin: usize) -> Vec<Mat> {
        let s = self.json.at("skins").arr().get(skin);
        let cells = s
            .and_then(|s| int(s.get("inverseBindMatrices")))
            .and_then(|a| self.numbers(a))
            .unwrap_or_default();
        cells
            .as_chunks::<16>()
            .0
            .iter()
            .map(|v| {
                let mut m = SAME;
                for (r, row) in m.iter_mut().enumerate() {
                    for (c, x) in row.iter_mut().enumerate() {
                        *x = v[c * 4 + r];
                    }
                }
                m
            })
            .collect()
    }

    /// A `.glb` of `json` with only the numbers and pictures it still names.
    fn packed(&self, mut json: Json) -> Vec<u8> {
        let mut accessors: Vec<usize> = Vec::new();
        let mut take = |j: Option<&mut Json>| {
            let Some(j) = j else { return };
            let Some(old) = int(Some(j)) else { return };
            let new = accessors.iter().position(|a| *a == old).unwrap_or_else(|| {
                accessors.push(old);
                accessors.len() - 1
            });
            *j = num(new);
        };
        for m in items(&mut json, "meshes") {
            for p in items(m, "primitives") {
                take(field(p, "indices"));
                if let Some(Json::Obj(a)) = field(p, "attributes") {
                    a.iter_mut().for_each(|(_, v)| take(Some(v)));
                }
                for t in items(p, "targets") {
                    if let Json::Obj(a) = t {
                        a.iter_mut().for_each(|(_, v)| take(Some(v)));
                    }
                }
            }
        }
        for s in items(&mut json, "skins") {
            take(field(s, "inverseBindMatrices"));
        }
        let old = self.json.at("accessors").arr();
        let mut kept: Vec<Json> = accessors
            .iter()
            .filter_map(|a| old.get(*a).cloned())
            .collect();
        let mut views: Vec<usize> = Vec::new();
        let mut take = |j: Option<&mut Json>| {
            let Some(j) = j else { return };
            let Some(old) = int(Some(j)) else { return };
            let new = views.iter().position(|a| *a == old).unwrap_or_else(|| {
                views.push(old);
                views.len() - 1
            });
            *j = num(new);
        };
        for a in &mut kept {
            take(field(a, "bufferView"));
        }
        for p in items(&mut json, "images") {
            take(field(p, "bufferView"));
        }
        json.set("accessors", Json::Arr(kept));
        let mut bin = Vec::new();
        let mut out = Vec::new();
        for v in views {
            let Some(mut view) = self.json.at("bufferViews").arr().get(v).cloned() else {
                continue;
            };
            view.set("buffer", num(0));
            view.set("byteOffset", num(bin.len()));
            bin.extend(self.view(v).unwrap_or_default());
            bin.resize(bin.len().next_multiple_of(4), 0);
            out.push(view);
        }
        json.set("bufferViews", Json::Arr(out));
        json.set(
            "buffers",
            Json::Arr(vec![Json::Obj(vec![("byteLength".into(), num(bin.len()))])]),
        );
        let mut text = json.write().into_bytes();
        text.resize(text.len().next_multiple_of(4), b' ');
        let mut file = b"glTF".to_vec();
        for n in [2, 28 + text.len() + bin.len(), text.len(), 0x4E4F534A] {
            file.extend((n as u32).to_le_bytes());
        }
        file.extend(&text);
        for n in [bin.len(), 0x004E4942] {
            file.extend((n as u32).to_le_bytes());
        }
        file.extend(&bin);
        file
    }
}

fn num(n: usize) -> Json {
    Json::Num(n.to_string())
}

fn field<'a>(j: &'a mut Json, key: &str) -> Option<&'a mut Json> {
    match j {
        Json::Obj(fields) => fields.iter_mut().find(|(k, _)| k == key).map(|(_, v)| v),
        _ => None,
    }
}

fn items<'a>(j: &'a mut Json, key: &str) -> impl Iterator<Item = &'a mut Json> {
    match field(j, key) {
        Some(Json::Arr(a)) => a.iter_mut(),
        _ => Default::default(),
    }
}

/// From one turn to another, the short way round.
fn turned(from: &[f64], to: &[f64], share: f64) -> [f64; 4] {
    let dot: f64 = (0..4).map(|i| from[i] * to[i]).sum();
    let sign = if dot < 0.0 { -1.0 } else { 1.0 };
    let angle = dot.abs().min(1.0).acos();
    let (a, b) = if angle < 1e-4 {
        (1.0 - share, share)
    } else {
        (
            ((1.0 - share) * angle).sin() / angle.sin(),
            (share * angle).sin() / angle.sin(),
        )
    };
    let q = [0, 1, 2, 3].map(|i| from[i] * a + to[i] * b * sign);
    let long = q.iter().map(|v| v * v).sum::<f64>().sqrt();
    q.map(|v| v / long)
}

/// An animation's moments, in order: what its custom properties name with a
/// time in seconds, as Blender exports them with "Custom Properties" on.
fn moments(extras: &Json) -> Result<Vec<(String, f64)>, String> {
    let mut out = Vec::new();
    if let Json::Obj(fields) = extras {
        for (name, at) in fields {
            if let Some(at) = at.num() {
                if at < 0.0 {
                    return Err(format!("its moment `{name}` comes before the start"));
                }
                out.push((name.clone(), at));
            }
        }
    }
    out.sort_by(|a, b| a.1.total_cmp(&b.1));
    Ok(out)
}
