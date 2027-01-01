//! What a player's side holds at one moment, from the text that `tools/watch/seen.luau` writes: a line for each thing, its
//! first letter says what it is, and tabs stand between its words.

use crate::flies::{Emitter, Flight};
use crate::ribbons::Ribbon;
use glam::{Mat4, Vec3, Vec4};
use std::collections::{BTreeMap, HashMap, HashSet};
use std::io::Read;
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

/// Where something is: its place, its right and its up.
#[derive(Clone, Copy, Debug)]
pub struct Placed {
    pub at: Vec3,
    pub right: Vec3,
    pub up: Vec3,
}

impl Placed {
    pub fn back(&self) -> Vec3 {
        self.right.cross(self.up)
    }

    pub fn matrix(&self) -> Mat4 {
        Mat4::from_cols(
            self.right.extend(0.),
            self.up.extend(0.),
            self.back().extend(0.),
            self.at.extend(1.),
        )
    }
}

#[derive(Clone, Debug)]
pub struct Part {
    pub placed: Placed,
    pub size: Vec3,
    pub color: Vec3,
    pub clear: f32,
    pub shape: String,
    pub material: String,
    pub variant: String,
    /// Which of the scene's `worn` it wears, "own" for the pictures of its file, and nothing if no picture is on it.
    pub wears: String,
    pub casts: bool,
    /// Its `Reflectance`.
    pub mirrors: f32,
    /// The color that shows where its picture is clear, if one does.
    pub paint: Option<Vec3>,
    /// Of a screen: how much the light of the world counts on it, and how bright it is by itself.
    pub shown: Option<[f32; 2]>,
}

impl Part {
    /// How far the box round it is from a place: 0 inside it.
    pub fn off(&self, from: Vec3) -> f32 {
        let to = from - self.placed.at;
        let on = [self.placed.right, self.placed.up, self.placed.back()].map(|way| to.dot(way));
        (Vec3::from(on).abs() - self.size / 2.)
            .max(Vec3::ZERO)
            .length()
    }
}

/// By how much each bone of a figure has moved from where its skin was made around it.
pub type Stands = HashMap<String, Mat4>;

/// A skin over bones, and by how much each bone has moved from where the skin was made around it.
#[derive(Clone, Debug)]
pub struct Skin {
    pub name: String,
    pub part: Part,
    pub bones: Arc<Stands>,
}

#[derive(Clone, Debug)]
pub struct Lamp {
    pub spot: bool,
    pub at: Vec3,
    pub way: Vec3,
    pub range: f32,
    pub bright: f32,
    pub angle: f32,
    pub color: Vec3,
    pub casts: bool,
}

/// The ground: its corners, which slot each is of, and three corners for each triangle.
#[derive(Clone, Default)]
pub struct Ground {
    pub corners: Vec<(Vec3, u32)>,
    pub faces: Vec<[u32; 3]>,
    /// The material, the game's own variant of it and the colour of each slot.
    pub slots: HashMap<u32, (String, String, Vec3)>,
}

/// A shape that the game made itself: its triangles, each corner with its colour, or with the way it faces and its place
/// on the picture that the shape wears.
#[derive(Clone)]
pub struct Made {
    pub name: String,
    pub corners: Vec<MadeCorner>,
    pub wears: String,
}

#[derive(Clone)]
pub struct MadeCorner {
    pub at: Vec3,
    pub up: Vec3,
    pub uv: [f32; 2],
    pub color: Vec3,
}

#[derive(Clone, Copy, Debug)]
pub struct Camera {
    pub placed: Placed,
    pub sees: f32,
}

/// The pictures of a `SurfaceAppearance` by their ids, each empty if it has none.
#[derive(Clone, Debug, Default)]
pub struct Worn {
    pub color: String,
    pub bumps: String,
    pub rough: String,
    pub metal: String,
}

/// A limb of a body whose skin isn't at hand.
#[derive(Clone, Debug)]
pub struct Bar {
    pub from: Vec3,
    pub to: Vec3,
    pub wide: f32,
    pub color: Vec3,
}

/// A sign in the world, laid out as a picture of its own at a place of the player's screen.
#[derive(Clone, Debug)]
pub struct Sign {
    pub at: [f32; 2],
    pub far: f32,
    pub on_top: bool,
    pub svg: String,
}

