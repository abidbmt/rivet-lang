//! Draws scenes. What the game's files hold is read and put on the device once, and then serves every picture.

use crate::bent::{Bent, Fold, OnCard};
use crate::clock::{Clock, Marks};
use crate::early::{self, Early, Key, Reads};
use crate::flies;
use crate::hidden;
use crate::marked::Marked;
use crate::measured::Measured;
use crate::over::{Over, Page};
use crate::scene::{
    BOTH, Bar, Camera, Files, Laid, Lamp, Lit, Made, Part, Placed, Scene, Skin, linear, wide,
};
use crate::shapes::{self, Corner, Shape, Shapes};
use crate::skies::{AIRED, WASHED, aired, light_around, of_the_template, turned, without_pictures};
use crate::stack::{Bumped, LONG, Of, Stack, Worn, long_of, of_sky, sized, steps};
use crate::tune::Tune;
use crate::words::Words;
use bytemuck::{Pod, Zeroable};
use glam::{Mat4, Vec3, Vec4};
use image::RgbaImage;
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};
use std::ops::Range;
use std::sync::{Arc, Mutex};
use std::time::Duration;
use wgpu::util::{DeviceExt, DrawIndexedIndirectArgs};
use wgpu::{BufferUsages as Use, TextureFormat as Format, TextureUsages as For};

/// What is nearer or farther isn't seen, in studs.
pub const NEAR: f32 = 0.1;
/// Roblox draws nothing farther ahead than this: from three heights the F-16's sea ended at 99,200 to 101,700 studs.
pub const FAR: f32 = 100_000.;
const SUN: u32 = 2048;
/// The sun's pictures keep e to the height: 0.093 a stud in the near ones, measured on bars before a wall. It is the
/// same number over how deep each sees, and more would grow too large to count with.
const SHADE: f32 = 0.093 * 800.;
/// How far each of the sun's three pictures reaches to a side, in studs.
const SUNS: [f32; 3] = [24., 90., 700.];
/// How much of `LOW` in `scene.wgsl` counts at a game's `ShadowSoftness`. Six games have 0.2, and there it is all of it. The farm
/// has 0.12: read off the joints of its walls, which then have Roblox's light to within three hundredths, and it held for its hedges,
/// its house and what climbs there. Bars at a softness of 0 (card 45) want next to nothing too. Between those the cube is a guess,
/// and nobody has looked at a low thing's shadow at more than 0.2.
fn faint(softness: f32) -> f32 {
    (softness / 0.2).clamp(0., 1.).powi(3)
}
/// How wide what the sun sees is once it is softened.
const SOFT: u32 = 1024;
/// How strongly the color counts that a `SurfaceAppearance` lays over leaves. Read off card 169, three plants, each with its own color,
/// right to 2 in a hundred. All other colors count in the square, also that of the flight's clouds, which one sees through.
const TINT: f32 = 1.8;
const LAMP: u32 = 512;
/// What a lamp sees to one of its six sides: how wide, beside 1 before it, a little over the edge so that it can be softened
/// there, and how near, in studs.
const LAMP_SEES: f32 = 1.11;
const LAMP_NEAR: f32 = 0.3;
/// How wide the edge of a lamp's shadow is, in studs a stud away from the lamp: by how far the light goes, not by how far away
/// it is what throws the shadow. Read off wall lamps under a vault of the crypt in Studio, and off a spotlight on two floors, whose
/// edge is a little narrower. `ShadowSoftness` is 0.2 there: what another one does to a lamp isn't measured.
const LAMP_SOFT: f32 = 0.013;
const SPOT_SOFT: f32 = 0.0115;
/// The cosine of half the angle below which a spotlight has one picture, straight along its way, and not six along the world's:
/// read off the same two floors. `lamp_seen` in `scene.wgsl` has it, too.
const SPOT: f32 = 0.7072;
/// How high the picture is on which the glow is made.
const GLOW: u32 = 360;
/// The strongest light that the air before a thing takes from the haze toward the sun: read off card 34, with a `Glare` of 5.
const BLINDS: f32 = 3.;

