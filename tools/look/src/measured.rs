//! What was read off Roblox's own pictures, since nobody knows its rule.
//!
//! The ground's corners are in `ground.txt`, the same for each game and each run, so every drawing has them and they count.
//! A corner that isn't there gets a number by dice of our own, right only by luck. `LOOK_GUESSED=1` gives it to all of them:
//! so near is the ground of a game that nobody measured.
//!
//! Where a block of concrete or slate begins Roblox throws anew at each start. `LOOK_MEASURED=<file>` puts that in, a row for
//! each block, `x y z<tab>across down`: its middle in studs, and where in the bands it begins. A picture drawn so has a count of
//! its own, never the one that says how near our drawing is (`tools/CLAUDE.md`): it shows what is off besides these.
//!
//! In the app the ground lies 1/64 stud higher than in Studio. `LOOK_APP=1` draws it so, for a picture beside one from there.

use glam::{Vec2, Vec3};
use std::collections::HashMap;

/// One step of the 256 in which Roblox keeps how full a block of 4 studs is: the app counts each block one step fuller than
/// Studio does. Read off the farm and the evening, flat and sloped ground, right to a twentieth of a dot.
const STEP: f32 = 4. / 256.;

pub struct Measured {
    /// How much higher the ground lies than in Studio.
    pub higher: f32,
    ground: HashMap<[i32; 3], u32>,
    begins: HashMap<[i32; 3], Vec2>,
}

impl Measured {
    pub fn read() -> Result<Measured, String> {
        let ground = if std::env::var("LOOK_GUESSED").is_ok() {
            HashMap::new()
        } else {
            corners(include_str!("../ground.txt"))
        };
        let higher = if std::env::var("LOOK_APP").is_ok() {
            STEP
        } else {
            0.
        };
        let Ok(path) = std::env::var("LOOK_MEASURED") else {
            let begins = HashMap::new();
            return Ok(Measured {
                higher,
                ground,
                begins,
            });
        };
        println!("measured\t{path}");
        let rows = std::fs::read_to_string(&path).map_err(|e| format!("{path}: {e}"))?;
        let mut begins = HashMap::new();
        for row in rows.lines().filter(|row| !row.starts_with('#')) {
            let n: Vec<f32> = row
                .split([' ', '\t'])
                .map_while(|n| n.parse().ok())
                .collect();
            let [x, y, z, across, down] = n[..] else {
                return Err(format!("{path}: not five numbers: {row}"));
            };
            begins.insert(middle(Vec3::new(x, y, z)), Vec2::new(across, down));
        }
        Ok(Measured {
            higher,
            ground,
            begins,
        })
    }

    /// The number of a corner of the ground, counted in cells of 4 studs.
    pub fn corner(&self, cell: [i32; 3]) -> Option<u32> {
        self.ground.get(&cell).copied()
    }

    /// Where in the bands a block begins.
    pub fn begins(&self, at: Vec3) -> Option<Vec2> {
        self.begins.get(&middle(at)).copied()
    }
}

/// A block's middle in twentieths of a stud, so that the last digit of a number doesn't matter.
fn middle(at: Vec3) -> [i32; 3] {
    at.to_array().map(|n| (n * 20.).round() as i32)
}

/// The rows of `ground.txt`: a first corner, and two digits for each one from there to the right.
fn corners(text: &str) -> HashMap<[i32; 3], u32> {
    let mut all = HashMap::new();
    for row in text.lines().filter(|row| !row.starts_with('#')) {
        let words: Vec<&str> = row.split(' ').collect();
        let [x, y, z] =
            [0, 1, 2].map(|i| words[i].parse::<i32>().expect("a whole number of cells"));
        for (i, two) in words[3].as_bytes().chunks(2).enumerate() {
            let digits = std::str::from_utf8(two).unwrap_or("");
            if let Ok(n) = u32::from_str_radix(digits, 16) {
                all.insert([x + i as i32, y, z], n);
            }
        }
    }
    all
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_row_of_the_ground_is_read_from_its_first_corner_on() {
        let all = corners("# a remark\n-3 0 5 1f--00\n");
        assert_eq!(all.get(&[-3, 0, 5]), Some(&31));
        assert_eq!(all.get(&[-2, 0, 5]), None);
        assert_eq!(all.get(&[-1, 0, 5]), Some(&0));
    }
}
