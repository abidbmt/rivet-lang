//! Pictures that a window reads beside its drawing. What a game shows for the first time has to be read from its file, made
//! smaller step by step and brought to the card. That takes up to half a second for one picture, and the window stood still for
//! as long, six times in four minutes of the farm (1 January 2027).
//!
//! So all of a game's pictures are read while it is being set up, as colors, for most of them are. What turns out to be needed
//! and isn't there yet goes before the others, and until it comes its thing is drawn without it. Whoever wants the same picture
//! as the picture tool's waits for it (`Drawer::waits`).

use crate::stack::{Bumped, Folded, Laying, Worn};
use image::RgbaImage;
use std::collections::{HashMap, VecDeque};
use std::sync::mpsc::{Receiver, Sender, channel};
use std::sync::{Arc, Condvar, Mutex};
use std::time::Duration;

/// What a picture is for, and how the drawer knows it: the color of something by its id, or its bumps, how rough and how much of
/// a metal it is by the three ids of these.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub enum Key {
    Color(String),
    Rest(String),
}

/// Reads what somebody wants. A guess may turn out to be nothing that one sees.
pub type Reads = Box<dyn FnOnce() -> Option<Bumped> + Send>;

struct Want {
    key: Key,
    guess: bool,
    reads: Reads,
}

#[derive(Default)]
struct Line {
    wants: Mutex<(VecDeque<Want>, State)>,
    changed: Condvar,
}

/// While the game is being set up, all threads read. Then the game needs them more than we do.
#[derive(Default, PartialEq)]
enum State {
    #[default]
    SetUp,
    Plays,
    Over,
}

/// So many threads go on reading while somebody plays.
const BESIDE: usize = 2;
/// So many bytes come to the card with one picture of the window: a picture of 2,048 dots in six of them.
const WITH_ONE: usize = 4 << 20;

pub struct Early {
    line: Arc<Line>,
    made: Receiver<(Key, bool, Option<Folded>)>,
    /// What was asked for and hasn't come, and whether that was only a guess.
    asked: HashMap<Key, bool>,
    laying: Option<(Key, Laying)>,
}

impl Early {
    pub fn new() -> Early {
        let line = Arc::new(Line::default());
        let (gives, made) = channel();
        let many = std::thread::available_parallelism().map_or(2, |n| n.get());
        for k in 0..many.clamp(BESIDE, 8) {
            let (line, gives) = (line.clone(), gives.clone());
            std::thread::spawn(move || reads(k, &line, &gives));
        }
        Early {
            line,
            made,
            asked: HashMap::new(),
            laying: None,
        }
    }

    /// Asks for a picture, unless somebody has. What is needed now comes before what was only guessed.
    pub fn ask(&mut self, key: Key, guess: bool, reads: Reads) {
        match self.asked.get(&key) {
            Some(false) => return,
            Some(true) if guess => return,
            _ => {}
        }
        let mut wants = self.line.wants.lock().unwrap();
        let waits = wants.0.iter().position(|want| want.key == key);
        let known = self.asked.insert(key.clone(), guess).is_some();
        if let Some(k) = waits {
            wants.0.remove(k);
        } else if known {
            // Somebody is reading it. If that ends with nothing, `come` says so, and it is asked for again.
            return;
        }
        let want = Want { key, guess, reads };
        if guess {
            wants.0.push_back(want);
        } else {
            wants.0.push_front(want);
        }
        self.line.changed.notify_one();
    }

    pub fn plays(&self) {
        let mut wants = self.line.wants.lock().unwrap();
        if wants.1 == State::SetUp {
            wants.1 = State::Plays;
        }
    }

    /// Whether anything is still to come.
    pub fn more(&self) -> bool {
        !self.asked.is_empty()
    }

    /// Brings what was read to the card: only as much as one picture of the window has time for, or the whole of one that it
    /// waits for. Says what has come, by its number, or that there is no such picture.
    pub fn come(
        &mut self,
        waits: Option<Duration>,
        device: &wgpu::Device,
        queue: &wgpu::Queue,
        colors: &mut Worn,
        rest: &mut Worn,
    ) -> Vec<(Key, Option<u32>)> {
        let mut out = vec![];
        let mut left = if waits.is_some() {
            usize::MAX
        } else {
            WITH_ONE
        };
        let mut waits = waits;
        loop {
            if self.laying.is_none() {
                let next = match waits.take() {
                    Some(long) => self.made.recv_timeout(long).ok(),
                    None => self.made.try_recv().ok(),
                };
                let Some((key, guess, made)) = next else {
                    return out;
                };
                let Some(made) = made else {
                    // A wrong guess. Whoever needs it meanwhile asks again.
                    self.asked.remove(&key);
                    if !guess {
                        out.push((key, None));
                    }
                    continue;
                };
                let to = if matches!(key, Key::Color(_)) {
                    &mut *colors
                } else {
                    &mut *rest
                };
                self.laying = Some((key, to.begin(device, queue, made)));
            }
            if let Some((key, laying)) = &mut self.laying {
                let to = if matches!(key, Key::Color(_)) {
                    &*colors
                } else {
                    &*rest
                };
                if !to.goes_on(queue, laying, &mut left) {
                    return out;
                }
                out.push((key.clone(), Some(laying.number)));
                self.asked.remove(key);
                self.laying = None;
            }
        }
    }
}

