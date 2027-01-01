//! Pictures of one size, one behind the other, each with its smaller ones. More may come later.

use glam::Vec3;
use image::RgbaImage;
use wgpu::{TextureFormat as Format, TextureUsages as For};

/// How long and high each is.
pub const LONG: u32 = 1024;
/// What is worn and was longer than that is kept this long: the F-16's islands and the crypt's walls were a blur without.
pub const LARGE: u32 = 2048;
/// What one sees of a thing and was longer than that, too: Roblox keeps the 4,096 dots of the F-16's islands.
const HUGE: u32 = 4096;
/// From these numbers on a worn picture lies among the large ones, or the huge ones, in `scene.wgsl` too.
const LARGES: u32 = 10000;
const HUGES: u32 = 20000;
/// So much more for each time that a picture lies below itself, since it is wider than high, in `scene.wgsl` too.
const TWICE: u32 = 100_000;

pub struct Stack {
    texture: wgpu::Texture,
    pub view: wgpu::TextureView,
    pub count: u32,
    light: bool,
    long: u32,
}

/// What things wear: most of it as long as everything else, and the large ones apart, or all would take four times the room.
pub struct Worn {
    pub small: Stack,
    pub large: Stack,
    /// One dot long until there is one, since each takes 90 MB.
    pub huge: Stack,
}

/// A picture, and its bumps as their file has them where its first two numbers say how they lean.
pub type Bumped = (RgbaImage, Option<RgbaImage>);

/// What a picture is of, since Roblox makes each kind smaller in its own way, and squeezes it.
#[derive(Clone, Copy, PartialEq)]
pub enum Of {
    /// Something seen that nobody squeezes: a screen, which Roblox draws itself.
    Screens,
    Colors,
    /// The colors of a material.
    Laid,
    /// The bumps of what is worn.
    Bumps,
    /// The bumps of a material, which are the picture itself.
    Ground,
    /// How rough or how high something is.
    Numbers,
}

impl Worn {
    pub fn new(device: &wgpu::Device, light: bool) -> Worn {
        let [small, large, huge] = [(LONG, 32), (LARGE, 2), (1, 0)]
            .map(|(long, room)| Stack::new(device, light, false, room, long));
        Worn { small, large, huge }
    }

    /// Takes more pictures in, each with the bumps that lie in it, and says the number of each.
    pub fn add(
        &mut self,
        device: &wgpu::Device,
        queue: &wgpu::Queue,
        list: Vec<Bumped>,
    ) -> Vec<u32> {
        let light = self.small.light;
        let all: Vec<Folded> = std::thread::scope(|s| {
            let each: Vec<_> = list
                .into_iter()
                .map(|one| s.spawn(move || Folded::of(one, light)))
                .collect();
            each.into_iter()
                .map(|one| one.join().expect("a picture is made smaller"))
                .collect()
        });
        for among in 0..3 {
            let more = all.iter().filter(|one| one.among == among).count() as u32;
            self.room(device, queue, among, more);
        }
        let mut left = usize::MAX;
        all.into_iter()
            .map(|one| {
                let mut laying = self.begin(device, queue, one);
                self.goes_on(queue, &mut laying, &mut left);
                laying.number
            })
            .collect()
    }

    fn among(&mut self, which: usize) -> &mut Stack {
        match which {
            0 => &mut self.small,
            1 => &mut self.large,
            _ => &mut self.huge,
        }
    }

    fn room(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, among: usize, more: u32) {
        if among == 2 && more > 0 && self.huge.long < HUGE {
            self.huge = Stack::new(device, true, false, more, HUGE);
        }
        let to = self.among(among);
        to.room(device, queue, to.count + more);
    }

    /// Takes a place for a picture, whose dots come with `goes_on`.
    pub fn begin(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, one: Folded) -> Laying {
        self.room(device, queue, one.among, 1);
        let to = self.among(one.among);
        let layer = to.count;
        to.count += 1;
        Laying {
            number: [0, LARGES, HUGES][one.among] + layer + one.times * TWICE,
            layer,
            step: 0,
            row: 0,
            one,
        }
    }

