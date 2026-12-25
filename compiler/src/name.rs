//! A name, kept once.
//!
//! A large game names its fields hundreds of thousands of times, and every
//! pass asks which one a line reads. So each different name is written down
//! once, for as long as the compiler runs, and a `Name` is where: it copies
//! as a number does, and two are the same when they are in the same place.

use std::collections::HashMap;
use std::sync::Mutex;

/// The name of a struct's field.
#[derive(Clone, Copy)]
pub struct Name(&'static Written);

struct Written {
    /// Its first eight bytes, which tell most names apart in the order of
    /// the alphabet: a zero stands after a shorter one.
    first: [u8; 8],
    text: Box<str>,
}

/// Each name met so far.
static MET: Mutex<Option<HashMap<&'static str, Name>>> = Mutex::new(None);

impl Name {
    pub fn of(text: &str) -> Name {
        let mut met = MET.lock().unwrap_or_else(|e| e.into_inner());
        let met = met.get_or_insert_default();
        if let Some(&name) = met.get(text) {
            return name;
        }
        let mut first = [0; 8];
        for (to, from) in first.iter_mut().zip(text.bytes()) {
            *to = from;
        }
        let name = Name(Box::leak(Box::new(Written {
            first,
            text: text.into(),
        })));
        met.insert(name.as_str(), name);
        name
    }

    pub fn as_str(self) -> &'static str {
        &self.0.text
    }
}

impl PartialEq for Name {
    fn eq(&self, other: &Name) -> bool {
        std::ptr::eq(self.0, other.0)
    }
}

impl Eq for Name {}

impl std::hash::Hash for Name {
    fn hash<H: std::hash::Hasher>(&self, state: &mut H) {
        state.write_usize(std::ptr::from_ref(self.0) as usize);
    }
}

/// In the order of the alphabet, as text is.
impl Ord for Name {
    fn cmp(&self, other: &Name) -> std::cmp::Ordering {
        if self == other {
            return std::cmp::Ordering::Equal;
        }
        let first = |n: &Name| u64::from_be_bytes(n.0.first);
        first(self)
            .cmp(&first(other))
            .then_with(|| self.0.text.cmp(&other.0.text))
    }
}

impl PartialOrd for Name {
    fn partial_cmp(&self, other: &Name) -> Option<std::cmp::Ordering> {
        Some(self.cmp(other))
    }
}

impl std::ops::Deref for Name {
    type Target = str;

    fn deref(&self) -> &str {
        &self.0.text
    }
}

impl AsRef<str> for Name {
    fn as_ref(&self) -> &str {
        &self.0.text
    }
}

impl PartialEq<str> for Name {
    fn eq(&self, other: &str) -> bool {
        self.as_str() == other
    }
}

impl PartialEq<&str> for Name {
    fn eq(&self, other: &&str) -> bool {
        self.as_str() == *other
    }
}

impl PartialEq<String> for Name {
    fn eq(&self, other: &String) -> bool {
        self.as_str() == other
    }
}

impl PartialEq<Name> for String {
    fn eq(&self, other: &Name) -> bool {
        self == other.as_str()
    }
}

impl PartialEq<Name> for str {
    fn eq(&self, other: &Name) -> bool {
        self == other.as_str()
    }
}

impl PartialEq<Name> for &str {
    fn eq(&self, other: &Name) -> bool {
        *self == other.as_str()
    }
}

impl From<&str> for Name {
    fn from(text: &str) -> Name {
        Name::of(text)
    }
}

impl From<&String> for Name {
    fn from(text: &String) -> Name {
        Name::of(text)
    }
}

impl From<String> for Name {
    fn from(text: String) -> Name {
        Name::of(&text)
    }
}

impl From<Name> for String {
    fn from(name: Name) -> String {
        name.as_str().to_string()
    }
}

impl std::fmt::Display for Name {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        std::fmt::Display::fmt(self.as_str(), f)
    }
}

impl std::fmt::Debug for Name {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        std::fmt::Debug::fmt(self.as_str(), f)
    }
}