/// How many lamps throw a shadow, of those that reach what is seen: the card keeps 256 pictures in one row, six for each. Ten,
/// counted from the eye on, left the far niches of the crypt light, and in Roblox they are black.
const SHADED: usize = 42;
const LAMPS: usize = 64;

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct One {
    x: Vec4,
    y: Vec4,
    z: Vec4,
    at: Vec4,
    color: Vec4,
    /// 0 plain, 1 a material, 2 a picture, 3 glowing, 4 a material laid in bands; its layer; studs, below 0 on a block, or
    /// for a picture 1 more than the layer of its bumps; how rough. 5 flies: its layer, how much it glows, how much the
    /// place's light counts. 6 is a picture with holes, 7 one over a color, which the next of them has. 9 is one of Roblox's own, in bands too.
    kind: Vec4,
    /// Where in the bands it begins, across and down (`measured.rs`).
    begins: Vec4,
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Shine {
    at: Vec4,
    way: Vec4,
    color: Vec4,
    more: Vec4,
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct World {
    view: Mat4,
    back: Mat4,
    suns: [Mat4; 3],
    /// How deep in each the level of the eye lies (`level_of`).
    levels: [Vec4; 3],
    eye: Vec4,
    way: Vec4,
    sun: Vec4,
    inside: Vec4,
    outside: Vec4,
    air: Vec4,
    decay: Vec4,
    more: Vec4,
    fog: Vec4,
    reach: Vec4,
    tune: [Vec4; 6],
    around: [Vec4; 9],
    /// How many dots the picture is wide and high, and how many a row of `first` holds.
    size: Vec4,
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Grade {
    size: Vec4,
    glow: Vec4,
    rays: Vec4,
    adds: Vec4,
    tint: Vec4,
}

#[repr(C)]
#[derive(Clone, Copy, Pod, Zeroable)]
struct Soil {
    at: [f32; 3],
    up: [f32; 3],
    share: [f32; 3],
    layer: [i32; 3],
    studs: [f32; 3],
    colors: [[f32; 3]; 3],
    /// Where in its picture each corner begins.
    spots: [[f32; 2]; 3],
    /// How much the heights of each corner's material count where it meets another, and how much it wins there anyway.
    rises: [[f32; 2]; 3],
}

/// The ground's pictures begin at another place at each corner, so that nobody sees them repeat. On Roblox a corner has a number `n`
/// from 0 to 255, and its picture is moved by `n / 3.3` of its own width across and by `floor(n * 2.66514) / 3.3` down. Found from
/// 18,859 corners on cards 112 to 114 and 116, the same in every material: the 256 numbers give 112 places, and each is there as often as the
/// rule says. The factor lies between 2.665138 and 2.665158, and 2 to the power of the root of 2 is in there.
///
/// Which corner gets which number isn't known (`platform/tried.md`). So the places are spread as wildly here, and none is the right one
/// but by luck, unless `read` has its number: `measured.rs`.
fn spot(at: Vec3, read: &Measured) -> [f32; 2] {
    let cell = at.to_array().map(|v| (v / 4.).round() as i32);
    if let Some(n) = read.corner(cell) {
        return place(n);
    }
    let [x, y, z] = cell.map(|v| v as u32);
    let wild = x
        .wrapping_mul(0x9E37_79B1)
        .wrapping_add(y.wrapping_mul(0x85EB_CA77))
        .wrapping_add(z.wrapping_mul(0xC2B2_AE3D));
    let wild = (wild ^ (wild >> 15)).wrapping_mul(0x2C1B_3C6D);
    // All 1,089 places and not Roblox's 112: either way the pictures are as far off, and so they stay as they were.
    let one = (wild ^ (wild >> 13)) % (33 * 33);
    [(one % 33) as f32 / 33., (one / 33) as f32 / 33.]
}

/// The place in its picture that the number of a corner stands for. In whole 33rds, so that no rounding comes in.
fn place(n: u32) -> [f32; 2] {
    let down = (f64::from(n) * std::f64::consts::SQRT_2.exp2()) as u32;
    [n, down].map(|n| ((33 - n * 10 % 33) % 33) as f32 / 33.)
}

/// Measured on grass, mud and earth. For the others it is the middle of these three.
fn rise(material: &str) -> [f32; 2] {
    match material {
        "LeafyGrass" => [1.24, 0.],
        "Mud" => [1.88, 0.55],
        "Ground" => [2.78, -0.79],
        _ => [1.9, 0.],
    }
}

/// Where the numbers of the ground's layers begin among those of all things, in `scene.wgsl` too.
const GROUND: u32 = 1 << 30;
/// So long a picture waits at once for what it shows, before it asks again whether all of it is here.
const LONGEST: Duration = Duration::from_millis(50);

/// Writes down what one of the things drawn is, by its number.
fn name_it(names: &mut Vec<String>, n: u32, what: String) {
    names.resize(n as usize, "something small".into());
    names.push(what);
}

/// The same shape in the same dress has the same name.
fn name_of(part: &Part) -> String {
    let worn = [&part.material, &part.variant, &part.wears];
    let worn: Vec<&str> = worn.into_iter().map(|w| w.as_str()).collect();
    format!("{} {}", part.shape, worn.join(" ").trim())
}

/// A part as the card is to have it.
struct Thing {
    one: One,
    /// The color that shows where its picture is clear.
    paint: Option<Vec4>,
    lies: Range<u32>,
    /// How far it reaches from its middle.
    far: f32,
    /// It wears a picture, and no color shows where that is clear.
    leaves: bool,
    /// Its picture has holes.
    holed: bool,
    /// Something behind it shows through.
    clear: bool,
    glass: bool,
    hides: bool,
    /// It neither darkens what is beside it nor throws a shadow: a stain, or what is more than half clear.
    plain: bool,
    casts: bool,
}

impl Thing {
    fn at(&self) -> Vec3 {
        self.one.at.truncate()
    }

    /// How far the box round it is from a place: 0 inside it.
    fn off(&self, from: Vec3) -> f32 {
        let to = from - self.at();
        let sides = [self.one.x, self.one.y, self.one.z];
        let on = sides.map(|way| to.dot(way.truncate()));
        (Vec3::from(on).abs() - Vec3::from(sides.map(|way| way.w)) / 2.)
            .max(Vec3::ZERO)
            .length()
    }
}

/// The parts of a scene as the card is to have them. Each is reckoned when it came or changed, and kept: from one picture of
/// the farm to the next some 65 of its 7,700 parts change, and reckoning all of them took more time than everything else.
#[derive(Default)]
struct Things {
    /// By their shape and their name, for what has the same shape is drawn with one call.
    all: BTreeMap<(String, String), Thing>,
    shape_of: HashMap<String, String>,
    /// Those whose shape has bones: `skins` draws them as they were made.
    boned: BTreeSet<String>,
    /// Those whose shape isn't here, each with the model that it should be in.
    lost: HashMap<String, String>,
}

impl Things {
    fn take_out(&mut self, name: &str) {
        if let Some(shape) = self.shape_of.remove(name) {
            self.all.remove(&(shape, name.into()));
        }
        self.boned.remove(name);
        self.lost.remove(name);
    }
}

/// Corners and things that are drawn with one call.
#[derive(Clone)]
struct Call {
    corners: Range<u32>,
    /// Which corner its triangles begin to count from.
    base: i32,
    ones: Range<u32>,
    leaves: bool,
    flies: bool,
    glass: bool,
    /// The `One::kind` that they all are, where it matters.
    kind: usize,
}

/// What is to be drawn, handed to the driver as one list: one call for each thing took most of a picture's time outside the
/// graphics card.
#[derive(Default)]
struct Orders(Vec<DrawIndexedIndirectArgs>);

impl Orders {
    fn of<'a>(&mut self, calls: impl Iterator<Item = &'a Call>) -> Range<usize> {
        let from = self.0.len();
        self.0.extend(calls.map(|c| DrawIndexedIndirectArgs {
            index_count: c.corners.len() as u32,
            instance_count: c.ones.len() as u32,
            first_index: c.corners.start,
            base_vertex: c.base,
            first_instance: c.ones.start,
        }));
        from..self.0.len()
    }

    /// For the driver to read.
    fn laid(&self, by: &Drawer) -> wgpu::Buffer {
        let none = [DrawIndexedIndirectArgs::default()];
        let all = if self.0.is_empty() {
            &none
        } else {
            &self.0[..]
        };
        let bytes: Vec<u8> = all.iter().flat_map(|a| a.as_bytes().to_vec()).collect();
        by.buffer(&bytes, Use::INDIRECT)
    }
}

fn draw(pass: &mut wgpu::RenderPass, laid: &wgpu::Buffer, orders: &Range<usize>) {
    if !orders.is_empty() {
        let from = (orders.start * size_of::<DrawIndexedIndirectArgs>()) as u64;
        pass.multi_draw_indexed_indirect(laid, from, orders.len() as u32);
    }
}

/// What a graphics card had to do for a picture, asked of the driver itself: how many triangles were in sight, and how
/// many dots were colored, also those that something else then covered. For guessing how fast a game runs (`LOOK_COUNT`).
struct Count {
    set: wgpu::QuerySet,
    whats: Mutex<Vec<&'static str>>,
}

impl Count {
    const MOST: u32 = 4096;

    fn begin(of: &Option<Count>, pass: &mut wgpu::RenderPass, what: &'static str) {
        let Some(of) = of else { return };
        let mut whats = of.whats.lock().unwrap();
        assert!((whats.len() as u32) < Count::MOST, "too much to count");
        pass.begin_pipeline_statistics_query(&of.set, whats.len() as u32);
        whats.push(what);
    }

    fn end(of: &Option<Count>, pass: &mut wgpu::RenderPass) {
        if of.is_some() {
            pass.end_pipeline_statistics_query();
        }
    }
}

/// How many triangles were in sight and how many dots were colored, by what they were for.
pub type Counted = BTreeMap<&'static str, [u64; 3]>;

/// What one picture leaves for the next (`Drawer::keep`).
#[derive(Default)]
struct Kept {
    textures: Vec<wgpu::Texture>,
    /// How many of them this picture has asked for.
    asked: usize,
    corners: Room,
    threes: Room,
    made: Room,
    /// Rows of numbers that the picture before had, and those of this one.
    free: Vec<wgpu::Buffer>,
    used: Vec<wgpu::Buffer>,
}

/// A buffer with room to grow, and how many bytes of what stays lie in it.
#[derive(Default)]
struct Room(Option<wgpu::Buffer>, usize);

/// A picture as the card has it: its light, how near each dot is, and its colors.
struct Painted {
    light: wgpu::Texture,
    near: wgpu::TextureView,
    last: wgpu::Texture,
}

/// A picture, and how far each point of it is from the eye where something needs to know.
pub struct Drawn {
    pub count: Option<Counted>,
    pub picture: RgbaImage,
    pub far: Option<Vec<f32>>,
    /// One part of the light, `Tune::part`: four halves of a float for each dot, before the camera makes a picture of it.
    pub light: Option<Vec<u8>>,
}

/// A picture that the device is drawing. Until somebody waits for it, the next one can be made ready beside it.
pub struct Drawing {
    device: wgpu::Device,
    until: wgpu::SubmissionIndex,
    wide: u32,
    high: u32,
    picture: wgpu::Buffer,
    far: Option<wgpu::Buffer>,
    light: Option<wgpu::Buffer>,
    count: Option<(Vec<&'static str>, wgpu::Buffer)>,
    of_lamps: u64,
    /// The corners that Roblox leaves out, since something plain stands before them (`hidden.rs`).
    hidden: u64,
}

/// A picture before its light: what is seen is sorted, and its shadows are drawn with it when it is first drawn.
pub struct Ready {
    /// The driver lets nobody make or drop a view while it draws, so whatever is asked of it for a picture is asked at once:
    /// asked for in two halves, the second one kept the next picture from being made ready beside it.
    shadows: Mutex<Option<wgpu::CommandBuffer>>,
    world: World,
    world_b: wgpu::Buffer,
    corners: wgpu::Buffer,
    threes: wgpu::Buffer,
    all: wgpu::BindGroup,
    dark: wgpu::BindGroup,
    calls: Calls,
    wide: u32,
    high: u32,
}

#[derive(Default)]
struct Calls {
    seen: Vec<Call>,
    /// Leaves and grass darken what is beside them, too, up to 340 studs away (`fs_touched` in `shade.wgsl`),
    /// whether they throw a shadow or not.
    dims: Vec<Call>,
    clear: Vec<Call>,
    suns: [Vec<Call>; 3],
    /// Whether something that throws a shadow moved in what each of the sun's pictures sees: Roblox draws a picture of
    /// shadows again only then. In the app, views in which all stands still had no triangle in any shadow.
    stirred: [bool; 3],
    lamps: Vec<Vec<Call>>,
    /// The corners that all lamps with a shadow see, for `LOOK_COUNT`: Roblox draws a shadow for each of them, and here only
    /// the nearest have one.
    of_lamps: u64,
    /// The corners that Roblox leaves out, since something plain stands before them (`hidden.rs`).
    hidden: u64,
    /// What each of the `ones` is, for whoever asks whose dot it is.
    names: Vec<String>,
    /// Which of the `ones` each part is that a `Highlight` lights up.
    lit: HashMap<String, u32>,
}

pub struct Drawer {
    device: wgpu::Device,
    queue: wgpu::Queue,
    pub driver: String,
    shapes: Shapes,
    /// The corners of all shapes in one row, and where each shape's are.
    /// Each corner once, and which three of them make each triangle. Most corners belong to several, and reckoning them once
    /// takes a fifth off a picture's time.
    corners: Vec<Corner>,
    threes: Vec<u32>,
    count: Option<Count>,
    lies: HashMap<String, Range<u32>>,
    /// The shapes of skins, which are bent anew for each picture.
    folds: HashMap<String, Fold>,
    materials: HashMap<String, (u32, f32, Laid)>,
    /// The small picture that the bands follow.
    field: wgpu::Buffer,
    measured: Measured,
    /// Where the pictures by their ids are, and which layers each `SurfaceAppearance` wears, of its color and of the rest.
    pictures: HashMap<String, String>,
    /// The files among them that are of a material.
    of_materials: HashSet<String>,
    colored: HashMap<String, Option<u32>>,
    bumped: HashMap<String, u32>,
    worn: HashMap<String, (Option<u32>, u32)>,
    grains: [Stack; 3],
    worn_colors: Worn,
    worn_bumps: Worn,
    sky: Stack,
    sky_of: String,
    /// The sky's sides, as small as the air needs them, how they look through the air, and for which air.
    sides: Vec<Vec<RgbaImage>>,
    aired: wgpu::Texture,
    aired_for: Option<[f32; 12]>,
    pipes: Pipes,
    smooth: wgpu::Sampler,
    held: wgpu::Sampler,
    /// How much of what is around it a thing mirrors, by how rough it is and how flat one looks at it.
    thrown: wgpu::Buffer,
    has_sky: bool,
    around: [Vec4; 9],
    ground: Option<(u32, wgpu::Buffer, u32)>,
    pub tune: Tune,
    pub missing: BTreeMap<String, usize>,
    /// The skins that the last picture shows pulled apart, and by how many studs.
    pub torn: Vec<(String, f32)>,
    words: Arc<Words>,
    /// The screens on things: what each shows, and among which pictures it lies. The next look's take the same places.
    screens: Vec<(String, u32)>,
    /// They as things.
    sheets: Vec<Part>,
    things: Things,
    /// What the parts wear whose pictures nobody has asked for yet.
    undressed: BTreeSet<String>,
    /// Whether somebody asks whose each dot is.
    named: bool,
    kept: Option<Mutex<Kept>>,
    /// The skins as they were made, where the card bends them itself.
    by_card: Option<OnCard>,
    /// Where pictures are read beside the drawing, and whether each picture of the window waits for those that it shows.
    early: Option<Early>,
    pub waits: bool,
}

/// One way to draw, for any kind of thing (`One::kind`, and `shown` in `scene.wgsl`), and the same for one kind alone, where
/// there is much of it: the driver then leaves out all that only the others need.
struct Kinds {
    any: wgpu::RenderPipeline,
    alone: Vec<(usize, wgpu::RenderPipeline)>,
}

impl Kinds {
    fn of(&self, kind: usize) -> &wgpu::RenderPipeline {
        let alone = self.alone.iter().find(|(of, _)| *of == kind);
        alone.map_or(&self.any, |(_, with)| with)
    }
}

struct Pipes {
    all: wgpu::BindGroupLayout,
    dark: wgpu::BindGroupLayout,
    shades: wgpu::BindGroupLayout,
    two: wgpu::RenderPipeline,
    lamp: wgpu::RenderPipeline,
    touched: wgpu::RenderPipeline,
    even: wgpu::RenderPipeline,
    softer: wgpu::RenderPipeline,
    one: wgpu::BindGroupLayout,
    last: wgpu::BindGroupLayout,
    glow: wgpu::BindGroupLayout,
    bright: wgpu::RenderPipeline,
    soft: wgpu::RenderPipeline,
    seen: Kinds,
    clear: wgpu::RenderPipeline,
    /// Glass: what of the light behind it comes through, and then what it adds.
    glass: [wgpu::RenderPipeline; 2],
    near: wgpu::RenderPipeline,
    hides: wgpu::RenderPipeline,
    leafy: Kinds,
    flying: wgpu::RenderPipeline,
    ground: wgpu::RenderPipeline,
    sky: wgpu::RenderPipeline,
    /// What is in the way of the sun, and of a lamp: there only the sides that face it. Seen where the crypt's stairs end,
    /// whose arch has no side toward the hall that keeps light from it. In the farm and the evening the sun is stopped by both.
    shadow: [wgpu::RenderPipeline; 2],
    leaf: [wgpu::RenderPipeline; 2],
    soil: wgpu::RenderPipeline,
    /// The same three for what the eye sees, which is told apart as finely far away as near: whole things, leaves and ground.
    first: [wgpu::RenderPipeline; 3],
    grade: wgpu::RenderPipeline,
    whose: wgpu::RenderPipeline,
    whose_ground: wgpu::RenderPipeline,
    deep: wgpu::BindGroupLayout,
    depth: wgpu::RenderPipeline,
}

fn open(path: &str) -> Option<RgbaImage> {
    if path.is_empty() {
        return None;
    }
    match image::open(path) {
        Ok(picture) => Some(picture.to_rgba8()),
        Err(why) => {
            eprintln!("can't read {path}: {why}");
            None
        }
    }
}

/// Reads many pictures at once.
fn open_all(paths: &[String]) -> Vec<Option<RgbaImage>> {
    std::thread::scope(|s| {
        let each: Vec<_> = paths.iter().map(|p| s.spawn(|| open(p))).collect();
        each.into_iter().map(|r| r.join().ok().flatten()).collect()
    })
}

/// Reads the three pictures of each material. Its bumps then also say how high each spot lies.
fn open_grains(paths: &[String]) -> Vec<Option<RgbaImage>> {
    std::thread::scope(|s| {
        let each: Vec<_> = paths
            .iter()
            .enumerate()
            .map(|(k, path)| {
                s.spawn(move || {
                    let mut picture = open(path)?;
                    if k % 3 == 1 {
                        crate::height::into(&mut picture);
                    }
                    Some(picture)
                })
            })
            .collect();
        each.into_iter().map(|r| r.join().ok().flatten()).collect()
    })
}

/// Bumps, how rough something is and how much of a metal, as a `.glb` says it: its green, and its blue times a number.
fn of_file(bumps: Option<&RgbaImage>, rough: Option<&RgbaImage>, metal: f32) -> Bumped {
    let long = long_of([bumps, rough]);
    let [bumps, rough] = [bumps, rough].map(|p| p.cloned().map(|p| sized(p, long)));
    let all = RgbaImage::from_fn(long, long, |x, y| {
        let [a, b] = bumps.as_ref().map_or([128, 128], |p| {
            let p = p.get_pixel(x, y).0;
            [p[0], p[1]]
        });
        let [_, r, m, _] = rough
            .as_ref()
            .map_or([255, 255, 0, 255], |p| p.get_pixel(x, y).0);
        image::Rgba([a, b, r, (m as f32 * metal) as u8])
    });
    (all, bumps)
}

/// Bumps, how rough and how much of a metal, in one picture. What has no bumps is no metal, whatever its picture says.
fn packed([bumps, rough, metal]: [Option<RgbaImage>; 3]) -> Bumped {
    let metal = metal.filter(|_| bumps.is_some());
    let long = long_of([&bumps, &rough, &metal].map(Option::as_ref));
    let [bumps, rough, metal] = [bumps, rough, metal].map(|p| p.map(|p| sized(p, long)));
    let all = RgbaImage::from_fn(long, long, |x, y| {
        let of = |p: &Option<RgbaImage>, k: usize, usual: u8| {
            p.as_ref().map_or(usual, |p| p.get_pixel(x, y).0[k])
        };
        image::Rgba([
            of(&bumps, 0, 128),
            of(&bumps, 1, 128),
            of(&rough, 0, 255),
            of(&metal, 0, 0),
        ])
    });
    (all, bumps)
}

fn material_of(name: &str) -> f32 {
    match name {
        "Glass" => 0.08,
        "SmoothPlastic" => 0.464,
        "Plastic" => 0.666,
        "Metal" | "DiamondPlate" | "Foil" => 0.35,
        "Neon" => 1.,
        // Floors in the sun from five steepnesses, toward it and away (cards 108 and 109): Ground is right at 0.92.
        "Concrete" => 0.75,
        "Slate" => 0.76,
        "Ground" | "Grass" => 1.,
        _ => 0.92,
    }
}

/// How rough a `MaterialVariant` without a picture for it is. Such a one leaves the part its own color, too: read off the evening's
/// sandbags in two views, 12 and 14 of 255 too dark before and 3 too light now. At 0.45, 0.75 and 0.92 they are farther off.
const BARE: f32 = 0.6;

/// A number of light in the 16 bits that a picture of light has for it.
fn short(x: f32) -> u16 {
    let x = x.clamp(0.0001, 60000.);
    ((x.to_bits() >> 13) - (112 << 10)) as u16
}

/// What Roblox's own materials make of a part's color: they multiply it, and some keep so much of their own of it. Fitted to
/// three cards with all of them, white, grey and red, in even light, each within 1 of 255 but Brick and Pavement (2 to 3).
/// Only the mean of each is known here, never its picture, which is Roblox's.
const MATERIALS: [(&str, [f32; 3], f32); 39] = [
    ("Wood", [0.717, 0.696, 0.670], 0.00),
    ("WoodPlanks", [0.783, 0.784, 0.777], 0.01),
    ("Marble", [0.672, 0.684, 0.723], 0.07),
    ("Basalt", [0.582, 0.583, 0.576], 0.15),
    ("Slate", [0.915, 0.911, 0.915], 0.01),
    ("CrackedLava", [0.277, 0.287, 0.299], 0.43),
    ("Concrete", [0.861, 0.862, 0.860], 0.00),
    ("Limestone", [0.967, 0.959, 0.938], 0.04),
    ("Granite", [0.793, 0.778, 0.754], 0.00),
    ("Pavement", [0.819, 0.822, 0.824], 0.12),
    ("Brick", [0.867, 0.808, 0.764], 0.21),
    ("Pebble", [0.764, 0.763, 0.754], 0.17),
    ("Cobblestone", [0.827, 0.827, 0.828], 0.10),
    ("Rock", [0.784, 0.784, 0.777], 0.06),
    ("Sandstone", [0.933, 0.900, 0.882], 0.09),
    ("CorrodedMetal", [0.772, 0.632, 0.565], 0.54),
    ("DiamondPlate", [0.989, 0.989, 0.989], 0.00),
    ("Foil", [0.989, 0.989, 0.989], 0.00),
    ("Metal", [0.866, 0.865, 0.865], 0.00),
    ("Grass", [0.735, 0.731, 0.700], 0.12),
    ("LeafyGrass", [0.673, 0.653, 0.638], 0.15),
    ("Sand", [0.829, 0.819, 0.793], 0.13),
    ("Fabric", [0.836, 0.837, 0.834], 0.00),
    ("Snow", [0.922, 0.924, 0.926], 0.00),
    ("Mud", [0.331, 0.276, 0.205], 0.00),
    ("Ground", [0.606, 0.605, 0.587], 0.13),
    ("Asphalt", [0.868, 0.867, 0.869], 0.18),
    ("Salt", [0.964, 0.964, 0.966], 0.00),
    ("Ice", [0.897, 0.913, 0.925], 0.06),
    ("Glacier", [0.860, 0.874, 0.876], 0.11),
    ("Glass", [0.979, 0.978, 0.979], 0.00),
    ("Cardboard", [0.623, 0.623, 0.624], 0.00),
    ("Carpet", [0.777, 0.777, 0.776], 0.21),
    ("CeramicTiles", [0.921, 0.921, 0.920], 0.02),
    ("ClayRoofTiles", [0.638, 0.637, 0.639], 0.00),
    ("RoofShingles", [0.754, 0.755, 0.729], 0.00),
    ("Leather", [0.857, 0.858, 0.856], 0.00),
    ("Plaster", [0.795, 0.776, 0.742], 0.00),
    ("Rubber", [0.787, 0.790, 0.786], 0.01),
];

fn on_material(name: &str, color: Vec3) -> Vec3 {
    match MATERIALS.iter().find(|one| one.0 == name) {
        Some((_, times, keeps)) => Vec3::from(*times) * (*keeps + (1. - keeps) * color),
        None => color,
    }
}

/// What each `Highlight` of the scene marks in a picture, by number, and how many dots wide its line is there.
fn marked<'a>(scene: &'a Scene, ready: &Ready) -> (Vec<(&'a Lit, HashSet<u32>)>, f32) {
    let ones = |lit: &Lit| -> HashSet<u32> {
        let of = |id| ready.calls.lit.get(id).copied();
        lit.parts.iter().filter_map(of).collect()
    };
    let list = scene.lit.iter().map(|lit| (lit, ones(lit)));
    let list = list.filter(|(_, ones)| !ones.is_empty()).collect();
    (list, (3. * ready.high as f32 / 1440.).max(1.))
}

/// Lets those calls stand together whose things follow each other.
/// Mixes a color into a dot of the picture, by how clear the color is and by a share.
fn mixed(picture: &mut RgbaImage, x: i64, y: i64, with: &[f32; 4], share: f32) {
    let (Ok(x), Ok(y)) = (u32::try_from(x), u32::try_from(y)) else {
        return;
    };
    if let Some(dot) = picture.get_pixel_mut_checked(x, y) {
        for (c, own) in dot.0.iter_mut().zip(with) {
            *c = (*c as f32 + (own * 255. - *c as f32) * (1. - with[3]) * share).round() as u8;
        }
    }
}

fn call(list: &mut Vec<Call>, corners: &Range<u32>, one: u32, leaves: bool, kind: usize) {
    call_from(list, corners, 0, one, leaves, kind);
}

fn call_from(
    list: &mut Vec<Call>,
    corners: &Range<u32>,
    base: i32,
    one: u32,
    leaves: bool,
    kind: usize,
) {
    if let Some(last) = list.last_mut()
        && last.corners == *corners
        && last.base == base
        && last.ones.end == one
        && last.leaves == leaves
        && last.kind == kind
        && !last.flies
        && !last.glass
    {
        last.ones.end += 1;
        return;
    }
    list.push(Call {
        corners: corners.clone(),
        base,
        ones: one..one + 1,
        leaves,
        flies: false,
        glass: false,
        kind,
    });
}

/// How many numbers a row of a picture so wide holds once it is copied: a row begins at a multiple of 256 bytes.
fn row_of(wide: u32) -> u32 {
    wide.next_multiple_of(64)
}

/// The six planes that shut in what a view sees.
fn planes(view: &Mat4) -> [Vec4; 6] {
    let r = [view.row(0), view.row(1), view.row(2), view.row(3)];
    [
        r[3] + r[0],
        r[3] - r[0],
        r[3] + r[1],
        r[3] - r[1],
        r[2],
        r[3] - r[2],
    ]
    .map(|p| p / p.truncate().length().max(1e-9))
}

fn sees(planes: &[Vec4; 6], at: Vec3, wide: f32) -> bool {
    planes.iter().all(|p| p.truncate().dot(at) + p.w > -wide)
}

/// The light that a `SunRaysEffect` lays over the picture: where the sun is, to the right and up as the eye sees it, how strong the
/// light is, and over how much of the way to the sun each dot gathers it (`last.wgsl`); and then how high the picture is one ahead of
/// the eye. Fitted to the farm's sixth picture (`Intensity` 0.03, `Spread` 0.6) and the F-16's (0.06 and 0.5) at once: one strength and
/// one share of `Spread` go for both, in the sky and over dark things below it. It fades until the sun stands beside the eye.
/// What stands before the sun still has to be measured: in neither picture does anything, and what stands between a dot and
/// the sun changed nothing there.
fn rays(scene: &Scene, ready: &Ready) -> (Vec4, f32) {
    let up = ready.world.view.row(1).truncate();
    let high = 1. / up.length();
    let right = ready.world.view.row(0).truncate().normalize();
    let sun = ready.world.way.truncate();
    let strong = scene.number("SunRaysEffect.Intensity", 0.);
    let ahead = (ready.world.view * sun.extend(0.)).w - 0.05;
    if strong <= 0. || ahead <= 0. || sun.y <= 0. {
        return (Vec4::ZERO, high);
    }
    let spread = scene.number("SunRaysEffect.Spread", 1.);
    (
        Vec4::new(
            sun.dot(right),
            sun.dot(up) * high,
            17.8 * strong * ahead,
            (1.17 * spread).min(1.),
        ),
        high,
    )
}

fn way_of_sun(scene: &Scene) -> Vec3 {
    scene.three("Sun", Vec3::new(0.4, 0.8, 0.4)).normalize()
}

/// How much brighter a `Glare` of 0.3 makes the haze before things. In the sky it is 0.37 (scene.wgsl): with that number here
/// the racer's sea gets too bright, and why the two differ nobody knows.
const GLARE: f32 = 0.2;

/// How much of its light a low sun keeps, by how high it stands (1 is straight above), beside one at 0.62, where the known cards
/// stand. Read off plain things in full sun: 0.92 at 0.133 (the evening), 0.977 at 0.227 (card 103), 0.98 at 0.25 (the racer),
/// and 1.00 at 0.44 (card 170). One curve goes through all four. Lower than 0.129 nobody has measured it.
fn of_low_sun(high: f32) -> f32 {
    (high.max(0.) / high.hypot(0.0555) * 1.004).min(1.)
}

/// How much light the sky's pictures give. With the sun far below the horizon they are black, and so are the air and all that
/// mirrors them: seen in the crypt, whose sun stands 66 degrees below. In the evening, 8 degrees above, they are whole.
/// Between the two nobody has measured, so it fades from the horizon down to 12 degrees below, where a real sky is dark.
fn by_day(scene: &Scene) -> f32 {
    let high = scene.three("Sun", Vec3::Y).normalize().y;
    (1. + high / 0.2).clamp(0., 1.)
}

impl Drawer {
    pub fn new(files: &Files, words: Arc<Words>) -> Result<Drawer, String> {
        Drawer::on(|| device(&instance(), None), files, words)
    }

    /// The same on the card that `found` gives: a window has asked for one that can draw into it.
    pub fn on(
        found: impl FnOnce() -> Result<Card, String> + Send,
        files: &Files,
        words: Arc<Words>,
    ) -> Result<Drawer, String> {
        // Everything of the game's files, read at the same time.
        let mut shapes = shapes::simple();
        let at = |id: &String| files.pictures.get(id).cloned().unwrap_or_default();
        let paths: Vec<String> = files
            .materials
            .iter()
            .flat_map(|m| [at(&m.color), at(&m.bumps), at(&m.rough)])
            .collect();
        let (models, grains, device) = std::thread::scope(|s| {
            let models: Vec<_> = files
                .models
                .iter()
                .map(|(name, path)| s.spawn(move || shapes::read(name, path)))
                .collect();
            let grains = s.spawn(|| open_grains(&paths));
            let device = s.spawn(found);
            (
                models
                    .into_iter()
                    .map(|m| m.join().expect("a file is read"))
                    .collect::<Vec<_>>(),
                grains.join().expect("they are read"),
                device.join().expect("a driver answers"),
            )
        });
        let Card {
            device,
            queue,
            adapter,
        } = device?;
        let driver = adapter.get_info().name;
        let counts = device
            .features()
            .contains(wgpu::Features::PIPELINE_STATISTICS_QUERY);
        let count = counts.then(|| Count {
            set: device.create_query_set(&wgpu::QuerySetDescriptor {
                label: None,
                ty: wgpu::QueryType::PipelineStatistics(
                    wgpu::PipelineStatisticsTypes::CLIPPER_INVOCATIONS
                        | wgpu::PipelineStatisticsTypes::CLIPPER_PRIMITIVES_OUT
                        | wgpu::PipelineStatisticsTypes::FRAGMENT_SHADER_INVOCATIONS,
                ),
                count: Count::MOST,
            }),
            whats: Default::default(),
        });
        let mut pictures: Vec<RgbaImage> = vec![];
        let mut roughs: Vec<Bumped> = vec![];
        for model in models {
            let model = model?;
            // A picture serves many shapes, and is either seen or says how rough something is.
            let (mut seen, mut felt) = (HashMap::new(), HashMap::new());
            let mut names: Vec<_> = model.shapes.into_iter().collect();
            names.sort_by(|a, b| a.0.cmp(&b.0));
            for (name, mut shape) in names {
                shape.picture = shape.picture.map(|p| {
                    *seen.entry(p).or_insert_with(|| {
                        pictures.push(model.pictures[p].clone());
                        pictures.len() - 1
                    })
                });
                if shape.rough.is_some() || shape.bumps.is_some() {
                    let all = (shape.rough, shape.bumps, shape.metal.to_bits());
                    shape.rough = Some(*felt.entry(all).or_insert_with(|| {
                        let of = |p: Option<usize>| p.map(|p| &model.pictures[p]);
                        roughs.push(of_file(of(shape.bumps), of(shape.rough), shape.metal));
                        roughs.len() - 1
                    }));
                }
                shapes.insert(name, shape);
            }
        }

        let mut materials = HashMap::new();
        let mut three: [Vec<RgbaImage>; 3] = Default::default();
        let mut grains = grains.into_iter();
        for m in &files.materials {
            let own = [grains.next(), grains.next(), grains.next()].map(Option::flatten);
            if let [Some(color), Some(bump), Some(rough)] = own {
                materials.insert(m.name.clone(), (three[0].len() as u32, m.tile, m.laid));
                for (list, picture) in three.iter_mut().zip([color, bump, rough]) {
                    list.push(picture);
                }
            }
        }
        let stack = |list: Vec<RgbaImage>, of, cube| {
            let mut to = Stack::new(
                &device,
                matches!(of, Of::Colors | Of::Laid),
                cube,
                list.len() as u32,
                LONG,
            );
            let list = list.into_iter().map(|p| (p, None)).collect();
            to.add(&device, &queue, steps(list, of, LONG));
            to
        };
        let [colors, bumps, roughs_] = three;
        let grains = [
            stack(colors, Of::Laid, false),
            stack(bumps, Of::Ground, false),
            stack(roughs_, Of::Numbers, false),
        ];
        let [mut worn_colors, mut worn_bumps] =
            [true, false].map(|light| Worn::new(&device, light));
        let pictures = pictures.into_iter().map(|p| (p, None)).collect();
        let colored = worn_colors.add(&device, &queue, pictures);
        let bumped = worn_bumps.add(&device, &queue, roughs);
        for shape in shapes.values_mut() {
            shape.picture = shape.picture.map(|p| colored[p] as usize);
            shape.rough = shape.rough.map(|r| bumped[r] as usize);
        }
        let sky = stack(vec![], Of::Colors, true);
        let aired = device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size: wgpu::Extent3d {
                width: AIRED,
                height: AIRED,
                depth_or_array_layers: 6,
            },
            mip_level_count: WASHED,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: Format::Rgba16Float,
            usage: For::TEXTURE_BINDING | For::COPY_DST,
            view_formats: &[],
        });

        let pipes = pipes(&device);
        let thrown = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: None,
            contents: bytemuck::cast_slice(&crate::mirror::thrown()),
            usage: Use::STORAGE,
        });
        let field: Vec<f32> = match open(&files.field) {
            Some(one) => one.pixels().map(|p| p.0[0] as f32 / 255.).collect(),
            None => vec![0.; 32 * 32],
        };
        let field = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
            label: None,
            contents: bytemuck::cast_slice(&field),
            usage: Use::STORAGE,
        });
        let repeat = wgpu::AddressMode::Repeat;
        let linear = wgpu::FilterMode::Linear;
        let smooth = device.create_sampler(&wgpu::SamplerDescriptor {
            address_mode_u: repeat,
            address_mode_v: repeat,
            mag_filter: linear,
            min_filter: linear,
            mipmap_filter: linear,
            anisotropy_clamp: 8,
            ..Default::default()
        });
        let held = device.create_sampler(&wgpu::SamplerDescriptor {
            mag_filter: linear,
            min_filter: linear,
            mipmap_filter: linear,
            ..Default::default()
        });
        Ok(Drawer {
            device,
            queue,
            driver,
            shapes,
            corners: vec![],
            threes: vec![],
            folds: HashMap::new(),
            lies: HashMap::new(),
            count,
            materials,
            pictures: files.pictures.clone(),
            of_materials: paths.iter().cloned().collect(),
            colored: HashMap::new(),
            bumped: HashMap::new(),
            worn: HashMap::new(),
            grains,
            worn_colors,
            worn_bumps,
            sky,
            sky_of: String::new(),
            sides: vec![],
            aired,
            aired_for: None,
            pipes,
            smooth,
            thrown,
            field,
            measured: Measured::read()?,
            held,
            has_sky: false,
            around: [Vec4::ZERO; 9],
            ground: None,
            tune: Tune::default(),
            missing: BTreeMap::new(),
            torn: vec![],
            words,
            screens: vec![],
            sheets: vec![],
            things: Things::default(),
            undressed: BTreeSet::new(),
            named: std::env::var_os("LOOK_WHOSE").is_some(),
            kept: None,
            by_card: None,
            early: None,
            waits: true,
        })
    }

    /// From now on each picture uses the textures and buffers of the one before it, as a window wants it: made anew they take
    /// longer than the picture. So each `ready` has to be drawn before the next one begins.
    pub fn keep(&mut self) {
        self.kept = Some(Default::default());
        self.by_card = Some(OnCard::new(&self.device));
        let mut early = Early::new();
        for (id, path) in &self.pictures {
            if !self.of_materials.contains(path) {
                let path = path.clone();
                let reads = move || Some((open(&path).filter(early::of_colors)?, None));
                early.ask(Key::Color(id.clone()), true, Box::new(reads));
            }
        }
        self.early = Some(early);
    }

    /// Brings what was read meanwhile to the card, while nobody waits for a picture. Says whether more is to come.
    pub fn gathers(&mut self, long: Duration) -> bool {
        let more = self.early.as_ref().is_some_and(Early::more);
        if more {
            self.comes(Some(long));
        }
        more
    }

    /// From now on the game needs the processor more than we do.
    pub fn plays(&self) {
        self.early.iter().for_each(Early::plays);
    }

    /// What was read beside the drawing finds its place among what things wear.
    fn comes(&mut self, waits: Option<Duration>) {
        let Some(early) = &mut self.early else { return };
        let (colors, rest) = (&mut self.worn_colors, &mut self.worn_bumps);
        for (key, number) in early.come(waits, &self.device, &self.queue, colors, rest) {
            match key {
                Key::Color(id) => {
                    self.colored.insert(id, number);
                }
                // 1 more than its layer, since 0 is none.
                Key::Rest(all) => {
                    self.bumped.insert(all, number.map_or(0, |layer| layer + 1));
                }
            }
        }
    }

    /// The same as `dress` where pictures are read beside the drawing: what isn't there yet is asked for, and comes with a later
    /// picture.
    fn dress_early(&mut self, scene: &Scene, mut wanted: BTreeSet<String>) -> HashSet<String> {
        let flown = scene.flights.iter().map(|f| &f.emitter.picture);
        let flown = flown.chain(scene.ribbons.iter().map(|r| &r.picture));
        let flown: Vec<&String> = flown.filter(|id| !self.colored.contains_key(*id)).collect();
        let at = |id: &String| self.pictures.get(id).cloned().unwrap_or_default();
        let mut asks: Vec<(Key, Reads)> = vec![];
        for id in &flown {
            let (path, name) = (at(id), id.to_string());
            let reads = move || Some((flies::picture(&name, open(&path))?, None));
            asks.push((Key::Color(id.to_string()), Box::new(reads)));
        }
        let mut come = HashSet::new();
        for worn in wanted.iter().filter_map(|name| scene.worn.get(name)) {
            if !self.colored.contains_key(&worn.color) {
                let path = at(&worn.color);
                let reads = move || Some((open(&path)?, None));
                asks.push((Key::Color(worn.color.clone()), Box::new(reads)));
            }
            let rest = [&worn.bumps, &worn.rough, &worn.metal];
            let all = rest.map(String::as_str).join(" ");
            if !all.trim().is_empty() && !self.bumped.contains_key(&all) {
                let paths = rest.map(at);
                let reads = move || Some(packed(paths.map(|path| open(&path))));
                asks.push((Key::Rest(all), Box::new(reads)));
            }
        }
        if let Some(early) = &mut self.early {
            for (key, reads) in asks {
                early.ask(key, false, reads);
            }
        }
        loop {
            self.comes(self.waits.then_some(LONGEST));
            wanted.retain(|name| {
                let Some(worn) = scene.worn.get(name) else {
                    return true;
                };
                let rest = [&worn.bumps, &worn.rough, &worn.metal];
                let all = rest.map(String::as_str).join(" ");
                let rest = match all.trim() {
                    "" => Some(0),
                    _ => self.bumped.get(&all).copied(),
                };
                if let Some(color) = self.colored.get(&worn.color) {
                    let now = (*color, rest.unwrap_or(0));
                    if self.worn.insert(name.clone(), now) != Some(now) {
                        come.insert(name.clone());
                    }
                }
                rest.is_none() || !self.colored.contains_key(&worn.color)
            });
            let here = flown.iter().all(|id| self.colored.contains_key(*id))
                && !wanted.iter().any(|name| scene.worn.contains_key(name));
            if here || !self.waits {
                break;
            }
        }
        self.undressed = wanted;
        come
    }

    /// Goes through what came, changed or went since the last picture, and through whatever the scene shows for the first time:
    /// shapes that the game made itself, the sky, and the pictures of what somebody wears.
    fn fetch(&mut self, scene: &mut Scene) {
        let mut touched = std::mem::take(&mut scene.touched);
        let made: HashSet<String> = scene.made.iter().map(|made| made.name.clone()).collect();
        for made in scene.made.drain(..) {
            self.take(made);
        }
        for part in touched.iter().filter_map(|name| scene.parts.get(name)) {
            if !self.worn.contains_key(&part.wears) {
                self.undressed.insert(part.wears.clone());
            }
        }
        let worn = self.dress(scene);
        if !made.is_empty() || !worn.is_empty() {
            let anew = scene.parts.iter().filter(|(_, part)| {
                let one = part.shape.strip_suffix(BOTH).unwrap_or(&part.shape);
                made.contains(one) || worn.contains(&part.wears)
            });
            touched.extend(anew.map(|(name, _)| name.clone()));
        }
        for shape in ["Block", "Cylinder", "Ball", "Sheet"] {
            self.lay_shape(shape);
        }
        for name in touched {
            self.things.take_out(&name);
            if let Some(part) = scene.parts.get(&name) {
                self.keep_thing(name, part);
            }
        }
        for held in &scene.held {
            self.lay_shape(&held.shape);
        }
    }

    /// Reckons how a part is drawn.
    fn keep_thing(&mut self, name: String, part: &Part) {
        // A shape that shows its faces from behind as well.
        if let Some(one) = part.shape.strip_suffix(BOTH)
            && !self.shapes.contains_key(&part.shape)
            && let Some(shape) = self.shapes.get(one)
        {
            let shape = shape.on_both_sides();
            self.shapes.insert(part.shape.clone(), shape);
        }
        if part.clear >= 0.99 {
            return;
        }
        let shape = match self.shapes.get(&part.shape) {
            // `skins` draws it as it was made.
            Some(shape) if !shape.bones.is_empty() => {
                self.things.boned.insert(name);
                return;
            }
            Some(_) => part.shape.clone(),
            None => {
                let model = part.shape.split('|').next().unwrap_or("").to_string();
                self.things.lost.insert(name.clone(), model);
                "Block".into()
            }
        };
        self.lay_shape(&shape);
        if let Some(thing) = self.thing(part, &shape) {
            self.things.shape_of.insert(name.clone(), shape.clone());
            self.things.all.insert((shape, name), thing);
        }
    }

    /// The sky, what flies and what is worn, as far as it is seen for the first time. Says which of the scene's `worn` have come.
    fn dress(&mut self, scene: &Scene) -> HashSet<String> {
        let sides = ["Rt", "Lf", "Up", "Dn", "Bk", "Ft"]
            .map(|s| scene.sky.get(s).cloned().unwrap_or_default());
        let named = sides.join(" ");
        if named != self.sky_of {
            self.sky_of = named;
            let paths = sides.map(|id| self.pictures.get(&id).cloned().unwrap_or_default());
            let read: Vec<RgbaImage> = open_all(&paths).into_iter().flatten().collect();
            let own = read.len() == 6;
            if !own && !scene.sky.is_empty() && !of_the_template(&scene.sky) {
                self.missing.insert("the sky's pictures".into(), 1);
            }
            self.has_sky = true;
            self.sky = Stack::new(&self.device, true, true, 6, LONG);
            let read = if own {
                turned(read)
            } else {
                without_pictures(&scene.sky)
            };
            self.around = light_around(&read);
            let steps = of_sky(read);
            let first = steps[0].len() - WASHED as usize;
            self.sides = steps.iter().map(|side| side[first..].to_vec()).collect();
            self.aired_for = None;
            self.sky.add(&self.device, &self.queue, steps);
        }
        self.lay_air(scene);

        let mut all_worn = std::mem::take(&mut self.undressed);
        for skin in &scene.skins {
            if !self.worn.contains_key(&skin.part.wears) && !all_worn.contains(&skin.part.wears) {
                all_worn.insert(skin.part.wears.clone());
            }
        }
        if self.early.is_some() {
            return self.dress_early(scene, all_worn);
        }
        let flown = scene.flights.iter().map(|f| &f.emitter.picture);
        for name in flown.chain(scene.ribbons.iter().map(|r| &r.picture)) {
            if self.colored.contains_key(name) {
                continue;
            }
            let path = self.pictures.get(name).cloned().unwrap_or_default();
            let own = open(&path);
            if own.is_none() && flies::own(name).is_none() {
                self.missing
                    .insert(format!("the picture {name}, which flies"), 1);
            }
            let picture = flies::picture(name, own);
            let layer = picture.map(|picture| {
                self.worn_colors
                    .add(&self.device, &self.queue, vec![(picture, None)])[0]
            });
            self.colored.insert(name.clone(), layer);
        }

        let mut colors: Vec<String> = vec![];
        let mut bumps: Vec<(String, [String; 3])> = vec![];
        let mut new = vec![];
        // What a game says later than who wears it is asked for again with the next picture.
        for name in &all_worn {
            let Some(worn) = scene
                .worn
                .get(name)
                .filter(|_| !self.worn.contains_key(name))
            else {
                continue;
            };
            let rest = [worn.bumps.clone(), worn.rough.clone(), worn.metal.clone()];
            let all = rest.join(" ");
            if !self.colored.contains_key(&worn.color) && !colors.contains(&worn.color) {
                colors.push(worn.color.clone());
            }
            if !all.trim().is_empty()
                && !self.bumped.contains_key(&all)
                && !bumps.iter().any(|b| b.0 == all)
            {
                bumps.push((all.clone(), rest));
            }
            new.push((name.clone(), worn.color.clone(), all));
        }
        all_worn.retain(|name| !scene.worn.contains_key(name));
        self.undressed = all_worn;
        if new.is_empty() {
            return HashSet::new();
        }
        let at = |id: &String| self.pictures.get(id).cloned().unwrap_or_default();
        let mut paths: Vec<String> = colors.iter().map(at).collect();
        paths.extend(bumps.iter().flat_map(|(_, rest)| rest.iter().map(at)));
        let mut read = open_all(&paths).into_iter();
        let own: Vec<_> = colors.iter().map(|_| read.next().flatten()).collect();
        let there: Vec<bool> = own.iter().map(Option::is_some).collect();
        let own = own.into_iter().flatten().map(|p| (p, None)).collect();
        let mut layers = self
            .worn_colors
            .add(&self.device, &self.queue, own)
            .into_iter();
        for (id, there) in colors.into_iter().zip(there) {
            let layer = there.then(|| layers.next()).flatten();
            // Most wear the pictures that their file has as well.
            let bare = |p: &&Part| {
                let shape = self.shapes.get(&p.shape);
                shape.is_some_and(|s| s.picture.is_none() && !self.materials.contains_key(&s.look))
                    && scene.worn.get(&p.wears).is_some_and(|w| w.color == id)
            };
            let skins = scene.skins.iter().map(|s| &s.part);
            if layer.is_none() && scene.parts.values().chain(skins).any(|p| bare(&p)) {
                self.missing
                    .insert(format!("the picture {id}, which a mesh wears"), 1);
            }
            self.colored.insert(id, layer);
        }
        // Its bumps, how rough and how much of a metal it is: the road's rifle was drawn without them, and nobody was told.
        for (name, color, _) in &new {
            let worn = &scene.worn[name];
            let gone = [&worn.bumps, &worn.rough, &worn.metal]
                .into_iter()
                .find(|id| !id.is_empty() && !self.pictures.contains_key(*id));
            let skins = scene.skins.iter().map(|s| &s.part);
            let bare = |p: &Part| {
                let own = self.shapes.get(&p.shape).is_some_and(|s| s.rough.is_some());
                p.wears == *name && (self.colored[color].is_some() || !own)
            };
            if let Some(id) = gone
                && scene.parts.values().chain(skins).any(bare)
            {
                self.missing
                    .insert(format!("the picture {id}, which a mesh wears"), 1);
            }
        }
        let (mut names, mut list) = (vec![], vec![]);
        for (all, _) in bumps {
            let own = [read.next(), read.next(), read.next()].map(Option::flatten);
            names.push(all);
            list.push(packed(own));
        }
        let layers = self.worn_bumps.add(&self.device, &self.queue, list);
        // 1 more than its layer, since 0 is none.
        self.bumped
            .extend(names.into_iter().zip(layers.iter().map(|l| l + 1)));
        let mut come = HashSet::new();
        for (name, color, all) in new {
            let layers = (
                self.colored[&color],
                self.bumped.get(&all).copied().unwrap_or(0),
            );
            self.worn.insert(name.clone(), layers);
            come.insert(name);
        }
        come
    }

    /// A shape that the game made itself. It may wear what a shape of a file does.
    fn take(&mut self, made: Made) {
        let like = self.shapes.get(&made.wears);
        let shape = Shape {
            corners: made
                .corners
                .iter()
                .map(|c| Corner {
                    at: c.at.into(),
                    up: c.up.into(),
                    uv: c.uv,
                    color: wide(linear(c.color), 1.).into(),
                })
                .collect(),
            picture: like.and_then(|s| s.picture),
            rough: like.and_then(|s| s.rough),
            bumps: None,
            metal: 0.,
            holed: like.is_some_and(|s| s.holed),
            look: String::new(),
            held: vec![],
            bones: vec![],
        };
        self.lies.remove(&made.name);
        self.shapes.insert(made.name, shape);
    }

    /// Puts a shape where the card finds it, when something shows it for the first time: a game has far more of them than one sees.
    fn lay_shape(&mut self, name: &str) {
        let Some(shape) = self.shapes.get(name) else {
            return;
        };
        // A skin is bent anew for each picture.
        if self.lies.contains_key(name) || !shape.bones.is_empty() {
            return;
        }
        let first = self.threes.len() as u32;
        let mut known: HashMap<[u32; 12], u32> = HashMap::new();
        for corner in &shape.corners {
            let n = *known.entry(bytemuck::cast(*corner)).or_insert_with(|| {
                self.corners.push(*corner);
                self.corners.len() as u32 - 1
            });
            self.threes.push(n);
        }
        let lies = first..self.threes.len() as u32;
        self.lies.insert(name.into(), lies);
    }

    /// Puts the skins that this scene shows for the first time where the card finds them, if it bends them itself.
    fn lay_skins(&mut self, scene: &Scene) {
        let Some(skins) = &mut self.by_card else {
            return;
        };
        let parts = self.things.boned.iter().map(|name| &scene.parts[name]);
        for part in scene.skins.iter().map(|skin| &skin.part).chain(parts) {
            let name = &part.shape;
            if let Some(shape) = self.shapes.get(name)
                && !shape.bones.is_empty()
                && !skins.known.contains_key(name)
            {
                let fold = self.folds.entry(name.clone());
                let fold = fold.or_insert_with(|| Fold::of(shape));
                skins.keep(name, fold, &mut self.threes);
            }
        }
    }

    /// The first corner of a picture's own, behind those that stay. The card writes them only from certain places on.
    fn own(&self) -> u32 {
        let stays = self.corners.len() as u32;
        match self.kept {
            Some(_) => stays.next_multiple_of(16),
            None => stays,
        }
    }

    /// Paints the screens on things, and makes a thing of each.
    fn screens(&mut self, scene: &Scene, eye: Vec3) {
        self.sheets.clear();
        for (k, sheet) in scene.sheets.iter().enumerate() {
            if self.screens.get(k).is_none_or(|one| one.0 != sheet.svg) {
                let Ok(picture) = self.words.alone(&sheet.svg, LONG) else {
                    self.missing.insert(format!("the screen {k}"), 1);
                    continue;
                };
                let made = steps(vec![(picture, None)], Of::Screens, LONG);
                let to = &mut self.worn_colors.small;
                match self.screens.get_mut(k) {
                    Some(one) => {
                        to.put(&self.queue, one.1, &made[0]);
                        one.0 = sheet.svg.clone();
                    }
                    None => {
                        self.screens.push((sheet.svg.clone(), to.count));
                        to.add(&self.device, &self.queue, made);
                    }
                }
            }
            let name = format!("screen {k}");
            self.worn.insert(name.clone(), (Some(self.screens[k].1), 0));
            // What lies on top of all is drawn as large as before, and right before the eye.
            let off = (sheet.placed.at - eye).length();
            let near = if sheet.on_top {
                (0.2 / off).min(1.)
            } else {
                1.
            };
            let mut placed = sheet.placed;
            placed.at = eye + (placed.at - eye) * near;
            self.sheets.push(Part {
                placed,
                size: Vec3::new(sheet.size[0], sheet.size[1], 0.) * near,
                color: Vec3::ONE,
                clear: 0.,
                shape: "Sheet".into(),
                material: "Plastic".into(),
                variant: String::new(),
                wears: name,
                casts: false,
                mirrors: 0.,
                paint: None,
                shown: Some(sheet.shown),
            });
        }
    }

    /// A material of the game's own by its name, and none of Roblox's.
    fn of_the_game(&self, name: &str) -> Option<&(u32, f32, Laid)> {
        self.materials
            .get(name)
            .filter(|(_, _, laid)| *laid != Laid::Bands)
    }

    fn kind(&self, part: &Part, shape: &Shape) -> Vec4 {
        let rough = material_of(&part.material);
        let known = self
            .of_the_game(&part.variant)
            .or_else(|| self.of_the_game(&shape.look))
            // Roblox's own, where the machine has its pictures (`look.py`, THEIRS) and it is known where in the bands it begins.
            .or_else(|| {
                self.measured.begins(part.placed.at)?;
                self.materials.get(&part.material)
            });
        if part.material == "Neon" {
            Vec4::new(3., 0., 1., rough)
        } else if let (Some([light, bright]), Some((Some(layer), _))) =
            (part.shown, self.worn.get(&part.wears))
        {
            Vec4::new(8., *layer as f32, light, bright)
        } else if let Some((Some(layer), rest)) = self.worn.get(&part.wears) {
            Vec4::new(2., *layer as f32, *rest as f32, rough)
        } else if let Some((layer, tile, laid)) = known {
            // On a mesh the picture begins in the middle, on a block at a corner: then its size is below 0.
            let tile = if part.shape == "Block" { -tile } else { *tile };
            Vec4::new(laid.kind(), *layer as f32, tile, rough)
        } else if let Some(picture) = shape.picture {
            Vec4::new(
                2.,
                picture as f32,
                shape.rough.map_or(0., |r| r as f32 + 1.),
                rough,
            )
        } else {
            let metal = matches!(&*part.material, "Metal" | "DiamondPlate" | "Foil");
            let rough = if part.variant.is_empty() { rough } else { BARE };
            Vec4::new(0., f32::from(metal), 1., rough)
        }
    }

    /// A part of a shape as the card is to have it. None, if nothing of it is drawn.
    fn thing(&self, part: &Part, name: &str) -> Option<Thing> {
        let shape = self.shapes.get(name)?;
        let kind = self.kind(part, shape);
        // A mark whose picture isn't here is no white square.
        if name == "Sheet" && kind.x < 2. {
            return None;
        }
        // A picture hides the part's own color.
        let bare = kind.x == 2. && part.wears.is_empty();
        let color = match () {
            _ if bare => Vec3::ONE,
            // A `MaterialVariant` without pictures leaves the part its own color.
            _ if kind.x == 0. && part.variant.is_empty() => on_material(&part.material, part.color),
            _ => part.color,
        };
        let one = One {
            x: part.placed.right.extend(part.size.x),
            y: part.placed.up.extend(part.size.y),
            z: part.placed.back().extend(part.size.z),
            at: part.placed.at.extend(part.mirrors),
            color: wide(
                if kind.x == 2. && !bare && shape.holed && part.clear <= 0.02 {
                    color.powf(TINT)
                } else {
                    linear(color)
                },
                1. - part.clear,
            ),
            kind: match part.paint {
                Some(_) if kind.x == 2. => kind.with_x(7.),
                None if kind.x == 2. && shape.holed => kind.with_x(6.),
                _ => kind,
            },
            begins: self
                .measured
                .begins(part.placed.at)
                .map_or(Vec4::ZERO, |b| Vec4::new(b.x, b.y, 0., 0.)),
        };
        let far = part.size.length() / 2.;
        let leaves = kind.x == 2. && part.paint.is_none();
        // A stain lies flat on what it stains, and its edge is soft.
        let stain = shape.holed && leaves && part.size.min_element() < 0.02 * far;
        Some(Thing {
            one,
            paint: part.paint.map(|paint| wide(linear(paint), 1.)),
            lies: self.lies[name].clone(),
            far,
            leaves,
            holed: shape.holed,
            clear: part.clear > 0.02 || stain || kind.x == 8. || shape.holed && leaves,
            glass: kind.x == 0. && part.material == "Glass",
            // Glass hides nothing, whatever it wears: a truck's window swallowed the trees behind it.
            hides: shape.holed && leaves && !stain && part.clear <= 0.02,
            plain: stain || part.clear > 0.5,
            casts: part.casts,
        })
    }

    /// The ground as the device wants it, made anew only when it changed.
    fn lay(&mut self, scene: &Scene) {
        if self.ground.as_ref().is_some_and(|g| g.0 == scene.laid) {
            return;
        }
        let mut soil: Vec<Soil> = vec![];
        for ground in scene.grounds.values() {
            let mut ups = vec![Vec3::ZERO; ground.corners.len()];
            for f in &ground.faces {
                let [a, b, c] = f.map(|i| ground.corners[i as usize].0);
                let up = (b - a).cross(c - a);
                for i in f {
                    ups[*i as usize] += up;
                }
            }
            for f in &ground.faces {
                let looks = f.map(|i| {
                    let slot = ground.corners[i as usize].1;
                    let (material, variant, color) = match ground.slots.get(&slot) {
                        Some((m, v, c)) => (m.as_str(), v.as_str(), *c),
                        None => ("", "", Vec3::ONE),
                    };
                    let rise = rise(material);
                    match self.of_the_game(variant).or(self.of_the_game(material)) {
                        Some((layer, tile, laid)) => {
                            let at = ground.corners[i as usize].0;
                            let spot = if *laid == Laid::Pieces {
                                spot(at, &self.measured)
                            } else {
                                [0.; 2]
                            };
                            (*layer as i32 + 1, *tile, linear(color), spot, rise)
                        }
                        None => (1, 8., linear(color), [0.; 2], rise),
                    }
                });
                for (k, i) in f.iter().enumerate() {
                    let mut share = [0.; 3];
                    share[k] = 1.;
                    soil.push(Soil {
                        at: (ground.corners[*i as usize].0 + Vec3::Y * self.measured.higher).into(),
                        up: ups[*i as usize].normalize_or(Vec3::Y).into(),
                        share,
                        layer: looks.map(|l| l.0),
                        studs: looks.map(|l| l.1),
                        colors: looks.map(|l| l.2.into()),
                        spots: looks.map(|l| l.3),
                        rises: looks.map(|l| l.4),
                    });
                }
            }
        }
        let count = soil.len() as u32;
        if soil.is_empty() {
            soil.push(Zeroable::zeroed());
        }
        let buffer = self.buffer(bytemuck::cast_slice(&soil), Use::VERTEX);
        self.ground = Some((scene.laid, buffer, count));
    }

    /// The sky as the air before things shows it, made anew when the sky or its haze has changed.
    fn lay_air(&mut self, scene: &Scene) {
        if scene.number("Atmosphere.Density", 0.) <= 0. {
            return;
        }
        let color = linear(scene.three("Atmosphere.Color", Vec3::ONE));
        let haze = scene.number("Atmosphere.Haze", 0.);
        let glare = scene.number("Atmosphere.Glare", 0.);
        let day = by_day(scene);
        let decay = linear(scene.three("Atmosphere.Decay", Vec3::ONE));
        let sun = way_of_sun(scene);
        let now = [
            color.x, color.y, color.z, decay.x, decay.y, decay.z, sun.x, sun.y, sun.z, haze, glare,
            day,
        ];
        if self.aired_for == Some(now) {
            return;
        }
        self.aired_for = Some(now);
        let tune = self.tune;
        // The same as `hazy`, `air_to`, `glare` and `sky_seen` in scene.wgsl, but where no haze is, the air's color darkens it: by its fourth
        // root, read off one card with a grey of 0.78, and all three colors alike: read off the farm's hills, which were too blue.
        let darker = color.dot(Vec3::new(0.2126, 0.7152, 0.0722)).powf(0.25) * tune.sky_shown;
        let strong = tune.haze * (haze / 0.9).min(1.) * (1.8 * (haze - 2.).max(0.)).exp();
        let steps = aired(&self.sides, |way, bare, whole| {
            let high = way.y;
            let there = if haze > 0. {
                1. - (-strong * high.max(0.0001).powf(-(0.6 + 0.5 * haze))).exp()
            } else {
                0.
            };
            let near = way.dot(sun);
            let glares = (0.5 * glare * there.sqrt()).exp()
                * (1.
                    + GLARE
                        * there
                        * ((near + 0.9) / 1.3).clamp(0., 1.)
                        * ((glare - 0.05) / 0.25)
                            .min((5. - glare) / 4.7)
                            .clamp(0., 1.));
            let all = ((glare - 0.05) / 0.25).clamp(0., 1.) * there;
            let white = (0.94 * (near - 0.45) / 0.55).max(0.);
            let gone = 0.5 * (0.4 - near.max(-0.1)).max(0.);
            let own = 1. + all * (1.1 * (1. - white) - 0.7 * gone - 1.);
            let color = color.max(Vec3::splat(1e-4)).powf(own)
                * decay.max(Vec3::splat(1e-4)).powf(gone * all);
            ((bare * darker).lerp(whole * color * tune.haze_light * glares, there) * day)
                .min(Vec3::splat(BLINDS))
        });
        for (m, dots) in steps.iter().enumerate() {
            let long = AIRED >> m;
            let raw: Vec<u16> = dots
                .iter()
                .flat_map(|c| [c.x, c.y, c.z, 1.].map(short))
                .collect();
            self.queue.write_texture(
                wgpu::TexelCopyTextureInfo {
                    texture: &self.aired,
                    mip_level: m as u32,
                    origin: wgpu::Origin3d::ZERO,
                    aspect: wgpu::TextureAspect::All,
                },
                bytemuck::cast_slice(&raw),
                wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(long * 8),
                    rows_per_image: Some(long),
                },
                wgpu::Extent3d {
                    width: long,
                    height: long,
                    depth_or_array_layers: 6,
                },
            );
        }
    }

    fn buffer(&self, contents: &[u8], usage: Use) -> wgpu::Buffer {
        self.device
            .create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents,
                usage,
            })
    }

    /// What stays, and from the byte `first` on what this picture alone has, with room behind it for `more` that the card writes.
    fn both(
        &self,
        stays: &[u8],
        own: &[u8],
        usage: Use,
        room: fn(&mut Kept) -> &mut Room,
        (first, more): (usize, usize),
    ) -> wgpu::Buffer {
        let size = (first + own.len() + more) as u64;
        if let Some(kept) = &self.kept {
            let mut kept = kept.lock().unwrap();
            let Room(there, filled) = room(&mut kept);
            if there.as_ref().is_none_or(|b| b.size() < size) {
                *there = Some(self.device.create_buffer(&wgpu::BufferDescriptor {
                    label: None,
                    size: size + size / 4 + (1 << 22),
                    usage: usage | Use::COPY_DST,
                    mapped_at_creation: false,
                }));
                *filled = 0;
            }
            let buffer = there.as_ref().expect("it was made");
            self.queue
                .write_buffer(buffer, *filled as u64, &stays[*filled..]);
            self.queue.write_buffer(buffer, first as u64, own);
            *filled = stays.len();
            return buffer.clone();
        }
        let buffer = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: None,
            size,
            usage,
            mapped_at_creation: true,
        });
        {
            let mut all = buffer.slice(..).get_mapped_range_mut();
            let (first, last) = all.split_at_mut(stays.len());
            first.copy_from_slice(stays);
            last.copy_from_slice(own);
        }
        buffer.unmap();
        buffer
    }

    /// Room for a picture that is looked up as a row of numbers.
    fn numbers(&self, size: u64) -> wgpu::Buffer {
        let mut kept = self.kept.as_ref().map(|kept| kept.lock().unwrap());
        if let Some(kept) = &mut kept {
            let free = kept.free.iter().position(|one| one.size() == size);
            if let Some(k) = free {
                let one = kept.free.swap_remove(k);
                kept.used.push(one.clone());
                return one;
            }
        }
        let made = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: None,
            size,
            usage: Use::STORAGE | Use::COPY_DST,
            mapped_at_creation: false,
        });
        if let Some(kept) = &mut kept {
            kept.used.push(made.clone());
        }
        made
    }

    fn texture(&self, size: [u32; 3], samples: u32, format: Format, usage: For) -> wgpu::Texture {
        self.steps(size, 1, samples, format, usage)
    }

    fn steps(
        &self,
        size: [u32; 3],
        steps: u32,
        samples: u32,
        format: Format,
        usage: For,
    ) -> wgpu::Texture {
        let size = wgpu::Extent3d {
            width: size[0],
            height: size[1],
            depth_or_array_layers: size[2],
        };
        let mut kept = self.kept.as_ref().map(|kept| kept.lock().unwrap());
        if let Some(kept) = &mut kept {
            kept.asked += 1;
            if let Some(one) = kept.textures.get(kept.asked - 1)
                && one.size() == size
                && one.mip_level_count() == steps
                && one.sample_count() == samples
                && one.format() == format
                && one.usage() == usage
            {
                return one.clone();
            }
        }
        let made = self.device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size,
            mip_level_count: steps,
            sample_count: samples,
            dimension: wgpu::TextureDimension::D2,
            format,
            usage,
            view_formats: &[],
        });
        if let Some(kept) = &mut kept {
            let k = kept.asked - 1;
            match kept.textures.get_mut(k) {
                Some(one) => *one = made.clone(),
                None => kept.textures.push(made.clone()),
            }
        }
        made
    }

    fn bind(
        &self,
        layout: &wgpu::BindGroupLayout,
        list: &[wgpu::BindingResource],
    ) -> wgpu::BindGroup {
        let entries: Vec<_> = list
            .iter()
            .enumerate()
            .map(|(i, resource)| wgpu::BindGroupEntry {
                binding: i as u32,
                resource: resource.clone(),
            })
            .collect();
        self.device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout,
            entries: &entries,
        })
    }

    /// Everything of a picture that the light has no part in: what is seen, and what is in the shade of what.
    pub fn ready(&mut self, scene: &mut Scene, camera: &Camera, wide: u32, high: u32) -> Ready {
        self.missing.clear();
        self.torn.clear();
        if let Some(kept) = &mut self.kept {
            let kept = kept.get_mut().unwrap();
            kept.asked = 0;
            // What was free and nobody took since is of another size than is wanted now.
            kept.free = std::mem::take(&mut kept.used);
        }
        let mut clock = Clock::begin();
        self.fetch(scene);
        for model in self.things.lost.values() {
            *self.missing.entry(model.clone()).or_default() += 1;
        }
        clock.at("fetch");
        self.lay_skins(scene);
        self.lay(scene);
        clock.at("lay");
        let eye = camera.placed.at;
        self.screens(scene, eye);
        let ahead = -camera.placed.back();
        let shape = wide as f32 / high as f32;
        // 1 at the eye and 0 at the end: so what lies far is told apart as well as what is near.
        let sees = camera.sees.to_radians();
        let flat = Mat4::perspective_rh(sees, shape, FAR, NEAR);
        let look = Mat4::look_to_rh(eye, ahead, camera.placed.up);
        let view = flat * look;
        let shut = Mat4::perspective_rh(sees, shape, NEAR, FAR) * look;

        let way = way_of_sun(scene);
        let suns = SUNS.map(|wide| sun_view(eye + ahead * wide * 0.7, way, wide));

        let every: Vec<_> = match self.count {
            Some(_) => lamps(&scene.lamps, eye, usize::MAX, None).1,
            None => vec![],
        };
        let every: Vec<_> = every.iter().map(planes).collect();
        let (lamps, lamp_views) = lamps(&scene.lamps, eye, SHADED, Some(&planes(&shut)));
        let mut calls = Calls {
            lamps: vec![vec![]; lamp_views.len()],
            ..Default::default()
        };
        let mut ones: Vec<One> = vec![];
        let mut bent = Bent::default();
        clock.at("lamps");
        let flying = self.flying(scene, &camera.placed, &mut ones, &mut bent);
        clock.at("fly");
        self.sort(
            scene,
            flying,
            &shut,
            &suns,
            &lamp_views,
            &every,
            eye,
            &mut ones,
            &mut calls,
        );
        clock.at("sort");
        let from = [&suns[..], &lamp_views[..]].concat();
        self.skins(scene, &from, &every, &mut ones, &mut bent, &mut calls);
        self.bars(&scene.bars, &mut ones, &mut calls);
        clock.at("skins");
        let world = World {
            view,
            back: view.inverse(),
            suns,
            levels: suns.map(|sun| level_of(&sun, eye, way)),
            size: Vec4::new(wide as f32, high as f32, row_of(wide) as f32, 0.),
            eye: eye.extend(lamps.len() as f32),
            way: way.extend(0.),
            ..Zeroable::zeroed()
        };
        let softness = scene.number("ShadowSoftness", 0.2);
        let ready = self.shadows(
            world,
            &shut,
            &lamps,
            &lamp_views,
            &ones,
            &bent,
            calls,
            wide,
            high,
            softness,
        );
        clock.at("shadows");
        ready
    }

    /// Whose each dot of a picture is: a number for each, and the names that the numbers from 1 on stand for. 0 is the sky.
    /// So a difference to a real picture can be laid at the door of what differs.
    pub fn whose(&self, scene: &Scene, ready: &Ready) -> (Vec<u32>, Vec<String>) {
        let mut names: Vec<String> = vec![];
        let mut numbers: HashMap<&str, u32> = HashMap::new();
        for name in &ready.calls.names {
            numbers.entry(name).or_insert_with(|| {
                names.push(name.clone());
                names.len() as u32
            });
        }
        // The ground's materials by their layers.
        let mut layers: HashMap<u32, u32> = HashMap::new();
        for ground in scene.grounds.values() {
            for (material, variant, _) in ground.slots.values() {
                let known = self.of_the_game(variant).or(self.of_the_game(material));
                if let Some((layer, _, _)) = known
                    && !layers.contains_key(&(layer + 1))
                {
                    names.push(format!("the ground: {material} {variant}"));
                    layers.insert(layer + 1, names.len() as u32);
                }
            }
        }
        names.push("the ground: something else".into());
        let rest = names.len() as u32;

        let dots = self.dots(ready, None);
        let which = dots.into_iter().map(|n| match n {
            0 => 0,
            n if n >= GROUND => layers.get(&(n - GROUND)).copied().unwrap_or(rest),
            n => match ready.calls.names.get(n as usize - 1) {
                Some(name) => numbers[name.as_str()],
                None => 0,
            },
        });
        (which.collect(), names)
    }

    /// Lights up what a `Highlight` does: fills its parts, and draws a line around them, 3 dots wide in a picture 1440 high.
    /// How wide the line is on Roblox and how the two are mixed in nobody has measured: card 111 asks for it.
    pub fn light_up(&self, scene: &Scene, ready: &Ready, picture: &mut RgbaImage) {
        let (list, reach) = marked(scene, ready);
        let all = list.iter().any(|(lit, _)| lit.behind);
        let all = all.then(|| self.dots(ready, None));
        let (wide, high) = (ready.wide as i64, ready.high as i64);
        for (lit, ones) in &list {
            let own = (!lit.behind).then(|| self.dots(ready, Some(ones)));
            let dots = own.as_ref().or(all.as_ref()).expect("one of both is drawn");
            let on = |x: i64, y: i64| {
                let there = (0..wide).contains(&x) && (0..high).contains(&y);
                there
                    && matches!(dots[(y * wide + x) as usize].checked_sub(1), Some(n) if ones.contains(&n))
            };
            // How near each dot beside them is to them.
            let mut near: HashMap<(i64, i64), f32> = HashMap::new();
            let far = reach.ceil() as i64 + 1;
            for y in 0..high {
                for x in 0..wide {
                    if !on(x, y) {
                        continue;
                    }
                    mixed(picture, x, y, &lit.fill, 1.);
                    let inside = on(x - 1, y) && on(x + 1, y) && on(x, y - 1) && on(x, y + 1);
                    if inside || lit.line[3] >= 0.99 {
                        continue;
                    }
                    for dy in -far..=far {
                        for dx in -far..=far {
                            if !on(x + dx, y + dy) {
                                let away = ((dx * dx + dy * dy) as f32).sqrt();
                                let one = near.entry((x + dx, y + dy)).or_insert(away);
                                *one = one.min(away);
                            }
                        }
                    }
                }
            }
            for ((x, y), away) in near {
                mixed(picture, x, y, &lit.line, (reach + 0.5 - away).clamp(0., 1.));
            }
        }
    }

    /// The same on the card, over the picture `to`, for a window.
    fn light_up_there(
        &self,
        todo: &mut wgpu::CommandEncoder,
        scene: &Scene,
        ready: &Ready,
        with: &Marked,
        to: &wgpu::TextureView,
    ) {
        let (list, reach) = marked(scene, ready);
        for one in &list {
            let which = self.which(todo, ready, (!one.0.behind).then_some(&one.1));
            with.lay(&self.device, todo, &which, one, reach, to);
        }
    }

    /// Which of the `ones` each dot shows, 1 more than its number: of all things and the ground, or of a few alone.
    fn dots(&self, ready: &Ready, only: Option<&HashSet<u32>>) -> Vec<u32> {
        let mut todo = self.device.create_command_encoder(&Default::default());
        let to = self.which(&mut todo, ready, only);
        let out = self.give(&mut todo, &to);
        let until = self.queue.submit([todo.finish()]);
        let bytes = taken(&self.device, &until, &out, ready.wide * 4);
        let dots = bytes.as_chunks::<4>().0.iter();
        dots.map(|b| u32::from_le_bytes(*b)).collect()
    }

    /// The same as a picture on the card.
    fn which(
        &self,
        todo: &mut wgpu::CommandEncoder,
        ready: &Ready,
        only: Option<&HashSet<u32>>,
    ) -> wgpu::Texture {
        let (wide, high) = (ready.wide, ready.high);
        let many = For::RENDER_ATTACHMENT;
        let uses = many | For::COPY_SRC | For::TEXTURE_BINDING;
        let to = self.texture([wide, high, 1], 1, Format::R32Uint, uses);
        let near = self
            .texture([wide, high, 1], 1, Format::Depth32Float, many)
            .create_view(&Default::default());
        {
            let view = to.create_view(&Default::default());
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &view,
                    resolve_target: None,
                    ops: Default::default(),
                    depth_slice: None,
                })],
                depth_stencil_attachment: Some(depth(&near, 0., wgpu::StoreOp::Discard)),
                ..Default::default()
            });
            pass.set_bind_group(0, &ready.all, &[]);
            pass.set_bind_group(1, &ready.dark, &[]);
            pass.set_vertex_buffer(0, ready.corners.slice(..));
            pass.set_index_buffer(ready.threes.slice(..), wgpu::IndexFormat::Uint32);
            pass.set_pipeline(&self.pipes.whose);
            let clear = ready.calls.clear.iter().filter(|c| !c.flies);
            for c in ready.calls.seen.iter().chain(clear) {
                match only {
                    None => pass.draw_indexed(c.corners.clone(), c.base, c.ones.clone()),
                    Some(only) => {
                        for n in c.ones.clone().filter(|n| only.contains(n)) {
                            pass.draw_indexed(c.corners.clone(), c.base, n..n + 1);
                        }
                    }
                }
            }
            if let Some((_, ground, count)) = &self.ground
                && *count > 0
                && only.is_none()
            {
                pass.set_pipeline(&self.pipes.whose_ground);
                pass.set_vertex_buffer(0, ground.slice(..));
                pass.draw(0..*count, 0..1);
            }
        }
        to
    }

    /// The picture, in the light of `tune`.
    pub fn draw(&self, scene: &Scene, ready: &Ready) -> Drawn {
        self.begin(scene, ready).end()
    }

    /// The same picture, for whoever doesn't wait for it yet.
    pub fn begin(&self, scene: &Scene, ready: &Ready) -> Drawing {
        let (world, grade) = self.lit(scene, ready);
        let far = scene.signs.iter().any(|s| !s.on_top);
        self.shade(ready, &world, &grade, far)
    }

    /// Draws it into the picture `to`, with the `pages` laid on top: for a window, which nobody reads back.
    pub fn show(
        &self,
        scene: &Scene,
        ready: &Ready,
        over: &Over,
        pages: &[&Page],
        to: &wgpu::Texture,
        marks: Option<&Marks>,
    ) {
        let mut clock = Clock::begin();
        let (world, grade) = self.lit(scene, ready);
        let mut todo = self.device.create_command_encoder(&Default::default());
        let Painted { near, last, .. } = self.paint(&mut todo, ready, &world, &grade);
        let last = last.create_view(&Default::default());
        self.light_up_there(&mut todo, scene, ready, &over.marked, &last);
        over.lay(&self.device, &mut todo, Some((&last, &near)), pages, to);
        clock.at("paint");
        let shadows = ready.shadows.lock().unwrap().take();
        let before = marks.map(|marks| marks.before(&self.device));
        let (after, read) = marks.map(|marks| marks.after(&self.device)).unzip();
        let all = before.into_iter().chain(shadows).chain([todo.finish()]);
        self.queue.submit(all.chain(after));
        if let Some((marks, read)) = marks.zip(read) {
            marks.read(read);
        }
        clock.at("submit");
    }

    /// What a texture shows, once all is drawn.
    pub fn read(&self, from: &wgpu::Texture) -> RgbaImage {
        let mut todo = self.device.create_command_encoder(&Default::default());
        let there = self.give(&mut todo, from);
        let until = self.queue.submit([todo.finish()]);
        let bytes = taken(&self.device, &until, &there, from.width() * 4);
        RgbaImage::from_raw(from.width(), from.height(), bytes).expect("as many as its size says")
    }

    /// The light of a picture, in numbers.
    fn lit(&self, scene: &Scene, ready: &Ready) -> (World, Grade) {
        let tune = self.tune;
        let light = |name: &str| linear(scene.three(name, Vec3::ZERO));
        let has_air = scene.light.contains_key("Atmosphere.Density");
        let shift = scene.three("ColorShift_Top", Vec3::ZERO);
        // `ColorShift_Top` colors the sun and makes it no brighter. `ColorShift_Bottom` did nothing.
        let sun = Vec3::new(1., tune.sun_green, tune.sun_blue) * (Vec3::ONE + shift);
        let sun = sun * 3. / (Vec3::ONE + shift).element_sum();
        let bright = if ready.world.way.y > 0. {
            scene.number("Brightness", 1.) * of_low_sun(ready.world.way.y)
        } else {
            0.
        };
        let world = World {
            sun: wide(sun * bright, bright),
            inside: wide(light("Ambient"), 0.),
            outside: wide(light("OutdoorAmbient"), 0.),
            air: wide(
                linear(scene.three("Atmosphere.Color", Vec3::ONE)),
                if has_air {
                    scene.number("Atmosphere.Density", 0.)
                } else {
                    0.
                },
            ),
            decay: wide(
                linear(scene.three("Atmosphere.Decay", Vec3::ONE)),
                scene.number("Atmosphere.Haze", 0.),
            ),
            more: Vec4::new(
                scene.number("Atmosphere.Offset", 0.),
                scene.number("Atmosphere.Glare", 0.),
                scene.number("EnvironmentDiffuseScale", 0.),
                scene.number("EnvironmentSpecularScale", 0.),
            ),
            fog: wide(light("FogColor"), 1.),
            reach: Vec4::new(
                scene.number("FogStart", 0.),
                scene.number("FogEnd", 1e5),
                if self.has_sky { 1. } else { 0. },
                SHADE,
            ),
            tune: [
                Vec4::new(tune.sun, 0., tune.outside, tune.sky_light),
                Vec4::new(tune.sky_shown, tune.ground, tune.mirror, tune.spark),
                Vec4::new(
                    tune.air,
                    faint(scene.number("ShadowSoftness", 0.2)),
                    tune.haze,
                    tune.haze_light,
                ),
                Vec4::new(0., tune.lamps, tune.neon, tune.lamp_spark),
                Vec4::new(by_day(scene), 0., 0., tune.part),
                Vec4::new(tune.bumps, ready.wide as f32, ready.high as f32, 0.),
            ],
            around: self.around.map(|a| a * by_day(scene)),
            ..ready.world
        };
        let (rays, high) = rays(scene, ready);
        // The crypt and the flight have two: the one that a new place brings, and their own. With the mean of both and the last one's
        // `Threshold` the crypt's gold lamp comes out right, and the flight no worse. How Roblox mixes them is a guess.
        let glows = match scene.light.get("BloomEffect.Intensity") {
            Some(all) if !all.is_empty() => all.iter().sum::<f32>() / all.len() as f32,
            _ => 1.,
        };
        let mut grade = Grade {
            rays,
            size: Vec4::new(
                ready.wide as f32,
                ready.high as f32,
                tune.light * 2_f32.powf(scene.number("ExposureCompensation", 0.)),
                high,
            ),
            glow: Vec4::new(
                // A place without the effect glows like one with an effect as it is made.
                glows,
                scene.number("BloomEffect.Size", 24.),
                scene.number("BloomEffect.Threshold", 2.),
                0.,
            ),
            adds: Vec4::ZERO,
            tint: Vec4::ONE,
        };
        for c in &scene.corrections {
            grade.adds += Vec4::new(c[0], c[1], c[2], 0.);
            grade.tint *= Vec4::new(c[3], c[4], c[5], 1.);
        }
        (world, grade)
    }

    #[allow(clippy::too_many_arguments)]
    fn sort(
        &mut self,
        scene: &Scene,
        flying: Vec<(f32, Range<u32>, u32)>,
        view: &Mat4,
        suns: &[Mat4; 3],
        lamp_views: &[Mat4],
        every: &[[Vec4; 6]],
        eye: Vec3,
        ones: &mut Vec<One>,
        calls: &mut Calls,
    ) {
        let others: Vec<&Part> = scene.held.iter().chain(&self.sheets).collect();
        let alone = others.iter().filter(|part| part.clear < 0.99);
        let alone = alone.filter_map(|part| Some((*part, self.thing(part, &part.shape)?)));
        let alone: Vec<(&Part, Thing)> = alone.collect();
        let lit: HashSet<&String> = scene.lit.iter().flat_map(|one| &one.parts).collect();
        let seen = planes(view);
        let suns = suns.map(|s| planes(&s));
        let lamp_views: Vec<_> = lamp_views.iter().map(planes).collect();
        let first = flying.len() as u32;
        let mut clear = flying;
        let mut holed: HashSet<u32> = HashSet::new();
        let mut panes: HashSet<u32> = HashSet::new();
        let mut firm = vec![];
        let mut asked = vec![];
        let none = String::new();
        let all = self.things.all.iter();
        let all = all.map(|((_, name), thing)| (name, thing, None));
        let alone = alone
            .iter()
            .map(|(part, thing)| (&none, thing, Some(*part)));
        for (name, thing, alone) in all.chain(alone) {
            let n = ones.len() as u32;
            let lies = &thing.lies;
            if self.named {
                let part = alone.unwrap_or_else(|| &scene.parts[name]);
                name_it(&mut calls.names, n, name_of(part));
            }
            if !lit.is_empty() && lit.contains(name) {
                calls.lit.insert(name.clone(), n);
            }
            ones.push(thing.one);
            if let Some(color) = thing.paint {
                ones.push(One { color, ..thing.one });
            }
            let (at, far) = (thing.at(), thing.far);
            let in_sight = sees(&seen, at, far);
            if in_sight {
                if self.count.is_some() {
                    let part = alone.unwrap_or_else(|| &scene.parts[name]);
                    let here = self.shapes.get_key_value(&part.shape);
                    let block = || self.shapes.get_key_value("Block");
                    if let Some((shape, of)) = here.or_else(block) {
                        asked.push((part, shape.as_str(), of));
                    }
                }
                if thing.clear {
                    clear.push(((*view * at.extend(1.)).w, lies.clone(), n));
                    panes.extend(thing.glass.then_some(n));
                    holed.extend(thing.hides.then_some(n));
                } else {
                    firm.push((thing.off(eye), lies, n, thing.leaves));
                }
            }
            if thing.plain {
                continue;
            }
            if thing.holed && thing.leaves && in_sight && (at - eye).length() < 340. + far {
                call(&mut calls.dims, lies, n, true, 0);
            }
            if !thing.casts {
                continue;
            }
            for (k, sun) in suns.iter().enumerate() {
                // From far away only what is large still throws a shadow that one sees.
                if far > [0., 0.6, 2.5][k] && sees(sun, at, far) {
                    call(&mut calls.suns[k], lies, n, thing.leaves, 0);
                    calls.stirred[k] |= alone.is_some() || scene.moved.contains(name);
                }
            }
            for (k, lamp) in lamp_views.iter().enumerate() {
                if sees(lamp, at, far) {
                    call(&mut calls.lamps[k], lies, n, thing.leaves, 0);
                }
            }
            let all = every.iter().filter(|lamp| sees(lamp, at, far));
            calls.of_lamps += (all.count() * lies.len()) as u64;
        }
        if self.count.is_some() {
            calls.hidden = hidden::corners(view, &seen[..4], &asked);
        }
        // The near ones first: a dot that something hides is then never colored.
        firm.sort_by(|a, b| a.0.total_cmp(&b.0));
        for (_, lies, n, leaves) in firm {
            let kind = ones[n as usize].kind.x as usize;
            call(&mut calls.seen, lies, n, leaves, kind);
        }
        clear.sort_by(|a, b| b.0.total_cmp(&a.0));
        for (_, corners, n) in clear {
            if n < first {
                calls.clear.push(Call {
                    base: 0,
                    corners,
                    ones: n..n + 1,
                    leaves: false,
                    flies: true,
                    glass: false,
                    kind: 5,
                });
            } else if panes.contains(&n) {
                calls.clear.push(Call {
                    base: 0,
                    corners,
                    ones: n..n + 1,
                    leaves: false,
                    flies: false,
                    glass: true,
                    kind: 0,
                });
            } else {
                let kind = ones[n as usize].kind.x as usize;
                call(&mut calls.clear, &corners, n, holed.contains(&n), kind);
            }
        }
    }

    /// What flies, and beams and trails, each with how far away it is, its corners and which of the `ones` it is. They are the first ones.
    fn flying(
        &self,
        scene: &Scene,
        eye: &Placed,
        ones: &mut Vec<One>,
        bent: &mut Bent,
    ) -> Vec<(f32, Range<u32>, u32)> {
        let mut out = vec![];
        let flights = scene.flights.iter().map(|flight| {
            let e = &flight.emitter;
            let how = [e.bright, e.glows, e.lit, 1.];
            (&e.picture, how, flight.corners(scene.second, eye))
        });
        let ribbons = scene.ribbons.iter().map(|ribbon| {
            let how = [ribbon.bright, ribbon.glows, ribbon.lit, 0.];
            (&ribbon.picture, how, ribbon.corners(eye))
        });
        for (picture, [bright, glows, lit, fades], (far, corners)) in flights.chain(ribbons) {
            let Some(Some(layer)) = self.colored.get(picture) else {
                continue;
            };
            if corners.is_empty() {
                continue;
            }
            let lies = bent.flat(corners);
            let first = self.threes.len() as u32;
            out.push((far, first + lies.start..first + lies.end, ones.len() as u32));
            ones.push(One {
                x: Vec4::new(1., 0., 0., 1.),
                y: Vec4::new(0., 1., 0., 1.),
                z: Vec4::new(0., 0., 1., 1.),
                at: Vec4::new(0., 0., 0., bright),
                color: Vec4::ONE,
                kind: Vec4::new(5., *layer as f32, glows, lit),
                begins: Vec4::new(fades, 0., 0., 0.),
            });
        }
        out
    }

    /// Limbs without a skin.
    fn bars(&self, bars: &[Bar], ones: &mut Vec<One>, calls: &mut Calls) {
        for bar in bars {
            let way = bar.to - bar.from;
            let x = way.normalize_or(Vec3::X);
            let middle = (bar.from + bar.to) / 2.;
            let y = x.any_orthonormal_vector();
            let n = ones.len() as u32;
            ones.push(One {
                x: x.extend(way.length()),
                y: y.extend(bar.wide),
                z: x.cross(y).extend(bar.wide),
                at: middle.extend(0.),
                color: wide(linear(bar.color), 1.),
                kind: Vec4::new(0., 0., 1., 0.9),
                begins: Vec4::ZERO,
            });
            call(&mut calls.seen, &self.lies["Cylinder"], n, false, 0);
            call(&mut calls.suns[0], &self.lies["Cylinder"], n, false, 0);
            let end = Placed {
                at: bar.to,
                right: Vec3::X,
                up: Vec3::Y,
            };
            ones.push(One {
                x: end.right.extend(bar.wide),
                y: end.up.extend(bar.wide),
                z: end.back().extend(bar.wide),
                at: end.at.extend(0.),
                ..ones[n as usize]
            });
            call(&mut calls.seen, &self.lies["Ball"], n + 1, false, 0);
        }
    }

    /// Skins, each bent by its bones as they stand now.
    fn skins(
        &mut self,
        scene: &Scene,
        from: &[Mat4],
        every: &[[Vec4; 6]],
        ones: &mut Vec<One>,
        bent: &mut Bent,
        calls: &mut Calls,
    ) {
        let from: Vec<_> = from.iter().map(planes).collect();
        let unbent: Vec<Skin> = self
            .things
            .boned
            .iter()
            .map(|name| Skin {
                name: name.clone(),
                part: scene.parts[name].clone(),
                bones: Default::default(),
            })
            .collect();
        let all: Vec<&Skin> = scene.skins.iter().chain(&unbent).collect();
        for skin in &all {
            let name = &skin.part.shape;
            match self.shapes.get(name) {
                Some(shape) if !self.folds.contains_key(name) => {
                    self.folds.insert(name.clone(), Fold::of(shape));
                }
                Some(_) => {}
                None => *self.missing.entry(name.clone()).or_default() += 1,
            }
        }
        let known = all.into_iter().filter_map(|skin| {
            let name = &skin.part.shape;
            Some((skin, self.shapes.get(name)?, self.folds.get(name)?))
        });
        let known: Vec<_> = known.collect();
        let first = self.threes.len() as u32;
        let lie: Vec<(Range<u32>, i32, Option<f32>)> = match &self.by_card {
            Some(card) => known
                .iter()
                .map(|(skin, shape, _)| {
                    let (made, count, threes) = card.known[&skin.part.shape].clone();
                    let to = bent.corners.len() as u32 + bent.later.count;
                    bent.later.add(skin, shape, (made, count), to);
                    (threes, (self.own() + to) as i32, None)
                })
                .collect(),
            None => bent
                .skins(&known)
                .into_iter()
                .map(|(lies, torn)| (first + lies.start..first + lies.end, 0, torn))
                .collect(),
        };
        for ((skin, shape, _), (corners, base, torn)) in known.into_iter().zip(lie) {
            if let Some(studs) = torn {
                self.torn.push((skin.name.clone(), studs));
            }
            let n = ones.len() as u32;
            let kind = self.kind(&skin.part, shape);
            if self.named {
                name_it(&mut calls.names, n, name_of(&skin.part));
            }
            calls.lit.insert(skin.name.clone(), n);
            let color = linear(skin.part.color);
            ones.push(One {
                x: Vec4::new(1., 0., 0., 1.),
                y: Vec4::new(0., 1., 0., 1.),
                z: Vec4::new(0., 0., 1., 1.),
                at: Vec4::new(0., 0., 0., skin.part.mirrors),
                color: wide(color, 1. - skin.part.clear),
                kind,
                begins: Vec4::ZERO,
            });
            let leaves = kind.x == 2.;
            let list = if skin.part.clear > 0.02 {
                &mut calls.clear
            } else {
                &mut calls.seen
            };
            call_from(list, &corners, base, n, leaves, kind.x as usize);
            if skin.part.casts && skin.part.clear < 0.5 {
                // An arm may reach out of where the skin was made.
                let (at, far) = (skin.part.placed.at, skin.part.size.length());
                let (suns, lamps) = from.split_at(calls.suns.len());
                for (k, sun) in suns.iter().enumerate() {
                    if sees(sun, at, far) {
                        call_from(&mut calls.suns[k], &corners, base, n, false, 0);
                        calls.stirred[k] = true;
                    }
                }
                for (k, lamp) in lamps.iter().enumerate() {
                    if sees(lamp, at, far) {
                        call_from(&mut calls.lamps[k], &corners, base, n, false, 0);
                    }
                }
                let all = every.iter().filter(|lamp| sees(lamp, at, far));
                calls.of_lamps += (all.count() * corners.len()) as u64;
            }
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn shadows(
        &self,
        world: World,
        shut: &Mat4,
        lamps: &[Shine],
        lamp_views: &[Mat4],
        ones: &[One],
        bent: &Bent,
        calls: Calls,
        wide: u32,
        high: u32,
        softness: f32,
    ) -> Ready {
        let none = [Mat4::IDENTITY];
        let dark_lamp: [Shine; 1] = [Zeroable::zeroed()];
        let no_one: [One; 1] = [Zeroable::zeroed()];
        let lamps = if lamps.is_empty() { &dark_lamp } else { lamps };
        let faces = if lamp_views.is_empty() {
            &none
        } else {
            lamp_views
        };
        let ones = if ones.is_empty() { &no_one } else { ones };
        let (first, corner) = (self.own(), size_of::<Corner>());
        let own = first as usize;
        let corners = self.both(
            bytemuck::cast_slice(&self.corners),
            bytemuck::cast_slice(&bent.corners),
            Use::VERTEX | Use::STORAGE,
            |kept| &mut kept.corners,
            (own * corner, bent.later.count as usize * corner),
        );
        let threes: Vec<u32> = bent.threes.iter().map(|n| first + n).collect();
        let threes = self.both(
            bytemuck::cast_slice(&self.threes),
            bytemuck::cast_slice(&threes),
            Use::INDEX,
            |kept| &mut kept.threes,
            (self.threes.len() * 4, 0),
        );
        let world_b = self.buffer(bytemuck::bytes_of(&world), Use::UNIFORM | Use::COPY_DST);
        let lamps_b = self.buffer(bytemuck::cast_slice(lamps), Use::STORAGE);
        let ones_b = self.buffer(bytemuck::cast_slice(ones), Use::STORAGE);
        let faces_b = self.buffer(bytemuck::cast_slice(faces), Use::STORAGE);

        use wgpu::BindingResource::{Sampler, TextureView as View};
        let all = self.bind(
            &self.pipes.all,
            &[
                world_b.as_entire_binding(),
                lamps_b.as_entire_binding(),
                ones_b.as_entire_binding(),
                faces_b.as_entire_binding(),
                Sampler(&self.smooth),
                View(&self.grains[0].view),
                View(&self.grains[1].view),
                View(&self.grains[2].view),
                View(&self.worn_colors.small.view),
                View(&self.sky.view),
                View(&self.worn_bumps.small.view),
                self.thrown.as_entire_binding(),
                View(&self.worn_colors.large.view),
                View(&self.worn_bumps.large.view),
                View(&self.worn_colors.huge.view),
                self.field.as_entire_binding(),
            ],
        );
        let both = For::RENDER_ATTACHMENT | For::TEXTURE_BINDING;
        let read = both | For::COPY_SRC;
        let deep = Format::Depth32Float;
        let sun_t = self.texture([SUN, SUN, 3], 1, deep, both);
        let soft_t = self.texture([SOFT, SOFT, 3], 1, Format::Rgba32Float, both);
        let sides = faces.len().max(2) as u32;
        let lamp_t = self.texture([LAMP, LAMP, sides], 1, deep, both);
        let lamp_soft_t = self.texture([LAMP / 2, LAMP / 2, sides], 1, Format::Rgba32Float, both);
        // How far off what one sees is, before anything of it is lit.
        let first_t = self.texture([wide, high, 1], 1, deep, read);
        // It is looked up many times for each dot, and a driver without a graphics card reads a row of numbers far faster than a
        // picture.
        let first_b = self.numbers((row_of(wide) * high * 4) as u64);
        let touched_t = self.texture([wide, high, 1], 1, Format::R32Float, both);
        let touched_v = touched_t.create_view(&Default::default());
        let layered = |t: &wgpu::Texture| {
            t.create_view(&wgpu::TextureViewDescriptor {
                dimension: Some(wgpu::TextureViewDimension::D2Array),
                ..Default::default()
            })
        };
        let layer = |t: &wgpu::Texture, k: usize| {
            t.create_view(&wgpu::TextureViewDescriptor {
                dimension: Some(wgpu::TextureViewDimension::D2),
                base_array_layer: k as u32,
                array_layer_count: Some(1),
                ..Default::default()
            })
        };
        let (sun_v, lamp_v) = (layered(&soft_t), layered(&lamp_soft_t));
        let aired_v = self.aired.create_view(&wgpu::TextureViewDescriptor {
            dimension: Some(wgpu::TextureViewDimension::Cube),
            ..Default::default()
        });
        let dark = self.bind(
            &self.pipes.dark,
            &[
                View(&sun_v),
                View(&lamp_v),
                View(&aired_v),
                Sampler(&self.held),
                first_b.as_entire_binding(),
                View(&touched_v),
            ],
        );

        let mut todo = self.device.create_command_encoder(&Default::default());
        if let Some(skins) = &self.by_card {
            let all: &[u8] = bytemuck::cast_slice(&skins.made);
            let room: fn(&mut Kept) -> &mut Room = |kept| &mut kept.made;
            let made = self.both(all, &[], Use::STORAGE, room, (all.len(), 0));
            let size = (bent.corners.len() as u64 + u64::from(bent.later.count)) * corner as u64;
            let to = wgpu::BufferBinding {
                buffer: &corners,
                offset: (own * corner) as u64,
                size: std::num::NonZero::new(size),
            };
            skins.bend(&self.device, &mut todo, &made, &bent.later, to);
        }
        let mut shadows: Vec<(wgpu::TextureView, &Mat4, &Vec<Call>, bool, &'static str)> = vec![];
        if world.way.y > 0. {
            for (k, list) in calls.suns.iter().enumerate() {
                let what = if calls.stirred[k] { "sun" } else { "still" };
                shadows.push((layer(&sun_t, k), &world.suns[k], list, true, what));
            }
        }
        for (k, list) in calls.lamps.iter().enumerate() {
            shadows.push((layer(&lamp_t, k), &faces[k], list, false, "lamp"));
        }
        // Leaves darken each other and what they stand on, like all else: read off the farm's hedges and card 52.
        let first: Vec<Call> = calls.seen.iter().chain(&calls.dims).cloned().collect();
        shadows.push((layer(&first_t, 0), &world.view, &first, true, "first"));
        let mut orders = Orders::default();
        let of: Vec<_> = shadows
            .iter()
            .map(|one| {
                [false, true].map(|leaves| orders.of(one.2.iter().filter(|c| c.leaves == leaves)))
            })
            .collect();
        let orders = orders.laid(self);
        for ((target, from, _, soil, what), of) in shadows.iter().zip(of) {
            let from = self.buffer(bytemuck::bytes_of(*from), Use::UNIFORM);
            let only = self.bind(&self.pipes.one, &[from.as_entire_binding()]);
            let eye = *what == "first";
            let end = if eye { 0. } else { 1. };
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                depth_stencil_attachment: Some(depth(target, end, wgpu::StoreOp::Store)),
                ..Default::default()
            });
            pass.set_bind_group(0, &all, &[]);
            pass.set_bind_group(1, &only, &[]);
            pass.set_vertex_buffer(0, corners.slice(..));
            pass.set_index_buffer(threes.slice(..), wgpu::IndexFormat::Uint32);
            Count::begin(&self.count, &mut pass, what);
            for leaves in [false, true] {
                // What the eye sees has no insides either: one's own vest stood before the evening's ground.
                let lamp = usize::from(*what == "lamp");
                pass.set_pipeline(match (eye, leaves) {
                    (true, _) => &self.pipes.first[usize::from(leaves)],
                    (_, true) => &self.pipes.leaf[lamp],
                    _ => &self.pipes.shadow[lamp],
                });
                draw(&mut pass, &orders, &of[usize::from(leaves)]);
            }
            if let Some((_, ground, count)) = &self.ground
                && *soil
                && *count > 0
            {
                Count::end(&self.count, &mut pass);
                Count::begin(&self.count, &mut pass, "hills");
                pass.set_pipeline(if eye {
                    &self.pipes.first[2]
                } else {
                    &self.pipes.soil
                });
                pass.set_vertex_buffer(0, ground.slice(..));
                pass.draw(0..*count, 0..1);
            }
            Count::end(&self.count, &mut pass);
        }
        let layout = wgpu::TexelCopyBufferLayout {
            offset: 0,
            bytes_per_row: Some(row_of(wide) * 4),
            rows_per_image: None,
        };
        let buffer = &first_b;
        todo.copy_texture_to_buffer(
            first_t.as_image_copy(),
            wgpu::TexelCopyBufferInfo { buffer, layout },
            first_t.size(),
        );
        // How dark it is where things touch, and that smoothed.
        let made = self.texture([wide, high, 1], 1, Format::R32Float, both);
        let made = made.create_view(&Default::default());
        let from = layer(&first_t, 0);
        let tall = shut.row(1).truncate().length().recip();
        let sees = Vec4::new(wide as f32, high as f32, tall, 0.);
        let touched = &self.pipes.touched;
        self.darken(&mut todo, [&from, &made, &touched_v], touched, sees);
        let soft = (2.5 * high as f32 / 1440.).max(0.5);
        let (aside, down) = (Vec4::new(1., 0., soft, 0.), Vec4::new(0., 1., soft, 0.));
        let even = &self.pipes.even;
        self.darken(&mut todo, [&from, &touched_v, &made], even, aside);
        self.darken(&mut todo, [&from, &made, &touched_v], even, down);

        if world.way.y > 0. {
            let made = self.texture([SOFT, SOFT, 1], 1, Format::Rgba32Float, both);
            let made = made.create_view(&Default::default());
            for (k, wide) in SUNS.into_iter().enumerate() {
                let dot = wide * 2. / SOFT as f32;
                // Measured on bars before a wall, at a softness of 0, 0.2, 0.5 and 1. Between 0 and 0.2 the farm alone says what
                // comes: at its 0.12 the edges near the eye are nearly as sharp as at 0, those from 24 studs on aren't.
                let less = if k == 0 {
                    (softness / 0.2).clamp(0., 1.)
                } else {
                    1.
                };
                let soft = (0.0136 + 0.272 * softness * less).sqrt() / dot;
                let (from, to) = (layer(&sun_t, k), layer(&soft_t, k));
                let first = (&self.pipes.two, world.levels[k].truncate().extend(SHADE));
                self.soften(&mut todo, [&from, &made, &to], first, soft, SOFT);
            }
        }
        // Six pictures for each lamp that throws a shadow.
        let made = self.texture([LAMP / 2, LAMP / 2, 1], 1, Format::Rgba32Float, both);
        let made = made.create_view(&Default::default());
        let ranges = lamps
            .iter()
            .filter(|l| l.more.x >= 0. && l.at.w > 0.)
            .map(|l| (l.at.w, if l.way.w > SPOT { SPOT_SOFT } else { LAMP_SOFT }));
        for (k, (range, soft)) in ranges.flat_map(|one| [one; 6]).enumerate() {
            let dots = LAMP / 2;
            let soft = soft * dots as f32 / 2. / LAMP_SEES;
            let (from, to) = (layer(&lamp_t, k), layer(&lamp_soft_t, k));
            let sees = Vec4::new(LAMP_SEES, dots as f32, LAMP_NEAR, range.max(1.));
            let first = (&self.pipes.lamp, sees);
            self.soften(&mut todo, [&from, &made, &to], first, soft, dots);
        }
        Ready {
            shadows: Mutex::new(Some(todo.finish())),
            world,
            world_b,
            corners,
            threes,
            all,
            dark,
            calls,
            wide,
            high,
        }
    }

    /// One step of a picture that is made of how deep things lie and of another picture.
    fn darken(
        &self,
        todo: &mut wgpu::CommandEncoder,
        [deep, from, to]: [&wgpu::TextureView; 3],
        with: &wgpu::RenderPipeline,
        step: Vec4,
    ) {
        use wgpu::BindingResource::TextureView as View;
        let of = self.buffer(bytemuck::bytes_of(&step), Use::UNIFORM);
        let bound = self.bind(
            &self.pipes.shades,
            &[View(deep), View(from), of.as_entire_binding()],
        );
        let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
            color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                view: to,
                resolve_target: None,
                ops: Default::default(),
                depth_slice: None,
            })],
            ..Default::default()
        });
        pass.set_pipeline(with);
        pass.set_bind_group(0, &bound, &[]);
        pass.draw(0..3, 0..1);
    }

    /// Makes the soft picture of what the sun or a lamp sees, `soft` dots wide of its `dots`: smaller by the first step, then
    /// aside, then down.
    fn soften(
        &self,
        todo: &mut wgpu::CommandEncoder,
        [deep, made, to]: [&wgpu::TextureView; 3],
        first: (&wgpu::RenderPipeline, Vec4),
        soft: f32,
        dots: u32,
    ) {
        // Where a dot is wider than that, it is soft enough by itself.
        let soft = (soft * soft - 1. / 6.).max(1e-4).sqrt();
        let mut pass = |from, to, with, step| self.darken(todo, [deep, from, to], with, step);
        let softer = &self.pipes.softer;
        pass(made, to, first.0, first.1);
        pass(to, made, softer, Vec4::new(1., 0., soft, dots as f32));
        pass(made, to, softer, Vec4::new(0., 1., soft, dots as f32));
    }

    fn paint(
        &self,
        todo: &mut wgpu::CommandEncoder,
        ready: &Ready,
        world: &World,
        grade_of: &Grade,
    ) -> Painted {
        let Ready {
            corners,
            threes,
            all,
            dark,
            calls,
            wide,
            high,
            ..
        } = ready;
        let (wide, high) = (*wide, *high);
        self.queue
            .write_buffer(&ready.world_b, 0, bytemuck::bytes_of(world));
        let many = For::RENDER_ATTACHMENT;
        let both = many | For::TEXTURE_BINDING;
        let deep = Format::Depth32Float;
        let rough = Format::Rgba16Float;
        let of = |t: wgpu::Texture| t.create_view(&Default::default());
        let four = of(self.texture([wide, high, 1], 4, rough, many));
        let near = of(self.texture([wide, high, 1], 4, deep, both));
        let light = self.texture([wide, high, 1], 1, rough, both | For::COPY_SRC);
        let made = light.create_view(&Default::default());
        let last = self.texture([wide, high, 1], 1, Format::Rgba8Unorm, both | For::COPY_SRC);
        let mut orders = Orders::default();
        let hides = orders.of(calls.seen.iter().filter(|c| !c.leaves));
        let same = calls.seen.chunk_by(|a, b| a.kind == b.kind);
        let seen: Vec<_> = same.map(|c| (c[0].kind, orders.of(c.iter()))).collect();
        // Leaves hide what is behind them, so they come before what one sees through, the nearest first.
        let (leaves, through): (Vec<&Call>, _) = calls.clear.iter().partition(|c| c.leaves);
        let leaves: Vec<&Call> = leaves.into_iter().rev().collect();
        let same = leaves.chunk_by(|a, b| a.kind == b.kind);
        let leaves: Vec<_> = same
            .map(|c| (c[0].kind, orders.of(c.iter().copied())))
            .collect();
        let kind = |c: &Call| match (c.flies, c.glass) {
            (true, _) => ("smoke", &self.pipes.flying),
            (_, true) => ("panes", &self.pipes.glass[1]),
            _ => ("glass", &self.pipes.clear),
        };
        let runs = through.chunk_by(|a, b| kind(a).0 == kind(b).0);
        let through: Vec<_> = runs
            .map(|run| (run, orders.of(run.iter().copied())))
            .collect();
        let orders = orders.laid(self);
        {
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &four,
                    resolve_target: Some(&made),
                    ops: wgpu::Operations {
                        load: wgpu::LoadOp::Clear(wgpu::Color::BLACK),
                        store: wgpu::StoreOp::Discard,
                    },
                    depth_slice: None,
                })],
                depth_stencil_attachment: Some(depth(&near, 0., wgpu::StoreOp::Store)),
                ..Default::default()
            });
            pass.set_bind_group(0, all, &[]);
            pass.set_bind_group(1, dark, &[]);
            pass.set_vertex_buffer(0, corners.slice(..));
            pass.set_index_buffer(threes.slice(..), wgpu::IndexFormat::Uint32);
            // Among many things only what is seen gets a color, as on the ground below.
            pass.set_pipeline(&self.pipes.hides);
            draw(&mut pass, &orders, &hides);
            Count::begin(&self.count, &mut pass, "seen");
            for (kind, same) in &seen {
                pass.set_pipeline(self.pipes.seen.of(*kind));
                draw(&mut pass, &orders, same);
            }
            Count::end(&self.count, &mut pass);
            if let Some((_, ground, count)) = &self.ground
                && *count > 0
            {
                pass.set_vertex_buffer(0, ground.slice(..));
                // A hill hides others, and a dot of the ground takes longer than anything else: only what is seen gets a color.
                // What is counted is what a card would color without that.
                Count::begin(&self.count, &mut pass, "ground");
                pass.set_pipeline(&self.pipes.near);
                pass.draw(0..*count, 0..1);
                Count::end(&self.count, &mut pass);
                pass.set_pipeline(&self.pipes.ground);
                pass.draw(0..*count, 0..1);
            }
            Count::begin(&self.count, &mut pass, "sky");
            pass.set_pipeline(&self.pipes.sky);
            pass.draw(0..3, 0..1);
            Count::end(&self.count, &mut pass);
            pass.set_vertex_buffer(0, corners.slice(..));
            Count::begin(&self.count, &mut pass, "leaves");
            for (kind, same) in &leaves {
                pass.set_pipeline(self.pipes.leafy.of(*kind));
                draw(&mut pass, &orders, same);
            }
            Count::end(&self.count, &mut pass);
            for (run, of) in &through {
                let (what, with) = kind(run[0]);
                Count::begin(&self.count, &mut pass, what);
                pass.set_pipeline(with);
                if run[0].glass {
                    for c in run.iter() {
                        pass.set_pipeline(&self.pipes.glass[0]);
                        pass.draw_indexed(c.corners.clone(), c.base, c.ones.clone());
                        pass.set_pipeline(with);
                        pass.draw_indexed(c.corners.clone(), c.base, c.ones.clone());
                    }
                } else {
                    draw(&mut pass, &orders, of);
                }
                Count::end(&self.count, &mut pass);
            }
        }
        use wgpu::BindingResource::TextureView as View;
        let grade = self.buffer(bytemuck::bytes_of(grade_of), Use::UNIFORM);
        let glow = self.glow(todo, &made, grade_of, wide, high);
        let grade = self.bind(
            &self.pipes.last,
            &[
                View(&made),
                grade.as_entire_binding(),
                View(&glow),
                wgpu::BindingResource::Sampler(&self.held),
            ],
        );
        {
            let last = last.create_view(&Default::default());
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &last,
                    resolve_target: None,
                    ops: Default::default(),
                    depth_slice: None,
                })],
                ..Default::default()
            });
            pass.set_pipeline(&self.pipes.grade);
            pass.set_bind_group(0, &grade, &[]);
            pass.draw(0..3, 0..1);
        }
        Painted { light, near, last }
    }

    fn shade(&self, ready: &Ready, world: &World, grade: &Grade, far: bool) -> Drawing {
        let (wide, high, calls) = (ready.wide, ready.high, &ready.calls);
        let mut todo = self.device.create_command_encoder(&Default::default());
        let Painted { light, near, last } = self.paint(&mut todo, ready, world, grade);
        let many = For::RENDER_ATTACHMENT;
        let raw = self.tune.part > 0.;
        use wgpu::BindingResource::TextureView as View;
        let depths = far.then(|| {
            let depths = self.texture([wide, high, 1], 1, Format::R32Float, many | For::COPY_SRC);
            let bound = self.bind(&self.pipes.deep, &[View(&near)]);
            let to = depths.create_view(&Default::default());
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: &to,
                    resolve_target: None,
                    ops: Default::default(),
                    depth_slice: None,
                })],
                ..Default::default()
            });
            pass.set_pipeline(&self.pipes.depth);
            pass.set_bind_group(0, &bound, &[]);
            pass.draw(0..3, 0..1);
            drop(pass);
            depths
        });
        let picture = self.give(&mut todo, &last);
        let depths = depths.map(|d| self.give(&mut todo, &d));
        let light = raw.then(|| self.give(&mut todo, &light));
        let counted = self.count.as_ref().map(|c| {
            let whats = std::mem::take(&mut *c.whats.lock().unwrap());
            let size = whats.len() as u64 * 24;
            let made = |usage| {
                self.device.create_buffer(&wgpu::BufferDescriptor {
                    label: None,
                    size,
                    usage,
                    mapped_at_creation: false,
                })
            };
            let there = made(Use::QUERY_RESOLVE | Use::COPY_SRC);
            let here = made(Use::MAP_READ | Use::COPY_DST);
            todo.resolve_query_set(&c.set, 0..whats.len() as u32, &there, 0);
            todo.copy_buffer_to_buffer(&there, 0, &here, 0, size);
            (whats, here)
        });
        let shadows = ready.shadows.lock().unwrap().take();
        Drawing {
            device: self.device.clone(),
            until: self
                .queue
                .submit(shadows.into_iter().chain([todo.finish()])),
            wide,
            high,
            picture,
            far: depths,
            light,
            count: counted,
            of_lamps: calls.of_lamps,
            hidden: calls.hidden,
        }
    }

    /// The glow round what is too bright, in three widths, each on a smaller picture.
    fn glow(
        &self,
        todo: &mut wgpu::CommandEncoder,
        made: &wgpu::TextureView,
        grade: &Grade,
        wide: u32,
        high: u32,
    ) -> wgpu::TextureView {
        use wgpu::BindingResource::{Sampler, TextureView as View};
        let both = For::RENDER_ATTACHMENT | For::TEXTURE_BINDING;
        let size = [(GLOW * wide).div_ceil(high), GLOW, 1];
        let [soft, aside] = [(); 2].map(|_| self.steps(size, 3, 1, Format::Rgba16Float, both));
        let step = |t: &wgpu::Texture, k: u32| {
            t.create_view(&wgpu::TextureViewDescriptor {
                base_mip_level: k,
                mip_level_count: Some(1),
                ..Default::default()
            })
        };
        let over = Vec4::new(grade.glow.z, grade.size.z, 0., 0.);
        let mut pass = |from: &wgpu::TextureView, to: &wgpu::TextureView, with, step: Vec4| {
            let of = self.buffer(bytemuck::bytes_of(&[step, over]), Use::UNIFORM);
            let bound = self.bind(
                &self.pipes.glow,
                &[View(from), Sampler(&self.held), of.as_entire_binding()],
            );
            let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
                color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                    view: to,
                    resolve_target: None,
                    ops: Default::default(),
                    depth_slice: None,
                })],
                ..Default::default()
            });
            pass.set_pipeline(with);
            pass.set_bind_group(0, &bound, &[]);
            pass.draw(0..3, 0..1);
        };
        let pipes = &self.pipes;
        pass(made, &step(&soft, 0), &pipes.bright, Vec4::ZERO);
        for k in 1..3 {
            pass(&step(&soft, k - 1), &step(&soft, k), &pipes.soft, Vec4::W);
        }
        // How wide each is, in dots of a picture 1440 high and for a `Size` of 24.
        for (k, reach) in [6.76, 17.9, 39.5].into_iter().enumerate() {
            let k = k as u32;
            let dots = (GLOW >> k) as f32;
            let reach = reach / 1440. * dots * grade.glow.y / 24.;
            let (soft, aside) = (step(&soft, k), step(&aside, k));
            let across = 1. / (size[0] >> k) as f32;
            pass(&soft, &aside, &pipes.soft, Vec4::new(across, 0., reach, 0.));
            pass(
                &aside,
                &soft,
                &pipes.soft,
                Vec4::new(0., 1. / dots, reach, 0.),
            );
        }
        soft.create_view(&Default::default())
    }

    /// Has a texture copied to where its bytes can be read, once all is drawn.
    fn give(&self, todo: &mut wgpu::CommandEncoder, from: &wgpu::Texture) -> wgpu::Buffer {
        // The device wants every row to begin at a multiple of 256 bytes.
        let dot = from.format().block_copy_size(None).unwrap_or(4);
        let row = (from.width() * dot).next_multiple_of(256);
        let out = self.device.create_buffer(&wgpu::BufferDescriptor {
            label: None,
            size: (row * from.height()) as u64,
            usage: Use::COPY_DST | Use::MAP_READ,
            mapped_at_creation: false,
        });
        todo.copy_texture_to_buffer(
            from.as_image_copy(),
            wgpu::TexelCopyBufferInfo {
                buffer: &out,
                layout: wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(row),
                    rows_per_image: Some(from.height()),
                },
            },
            from.size(),
        );
        out
    }
}