/// A screen on a side of a block, turned to whoever sees it.
#[derive(Clone, Debug)]
pub struct Sheet {
    pub placed: Placed,
    pub size: [f32; 2],
    pub shown: [f32; 2],
    pub on_top: bool,
    pub svg: String,
}

/// What a `Highlight` lights up: which parts, and the color and the clearness of what fills and what lines them.
#[derive(Clone, Debug)]
pub struct Lit {
    pub behind: bool,
    pub fill: [f32; 4],
    pub line: [f32; 4],
    pub parts: Vec<String>,
}

#[derive(Clone, Default)]
pub struct Scene {
    pub parts: BTreeMap<String, Part>,
    pub skins: Vec<Skin>,
    /// The bones that several skins lie on, as a window hears of them: once, before the skins.
    stands: HashMap<String, Arc<Stands>>,
    pub lamps: Vec<Lamp>,
    pub grounds: BTreeMap<String, Ground>,
    pub light: HashMap<String, Vec<f32>>,
    /// The ids of the sky's six pictures, by side.
    pub sky: HashMap<String, String>,
    /// What each number in a part's `wears` stands for.
    pub worn: HashMap<String, Worn>,
    /// How each emitter is set, what is on its way, and how many left so far.
    pub emitters: HashMap<String, Arc<Emitter>>,
    pub flights: Vec<Flight>,
    /// How fast the time of an emitter's particles runs, where that was said.
    paces: HashMap<String, f32>,
    /// The parts that are elsewhere than in the look before, or new.
    pub moved: HashSet<String>,
    pub ribbons: Vec<Ribbon>,
    pub flown: u64,
    /// Shapes that the game made since somebody last took them away from here.
    pub made: Vec<Made>,
    pub bars: Vec<Bar>,
    /// What a skeleton holds in its hands.
    pub held: Vec<Part>,
    pub signs: Vec<Sign>,
    pub sheets: Vec<Sheet>,
    pub lit: Vec<Lit>,
    /// All that lies on the player's screen, as a picture.
    pub screen: String,
    pub corrections: Vec<[f32; 6]>,
    pub camera: Option<Camera>,
    /// How wide and high the player's screen is.
    pub size: [f32; 2],
    pub second: f32,
    /// Counts up as the ground changes, so that it is made anew only then.
    pub laid: u32,
}

impl Scene {
    /// Goes on by what the recorder wrote.
    pub fn hear(&mut self, text: &str) {
        for line in text.lines() {
            read_line(line, self);
        }
    }

    pub fn number(&self, name: &str, usual: f32) -> f32 {
        self.light
            .get(name)
            .and_then(|v| v.first())
            .copied()
            .unwrap_or(usual)
    }

    /// Only what `Words` lays over a picture, so that the scene can go on meanwhile.
    pub fn words(&self) -> Scene {
        Scene {
            signs: self.signs.clone(),
            screen: self.screen.clone(),
            size: self.size,
            ..Default::default()
        }
    }

    pub fn three(&self, name: &str, usual: Vec3) -> Vec3 {
        match self.light.get(name).map(Vec::as_slice) {
            Some([x, y, z, ..]) => Vec3::new(*x, *y, *z),
            _ => usual,
        }
    }
}

/// What lies in the game's files: its shapes, its materials, and its pictures by the ids that Roblox knows them by.
#[derive(Default)]
pub struct Files {
    pub models: Vec<(String, String)>,
    pub materials: Vec<Material>,
    pub pictures: HashMap<String, String>,
    /// Roblox's small picture of dice, where the machine has it.
    pub field: String,
}

pub struct Material {
    pub name: String,
    pub color: String,
    pub bumps: String,
    pub rough: String,
    pub tile: f32,
    pub laid: Laid,
}

/// How a material's picture is laid over a thing or the ground, whose size it doesn't have.
#[derive(Clone, Copy, PartialEq)]
pub enum Laid {
    /// Again and again.
    Whole,
    /// So that nobody sees it repeat (`MaterialPattern.Organic`): the ground in pieces, all else in bands.
    Pieces,
    /// In bands, as Roblox lays its own concrete and slate: `banded` in `scene.wgsl`.
    Bands,
}

