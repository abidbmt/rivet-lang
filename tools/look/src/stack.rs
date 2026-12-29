//! Pictures of one size, one behind the other, each with its smaller ones. More may come later.

use image::RgbaImage;
use wgpu::{TextureFormat as Format, TextureUsages as For};

/// How long and high each is.
pub const LONG: u32 = 1024;

pub struct Stack {
    texture: wgpu::Texture,
    pub view: wgpu::TextureView,
    pub count: u32,
    light: bool,
}

pub fn sized(picture: RgbaImage) -> RgbaImage {
    if picture.dimensions() == (LONG, LONG) {
        return picture;
    }
    image::imageops::resize(&picture, LONG, LONG, image::imageops::FilterType::Triangle)
}

/// Half as long and high. In a picture that is seen, what shows weighs more than what is clear, so that no leaf gets a rim.
fn halved(from: &RgbaImage, seen: bool) -> RgbaImage {
    let (w, h) = ((from.width() / 2).max(1), (from.height() / 2).max(1));
    let (long, high) = (from.width() as usize, from.height() as usize);
    let raw = from.as_raw();
    let mut out = Vec::with_capacity((w * h * 4) as usize);
    for y in 0..h as usize {
        for x in 0..w as usize {
            let (mut sum, mut shown, mut plain) = ([0u32; 3], 0u32, [0u32; 3]);
            for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                let i = ((y * 2 + dy).min(high - 1) * long + (x * 2 + dx).min(long - 1)) * 4;
                let a = raw[i + 3] as u32;
                shown += a;
                for k in 0..3 {
                    sum[k] += raw[i + k] as u32 * a;
                    plain[k] += raw[i + k] as u32;
                }
            }
            for k in 0..3 {
                let by = sum[k].checked_div(shown).filter(|_| seen);
                out.push(by.unwrap_or(plain[k] / 4) as u8);
            }
            out.push((shown / 4) as u8);
        }
    }
    RgbaImage::from_raw(w, h, out).expect("as many as its size says")
}

/// Each picture and its smaller ones, all at the same time.
pub fn steps(list: Vec<RgbaImage>, seen: bool) -> Vec<Vec<RgbaImage>> {
    std::thread::scope(|s| {
        let each: Vec<_> = list
            .into_iter()
            .map(|p| {
                s.spawn(move || {
                    let mut out = vec![sized(p)];
                    while out.len() <= LONG.ilog2() as usize {
                        out.push(halved(&out[out.len() - 1], seen));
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

impl Stack {
    /// `light`: its numbers are how a color is written, and not how much of something there is.
    pub fn new(device: &wgpu::Device, light: bool, cube: bool, room: u32) -> Stack {
        let texture = device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size: wgpu::Extent3d {
                width: LONG,
                height: LONG,
                depth_or_array_layers: if cube { 6 } else { room.max(2) },
            },
            mip_level_count: LONG.ilog2() + 1,
            sample_count: 1,
            dimension: wgpu::TextureDimension::D2,
            format: if light {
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
        }
    }

    /// Lays more pictures behind those that are there.
    pub fn add(&mut self, device: &wgpu::Device, queue: &wgpu::Queue, list: Vec<Vec<RgbaImage>>) {
        let count = self.count + list.len() as u32;
        if count > self.texture.depth_or_array_layers() {
            let mut more = Stack::new(device, self.light, false, count + 8);
            let mut todo = device.create_command_encoder(&Default::default());
            for m in 0..self.texture.mip_level_count() {
                let whole = |texture| wgpu::TexelCopyTextureInfo {
                    texture,
                    mip_level: m,
                    origin: wgpu::Origin3d::ZERO,
                    aspect: wgpu::TextureAspect::All,
                };
                let size = wgpu::Extent3d {
                    width: LONG >> m,
                    height: LONG >> m,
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
            for (m, picture) in steps.iter().enumerate() {
                queue.write_texture(
                    wgpu::TexelCopyTextureInfo {
                        texture: &self.texture,
                        mip_level: m as u32,
                        origin: wgpu::Origin3d {
                            x: 0,
                            y: 0,
                            z: self.count + k as u32,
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
        self.count = count;
    }
}