    /// Brings so many bytes of a picture to the card, and says whether that was the last of it.
    pub fn goes_on(&self, queue: &wgpu::Queue, laying: &mut Laying, left: &mut usize) -> bool {
        let to = [&self.small, &self.large, &self.huge][laying.one.among];
        while let Some(picture) = laying.one.steps.get(laying.step) {
            if *left == 0 {
                return false;
            }
            let row = picture.width() as usize * 4;
            let rest = (picture.height() - laying.row) as usize;
            let rows = left.div_ceil(row).min(rest) as u32;
            to.put_rows(
                queue,
                laying.layer,
                laying.step,
                picture,
                laying.row..laying.row + rows,
            );
            *left = left.saturating_sub(rows as usize * row);
            laying.row += rows;
            if laying.row == picture.height() {
                (laying.step, laying.row) = (laying.step + 1, 0);
            }
        }
        true
    }
}

/// A picture with its smaller ones, made ready for the card: among which ones it is to lie, and how often it lies below itself.
pub struct Folded {
    among: usize,
    times: u32,
    steps: Vec<RgbaImage>,
}

impl Folded {
    pub fn of(mut one: Bumped, light: bool) -> Folded {
        let times = if light { piled(&mut one.0) } else { 0 };
        let long = one.0.width().max(one.0.height());
        let (among, kept) = match long_of([Some(&one.0)]) {
            LARGE if long > LARGE && light => (2, HUGE),
            LARGE => (1, LARGE),
            _ => (0, LONG),
        };
        let of = if light { Of::Colors } else { Of::Bumps };
        let steps = steps(vec![one], of, kept).remove(0);
        Folded {
            among,
            times,
            steps,
        }
    }
}

/// A picture on its way to the card.
pub struct Laying {
    /// By which `scene.wgsl` finds it.
    pub number: u32,
    layer: u32,
    step: usize,
    row: u32,
    one: Folded,
}

/// Lays a picture that is twice as wide as high below itself, or four times as wide, until it is square, and says how often.
/// Pressed into a square instead, the long grass of the road's meadows was a blur: Roblox keeps its 1,024 by 512 dots.
fn piled(picture: &mut RgbaImage) -> u32 {
    let (wide, high) = picture.dimensions();
    let more = wide / high.max(1);
    if more < 2 || !more.is_power_of_two() || more * high != wide {
        return 0;
    }
    let all = picture.as_raw().repeat(more as usize);
    *picture = RgbaImage::from_raw(wide, wide, all).expect("as many as its size says");
    more.ilog2()
}

/// How long pictures that belong together are kept.
pub fn long_of<const N: usize>(all: [Option<&RgbaImage>; N]) -> u32 {
    let long = |p: &RgbaImage| p.width().max(p.height()) > LONG;
    if all.into_iter().flatten().any(long) {
        LARGE
    } else {
        LONG
    }
}

pub fn sized(picture: RgbaImage, long: u32) -> RgbaImage {
    if picture.dimensions() == (long, long) {
        return picture;
    }
    image::imageops::resize(&picture, long, long, image::imageops::FilterType::Triangle)
}

/// How much light each written number stands for, from 0 to 65535.
fn lights() -> [u32; 256] {
    std::array::from_fn(|v| {
        let v = v as f32 / 255.;
        let light: f32 = if v <= 0.04045 {
            v / 12.92
        } else {
            ((v + 0.055) / 1.055).powf(2.4)
        };
        (light * 65535.) as u32
    })
}

/// The written number whose light is nearest to this.
fn written(light: u32, lights: &[u32; 256]) -> u8 {
    let above = lights.partition_point(|l| *l < light).clamp(1, 255);
    if lights[above] - light < light - lights[above - 1] {
        above as u8
    } else {
        above as u8 - 1
    }
}

