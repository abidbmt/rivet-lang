//! What a player hears in a window: each sound as loud, as fast and from the side as the game plays it, as `tools/watch/hear.py`
//! lays it under a film. Left out, as there: how a wall dulls, how a room rings and what a head does to two ears.

use glam::Vec3;
use std::collections::HashMap;
use std::sync::{Arc, Mutex};

/// In a second, in the files as `tools/window.py` writes them.
const RATE: f64 = 44100.;
/// The game's moments in a second.
const FRAMES: f64 = 60.;
/// A change of how loud something is, or from where it comes, is spread over so many seconds: it is told ten times a second.
const SLIDES: f32 = 0.05;
/// A cut end clicks, so it fades out.
const FADES: f32 = 0.009;
/// The loudest that comes out: Roblox's limiter lets no more through, more or less.
const MOST: f32 = 0.89;
/// So many sounds of one moment are mixed before the limiter looks at them.
const BLOCK: usize = 256;

/// What the left and the right ear get, as it stands in a file.
type Both = [i16; 2];

pub struct Sounds {
    files: HashMap<String, Arc<[Both]>>,
    mixer: Mutex<Mixer>,
}

struct Mixer {
    voices: Vec<Voice>,
    /// The second of the game.
    now: f64,
    ears: Option<[Vec3; 2]>,
    /// What the limiter leaves of all.
    held: f32,
}

struct Voice {
    id: String,
    file: Arc<[Both]>,
    /// Where its stretch of the file ends, where in it it is, and where it goes round to.
    until: f64,
    at: f64,
    back: Option<f64>,
    /// Seconds until it begins.
    waits: f64,
    speed: f64,
    loud: f32,
    place: Option<Vec3>,
    /// What the left ear gets now of the file's left and right, and then the right ear. Nothing yet before its first moment.
    sides: Option<[f32; 4]>,
    /// How much of it is left, once it was ended.
    ends: Option<f32>,
}

fn numbers(text: &str) -> Option<Vec3> {
    let mut n = text.split(' ').map_while(|n| n.parse().ok());
    Some(Vec3::new(n.next()?, n.next()?, n.next()?))
}

impl Sounds {
    /// A line of the list for each file: the sound's number on Roblox, and where it lies.
    pub fn read(list: &str) -> Sounds {
        let file = |line: &str| {
            let (id, path) = line.split_once('\t')?;
            let bytes = std::fs::read(path).ok()?;
            let all = bytes.as_chunks::<4>().0.iter();
            let all = all.map(|[a, b, c, d]| [[*a, *b], [*c, *d]].map(i16::from_le_bytes));
            Some((id.to_string(), all.collect()))
        };
        Sounds {
            files: list.lines().filter_map(file).collect(),
            mixer: Mutex::new(Mixer {
                voices: vec![],
                now: 0.,
                ears: None,
                held: 1.,
            }),
        }
    }

    /// Goes on by what the recorder wrote (`sounds` in `tools/watch/seen.luau`).
    pub fn hear(&self, look: &str) {
        let mut mixer = self.mixer.lock().unwrap();
        for line in look.lines() {
            let Some((kind @ ("T" | "S" | "V" | "X" | "E"), rest)) = line.split_once('\t') else {
                continue;
            };
            let words: Vec<&str> = rest.split('\t').collect();
            let number = |k: usize| words.get(k).and_then(|n| n.parse::<f64>().ok());
            match kind {
                // It is written to a hundredth, and a burst of shots has to come as evenly as it was fired.
                "T" => mixer.now = number(0).map_or(mixer.now, |t| (t * FRAMES).round() / FRAMES),
                "E" => {
                    let all: Vec<&str> = words[0].split(' ').collect();
                    let ears = (all.len() >= 6).then(|| {
                        Some([
                            numbers(&all[..3].join(" "))?,
                            numbers(&all[3..6].join(" "))?,
                        ])
                    });
                    mixer.ears = ears.flatten();
                }
                "X" => mixer.end(words[0]),
                "V" if words.len() >= 4 => {
                    if let Some(voice) = mixer.voice(words[0]) {
                        voice.loud = number(1).unwrap_or(0.) as f32;
                        voice.speed = number(2).unwrap_or(1.);
                        voice.place = numbers(words[3]);
                    }
                }
                "S" if words.len() >= 11 => {
                    mixer.end(words[0]);
                    let asset: String = words[1].chars().filter(char::is_ascii_digit).collect();
                    let (Some(file), Some(first), Some(last)) =
                        (self.files.get(&asset), number(2), number(3))
                    else {
                        continue;
                    };
                    let from = first * RATE;
                    let until = (last * RATE).min(file.len() as f64) - 1.;
                    if until - from < 1. {
                        continue;
                    }
                    let waits = number(7).map_or(0., |at| (at - mixer.now).clamp(0., 1.));
                    let voice = Voice {
                        id: words[0].into(),
                        file: file.clone(),
                        until,
                        at: from + number(9).unwrap_or(0.) * RATE,
                        back: (words[6] == "1").then(|| from + number(10).unwrap_or(0.) * RATE),
                        waits,
                        speed: number(4).unwrap_or(1.),
                        loud: number(5).unwrap_or(0.) as f32,
                        place: numbers(words[8]),
                        sides: None,
                        ends: None,
                    };
                    mixer.voices.push(voice);
                }
                _ => {}
            }
        }
    }