impl Drawing {
    /// Waits until it is drawn.
    pub fn end(self) -> Drawn {
        let taken = |from: &wgpu::Buffer, long| taken(&self.device, &self.until, from, long);
        let count = self.count.as_ref().map(|(whats, here)| {
            let mut all = Counted::new();
            let counts = taken(here, whats.len() as u32 * 24);
            let counts = counts.as_chunks::<8>().0.as_chunks::<3>().0;
            for (what, n) in whats.iter().zip(counts) {
                let of = all.entry(what).or_default();
                // Three corners for each triangle, also where two triangles share one.
                for ((sum, n), times) in of.iter_mut().zip(n).zip([3, 1, 1]) {
                    *sum += times * u64::from_le_bytes(*n);
                }
            }
            all.insert("all lamps", [self.of_lamps, 0, 0]);
            all.insert("hidden", [self.hidden, 0, 0]);
            all
        });
        let (wide, high) = (self.wide, self.high);
        let picture = RgbaImage::from_raw(wide, high, taken(&self.picture, wide * 4))
            .expect("as many as its size says");
        let far = self.far.as_ref().map(|d| {
            let deep = taken(d, wide * 4);
            let deep = deep.as_chunks::<4>().0.iter();
            // From how deep a point is in the picture to studs.
            deep.map(|b| NEAR / (f32::from_le_bytes(*b) + NEAR / FAR))
                .collect()
        });
        let light = self.light.as_ref().map(|l| taken(l, wide * 8));
        Drawn {
            count,
            picture,
            far,
            light,
        }
    }
}