/// Half as long and high. In a picture that is seen it is light that is added up, and what is clear counts as much as what
/// shows: Roblox's far hedges have the color of the clear dots between their leaves in them, too.
fn halved(from: &RgbaImage, seen: bool, lights: &[u32; 256]) -> RgbaImage {
    let (w, h) = ((from.width() / 2).max(1), (from.height() / 2).max(1));
    let (long, high) = (from.width() as usize, from.height() as usize);
    let raw = from.as_raw();
    let mut out = Vec::with_capacity((w * h * 4) as usize);
    for y in 0..h as usize {
        for x in 0..w as usize {
            let (mut sum, mut shown) = ([0u64; 3], 0u64);
            for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                let i = ((y * 2 + dy).min(high - 1) * long + (x * 2 + dx).min(long - 1)) * 4;
                shown += raw[i + 3] as u64;
                for k in 0..3 {
                    let v = raw[i + k];
                    sum[k] += if seen {
                        lights[v as usize] as u64
                    } else {
                        v as u64
                    };
                }
            }
            for by in sum.map(|s| s / 4) {
                out.push(if seen {
                    written(by as u32, lights)
                } else {
                    by as u8
                });
            }
            out.push((shown / 4) as u8);
        }
    }
    RgbaImage::from_raw(w, h, out).expect("as many as its size says")
}

/// Half as long and high, each dot out of four by four, the inner ones counting three times as much, and light added up. So Roblox
/// makes the half size of a material's color, and only that one. Read off the finest grain of the ground in two games (of what
/// was off there, a sixth went on the evening's track and a fourteenth on the farm's grass), and then no material of the farm, the road or the crypt got worse by it. What else was tried:
/// `platform/tried.md`.
fn softly(from: &RgbaImage, lights: &[u32; 256]) -> RgbaImage {
    let (w, h) = from.dimensions();
    let raw = from.as_raw();
    let mut out = Vec::with_capacity((w * h) as usize);
    for y in 0..h / 2 {
        for x in 0..w / 2 {
            let mut sum = [0u64; 4];
            for (dy, much) in [(h - 1, 1), (0, 3), (1, 3), (2, 1)] {
                for (dx, more) in [(w - 1, 1), (0, 3), (1, 3), (2, 1)] {
                    let i = (((y * 2 + dy) % h * w + (x * 2 + dx) % w) * 4) as usize;
                    for k in 0..3 {
                        sum[k] += much * more * lights[raw[i + k] as usize] as u64;
                    }
                    sum[3] += much * more * raw[i + 3] as u64;
                }
            }
            let [r, g, b, there] = sum.map(|s| (s + 32) / 64);
            out.extend([r, g, b].map(|s| written(s as u32, lights)));
            out.push(there as u8);
        }
    }
    RgbaImage::from_raw(w / 2, h / 2, out).expect("as many as its size says")
}

/// Each picture and its smaller ones, all at the same time.
pub fn steps(list: Vec<Bumped>, of: Of, long: u32) -> Vec<Vec<RgbaImage>> {
    let lights = &lights();
    let seen = matches!(of, Of::Screens | Of::Colors | Of::Laid);
    std::thread::scope(|s| {
        let each: Vec<_> = list
            .into_iter()
            .map(|(p, bumps)| {
                s.spawn(move || {
                    let own = [p.width(), p.height()];
                    let mut out = vec![sized(p, long)];
                    while out.len() <= long.ilog2() as usize {
                        let last = &out[out.len() - 1];
                        // A picture that was smaller has been made larger here, and has nothing finer to lose.
                        let soft = of == Of::Laid && out.len() == 1 && own[0].min(own[1]) >= long;
                        out.push(if soft {
                            softly(last, lights)
                        } else {
                            halved(last, seen, lights)
                        });
                    }
                    match of {
                        Of::Colors | Of::Laid => {
                            dense(&mut out);
                            for p in &mut out {
                                one_color(p, own.map(|own| (BLOCK * p.width()).div_ceil(own)));
                            }
                        }
                        Of::Ground => out.iter_mut().for_each(whole),
                        Of::Bumps => {
                            if let Some(bumps) = bumps {
                                lean(&mut out, sized(bumps, long), lights);
                            }
                        }
                        Of::Screens | Of::Numbers => {}
                    }
                    out
                })
            })
            .collect();
        each.into_iter()
            .map(|r| r.join().expect("a picture is made smaller"))
            .collect()
    })
}