    /// The next moments: the left ear, the right one, and so on, `rate` of both in a second.
    pub fn fill(&self, out: &mut [f32], rate: f64) {
        let mut mixer = self.mixer.lock().unwrap();
        for block in out.chunks_mut(BLOCK * 2) {
            mixer.fill(block, rate);
        }
    }
}

impl Mixer {
    fn voice(&mut self, id: &str) -> Option<&mut Voice> {
        let mut all = self.voices.iter_mut().rev();
        all.find(|one| one.id == id && one.ends.is_none())
    }

    fn end(&mut self, id: &str) {
        if let Some(voice) = self.voice(id) {
            voice.ends = Some(1.);
        }
    }

    fn fill(&mut self, out: &mut [f32], rate: f64) {
        out.fill(0.);
        let ears = self.ears;
        self.voices.retain_mut(|one| one.add(out, rate, ears));
        let most = out.iter().fold(1e-9, |most: f32, one| most.max(one.abs()));
        let was = self.held;
        self.held = (MOST / most).min(was + (1. - was) * 0.06).min(1.);
        let count = out.len() as f32;
        for (k, one) in out.iter_mut().enumerate() {
            // Down at once, since it would be too loud already, and up along the block.
            let held = if self.held < was {
                self.held
            } else {
                was + (self.held - was) * k as f32 / count
            };
            *one *= held;
        }
    }
}

impl Voice {
    /// How much of it each ear gets. In one's own head each has its own. From a place comes one sound, which is taken to be
    /// the middle of both, and all to one side is never quite all.
    fn sides(&self, ears: Option<[Vec3; 2]>) -> [f32; 4] {
        let Some(place) = self.place else {
            return [self.loud, 0., 0., self.loud];
        };
        let side = ears.map_or(0., |[at, right]| {
            let way = place - at;
            let far = way.length();
            if far < 0.01 { 0. } else { way.dot(right) / far }
        });
        let turn = (side * 0.8 + 1.) * std::f32::consts::FRAC_PI_4;
        let [left, right] =
            [turn.cos(), turn.sin()].map(|n| n * self.loud / std::f32::consts::SQRT_2);
        [left, left, right, right]
    }

    /// Adds its next moments, and says whether it goes on.
    fn add(&mut self, out: &mut [f32], rate: f64, ears: Option<[Vec3; 2]>) -> bool {
        let to = self.sides(ears);
        let mut now = self.sides.unwrap_or(to);
        let slide = (1. / (SLIDES * rate as f32)).min(1.);
        let fade = 1. / (FADES * rate as f32);
        let step = self.speed.max(0.) * RATE / rate;
        for both in out.as_chunks_mut::<2>().0 {
            if self.waits > 0. {
                self.waits -= 1. / rate;
                continue;
            }
            if self.at >= self.until {
                let Some(back) = self.back.filter(|back| *back < self.until) else {
                    return false;
                };
                self.at = back + (self.at - back) % (self.until - back);
            }
            let (whole, part) = (self.at as usize, self.at.fract() as f32);
            let (one, two) = (self.file[whole], self.file[whole + 1]);
            let mut much = 1.;
            // The last of a stretch that ends there fades out as well.
            if self.back.is_none() {
                let left = (self.until - self.at) / step.max(1e-9) / rate;
                much *= (left as f32 / FADES).min(1.);
            }
            if let Some(ends) = &mut self.ends {
                *ends -= fade;
                if *ends <= 0. {
                    return false;
                }
                much *= *ends;
            }
            for (now, to) in now.iter_mut().zip(to) {
                *now += (to - *now) * slide;
            }
            let of = |k: usize| {
                let (one, two) = (f32::from(one[k]), f32::from(two[k]));
                (one + (two - one) * part) / 32768. * much
            };
            let (left, right) = (of(0), of(1));
            both[0] += left * now[0] + right * now[1];
            both[1] += left * now[2] + right * now[3];
            self.at += step;
        }
        self.sides = Some(now);
        true
    }
}

