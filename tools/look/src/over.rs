//! Lays words and screens over a picture on the graphics card, for a window (`live.rs`). `words.rs` does the same on the
//! processor, for a picture that goes into a file.

use crate::draw::{FAR, NEAR};
use crate::marked::Marked;
use crate::scene::Sign;
use crate::words::Words;
use wgpu::{TextureFormat as Format, TextureUsages as For};

pub struct Over {
    /// What lights up things in the picture itself, before anything lies over it.
    pub marked: Marked,
    pipe: wgpu::RenderPipeline,
    smooth: wgpu::Sampler,
    /// Where nothing is asked about depth, the card still wants a picture of it.
    nowhere: wgpu::TextureView,
}

/// Something flat that lies over the picture.
pub struct Page {
    shown: wgpu::TextureView,
    /// Where its left upper corner lies and how large it is, in dots.
    at: [f32; 2],
    size: [f32; 2],
    /// How far off it is, in studs, where what is nearer hides it.
    behind: Option<f32>,
}

impl Page {
    /// How wide and high it is, and its dots, each color with its share of them.
    pub fn new(
        device: &wgpu::Device,
        queue: &wgpu::Queue,
        (wide, high, dots): &(u32, u32, Vec<u8>),
        at: [f32; 2],
        behind: Option<f32>,
    ) -> Page {
        use wgpu::util::DeviceExt;
        let made = device.create_texture_with_data(
            queue,
            &wgpu::TextureDescriptor {
                label: None,
                size: wgpu::Extent3d {
                    width: *wide,
                    height: *high,
                    depth_or_array_layers: 1,
                },
                mip_level_count: 1,
                sample_count: 1,
                dimension: wgpu::TextureDimension::D2,
                format: Format::Rgba8Unorm,
                usage: For::TEXTURE_BINDING | For::COPY_DST,
                view_formats: &[],
            },
            wgpu::util::TextureDataOrder::LayerMajor,
            dots,
        );
        Page {
            shown: made.create_view(&Default::default()),
            at,
            size: [*wide as f32, *high as f32],
            behind,
        }
    }

    /// A sign over something in the place, in a picture that is so many times as large as the player's screen.
    pub fn of_sign(
        device: &wgpu::Device,
        queue: &wgpu::Queue,
        words: &Words,
        sign: &Sign,
        larger: f32,
    ) -> Option<Page> {
        let at = sign.at.map(|v| v * larger);
        let whole = at.map(f32::floor);
        let page = words.page(&sign.svg, larger, [at[0] - whole[0], at[1] - whole[1]])?;
        let behind = (!sign.on_top).then_some(sign.far);
        Some(Page::new(device, queue, &page, whole, behind))
    }
}

impl Over {
    /// For pictures of this `format`.
    pub fn new(device: &wgpu::Device, format: Format) -> Over {
        let shader = device.create_shader_module(wgpu::include_wgsl!("over.wgsl"));
        let pipe = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: None,
            layout: None,
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: None,
                compilation_options: Default::default(),
                buffers: &[],
            },
            primitive: wgpu::PrimitiveState {
                topology: wgpu::PrimitiveTopology::TriangleStrip,
                ..Default::default()
            },
            depth_stencil: None,
            multisample: Default::default(),
            fragment: Some(wgpu::FragmentState {
                module: &shader,
                entry_point: None,
                compilation_options: Default::default(),
                targets: &[Some(wgpu::ColorTargetState {
                    format,
                    blend: Some(wgpu::BlendState::PREMULTIPLIED_ALPHA_BLENDING),
                    write_mask: wgpu::ColorWrites::ALL,
                })],
            }),
            multiview: None,
            cache: None,
        });
        let smooth = device.create_sampler(&wgpu::SamplerDescriptor {
            mag_filter: wgpu::FilterMode::Linear,
            min_filter: wgpu::FilterMode::Linear,
            ..Default::default()
        });
        let nowhere = device.create_texture(&wgpu::TextureDescriptor {
            label: None,
            size: wgpu::Extent3d {
                width: 1,
                height: 1,
                depth_or_array_layers: 1,
            },
            mip_level_count: 1,
            sample_count: 4,
            dimension: wgpu::TextureDimension::D2,
            format: Format::Depth32Float,
            usage: For::TEXTURE_BINDING | For::RENDER_ATTACHMENT,
            view_formats: &[],
        });
        Over {
            marked: Marked::new(device),
            pipe,
            smooth,
            nowhere: nowhere.create_view(&Default::default()),
        }
    }

    /// The picture and how near each of its dots is, and the `pages` over it, the last one on top. Without a picture they lie
    /// on black.
    pub fn lay(
        &self,
        device: &wgpu::Device,
        todo: &mut wgpu::CommandEncoder,
        picture: Option<(&wgpu::TextureView, &wgpu::TextureView)>,
        pages: &[&Page],
        to: &wgpu::Texture,
    ) {
        use wgpu::util::DeviceExt;
        let (wide, high) = (to.width() as f32, to.height() as f32);
        let near = picture.map_or(&self.nowhere, |p| p.1);
        let bound = |shown: &wgpu::TextureView, rect: [f32; 4], more: [f32; 4]| {
            let over = device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents: bytemuck::bytes_of(&[rect, more]),
                usage: wgpu::BufferUsages::UNIFORM,
            });
            use wgpu::BindingResource::{Sampler, TextureView};
            let all = [
                over.as_entire_binding(),
                TextureView(shown),
                Sampler(&self.smooth),
                TextureView(near),
            ];
            let entries: Vec<_> = (0..)
                .zip(all)
                .map(|(binding, resource)| wgpu::BindGroupEntry { binding, resource })
                .collect();
            device.create_bind_group(&wgpu::BindGroupDescriptor {
                label: None,
                layout: &self.pipe.get_bind_group_layout(0),
                entries: &entries,
            })
        };
        let whole = picture.map(|(shown, _)| bound(shown, [0., 0., 1., 1.], [-1., 1., wide, high]));
        let over = pages.iter().map(|page| {
            let [x, y] = page.at;
            let rect = [
                x / wide,
                y / high,
                (x + page.size[0]) / wide,
                (y + page.size[1]) / high,
            ];
            // As deep as it would lie in the picture, where 1 is at the eye (`ready` in `draw.rs`).
            let deep = page
                .behind
                .map_or(-1., |far| NEAR / (far - 0.05).max(NEAR) - NEAR / FAR);
            bound(&page.shown, rect, [deep, 0., wide, high])
        });
        let all: Vec<_> = whole.into_iter().chain(over).collect();
        let to = to.create_view(&Default::default());
        let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
            color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                view: &to,
                resolve_target: None,
                ops: wgpu::Operations {
                    load: wgpu::LoadOp::Clear(wgpu::Color::BLACK),
                    store: wgpu::StoreOp::Store,
                },
                depth_slice: None,
            })],
            ..Default::default()
        });
        pass.set_pipeline(&self.pipe);
        for one in &all {
            pass.set_bind_group(0, one, &[]);
            pass.draw(0..4, 0..1);
        }
    }
}