impl Laid {
    /// The number of a thing's kind that `scene.wgsl` knows it by.
    pub fn kind(self) -> f32 {
        match self {
            Laid::Whole => 1.,
            Laid::Pieces => 4.,
            Laid::Bands => 9.,
        }
    }
}

impl Files {
    pub fn read(text: &str) -> Files {
        let mut files = Files::default();
        for line in text.lines().filter(|l| l.starts_with("Q\t")) {
            let f: Vec<&str> = line.split('\t').collect();
            match f[1..] {
                ["model", name, path] => files.models.push((name.into(), path.into())),
                ["picture", id, path] => {
                    files.pictures.insert(id.into(), path.into());
                }
                ["field", path] => files.field = path.into(),
                ["material", name, color, bumps, rough, tile, laid] => {
                    files.materials.push(Material {
                        name: name.into(),
                        color: color.into(),
                        bumps: bumps.into(),
                        rough: rough.into(),
                        tile: tile.parse().unwrap_or(8.),
                        laid: match laid {
                            "1" => Laid::Pieces,
                            "bands" => Laid::Bands,
                            _ => Laid::Whole,
                        },
                    });
                }
                _ => {}
            }
        }
        files
    }
}

pub fn numbers(words: &str) -> Vec<f32> {
    words
        .split_whitespace()
        .filter_map(|v| v.parse().ok())
        .collect()
}

pub fn three(n: &[f32]) -> Vec3 {
    match n {
        [x, y, z, ..] => Vec3::new(*x, *y, *z),
        _ => Vec3::ZERO,
    }
}

/// The number in `rbxassetid://1234`.
pub fn id_in(address: &str) -> String {
    address.chars().filter(char::is_ascii_digit).collect()
}

pub fn placed(words: &str) -> Placed {
    let n = numbers(words);
    if n.len() < 9 {
        return Placed {
            at: Vec3::ZERO,
            right: Vec3::X,
            up: Vec3::Y,
        };
    }
    Placed {
        at: three(&n),
        right: three(&n[3..]),
        up: three(&n[6..]),
    }
}

/// The bones of one figure: each name with its move, and a comma between.
fn stands(words: &str) -> Stands {
    words
        .split(',')
        .filter_map(|b| b.split_once(' '))
        .map(|(name, at)| (name.to_string(), placed(at).matrix()))
        .collect()
}

/// A look that somebody wants to be drawn.
pub enum Asked {
    /// Nobody will see it: everything comes to the drawer with it, while the game plays on (`WARM` in `seen.luau`).
    Early,
    /// A picture, by its number. Whoever plays by hand begins with 0.
    Picture(usize),
}

/// The text of a game that may still be playing: it is read as it grows.
pub struct Record {
    file: std::fs::File,
    text: String,
    at: usize,
    whole: Arc<AtomicBool>,
}

impl Record {
    /// `whole` says when nothing more will come.
    pub fn open(path: &str, whole: Arc<AtomicBool>) -> std::io::Result<Record> {
        Ok(Record {
            file: std::fs::File::open(path)?,
            text: String::new(),
            at: 0,
            whole,
        })
    }

    /// Where the next line begins and ends. Nothing once the text is at its end.
    fn next(&mut self) -> Option<(usize, usize)> {
        loop {
            if let Some(n) = self.text[self.at..].find('\n') {
                let line = (self.at, self.at + n);
                self.at += n + 1;
                return Some(line);
            }
            self.text.drain(..self.at);
            self.at = 0;
            // Asked before the reading, so that no last line is missed.
            let whole = self.whole.load(Ordering::Acquire);
            let mut more = vec![];
            let got = self.file.by_ref().take(1 << 22).read_to_end(&mut more);
            // A letter of several bytes may be cut in two here. No line that is read has any but on the screen.
            self.text.push_str(&String::from_utf8_lossy(&more));
            if got.is_err() || (more.is_empty() && whole) {
                return None;
            }
            if more.is_empty() {
                std::thread::sleep(std::time::Duration::from_millis(15));
            }
        }
    }