/// A buffer's bytes, of which each row has `long`, once the device has done what it was given `until` then.
fn taken(
    device: &wgpu::Device,
    until: &wgpu::SubmissionIndex,
    from: &wgpu::Buffer,
    long: u32,
) -> Vec<u8> {
    from.slice(..)
        .map_async(wgpu::MapMode::Read, |r| r.expect("the picture is there"));
    device
        .poll(wgpu::PollType::WaitForSubmissionIndex(until.clone()))
        .expect("the device draws");
    let row = long.next_multiple_of(256) as usize;
    let bytes = from.slice(..).get_mapped_range();
    bytes
        .chunks(row)
        .flat_map(|r| &r[..long as usize])
        .copied()
        .collect()
}

fn depth(
    view: &wgpu::TextureView,
    far: f32,
    store: wgpu::StoreOp,
) -> wgpu::RenderPassDepthStencilAttachment<'_> {
    wgpu::RenderPassDepthStencilAttachment {
        view,
        depth_ops: Some(wgpu::Operations {
            load: wgpu::LoadOp::Clear(far),
            store,
        }),
        stencil_ops: None,
    }
}

/// What the sun sees, a square so many studs to each side.
fn sun_view(middle: Vec3, way: Vec3, wide: f32) -> Mat4 {
    let up = if way.z.abs() > 0.95 { Vec3::X } else { Vec3::Z };
    let look = Mat4::look_to_rh(Vec3::ZERO, -way, up);
    // In whole steps of its picture, so that shadows don't crawl.
    let step = wide * 2. / SUN as f32;
    let at = (look.transform_point3(middle) / step).round() * step;
    let deep = wide.max(200.) * 2.;
    Mat4::orthographic_rh(-wide, wide, -wide, wide, -deep, deep)
        * Mat4::from_translation(-at)
        * look
}

