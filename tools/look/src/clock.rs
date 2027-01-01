//! How long each step of a picture takes on the processor, for whoever asks with `LOOK_CLOCK=1`. With `LOOK_NOOP=1` beside it
//! nothing is drawn, so that only our own part is timed.

use std::sync::{Arc, Mutex};
use std::time::Instant;
use wgpu::BufferUsages as For;

pub struct Clock(Option<Instant>);

impl Clock {
    pub fn begin() -> Clock {
        Clock(std::env::var_os("LOOK_CLOCK").map(|_| Instant::now()))
    }

    /// What was done since the last time.
    pub fn at(&mut self, what: &str) {
        if let Some(since) = &mut self.0 {
            eprintln!("step\t{what}\t{:.3}", since.elapsed().as_secs_f64() * 1e3);
            *since = Instant::now();
        }
    }
}

/// How long the card itself works on each picture of a window, by two marks that it sets in its own list of orders. The time
/// until it says that it is done would say nothing: nobody asks for that before the next picture, so a card that needs 3
/// milliseconds looked like one that needs 16, and the window drew a quarter of the dots for it (1 January 2027).
pub struct Marks {
    set: wgpu::QuerySet,
    to: wgpu::Buffer,
    /// Those that nobody waits for. Each holds the two marks of a picture until we have read them.
    free: Arc<Mutex<Vec<wgpu::Buffer>>>,
    /// Milliseconds, in the order of the pictures.
    took: Arc<Mutex<Vec<f32>>>,
    /// So many milliseconds is one step of the card's clock.
    step: f32,
}

const TWO: u64 = 2 * wgpu::QUERY_SIZE as u64;

impl Marks {
    /// What a card has to be able to do for it.
    pub const NEED: wgpu::Features =
        wgpu::Features::TIMESTAMP_QUERY.union(wgpu::Features::TIMESTAMP_QUERY_INSIDE_ENCODERS);

    /// None, if the card sets no marks.
    pub fn new(device: &wgpu::Device, queue: &wgpu::Queue) -> Option<Marks> {
        if !device.features().contains(Marks::NEED) {
            return None;
        }
        Some(Marks {
            set: device.create_query_set(&wgpu::QuerySetDescriptor {
                label: None,
                ty: wgpu::QueryType::Timestamp,
                count: 2,
            }),
            to: buffer(device, For::QUERY_RESOLVE | For::COPY_SRC),
            free: Arc::default(),
            took: Arc::default(),
            step: queue.get_timestamp_period() / 1e6,
        })
    }

    /// The first mark.
    pub fn before(&self, device: &wgpu::Device) -> wgpu::CommandBuffer {
        let mut todo = device.create_command_encoder(&Default::default());
        todo.write_timestamp(&self.set, 0);
        todo.finish()
    }

    /// The second mark, and both to where we can read them.
    pub fn after(&self, device: &wgpu::Device) -> (wgpu::CommandBuffer, wgpu::Buffer) {
        let free = self.free.lock().unwrap().pop();
        let read = free.unwrap_or_else(|| buffer(device, For::MAP_READ | For::COPY_DST));
        let mut todo = device.create_command_encoder(&Default::default());
        todo.write_timestamp(&self.set, 1);
        todo.resolve_query_set(&self.set, 0..2, &self.to, 0);
        todo.copy_buffer_to_buffer(&self.to, 0, &read, 0, TWO);
        (todo.finish(), read)
    }

    /// Once the orders are on their way: whenever the card is done with them, the time is there.
    pub fn read(&self, from: wgpu::Buffer) {
        let (free, took, step, kept) = (
            self.free.clone(),
            self.took.clone(),
            self.step,
            from.clone(),
        );
        from.slice(..).map_async(wgpu::MapMode::Read, move |there| {
            if there.is_err() {
                return;
            }
            let bytes = kept.slice(..).get_mapped_range();
            let marks: [u64; 2] = *bytemuck::from_bytes(&bytes);
            drop(bytes);
            kept.unmap();
            let steps = marks[1].saturating_sub(marks[0]);
            took.lock().unwrap().push(steps as f32 * step);
            free.lock().unwrap().push(kept);
        });
    }

    /// What is there since somebody asked last.
    pub fn taken(&self) -> Vec<f32> {
        std::mem::take(&mut *self.took.lock().unwrap())
    }
}

fn buffer(device: &wgpu::Device, usage: For) -> wgpu::Buffer {
    device.create_buffer(&wgpu::BufferDescriptor {
        label: None,
        size: TWO,
        usage,
        mapped_at_creation: false,
    })
}