    /// Goes on until the first look at or after a second, or to the end.
    pub fn until(&mut self, second: f32, scene: &mut Scene) {
        let mut there = false;
        while let Some((from, to)) = self.next() {
            let line = &self.text[from..to];
            if let Some(at) = line.strip_prefix("T\t") {
                if there {
                    self.at = from;
                    return;
                }
                there = numbers(at).first().is_some_and(|t| *t >= second);
            }
            read_line(line, scene);
        }
    }

    /// Goes on until the next look that somebody asked for, and says which it is.
    pub fn asked(&mut self, scene: &mut Scene) -> Option<Asked> {
        while let Some((from, to)) = self.next() {
            let line = &self.text[from..to];
            if let Some(which) = line.strip_prefix("A\t") {
                return which.trim().parse().ok().map(Asked::Picture);
            }
            if line.starts_with("a\t") {
                return Some(Asked::Early);
            }
            read_line(line, scene);
        }
        None
    }
}

/// Its corners are shares of its size, and so are the ways that they face, where it has any: `vs` in `scene.wgsl` goes by both.
fn made(f: &[&str]) -> Made {
    let corners = f[2]
        .split(',')
        .flat_map(|t| {
            let n = numbers(t);
            if n.len() == 24 {
                return n
                    .chunks(8)
                    .map(|c| MadeCorner {
                        at: three(c),
                        up: three(&c[3..]).normalize_or_zero(),
                        uv: [c[6], c[7]],
                        color: Vec3::ONE,
                    })
                    .collect::<Vec<_>>();
            }
            if n.len() != 27 {
                return vec![];
            }
            n.chunks(9)
                .map(|c| MadeCorner {
                    at: three(c),
                    up: three(&c[3..]).normalize_or_zero(),
                    uv: [0.; 2],
                    color: three(&c[6..]),
                })
                .collect()
        })
        .collect();
    Made {
        name: f[1].into(),
        corners,
        wears: f.get(3).copied().unwrap_or("").into(),
    }
}

/// The limbs of a skeleton, and what it holds in its hands.
fn limbs(f: &[&str], s: &mut Scene) {
    let color = three(&numbers(f[1]));
    for limb in f[2].split(',') {
        let n = numbers(limb);
        if n.len() == 7 {
            s.bars.push(Bar {
                from: three(&n),
                to: three(&n[3..]),
                wide: n[6] * 2.,
                color,
            });
        }
    }
    for held in f[3].split(',') {
        let n = numbers(held);
        if n.len() == 12 {
            s.held.push(Part {
                placed: placed(held),
                size: three(&n[9..]),
                color: Vec3::splat(0.13),
                clear: 0.,
                shape: "Block".into(),
                material: "Metal".into(),
                variant: String::new(),
                wears: String::new(),
                casts: true,
                mirrors: 0.,
                paint: None,
                shown: None,
            });
        }
    }
}

/// Behind the name of a shape that shows its faces from behind as well, as `DoubleSided` says.
pub const BOTH: &str = " from both sides";

/// How far a lamp's light really reaches, in studs, by its `Range`. One number brings four kinds of lamps to where their light
/// ends in Studio: 16 studs on a card stay 16, and in the crypt 21.4 come to 21.3, 39.3 to 38.7 and 42.9 to 42.1.
fn reaches(range: f32) -> f32 {
    1. / (1. / (range * range) + 2.1e-5).sqrt()
}

