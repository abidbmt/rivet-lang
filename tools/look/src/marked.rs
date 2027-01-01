//! Lights up what a `Highlight` marks on the graphics card, for a window (`live.rs`). `light_up` in `draw.rs` does the same on
//! the processor, for a picture that goes into a file.

use crate::scene::Lit;
use std::collections::HashSet;
use wgpu::TextureFormat as Format;

pub struct Marked {
    pipe: wgpu::RenderPipeline,
}

impl Marked {
    pub fn new(device: &wgpu::Device) -> Marked {
        let shader = device.create_shader_module(wgpu::include_wgsl!("marked.wgsl"));
        let mixed = wgpu::BlendState {
            color: wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::SrcAlpha,
                dst_factor: wgpu::BlendFactor::OneMinusSrcAlpha,
                operation: wgpu::BlendOperation::Add,
            },
            alpha: wgpu::BlendComponent {
                src_factor: wgpu::BlendFactor::Zero,
                dst_factor: wgpu::BlendFactor::One,
                operation: wgpu::BlendOperation::Add,
            },
        };
        let pipe = device.create_render_pipeline(&wgpu::RenderPipelineDescriptor {
            label: None,
            layout: None,
            vertex: wgpu::VertexState {
                module: &shader,
                entry_point: None,
                compilation_options: Default::default(),
                buffers: &[],
            },
            primitive: Default::default(),
            depth_stencil: None,
            multisample: Default::default(),
            fragment: Some(wgpu::FragmentState {
                module: &shader,
                entry_point: None,
                compilation_options: Default::default(),
                targets: &[Some(wgpu::ColorTargetState {
                    format: Format::Rgba8Unorm,
                    blend: Some(mixed),
                    write_mask: wgpu::ColorWrites::ALL,
                })],
            }),
            multiview: None,
            cache: None,
        });
        Marked { pipe }
    }

    /// Lights up those of the numbers in `which` that are among the `ones`, with a line of so many dots around them.
    pub fn lay(
        &self,
        device: &wgpu::Device,
        todo: &mut wgpu::CommandEncoder,
        which: &wgpu::Texture,
        (lit, ones): &(&Lit, HashSet<u32>),
        reach: f32,
        to: &wgpu::TextureView,
    ) {
        use wgpu::util::DeviceExt;
        let mut bits = vec![0_u32; ones.iter().max().map_or(1, |n| *n as usize / 32 + 1)];
        for n in ones {
            bits[*n as usize / 32] |= 1 << (n % 32);
        }
        let made = |contents: &[u8], usage| {
            device.create_buffer_init(&wgpu::util::BufferInitDescriptor {
                label: None,
                contents,
                usage,
            })
        };
        let how = [lit.fill, lit.line, [reach, 0., 0., 0.]];
        let how = made(bytemuck::bytes_of(&how), wgpu::BufferUsages::UNIFORM);
        let bits = made(bytemuck::cast_slice(&bits), wgpu::BufferUsages::STORAGE);
        let which = which.create_view(&Default::default());
        let all = [
            how.as_entire_binding(),
            wgpu::BindingResource::TextureView(&which),
            bits.as_entire_binding(),
        ];
        let entries: Vec<_> = (0..)
            .zip(all)
            .map(|(binding, resource)| wgpu::BindGroupEntry { binding, resource })
            .collect();
        let bound = device.create_bind_group(&wgpu::BindGroupDescriptor {
            label: None,
            layout: &self.pipe.get_bind_group_layout(0),
            entries: &entries,
        });
        let mut pass = todo.begin_render_pass(&wgpu::RenderPassDescriptor {
            color_attachments: &[Some(wgpu::RenderPassColorAttachment {
                view: to,
                resolve_target: None,
                ops: wgpu::Operations {
                    load: wgpu::LoadOp::Load,
                    store: wgpu::StoreOp::Store,
                },
                depth_slice: None,
            })],
            ..Default::default()
        });
        pass.set_pipeline(&self.pipe);
        pass.set_bind_group(0, &bound, &[]);
        pass.draw(0..3, 0..1);
    }
}