/// So many studs above the eye a house may stand and still be told from what is higher.
const HOUSE: f32 = 40.;

/// How deep the level of `HOUSE` above the eye lies in a picture of the sun's: so much for each step to its right, upward and in
/// its middle. `HIGHEST` in `shade.wgsl` counts from there on. Counted from the eye alone, whatever lay some 65 studs farther
/// toward the sun stood too high and threw no shadow: a car on the road, and all houses of the depot from above.
fn level_of(sun: &Mat4, eye: Vec3, way: Vec3) -> Vec4 {
    if way.y < 0.1 {
        return Vec4::new(0., 0., (*sun * eye.extend(1.)).z, 0.);
    }
    let y = sun.inverse().row(1);
    Vec4::new(-y.x, -y.y, eye.y + HOUSE - y.w, 0.) / y.z
}

fn lamps(
    all: &[Lamp],
    eye: Vec3,
    shaded: usize,
    seen: Option<&[Vec4; 6]>,
) -> (Vec<Shine>, Vec<Mat4>) {
    let mut near: Vec<&Lamp> = all
        .iter()
        .filter(|l| l.bright > 0. && (l.at - eye).length() < 200. + l.range)
        .collect();
    near.sort_by(|a, b| (a.at - eye).length().total_cmp(&(b.at - eye).length()));
    near.truncate(LAMPS);
    let mut views = vec![];
    let ways = [
        (Vec3::X, Vec3::Y),
        (-Vec3::X, Vec3::Y),
        (Vec3::Y, Vec3::Z),
        (-Vec3::Y, Vec3::Z),
        (Vec3::Z, Vec3::Y),
        (-Vec3::Z, Vec3::Y),
    ];
    let shines = near
        .iter()
        .map(|l| {
            let mut first = -1.;
            let edge = if l.spot {
                (l.angle.to_radians() / 2.).cos()
            } else {
                -1.
            };
            if l.casts
                && views.len() / 6 < shaded
                && seen.is_none_or(|seen| sees(seen, l.at, l.range))
            {
                first = views.len() as f32;
                let flat =
                    Mat4::perspective_rh(2. * LAMP_SEES.atan(), 1., LAMP_NEAR, l.range.max(1.));
                let mut ways = ways;
                if edge > SPOT {
                    let up = if l.way.y.abs() > 0.9 {
                        Vec3::Z
                    } else {
                        Vec3::Y
                    };
                    ways[0] = (l.way, up);
                }
                views.extend(ways.map(|(way, up)| flat * Mat4::look_to_rh(l.at, way, up)));
            }
            Shine {
                at: wide(l.at, l.range),
                way: wide(l.way, edge),
                // The power 2.2, not the square that all other colors get: read off card 96, a warm lamp over a plain floor.
                color: wide(l.color.powf(2.2), l.bright),
                more: Vec4::new(first, 0., 0., 0.),
            }
        })
        .collect();
    (shines, views)
}