fn read_line(line: &str, s: &mut Scene) {
    let f: Vec<&str> = line.split('\t').collect();
    match f[0] {
        "T" => {
            s.second = numbers(f[1]).first().copied().unwrap_or(0.);
            s.lamps.clear();
            s.skins.clear();
            s.stands.clear();
            s.bars.clear();
            s.ribbons.clear();
            s.moved.clear();
            s.held.clear();
            s.signs.clear();
            s.sheets.clear();
            s.lit.clear();
            let now = s.second;
            s.flights.retain(|flight| !flight.over(now));
        }
        "M" if f.len() >= 3 => s.made.push(made(&f)),
        "U" if f.len() >= 6 => {
            let [color, bumps, rough, metal] = [f[2], f[3], f[4], f[5]].map(String::from);
            let worn = Worn {
                color,
                bumps,
                rough,
                metal,
            };
            s.worn.insert(f[1].into(), worn);
        }
        "F" if f.len() >= 3 => {
            if let Some(emitter) = Emitter::read(f[2]) {
                s.emitters.insert(f[1].into(), Arc::new(emitter));
            }
        }
        "f" if f.len() >= 6 => {
            if let Some(emitter) = s.emitters.get(f[1]) {
                s.flown += 1;
                let pace = s.paces.get(f[1]).copied().unwrap_or(1.);
                let flight = Flight::read(&f, emitter.clone(), pace, s.flown);
                s.flights.push(flight);
            }
        }
        // An emitter that is gone takes with it what flew: no puff of card 58 is left on card 59, though they live 100 seconds.
        "x" => s.flights.retain(|flight| flight.id != f[1]),
        "k" if f.len() >= 3 => {
            let (now, pace) = (s.second, f[2].parse().unwrap_or(1.));
            s.paces.insert(f[1].into(), pace);
            for flight in s.flights.iter_mut().filter(|flight| flight.id == f[1]) {
                flight.runs(now, pace);
            }
        }
        "K" if f.get(5) == Some(&"0") => limbs(&f, s),
        "L" | "l" => s.ribbons.extend(Ribbon::read(&f)),
        "G" => s.screen = f[1].into(),
        "B" => {
            let n = numbers(f[1]);
            s.signs.push(Sign {
                at: [n[0], n[1]],
                far: n[4],
                on_top: f[2] == "1",
                svg: f[3].into(),
            });
        }
        "q" if f.len() >= 4 => {
            if let [wide, high, influence, bright, on_top] = numbers(f[2])[..] {
                s.sheets.push(Sheet {
                    placed: placed(f[1]),
                    size: [wide, high],
                    shown: [influence, bright],
                    on_top: on_top == 1.,
                    svg: f[3].into(),
                });
            }
        }
        "h" if f.len() >= 5 => {
            if let (Ok(fill), Ok(line)) = (numbers(f[2]).try_into(), numbers(f[3]).try_into()) {
                s.lit.push(Lit {
                    behind: f[1] == "1",
                    fill,
                    line,
                    parts: f[4].split(' ').map(String::from).collect(),
                });
            }
        }
        "C" => {
            let n = numbers(f[1]);
            if n.len() >= 12 {
                s.camera = Some(Camera {
                    placed: placed(f[1]),
                    sees: n[9],
                });
                s.size = [n[10], n[11]];
            }
        }
        "Z" => {
            s.light.clear();
            s.corrections.clear();
            s.sky.clear();
            for one in f[1].split(';') {
                if let Some((name, value)) = one.split_once('=') {
                    let n = numbers(value);
                    if let Some(side) = name.strip_prefix("Sky.Skybox") {
                        // Roblox's own sky has no number, only a path among its files.
                        let own = value.starts_with("rbxasset:");
                        let named = if own { value.into() } else { id_in(value) };
                        s.sky.insert(side.into(), named);
                    } else if let Some(what) = name.strip_prefix("ColorCorrectionEffect.") {
                        if what == "Brightness" {
                            s.corrections.push([0., 0., 0., 1., 1., 1.]);
                        }
                        let last = s
                            .corrections
                            .last_mut()
                            .expect("its brightness comes first");
                        match what {
                            "Brightness" => last[0] = n[0],
                            "Contrast" => last[1] = n[0],
                            "Saturation" => last[2] = n[0],
                            _ => last[3..].copy_from_slice(&n[..3]),
                        }
                    } else if name == "BloomEffect.Intensity" {
                        s.light.entry(name.into()).or_default().extend(n);
                    } else {
                        s.light.insert(name.into(), n);
                    }
                }
            }
        }
        "Y" => {
            let n = numbers(f[2]);
            s.lamps.push(Lamp {
                spot: f[1] != "PointLight",
                at: three(&n),
                way: three(&n[3..]),
                range: reaches(n[6]),
                bright: n[7],
                angle: n[8],
                color: three(&numbers(f[3])),
                casts: f[4] == "1",
            });
        }
        "+" => {
            s.moved.insert(f[1].into());
            let mut shape = String::from(if f[7].is_empty() { f[6] } else { f[7] });
            if f.get(15) == Some(&"1") {
                shape += BOTH;
            }
            s.parts.insert(
                f[1].into(),
                Part {
                    placed: placed(f[2]),
                    size: round(&shape, three(&numbers(f[3]))),
                    color: three(&numbers(f[4])),
                    clear: f[5].parse().unwrap_or(0.),
                    shape,
                    material: f[8].into(),
                    casts: f[10] != "0",
                    variant: f.get(11).copied().unwrap_or("").into(),
                    wears: f.get(12).copied().unwrap_or("").into(),
                    mirrors: f.get(13).and_then(|v| v.parse().ok()).unwrap_or(0.),
                    paint: f
                        .get(14)
                        .filter(|v| !v.is_empty())
                        .map(|v| three(&numbers(v))),
                    shown: None,
                },
            );
        }
        "@" => {
            if let Some(p) = s.parts.get_mut(f[1]) {
                p.placed = placed(f[2]);
                s.moved.insert(f[1].into());
            }
        }
        "-" => {
            s.parts.remove(f[1]);
        }
        "j" if f.len() >= 3 => {
            s.stands.insert(f[1].into(), Arc::new(stands(f[2])));
        }
        "J" => {
            let part = Part {
                placed: placed(f[3]),
                size: three(&numbers(f[4])),
                color: three(&numbers(f[5])),
                clear: f[8].parse().unwrap_or(0.),
                shape: f[2].into(),
                material: "Plastic".into(),
                variant: String::new(),
                wears: f[6].into(),
                casts: f[7] != "0",
                mirrors: 0.,
                paint: None,
                shown: None,
            };
            let bones = match f[9].strip_prefix('=') {
                Some(of) => s.stands.get(of).cloned().unwrap_or_default(),
                None => Arc::new(stands(f[9])),
            };
            s.skins.push(Skin {
                name: f[1].into(),
                part,
                bones,
            });
        }
        "H" => {
            let mut ground = Ground::default();
            for c in f[2].split(',') {
                let n = numbers(c);
                if n.len() == 4 {
                    ground.corners.push((three(&n), n[3] as u32));
                }
            }
            for t in f[3].split(',') {
                let n: Vec<u32> = t
                    .split_whitespace()
                    .filter_map(|v| v.parse().ok())
                    .collect();
                if let [a, b, c] = n[..] {
                    ground.faces.push([a, b, c]);
                }
            }
            for one in f[4].split(',') {
                let w: Vec<&str> = one.split(' ').collect();
                if w.len() == 6 {
                    let slot = w[0].parse().unwrap_or(0);
                    let color = three(&numbers(&w[3..].join(" ")));
                    ground.slots.insert(slot, (w[1].into(), w[2].into(), color));
                }
            }
            s.grounds.insert(f[1].into(), ground);
            s.laid += 1;
        }
        _ => {}
    }
}