impl Drop for Early {
    fn drop(&mut self) {
        let mut wants = self.line.wants.lock().unwrap();
        *wants = (VecDeque::new(), State::Over);
        self.line.changed.notify_all();
    }
}

fn reads(k: usize, line: &Line, gives: &Sender<(Key, bool, Option<Folded>)>) {
    loop {
        let mut wants = line.wants.lock().unwrap();
        let want = loop {
            if wants.1 == State::Over || wants.1 == State::Plays && k >= BESIDE {
                return;
            }
            if let Some(want) = wants.0.pop_front() {
                break want;
            }
            wants = line.changed.wait(wants).unwrap();
        };
        drop(wants);
        let light = matches!(want.key, Key::Color(_));
        let made = (want.reads)().map(|one| Folded::of(one, light));
        // Nobody hears it once the window is closed.
        if gives.send((want.key, want.guess, made)).is_err() {
            return;
        }
    }
}

/// Whether a picture of a game is one of colors, for whoever has only its file to go by. Bumps are blue nearly everywhere, and
/// what says how rough something is is gray everywhere and nowhere clear. A wrong answer costs a little time and nothing else.
pub fn of_colors(picture: &RgbaImage) -> bool {
    let all = picture.pixels().step_by(97);
    let (mut count, mut blue, mut gray) = (0, 0, 0);
    for [r, g, b, a] in all.map(|dot| dot.0) {
        count += 1;
        blue += u32::from(b > 180 && r.abs_diff(128) < 60 && g.abs_diff(128) < 60);
        gray += u32::from(a == 255 && r.abs_diff(g) < 4 && g.abs_diff(b) < 4);
    }
    blue * 10 < count * 9 && gray < count
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::draw::no_card;

    /// A guess that was wrong is told to nobody, and whoever needs the same picture afterwards gets it. A large one comes in
    /// several pieces, unless somebody waits for it.
    #[test]
    fn what_is_read_beside_the_drawing_comes_bit_by_bit() {
        let card = no_card();
        let [mut colors, mut rest] = [true, false].map(|light| Worn::new(&card.device, light));
        let mut early = Early::new();
        let mut come = |early: &mut Early, long: Option<u64>| {
            let long = long.map(Duration::from_millis);
            early.come(long, &card.device, &card.queue, &mut colors, &mut rest)
        };
        let key = |name: &str| Key::Color(name.into());
        let large = || Some((RgbaImage::from_pixel(2048, 2048, image::Rgba([9; 4])), None));

        early.ask(key("bumps"), true, Box::new(|| None));
        while early.more() {
            assert_eq!(come(&mut early, Some(50)), []);
        }
        early.ask(key("bumps"), false, Box::new(large));
        let mut pieces = 0;
        let came = loop {
            let came = come(&mut early, None);
            if !came.is_empty() {
                break came;
            }
            pieces += u32::from(early.laying.is_some());
            std::thread::sleep(Duration::from_millis(1));
        };
        // 2,048 by 2,048 dots of four bytes and a third more for the smaller ones, 4 MB at once.
        assert_eq!((came, pieces), (vec![(key("bumps"), Some(10_000))], 5));

        early.ask(key("waited for"), false, Box::new(large));
        let came = loop {
            let came = come(&mut early, Some(50));
            assert!(early.laying.is_none());
            if !came.is_empty() {
                break came;
            }
        };
        assert_eq!(came, [(key("waited for"), Some(10_001))]);

        // One that isn't there is said, so that nobody waits for it.
        early.ask(Key::Rest("gone".into()), false, Box::new(|| None));
        let came = loop {
            let came = come(&mut early, Some(50));
            if !came.is_empty() {
                break came;
            }
        };
        assert_eq!(came, [(Key::Rest("gone".into()), None)]);
    }

    #[test]
    fn bumps_and_what_says_how_rough_something_is_are_no_colors() {
        let all = |dot: [u8; 4]| RgbaImage::from_pixel(64, 64, image::Rgba(dot));
        assert!(!of_colors(&all([120, 140, 250, 255])));
        assert!(!of_colors(&all([90, 90, 90, 255])));
        // Smoke is gray, too, and somewhere clear. Grass is green.
        assert!(of_colors(&all([200, 200, 200, 90])));
        assert!(of_colors(&all([70, 110, 40, 255])));
    }
}