/// How solid a dot has to be to count as there, when a picture is made smaller: just less than the 7/8 from which on all four parts
/// of a dot of the screen are there (`fs_leafy`).
const SOLID: f32 = 0.87;

/// What is cut out of a picture stays as dense when it gets smaller: Roblox makes each smaller one more solid, until as many of its
/// dots count as there as in the large one. Read off card 168, leaves from 16 to 512 studs before white: without it half of a hedge
/// was gone at 256 studs, and with it as much is there to within 4 in a hundred, of grass to within 11, and at 512 studs 25. At 0.8
/// and at 0.9 it fits worse. A picture that is nearly nowhere solid is left alone, or the flight's sea was wrong; where between 2 and
/// 16 in a hundred the border lies is a guess.
fn dense(steps: &mut [RgbaImage]) {
    // How many dots are so solid, from the most solid ones down.
    let solid = |p: &RgbaImage| {
        let mut many = [0usize; 256];
        p.pixels().for_each(|d| many[d[3] as usize] += 1);
        many
    };
    let all = |p: &RgbaImage| (p.width() * p.height()) as f32;
    let least = SOLID * 255.;
    let first =
        solid(&steps[0])[least as usize + 1..].iter().sum::<usize>() as f32 / all(&steps[0]);
    if !(0.05..1.).contains(&first) {
        return;
    }
    for p in &mut steps[1..] {
        let (mut left, mut at) = ((first * all(p)).round() as usize, 255);
        for (a, many) in solid(p).iter().enumerate().rev() {
            at = a.max(1);
            if *many >= left {
                break;
            }
            left -= many;
        }
        let by = (least / at as f32).min(8.);
        p.pixels_mut()
            .for_each(|d| d[3] = (d[3] as f32 * by).round().min(255.) as u8);
    }
}

/// Roblox squeezes each picture in blocks of so many dots, each of its smaller ones by itself.
const BLOCK: u32 = 4;

/// All dots of a block share one color, and each keeps its own light. Read off the road's gravel, whose dots are larger than
/// the screen's: in Roblox the color jumps where one block ends, twice as far as anywhere else, and nothing is left inside of
/// how it changes in our picture. The light has four steps for each block there. Which ones we don't know, and guessing them
/// made it worse. A picture that was made larger has larger blocks.
fn one_color(p: &mut RgbaImage, block: [u32; 2]) {
    let [wide, high] = block.map(|b| b.max(BLOCK));
    let (w, h) = p.dimensions();
    for top in (0..h).step_by(high as usize) {
        for left in (0..w).step_by(wide as usize) {
            let dots = || {
                (top..(top + high).min(h))
                    .flat_map(move |y| (left..(left + wide).min(w)).map(move |x| (x, y)))
            };
            // What is clear counts like all else, so the color behind it shows at the rims: read off the weeds and the grass of the
            // evening, the farm and the road.
            let mut sum = [0.; 3];
            for (x, y) in dots() {
                let c = p.get_pixel(x, y).0;
                for k in 0..3 {
                    sum[k] += c[k] as f32;
                }
            }
            let many = dots().count() as f32;
            let color = sum.map(|c| c / many);
            let light = color.iter().sum::<f32>() / 3.;
            for (x, y) in dots() {
                let c = &mut p.get_pixel_mut(x, y).0;
                let own = c[..3].iter().map(|c| *c as f32).sum::<f32>() / 3.;
                for k in 0..3 {
                    c[k] = (color[k] + own - light).round().clamp(0., 255.) as u8;
                }
            }
        }
    }
}

