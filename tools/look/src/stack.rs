//! Pictures of one size, one behind the other, each with its smaller ones. More may come later.

use image::RgbaImage;
use wgpu::{TextureFormat as Format, TextureUsages as For};

/// How long and high each is.
pub const LONG: u32 = 1024;
/// What is worn and was longer than that is kept this long: the F-16's islands and the crypt's walls were a blur without.
pub const LARGE: u32 = 2048;
/// From this number on a worn picture lies among the large ones, in `scene.wgsl` too.
const LARGES: u32 = 10000;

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
}

impl Worn {
    pub fn new(device: &wgpu::Device, light: bool) -> Worn {
        let [small, large] = [(LONG, 32), (LARGE, 2)]
            .map(|(long, room)| Stack::new(device, light, false, room, long));
        Worn { small, large }
    }

    /// Takes more pictures in, and says the number of each.
    pub fn add(
        &mut self,
        device: &wgpu::Device,
        queue: &wgpu::Queue,
        list: Vec<RgbaImage>,
    ) -> Vec<u32> {
        let (mut small, mut large) = (vec![], vec![]);
        let numbers = list
            .into_iter()
            .map(|p| {
                let (list, first) = match long_of([Some(&p)]) {
                    LARGE => (&mut large, LARGES + self.large.count),
                    _ => (&mut small, self.small.count),
                };
                list.push(p);
                first + list.len() as u32 - 1
            })
            .collect();
        for (to, list) in [(&mut self.small, small), (&mut self.large, large)] {
            to.add(device, queue, steps(list, to.light, to.long));
        }
        numbers
    }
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

/// Half as long and high. In a picture that is seen it is light that is added up, and what shows weighs more than what is
/// clear, so that no leaf gets a rim.
fn halved(from: &RgbaImage, seen: bool, lights: &[u32; 256]) -> RgbaImage {
    let (w, h) = ((from.width() / 2).max(1), (from.height() / 2).max(1));
    let (long, high) = (from.width() as usize, from.height() as usize);
    let raw = from.as_raw();
    let mut out = Vec::with_capacity((w * h * 4) as usize);
    for y in 0..h as usize {
        for x in 0..w as usize {
            let (mut sum, mut shown, mut plain) = ([0u64; 3], 0u64, [0u64; 3]);
            for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                let i = ((y * 2 + dy).min(high - 1) * long + (x * 2 + dx).min(long - 1)) * 4;
                let a = raw[i + 3] as u64;
                shown += a;
                for k in 0..3 {
                    let v = raw[i + k];
                    let v = if seen {
                        lights[v as usize] as u64
                    } else {
                        v as u64
                    };
                    sum[k] += v * a;
                    plain[k] += v;
                }
            }
            for k in 0..3 {
                let by = sum[k].checked_div(shown).filter(|_| seen);
                let by = by.unwrap_or(plain[k] / 4);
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

/// Each picture and its smaller ones, all at the same time.
pub fn steps(list: Vec<RgbaImage>, seen: bool, long: u32) -> Vec<Vec<RgbaImage>> {
    let lights = &lights();
    std::thread::scope(|s| {
        let each: Vec<_> = list
            .into_iter()
            .map(|p| {
                s.spawn(move || {
                    let mut out = vec![sized(p, long)];
                    while out.len() <= long.ilog2() as usize {
                        out.push(halved(&out[out.len() - 1], seen, lights));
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

    /// Lays more pictures behind those that are there.
    pub fn add(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, list: Vec<Vec<RgbaImage>>) {
        let count = self.count + list.len() as u32;
        if count > self.texture.depth_or_array_layers() {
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
        for (k, steps) in list.iter().enumerate() {
            self.put(queue, self.count + k as u32, steps);
        }
        self.count = count;
    }

    /// Lays a picture where another one lay.
    pub fn put(&self, queue: &wgpu::Queue, layer: u32, steps: &[RgbaImage]) {
        for (m, picture) in steps.iter().enumerate() {
            queue.write_texture(
                wgpu::TexelCopyTextureInfo {
                    texture: &self.texture,
                    mip_level: m as u32,
                    origin: wgpu::Origin3d {
                        x: 0,
                        y: 0,
                        z: layer,
                    },
                    aspect: wgpu::TextureAspect::All,
                },
                picture,
                wgpu::TexelCopyBufferLayout {
                    offset: 0,
                    bytes_per_row: Some(picture.width() * 4),
                    rows_per_image: Some(picture.height()),
                },
                wgpu::Extent3d {
                    width: picture.width(),
                    height: picture.height(),
                    depth_or_array_layers: 1,
                },
            );
        }
    }
}
