//! How long each step of a picture takes on the processor, for whoever asks with `LOOK_CLOCK=1`. With `LOOK_NOOP=1` beside it
//! nothing is drawn, so that only our own part is timed.

use std::time::Instant;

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