/// Every bump's arrow gets as long as one, which makes the steep ones steeper: a file's are between 0.6 and 1.2 long. Read
/// off the road's gravel, whose dark slits were too light, and off the crypt's floor.
fn whole(p: &mut RgbaImage) {
    for c in p.pixels_mut() {
        let way = [0, 1, 2].map(|k| c[k] as f32 / 127.5 - 1.);
        let long = way.iter().map(|w| w * w).sum::<f32>().sqrt().max(0.01);
        for k in 0..3 {
            c[k] = ((way[k] / long + 1.) * 127.5).round() as u8;
        }
    }
}

/// The bumps of what is worn, in the first two numbers of each step: made smaller, squeezed, and then whole again.
fn lean(steps: &mut [RgbaImage], mut bumps: RgbaImage, lights: &[u32; 256]) {
    for to in steps {
        if bumps.width() > to.width() {
            bumps = halved(&bumps, false, lights);
        }
        let mut own = bumps.clone();
        one_line(&mut own);
        whole(&mut own);
        for (to, own) in to.pixels_mut().zip(own.pixels()) {
            to[0] = own[0];
            to[1] = own[1];
        }
    }
}

/// All dots of a block lie on one line between two of its values, at one of sixteen places. With it what things wear came
/// nearer to Roblox (the road, 1.84 to 1.83 of 100), and a material's bumps went away from it.
fn one_line(p: &mut RgbaImage) {
    let (w, h) = p.dimensions();
    if w < BLOCK || h < BLOCK {
        return;
    }
    for top in (0..h).step_by(BLOCK as usize) {
        for left in (0..w).step_by(BLOCK as usize) {
            let at = |i: u32| (left + i % BLOCK, top + i / BLOCK);
            let dots: [Vec3; 16] = std::array::from_fn(|i| {
                let c = p.get_pixel(at(i as u32).0, at(i as u32).1).0;
                Vec3::new(c[0] as f32, c[1] as f32, c[2] as f32)
            });
            let mean = dots.iter().sum::<Vec3>() / 16.;
            // It begins with the dot farthest off, since a line that lies across the start would never be found.
            let far =
                |a: &&Vec3, b: &&Vec3| (**a - mean).length().total_cmp(&(**b - mean).length());
            let mut along = dots.iter().max_by(far).map_or(Vec3::ONE, |d| *d - mean);
            for _ in 0..12 {
                let next: Vec3 = dots
                    .iter()
                    .map(|d| (*d - mean) * (*d - mean).dot(along))
                    .sum();
                along = next.try_normalize().unwrap_or(along);
            }
            let places = dots.map(|d| (d - mean).dot(along));
            let low = places.iter().copied().fold(f32::MAX, f32::min);
            let high = places.iter().copied().fold(f32::MIN, f32::max);
            let step = ((high - low) / 15.).max(0.001);
            for (i, place) in places.iter().enumerate() {
                let c = mean + along * (low + ((place - low) / step).round() * step);
                let to = &mut p.get_pixel_mut(at(i as u32).0, at(i as u32).1).0;
                for k in 0..3 {
                    to[k] = c[k].round().clamp(0., 255.) as u8;
                }
            }
        }
    }
}