/// Plays them on what this machine plays everything on, for as long as what it gives back is kept. Nothing where there is none.
#[cfg(windows)]
pub fn play(sounds: Arc<Sounds>) -> Option<cpal::Stream> {
    use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};
    let device = cpal::default_host().default_output_device()?;
    let usual = device.default_output_config().ok()?;
    let (rate, ears) = (f64::from(usual.sample_rate()), usual.channels() as usize);
    let mut two = vec![];
    let stream = device
        .build_output_stream(
            usual.config(),
            move |out: &mut [f32], _| {
                two.resize(out.len() / ears * 2, 0.);
                sounds.fill(&mut two, rate);
                out.fill(0.);
                for (to, both) in out.chunks_mut(ears).zip(two.as_chunks::<2>().0) {
                    match to {
                        [one] => *one = (both[0] + both[1]) / 2.,
                        [left, right, ..] => [*left, *right] = *both,
                        [] => {}
                    }
                }
            },
            |_| {},
            None,
        )
        .ok()?;
    stream.play().ok()?;
    Some(stream)
}

/// Only Windows has somebody who listens so far. Elsewhere a player's sound goes into a file (`LOOK_HANDS` in `live.rs`).
#[cfg(not(windows))]
pub fn play(_: Arc<Sounds>) -> Option<()> {
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sounds() -> Sounds {
        let mut sounds = Sounds::read("");
        // One second of the same, so that what comes out is how loud it is.
        sounds
            .files
            .insert("7".into(), vec![[16384; 2]; 44100].into());
        sounds
    }

    fn next(sounds: &Sounds, seconds: f64) -> Vec<[f32; 2]> {
        let mut out = vec![0.; (seconds * RATE) as usize * 2];
        sounds.fill(&mut out, RATE);
        out.as_chunks::<2>().0.to_vec()
    }

    #[test]
    fn a_sound_comes_from_its_side_and_ends() {
        let all = sounds();
        let begins =
            "E\t0 5 0 1 0 0 0 1 0\nS\ta\trbxassetid://7\t0\t0.5\t1\t0.5\t0\t0\t9 5 0\t0\t0\n";
        all.hear(&format!("T\t0\n{begins}"));
        let out = next(&all, 0.6);
        let [left, right] = out[4410];
        assert!(right > 0.3 && left < 0.1, "{left} {right}");
        assert_eq!(out[24000], [0., 0.], "it lasts half a second");
        assert!(all.mixer.lock().unwrap().voices.is_empty());
    }

    #[test]
    fn one_goes_round_until_it_is_ended() {
        let all = sounds();
        all.hear("T\t3\nS\ta\t7\t0\t1\t2\t0.5\t1\t3.1\t-\t0\t0.2\n");
        let out = next(&all, 2.);
        assert_eq!(out[4000], [0., 0.], "it begins a tenth of a second later");
        assert!(out[80000][0] > 0.2, "it has gone round");
        all.hear("X\ta\t5\n");
        let out = next(&all, 0.1);
        assert!(out[0][0] > 0.2 && out[4000][0] == 0.);
        assert!(
            out.windows(2).all(|w| (w[0][0] - w[1][0]).abs() < 0.01),
            "no click"
        );
    }

    #[test]
    fn many_at_once_are_held_down() {
        let all = sounds();
        for k in 0..20 {
            all.hear(&format!("S\t{k}\t7\t0\t1\t1\t1\t0\t0\t-\t0\t0\n"));
        }
        let most = next(&all, 0.5)
            .iter()
            .map(|b| b[0].abs())
            .fold(0., f32::max);
        assert!(most <= 0.9 && most > 0.8, "{most}");
    }
}
