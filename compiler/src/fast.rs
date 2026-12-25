//! Maps and sets for the compiler's own keys.
//!
//! A large game's functions are gone through many times, and much of that is
//! putting ids in maps and sets. Rust's own hash is made for keys a stranger
//! picks, which could all be put in one place on purpose. These are numbers
//! the compiler gave out itself, and names in the game's own code, so they
//! are mixed with one multiplication instead.
//!
//! The order a map or set is gone through means nothing here either: what is
//! written or told in an order is sorted first.

use std::hash::{BuildHasherDefault, Hasher};

pub type HashMap<K, V> = std::collections::HashMap<K, V, BuildHasherDefault<Mix>>;
pub type HashSet<K> = std::collections::HashSet<K, BuildHasherDefault<Mix>>;

#[derive(Default)]
pub struct Mix(u64);

impl Mix {
    fn mix(&mut self, x: u64) {
        self.0 = (self.0.rotate_left(5) ^ x).wrapping_mul(0x517c_c1b7_2722_0a95);
    }
}

impl Hasher for Mix {
    fn write(&mut self, bytes: &[u8]) {
        let (parts, rest) = bytes.as_chunks();
        for part in parts {
            self.mix(u64::from_le_bytes(*part));
        }
        if !rest.is_empty() {
            let mut x = [0; 8];
            x[..rest.len()].copy_from_slice(rest);
            self.mix(u64::from_le_bytes(x));
        }
    }

    fn write_u8(&mut self, x: u8) {
        self.mix(u64::from(x));
    }

    fn write_u32(&mut self, x: u32) {
        self.mix(u64::from(x));
    }

    fn write_u64(&mut self, x: u64) {
        self.mix(x);
    }

    fn write_usize(&mut self, x: usize) {
        self.mix(x as u64);
    }

    /// The high bits are the well mixed ones, and a set looks at the low ones.
    fn finish(&self) -> u64 {
        self.0.rotate_left(26)
    }
}