/// The same for the sides of a sky. Its smaller ones hold the mean of the light itself, whose root is written: measured on
/// Roblox's haze, which takes its color from the smallest.
pub fn of_sky(list: Vec<RgbaImage>) -> Vec<Vec<RgbaImage>> {
    list.into_iter()
        .map(|side| {
            let mut out = vec![sized(side, LONG)];
            let mut light: Vec<[f32; 3]> = out[0]
                .pixels()
                .map(|p| [0, 1, 2].map(|k| (p[k] as f32 / 255.).powi(2)))
                .collect();
            let mut long = LONG as usize;
            while long > 1 {
                let half = long / 2;
                light = (0..half * half)
                    .map(|i| {
                        let at = i / half * 2 * long + i % half * 2;
                        let four = [at, at + 1, at + long, at + long + 1].map(|j| light[j]);
                        std::array::from_fn(|k| four.iter().map(|c| c[k]).sum::<f32>() / 4.)
                    })
                    .collect();
                long = half;
                let raw = light
                    .iter()
                    .flat_map(|c| {
                        let [r, g, b] = c.map(|x| (x.sqrt() * 255.).round() as u8);
                        [r, g, b, 255]
                    })
                    .collect();
                out.push(RgbaImage::from_raw(half as u32, half as u32, raw).expect("as many"));
            }
            out
        })
        .collect()
}

impl Stack {
    /// `light`: its numbers are how a color is written, and not how much of something there is.
    pub fn new(device: &wgpu::Device, light: bool, cube: bool, room: u32, long: u32) -> Stack {
        let texture = device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size: wgpu::Extent3d {
                width: long,
                height: long,
                depth_or_array_layers: if cube { 6 } else { room.max(2) },
            },
            mip_level_count: long.ilog2() + 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            // The sides of a sky are read as they are written: Roblox squares them (`light_of`).
            format: if light && !cube {
                Format::Rgba8UnormSrgb
            } else {
                Format::Rgba8Unorm
            },
            usage: For::TEXTURE_BINDING | For::COPY_DST | For::COPY_SRC,
            view_formats: &[],
        });
        use wgpu::TextureViewDimension::{Cube, D2Array};
        let view = texture.create_view(&wgpu::TextureViewDescriptor {
            dimension: Some(if cube { Cube } else { D2Array }),
            ..Default::default()
        });
        Stack {
            texture,
            view,
            count: 0,
            light,
            long,
        }
    }

    /// Makes room for so many in all.
    fn room(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, count: u32) {
        if count <= self.texture.depth_or_array_layers() {
            return;
        }
        let mut more = Stack::new(device, self.light, false, count + 8, self.long);
        let mut todo = device.create_command_encoder(&Default::default());
        for m in 0..self.texture.mip_level_count() {
            let whole = |texture| wgpu::TexelCopyTextureInfo {
                texture,
                mip_level: m,
                origin: wgpu::Origin3d::ZERO,
                aspect: wgpu::TextureAspect::All,
            };
            let size = wgpu::Extent3d {
                width: self.long >> m,
                height: self.long >> m,
                depth_or_array_layers: self.count,
            };
            if self.count > 0 {
                todo.copy_texture_to_texture(whole(&self.texture), whole(&more.texture), size);
            }
        }
        queue.submit([todo.finish()]);
        more.count = self.count;
        *self = more;
    }

    /// Lays more pictures behind those that are there.
    pub fn add(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, list: Vec<Vec<RgbaImage>>) {
        let count = self.count + list.len() as u32;
        self.room(device, queue, count);
        for (k, steps) in list.iter().enumerate() {
            self.put(queue, self.count + k as u32, steps);
        }
        self.count = count;
    }

    /// Lays a picture where another one lay.
    pub fn put(&self, queue: &wgpu::Queue, layer: u32, steps: &[RgbaImage]) {
        for (m, picture) in steps.iter().enumerate() {
            self.put_rows(queue, layer, m, picture, 0..picture.height());
        }
    }

    fn put_rows(
        &self,
        queue: &wgpu::Queue,
        layer: u32,
        step: usize,
        picture: &RgbaImage,
        rows: std::ops::Range<u32>,
    ) {
        let row = picture.width() * 4;
        let dots = (rows.start * row) as usize..(rows.end * row) as usize;
        queue.write_texture(
            wgpu::TexelCopyTextureInfo {
                texture: &self.texture,
                mip_level: step as u32,
                origin: wgpu::Origin3d {
                    x: 0,
                    y: rows.start,
                    z: layer,
                },
                aspect: wgpu::TextureAspect::All,
            },
            &picture.as_raw()[dots],
            wgpu::TexelCopyBufferLayout {
                offset: 0,
                bytes_per_row: Some(row),
                rows_per_image: Some(rows.end - rows.start),
            },
            wgpu::Extent3d {
                width: picture.width(),
                height: rows.end - rows.start,
                depth_or_array_layers: 1,
            },
        );
    }
}