/// What draws: a graphics card, or a driver that does without one.
pub struct Card {
    pub device: wgpu::Device,
    pub queue: wgpu::Queue,
    pub adapter: wgpu::Adapter,
}

pub fn instance() -> wgpu::Instance {
    instance_of(match std::env::var_os("LOOK_NOOP") {
        Some(_) => wgpu::Backends::NOOP,
        None => wgpu::Backends::VULKAN,
    })
}

/// A card that draws nothing, for the tests of our own part.
#[cfg(test)]
pub fn no_card() -> Card {
    device(&instance_of(wgpu::Backends::NOOP), None).expect("it needs nothing")
}

fn instance_of(backends: wgpu::Backends) -> wgpu::Instance {
    wgpu::Instance::new(&wgpu::InstanceDescriptor {
        backends,
        backend_options: wgpu::BackendOptions {
            noop: wgpu::NoopBackendOptions { enable: true },
            ..Default::default()
        },
        // Each order is made in `Orders`, so nobody has to read them through.
        flags: wgpu::InstanceFlags::from_build_config()
            - wgpu::InstanceFlags::VALIDATION_INDIRECT_CALL,
        ..Default::default()
    })
}

/// A card, and with a window the fastest of those that can draw into it.
pub fn device(instance: &wgpu::Instance, window: Option<&wgpu::Surface>) -> Result<Card, String> {
    let adapter = pollster::block_on(instance.request_adapter(&wgpu::RequestAdapterOptions {
        power_preference: match window {
            Some(_) => wgpu::PowerPreference::HighPerformance,
            None => wgpu::PowerPreference::None,
        },
        compatible_surface: window,
        ..Default::default()
    }))
    .map_err(|e| {
        format!("no driver to draw with (mesa-vulkan-drivers is one without a graphics card): {e}")
    })?;
    let lists = wgpu::Features::INDIRECT_FIRST_INSTANCE | wgpu::Features::MULTI_DRAW_INDIRECT;
    let counts = match std::env::var_os("LOOK_COUNT") {
        Some(_) => wgpu::Features::PIPELINE_STATISTICS_QUERY,
        None => wgpu::Features::empty(),
    };
    let marks = adapter.features() & Marks::NEED;
    let (device, queue) = pollster::block_on(adapter.request_device(&wgpu::DeviceDescriptor {
        required_features: lists | counts | marks,
        required_limits: wgpu::Limits {
            max_texture_array_layers: 256,
            // The ground of the evening takes 1.3 GB.
            max_buffer_size: adapter.limits().max_buffer_size,
            ..Default::default()
        },
        ..Default::default()
    }))
    .map_err(|e| e.to_string())?;
    Ok(Card {
        device,
        queue,
        adapter,
    })
}