/// From how a colour is written to how much light it is. Roblox takes its square.
/// Roblox shows a ball as large as its shortest side, and a cylinder as thick as its thinner one. Only a `SpecialMesh` can be
/// a `Sphere` that is longer than wide. The red band on the medic's helmet was made uneven, and there it hardly shows.
fn round(shape: &str, size: Vec3) -> Vec3 {
    match shape {
        "Ball" => Vec3::splat(size.min_element()),
        "Cylinder" => Vec3::new(size.x, size.y.min(size.z), size.y.min(size.z)),
        _ => size,
    }
}

pub fn linear(c: Vec3) -> Vec3 {
    c * c
}

pub fn wide(c: Vec3, w: f32) -> Vec4 {
    c.extend(w)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A shape says its corners, and the ways that they face, as shares of its size, and they stay so until they are drawn.
    #[test]
    fn what_a_game_made_faces_as_it_says() {
        let slope = "-0.5 -0.5 0 -1 1 0 1 1 1 -0.5 -0.5 -0.5 -1 1 0 1 1 1 0.5 0.5 0 -1 1 0 1 0 0";
        let one = made(&["M", "made|1", slope, "", "100 1 100"]);
        assert!((one.corners[0].up - Vec3::new(-1., 1., 0.).normalize()).length() < 1e-5);
        assert_eq!(one.corners[2].color, Vec3::X);

        // One that wears a picture says each corner's place on it too.
        let corner = "0 0 0 10 1 0 0 0";
        let worn = [corner; 3].join(" ");
        let one = made(&["M", "made|2", &worn, "like|1", "100 1 100"]);
        let up = one.corners[0].up;
        assert!((up - Vec3::new(10., 1., 0.).normalize()).length() < 1e-5);
    }

    /// Whatever is told anew with each look is gone with the next one.
    #[test]
    fn screens_and_highlights_last_for_one_look() {
        let mut s = Scene::default();
        read_line("q\t1 2 3 1 0 0 0 1 0\t4 2 0 1.5 1\t<svg/>", &mut s);
        read_line("h\t1\t1 0 0 0.5\t1 1 1 0\t7 12", &mut s);
        assert_eq!(s.sheets[0].size, [4., 2.]);
        assert_eq!(s.sheets[0].shown, [0., 1.5]);
        assert!(s.sheets[0].on_top && s.lit[0].behind);
        assert_eq!(s.lit[0].parts, ["7", "12"]);
        read_line("T\t2.00\t", &mut s);
        assert!(s.sheets.is_empty() && s.lit.is_empty());
    }

    /// A window hears of a figure's bones once for all skins on them, a film with each skin.
    #[test]
    fn skins_share_the_bones_they_lie_on() {
        let stands = "1 2 3 1 0 0 0 1 0";
        let skin = |id, bones| {
            format!("J\t{id}\tKit|Vest|1\t{stands}\t1 1 1\t1 1 1\town\t1\t0.00\t{bones}")
        };
        let arm = format!("Arm {stands}");
        let mut s = Scene::default();
        s.hear(
            &[
                format!("j\t7\t{arm}"),
                skin("8", "=7"),
                skin("9", "=7"),
                skin("10", &arm),
                skin("11", "=6"),
            ]
            .join("\n"),
        );
        let arms: Vec<_> = s
            .skins
            .iter()
            .map(|one| one.bones.get("Arm").map(|m| m.w_axis.y))
            .collect();
        assert_eq!(arms, [Some(2.), Some(2.), Some(2.), None]);
        s.hear(&format!("T\t1.00\t\n{}", skin("8", "=7")));
        assert!(
            s.skins[0].bones.is_empty(),
            "the bones of the look before are gone"
        );
    }

    #[test]
    fn an_uneven_cylinder_is_as_thick_as_its_thinner_side() {
        let uneven = Vec3::new(0.11, 0.96, 1.12);
        assert_eq!(round("Cylinder", uneven), Vec3::new(0.11, 0.96, 0.96));
        assert_eq!(round("Ball", uneven), Vec3::splat(0.11));
        assert_eq!(round("Sphere", uneven), uneven);
    }

    #[test]
    fn a_shape_that_shows_its_faces_from_behind_is_another_one() {
        let mut scene = Scene::default();
        let row =
            "+\t1\t0 0 0 1 0 0 0 1 0\t1 1 1\t1 1 1\t0\tMesh\tcar|Wheel|1\tMetal\tA\t1\t\t\t0\t";
        for end in ["\t0", "\t1"] {
            read_line(&(row.to_string() + end), &mut scene);
            let part = &scene.parts["1"];
            assert_eq!(part.shape.ends_with(BOTH), end == "\t1");
            assert!(part.paint.is_none());
        }
        let one = &crate::shapes::simple()["Wedge"];
        let both = one.on_both_sides();
        assert_eq!(both.corners.len(), 2 * one.corners.len());
        assert_eq!(
            both.corners[one.corners.len()].up,
            one.corners[0].up.map(|n| -n)
        );
    }

    #[test]
    fn what_moved_is_known_until_the_next_look() {
        let mut scene = Scene::default();
        let part = "+\t1\t0 0 0 1 0 0 0 1 0\t1 1 1\t1 1 1\t0\tBlock\t\tWood\tA\t1\t\t\t0";
        for line in [part, "T\t1\t", "@\t1\t2 0 0 1 0 0 0 1 0"] {
            read_line(line, &mut scene);
        }
        assert!(scene.moved.contains("1"));
        read_line("T\t2\t", &mut scene);
        assert!(scene.moved.is_empty());
        assert_eq!(scene.parts["1"].placed.at.x, 2.);
    }
}