#[cfg(test)]
mod tests {
    use super::{one_color, one_line, piled, whole};
    use image::{Rgba, RgbaImage};

    fn dots(of: impl Fn(u32, u32) -> [u8; 4]) -> RgbaImage {
        RgbaImage::from_fn(8, 4, |x, y| Rgba(of(x, y)))
    }

    #[test]
    fn a_wide_picture_lies_below_itself() {
        let mut wide = dots(|x, y| [x as u8, y as u8, 0, 255]);
        assert_eq!(piled(&mut wide), 1);
        assert_eq!(wide.dimensions(), (8, 8));
        assert_eq!(wide.get_pixel(5, 6), wide.get_pixel(5, 2));
        assert_eq!(piled(&mut wide), 0);
    }

    #[test]
    fn a_block_has_one_color_and_each_dot_its_own_light() {
        // Red and blue by turns to the left, green to the right, each row lighter than the one above.
        let mut p = dots(|x, y| {
            let more = 10 * y as u8;
            match (x < 4, x % 2) {
                (true, 0) => [90 + more, 30, 30, 255],
                (true, _) => [30, 30, 90 + more, 255],
                _ => [20, 80 + more, 20, 255],
            }
        });
        one_color(&mut p, [4, 4]);
        let tint = |x, y| {
            let c = p.get_pixel(x, y).0.map(i32::from);
            [c[0] - c[1], c[2] - c[1]]
        };
        for (x, y) in [(1, 0), (2, 3), (3, 1)] {
            for k in 0..2 {
                assert!((tint(0, 0)[k] - tint(x, y)[k]).abs() <= 2);
            }
        }
        assert!(tint(0, 0)[0] > 20 && tint(4, 0)[0] < -20);
        let light = |y| {
            p.get_pixel(0, y).0[..3]
                .iter()
                .map(|c| *c as i32)
                .sum::<i32>()
        };
        assert!((light(3) - light(0) - 30).abs() <= 4);
    }

    #[test]
    fn an_arrow_gets_as_long_as_one_and_keeps_its_way() {
        let mut p = dots(|x, _| {
            if x < 4 {
                [178, 128, 204, 7]
            } else {
                [128, 128, 255, 7]
            }
        });
        whole(&mut p);
        let c = p.get_pixel(0, 0).0;
        let way = [0, 1, 2].map(|k| c[k] as f32 / 127.5 - 1.);
        assert!((way.iter().map(|w| w * w).sum::<f32>().sqrt() - 1.).abs() < 0.01);
        assert!((way[0] / way[2] - 0.66).abs() < 0.02);
        assert_eq!((c[3], p.get_pixel(5, 0).0), (7, [128, 128, 255, 7]));
    }

    #[test]
    fn what_lies_on_one_line_stays_when_it_is_squeezed() {
        let of = |x: u32, y: u32| {
            let far = 10 * ((x % 4 + 4 * y) as u8);
            [40 + far, 200 - far, 128, 255]
        };
        let (mut p, before) = (dots(of), dots(of));
        one_line(&mut p);
        for (a, b) in p.pixels().zip(before.pixels()) {
            assert!((0..3).all(|k| a[k].abs_diff(b[k]) <= 1), "{a:?} for {b:?}");
        }
    }
}