fn pipes(device: &wgpu::Device) -> Pipes {
    use wgpu::{BindingType as Is, ShaderStages as To, TextureViewDimension as D};
    let group = |list: &[(To, Is)]| {
        let entries: Vec<_> = list
            .iter()
            .enumerate()
            .map(|(i, (visibility, ty))| wgpu::BindGroupLayoutEntry {
                binding: i as u32,
                visibility: *visibility,
                ty: *ty,
                count: None,
            })
            .collect();
        device.create_bind_group_layout(&wgpu::BindGroupLayoutDescriptor {
            label: None,
            entries: &entries,
        })
    };
    let buffer = |ty| Is::Buffer {
        ty,
        has_dynamic_offset: false,
        min_binding_size: None,
    };
    let uniform = buffer(wgpu::BufferBindingType::Uniform);
    let row = buffer(wgpu::BufferBindingType::Storage { read_only: true });
    let picture = |sample_type, view_dimension| Is::Texture {
        sample_type,
        view_dimension,
        multisampled: false,
    };
    let float = wgpu::TextureSampleType::Float { filterable: true };
    let raw = wgpu::TextureSampleType::Float { filterable: false };
    let deep = wgpu::TextureSampleType::Depth;
    let smooth = Is::Sampler(wgpu::SamplerBindingType::Filtering);
    let (both, each) = (To::VERTEX_FRAGMENT, To::FRAGMENT);
    let all = group(&[
        (both, uniform),
        (each, row),
        (both, row),
        (each, row),
        (each, smooth),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::Cube)),
        (each, picture(float, D::D2Array)),
        (each, row),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::D2Array)),
        (each, picture(float, D::D2Array)),
        (each, row),
    ]);
    let shades = group(&[
        (each, picture(deep, D::D2)),
        (each, picture(raw, D::D2)),
        (each, uniform),
    ]);
    let dark = group(&[
        (each, picture(raw, D::D2Array)),
        (each, picture(raw, D::D2Array)),
        (each, picture(float, D::Cube)),
        (each, smooth),
        (each, row),
        (each, picture(raw, D::D2)),
    ]);
    let one = group(&[(To::VERTEX, uniform)]);
    let last = group(&[
        (each, picture(raw, D::D2)),
        (each, uniform),
        (each, picture(float, D::D2)),
        (each, smooth),
    ]);
    let glow = group(&[
        (each, picture(float, D::D2)),
        (each, smooth),
        (each, uniform),
    ]);
    let samples = Is::Texture {
        sample_type: deep,
        view_dimension: D::D2,
        multisampled: true,
    };
    let depth = group(&[(each, samples)]);

    // While the light is worked on, it is read anew each time.
    let shader = |name: &str, own: &'static str| {
        let text = std::env::var("LOOK_SHADERS")
            .ok()
            .and_then(|folder| std::fs::read_to_string(format!("{folder}/{name}")).ok());
        device.create_shader_module(wgpu::ShaderModuleDescriptor {
            label: Some(name),
            source: wgpu::ShaderSource::Wgsl(text.map_or(own.into(), |t| t.into())),
        })
    };
    let scene = shader("scene.wgsl", include_str!("scene.wgsl"));
    let grade = shader("last.wgsl", include_str!("last.wgsl"));
    let far = shader("far.wgsl", include_str!("far.wgsl"));
    let glows = shader("glow.wgsl", include_str!("glow.wgsl"));
    let shaded = shader("shade.wgsl", include_str!("shade.wgsl"));
    let of_corner =
        wgpu::vertex_attr_array![0 => Float32x3, 1 => Float32x3, 2 => Float32x2, 3 => Float32x4];
    let of_soil = wgpu::vertex_attr_array![0 => Float32x3, 1 => Float32x3, 2 => Float32x3, 3 => Sint32x3, 4 => Float32x3, 5 => Float32x3, 6 => Float32x3, 7 => Float32x3, 8 => Float32x2, 9 => Float32x2, 10 => Float32x2, 11 => Float32x2, 12 => Float32x2, 13 => Float32x2];
    let corner = [wgpu::VertexBufferLayout {
        array_stride: size_of::<Corner>() as u64,
        step_mode: wgpu::VertexStepMode::Vertex,
        attributes: &of_corner,
    }];
    let soil = [wgpu::VertexBufferLayout {
        array_stride: size_of::<Soil>() as u64,
        step_mode: wgpu::VertexStepMode::Vertex,
        attributes: &of_soil,
    }];

    struct Want<'a> {
        module: &'a wgpu::ShaderModule,
        groups: &'a [&'a wgpu::BindGroupLayout],
        from: &'a [wgpu::VertexBufferLayout<'a>],
        vs: &'a str,
        fs: Option<&'a str>,
        /// Which kind of thing alone it draws, if it doesn't draw all.
        kind: Option<usize>,
        format: Option<Format>,
        /// Writes how near it is, and is compared with what does.
        depth: Option<(bool, wgpu::CompareFunction)>,
        samples: u32,
        blend: Option<wgpu::BlendState>,
        outside: bool,
    }
    let pipe = |w: Want| {
        let layout = device.create_pipeline_layout(&wgpu::PipelineLayoutDescriptor {
            label: None,
            bind_group_layouts: w.groups,
            push_constant_ranges: &[],
        });
        let targets: Vec<_> = w
            .format
            .iter()
            .map(|format| {
                Some(wgpu::ColorTargetState {
                    format: *format,
                    blend: w.blend,
                    write_mask: if w.fs == Some("fs_near") {
                        wgpu::ColorWrites::empty()
                    } else {
                        wgpu::ColorWrites::ALL
                    },
                })
            })
            .collect();
        let only: Vec<_> = w.kind.iter().map(|k| ("KIND", *k as f64)).collect();
        device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: Some(w.vs),
            layout: Some(&layout),
            vertex: wgpu::VertexState {
                module: w.module,
                entry_point: Some(w.vs),
                compilation_options: Default::default(),
                buffers: w.from,
            },
            // Roblox draws a shape from its outside alone.
            primitive: wgpu::PrimitiveState {
                cull_mode: w.outside.then_some(wgpu::Face::Back),
                ..Default::default()
            },
            depth_stencil: w.depth.map(|(writes, compare)| wgpu::DepthStencilState {
                format: Format::Depth32Float,
                depth_write_enabled: writes,
                depth_compare: compare,
                stencil: Default::default(),
                bias: wgpu::DepthBiasState {
                    constant: if w.fs == Some("fs_near") { -64 } else { 0 },
                    ..Default::default()
                },
            }),
            multisample: wgpu::MultisampleState {
                count: w.samples,
                alpha_to_coverage_enabled: w.outside
                    && w.blend.is_none()
                    && w.samples > 1
                    && !matches!(w.fs, Some("fs_near" | "fs_leafy")),
                ..Default::default()
            },
            fragment: w.fs.map(|fs| wgpu::FragmentState {
                module: w.module,
                entry_point: Some(fs),
                compilation_options: wgpu::PipelineCompilationOptions {
                    constants: &only,
                    ..Default::default()
                },
                targets: &targets,
            }),
            multiview: None,
            cache: None,
        })
    };
    use wgpu::CompareFunction::{Greater, GreaterEqual, Less};
    let of_kind = |kind, vs, fs, from, depth, blend| {
        pipe(Want {
            module: &scene,
            groups: &[&all, &dark],
            from,
            vs,
            fs: Some(fs),
            kind,
            format: Some(Format::Rgba16Float),
            depth: Some(depth),
            samples: 4,
            blend,
            outside: (vs == "vs" || vs == "vs_hides") && fs != "fs_flying",
        })
    };
    let seen = |vs, fs, from, depth, blend| of_kind(None, vs, fs, from, depth, blend);
    let each = |fs, alone: &[usize], depth, blend| {
        let of = |kind| of_kind(kind, "vs", fs, &corner, depth, blend);
        Kinds {
            any: of(None),
            alone: alone.iter().map(|k| (*k, of(Some(*k)))).collect(),
        }
    };
    let shadow = |vs, fs, from, outside, nearer| {
        pipe(Want {
            module: &scene,
            groups: &[&all, &one],
            from,
            vs,
            fs,
            kind: None,
            format: None,
            depth: Some((true, nearer)),
            samples: 1,
            blend: None,
            outside,
        })
    };
    let whose = |vs, fs, from| {
        pipe(Want {
            module: &scene,
            groups: &[&all, &dark],
            from,
            vs,
            fs: Some(fs),
            kind: None,
            format: Some(Format::R32Uint),
            depth: Some((true, Greater)),
            samples: 1,
            blend: None,
            outside: vs == "vs",
        })
    };
    let glowing = |fs| {
        pipe(Want {
            module: &glows,
            groups: &[&glow],
            from: &[],
            vs: "vs_all",
            fs: Some(fs),
            kind: None,
            format: Some(Format::Rgba16Float),
            depth: None,
            samples: 1,
            blend: None,
            outside: false,
        })
    };
    let shading = |fs, format| {
        pipe(Want {
            module: &shaded,
            groups: &[&shades],
            from: &[],
            vs: "vs_all",
            fs: Some(fs),
            kind: None,
            format: Some(format),
            depth: None,
            samples: 1,
            blend: None,
            outside: false,
        })
    };
    let over = Some(wgpu::BlendState::ALPHA_BLENDING);
    let added = Some(wgpu::BlendState::PREMULTIPLIED_ALPHA_BLENDING);
    let on_top = |src_factor, dst_factor| {
        let color = wgpu::BlendComponent {
            src_factor,
            dst_factor,
            operation: wgpu::BlendOperation::Add,
        };
        Some(wgpu::BlendState {
            color,
            alpha: wgpu::BlendComponent::OVER,
        })
    };
    use wgpu::BlendFactor::{One as Whole, Src, Zero};
    Pipes {
        seen: each("fs", &[0, 1, 2, 4], (true, Greater), None),
        near: seen("vs_near", "fs_near", &soil, (true, Greater), None),
        hides: seen("vs_hides", "fs_near", &corner, (true, Greater), None),
        clear: seen("vs", "fs", &corner, (false, Greater), over),
        glass: [("fs_through", Zero, Src), ("fs_glass", Whole, Whole)]
            .map(|(fs, new, old)| seen("vs", fs, &corner, (false, Greater), on_top(new, old))),
        leafy: each("fs_leafy", &[2, 6], (true, Greater), None),
        flying: seen("vs", "fs_flying", &corner, (false, Greater), added),
        ground: seen("vs_ground", "fs_ground", &soil, (true, Greater), None),
        sky: seen("vs_all", "fs_sky", &[], (false, GreaterEqual), None),
        shadow: [false, true].map(|lamp| shadow("vs_dark", None, &corner, lamp, Less)),
        leaf: [false, true].map(|lamp| shadow("vs_leaf", Some("fs_leaf"), &corner, lamp, Less)),
        soil: shadow("vs_soil", None, &soil, false, Less),
        first: [
            shadow("vs_dark", None, &corner, true, Greater),
            shadow("vs_leaf", Some("fs_leaf"), &corner, false, Greater),
            shadow("vs_soil", None, &soil, false, Greater),
        ],
        whose: whose("vs", "fs_whose", &corner),
        whose_ground: whose("vs_ground", "fs_whose_ground", &soil),
        grade: pipe(Want {
            module: &grade,
            groups: &[&last],
            from: &[],
            vs: "vs_all",
            fs: Some("fs_last"),
            kind: None,
            format: Some(Format::Rgba8Unorm),
            depth: None,
            samples: 1,
            blend: None,
            outside: false,
        }),
        depth: pipe(Want {
            module: &far,
            groups: &[&depth],
            from: &[],
            vs: "vs_all",
            fs: Some("fs_far"),
            kind: None,
            format: Some(Format::R32Float),
            depth: None,
            samples: 1,
            blend: None,
            outside: false,
        }),
        bright: glowing("fs_bright"),
        soft: glowing("fs_soft"),
        two: shading("fs_two", Format::Rgba32Float),
        lamp: shading("fs_lamp", Format::Rgba32Float),
        touched: shading("fs_touched", Format::R32Float),
        even: shading("fs_even", Format::R32Float),
        softer: shading("fs_soft", Format::Rgba32Float),
        all,
        dark,
        shades,
        one,
        last,
        glow,
        deep: depth,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A part as `seen.luau` writes it: where it is, its color, how clear it is, its shape and what it wears.
    fn part(n: u64, dice: &mut impl FnMut(u64) -> u64) -> String {
        let shape = ["Block", "Ball", "Cylinder", "made|1", "made|2", "gone|1"][dice(6) as usize];
        let material = ["Plastic", "Wood", "Glass", "Neon"][dice(4) as usize];
        let (clear, both) = (["0", "0.3", "1"][dice(3) as usize], dice(2));
        let worn = ["", "1", "2", "3", "4", "5", "6"][dice(7) as usize];
        format!(
            "+\tp{n}\t{} 2 {} 1 0 0 0 1 0\t1 {} 3\t0.5 0.25 {}\t{clear}\t{shape}\t\t{material}\t\t1\t\t{worn}\t0\t\t{both}\n",
            dice(50),
            dice(50),
            1 + dice(4),
            dice(3),
        )
    }

    /// What was reckoned when a part came or changed, and kept, is the same as if all of it were reckoned anew: whatever comes,
    /// moves, changes or goes, and whether a shape or what a part wears is told before the part or after it.
    #[test]
    fn what_is_kept_of_the_parts_is_what_they_are_now() {
        let green = std::env::temp_dir().join(format!("look-green-{}.png", std::process::id()));
        let dots = RgbaImage::from_pixel(8, 8, image::Rgba([40, 90, 30, 255]));
        dots.save(&green).unwrap();
        let files = Files {
            pictures: [("101".into(), green.to_string_lossy().into_owned())].into(),
            ..Default::default()
        };
        let drawer = || {
            let words = Arc::new(Words::new());
            let mut one = Drawer::on(|| Ok(no_card()), &files, words).unwrap();
            one.keep();
            one
        };
        let seen = |by: &Drawer| -> Vec<String> {
            let all = by.things.all.iter();
            let all = all.map(|((shape, name), t)| {
                let bytes = bytemuck::bytes_of(&t.one);
                let flags = [
                    t.leaves, t.holed, t.clear, t.glass, t.hides, t.plain, t.casts,
                ];
                let long = t.lies.len();
                format!(
                    "{shape} {name} {bytes:?} {:?} {long} {} {flags:?}",
                    t.paint, t.far
                )
            });
            let lost = by.things.lost.iter().map(|one| format!("{one:?}"));
            let mut all: Vec<String> = all.chain(lost).collect();
            all.sort();
            all
        };
        let mut luck = 7u64;
        let mut dice = move |n: u64| {
            luck = luck
                .wrapping_mul(6364136223846793005)
                .wrapping_add(1442695040888963407);
            (luck >> 33) % n
        };
        let corner = |x: u64| format!("0 {x} 0 0 1 0 1 1 1 1 0 0 0 1 0 1 1 1 0 0 1 0 1 0 1 1 1");
        let (mut keeps, mut scene, mut told) = (drawer(), Scene::default(), String::new());
        for round in 0..40 {
            let mut text = format!("T\t{round}\nC\t0 9 0 1 0 0 0 1 0 70 64 36\n");
            for _ in 0..dice(12) {
                let n = dice(25);
                text += &match dice(8) {
                    0..4 => part(n, &mut dice),
                    4 => format!("@\tp{n}\t{} 5 1 0 0 1 0 1 0\n", dice(9)),
                    5 => format!("-\tp{n}\n"),
                    6 => format!("M\tmade|{}\t{}\n", 1 + dice(2), corner(dice(5))),
                    _ => format!("U\t{}\t101\t\t\t\n", 1 + dice(6)),
                };
            }
            told += &text;
            scene.hear(&text);
            let camera = scene.camera.unwrap();
            keeps.ready(&mut scene, &camera, 64, 36);
            if round % 4 > 0 {
                continue;
            }
            let (mut anew, mut whole) = (drawer(), Scene::default());
            whole.hear(&told);
            anew.ready(&mut whole, &camera, 64, 36);
            assert_eq!(seen(&keeps), seen(&anew), "round {round}");
        }
        std::fs::remove_file(green).unwrap();
    }
}
