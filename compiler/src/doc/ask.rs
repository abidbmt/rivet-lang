//! `rivet doc "throw a stone"`: which part of the framework does that. Each
//! thing the framework gives, and each section of a guide, is weighed by the
//! words it shares with the question, a rare word more than a common one
//! (BM25).

use std::collections::{BTreeMap, HashMap, HashSet};

use super::written::{self, File, Found, PAGES};
use crate::framework;
use crate::source::module_of;

/// Words that say nothing of what is meant.
const COMMON: &[&str] = &[
    "a",
    "an",
    "and",
    "any",
    "are",
    "as",
    "at",
    "be",
    "by",
    "can",
    "do",
    "does",
    "for",
    "from",
    "has",
    "have",
    "how",
    "i",
    "if",
    "in",
    "is",
    "it",
    "its",
    "make",
    "me",
    "my",
    "of",
    "on",
    "one",
    "or",
    "so",
    "some",
    "somebody",
    "someone",
    "something",
    "that",
    "the",
    "their",
    "them",
    "then",
    "they",
    "thing",
    "this",
    "to",
    "what",
    "when",
    "where",
    "which",
    "who",
    "with",
    "you",
    "your",
];

/// The words of a text, each by its stem: `turn_from` is `turn` and `from`,
/// `RifleHands` `rifl` and `hand`.
fn words(text: &str) -> Vec<String> {
    let mut out = Vec::new();
    let mut word = String::new();
    let mut small = false;
    for c in text.chars().chain([' ']) {
        if !c.is_ascii_alphanumeric() || (small && c.is_ascii_uppercase()) {
            let whole = std::mem::take(&mut word);
            if whole.len() > 1 && !COMMON.contains(&whole.as_str()) {
                out.push(stem(&whole));
            }
        }
        if c.is_ascii_alphanumeric() {
            word.push(c.to_ascii_lowercase());
        }
        small = c.is_ascii_lowercase();
    }
    out
}

/// `throws`, `thrown` and `thrower` are `throw`.
fn stem(word: &str) -> String {
    let mut w = word.to_string();
    for (end, with, least) in [
        ("ies", "y", 5),
        ("ing", "", 6),
        ("ers", "", 6),
        ("es", "e", 5),
        ("ed", "", 5),
        ("er", "", 5),
        ("s", "", 4),
        ("wn", "w", 5),
    ] {
        if w.len() >= least
            && !w.ends_with("ss")
            && let Some(s) = w.strip_suffix(end)
        {
            w = format!("{s}{with}");
            break;
        }
    }
    let b = w.as_bytes();
    if b.len() > 3 && b[b.len() - 1] == b[b.len() - 2] && !b"lsaeiou".contains(&b[b.len() - 1]) {
        w.pop();
    }
    if w.len() > 3 && w.ends_with('e') {
        w.pop();
    }
    w
}

/// The parts of the framework a text uses, each as `rivet.melee`.
fn uses(text: &str, files: &[File]) -> Vec<String> {
    files
        .iter()
        .filter(|f| !framework::inner(&f.text))
        .map(|f| module_of(&f.name))
        .filter(|m| {
            text.match_indices(m.as_str()).any(|(i, _)| {
                let after = text[i + m.len()..].chars().next();
                !after.is_some_and(|c| c.is_alphanumeric() || c == '_')
            })
        })
        .collect()
}

/// Something that may answer: whose it is, its words, and how it is shown.
struct Answer {
    part: String,
    /// The parts a section of a guide uses.
    uses: Vec<String>,
    said: String,
    count: HashMap<String, f64>,
    length: f64,
}

impl Answer {
    /// `text`s, each with how much a word of it weighs.
    fn new(part: &str, said: String, texts: &[(&str, f64)]) -> Answer {
        let mut count = HashMap::new();
        let mut length = 0.0;
        for (text, weight) in texts {
            for w in words(text) {
                *count.entry(w).or_insert(0.0) += weight;
                length += weight;
            }
        }
        Answer {
            part: part.to_string(),
            uses: Vec::new(),
            said,
            count,
            length,
        }
    }
}

/// How many parts, things of each and sections of guides are named.
const PARTS: usize = 3;
const THINGS: usize = 3;
const SECTIONS: usize = 3;

/// How much a guide's section that uses a part says for the part.
const GUIDE: f64 = 0.4;

/// What answers a question, or `None` when no word of it is known.
pub fn ask(files: &[File], question: &str) -> Option<String> {
    let mut things = Vec::new();
    let mut heads = Vec::new();
    for f in files {
        if !f.ours() || framework::inner(&f.text) {
            continue;
        }
        let module = module_of(&f.name);
        heads.push(Answer::new(
            &module,
            f.purpose(),
            &[(&f.opening(), 1.0), (&module, 3.0)],
        ));
        for i in f.top(false) {
            let doc = f.doc(i);
            let said = doc.clone().unwrap_or_default();
            let found = Found {
                file: f,
                way: vec![i],
            };
            let shown = |found: &Found, head: &str, doc| {
                format!("{}  {}", found.name(), written::line(head, doc))
            };
            if i.detail != "impl" {
                things.push(Answer::new(
                    &module,
                    shown(&found, &f.head(i), doc),
                    &[(&i.name, 3.0), (&said, 1.0)],
                ));
            }
            for c in i.children.iter().filter(|c| !f.own(i, c)) {
                let doc = f.doc(c);
                let said = doc.clone().unwrap_or_default();
                let found = Found {
                    file: f,
                    way: vec![i, c],
                };
                things.push(Answer::new(
                    &module,
                    shown(&found, &f.head(c), doc),
                    &[(&c.name, 3.0), (&said, 1.0), (&i.name, 0.5)],
                ));
            }
        }
    }
    let mut guides = Vec::new();
    let mut forms = Vec::new();
    for (path, text) in PAGES {
        for (n, (title, body)) in written::sections(text).into_iter().enumerate() {
            let place = if n == 0 {
                path.to_string()
            } else {
                format!("{path}#{}", written::slug(title))
            };
            let mut section = Answer::new(path, place, &[(title, 3.0), (body, 1.0)]);
            match *path {
                "language.md" => forms.push(section),
                "docs/style.md" => {}
                _ => {
                    section.uses = uses(body, files);
                    guides.push(section);
                }
            }
        }
    }
    let asked: HashSet<String> = words(question).into_iter().collect();
    let things = weighed(&things, &asked);
    let heads = weighed(&heads, &asked);
    let guides = weighed(&guides, &asked);
    let forms = weighed(&forms, &asked);
    if things.is_empty() && heads.is_empty() && guides.is_empty() {
        return None;
    }

    // A part is worth what its best things say, what it says of itself, and what
    // the guides that use it say.
    let mut worth: BTreeMap<&str, f64> = BTreeMap::new();
    for (weight, a) in &heads {
        *worth.entry(&a.part).or_default() += weight;
    }
    let mut seen: HashMap<&str, usize> = HashMap::new();
    for (weight, a) in &things {
        let n = seen.entry(&a.part).or_default();
        *worth.entry(&a.part).or_default() += weight / (1 << (*n).min(20)) as f64;
        *n += 1;
    }
    let mut seen: HashMap<&str, usize> = HashMap::new();
    for (weight, a) in &guides {
        for part in &a.uses {
            let n = seen.entry(part).or_default();
            let share = GUIDE * weight / a.uses.len() as f64;
            *worth.entry(part).or_default() += share / (1 << (*n).min(20)) as f64;
            *n += 1;
        }
    }
    let mut parts: Vec<(&str, f64)> = worth.into_iter().collect();
    parts.sort_by(|a, b| b.1.total_cmp(&a.1));
    let mut out = String::from(if parts.is_empty() {
        "Rivet's framework has nothing by these words.\n\n"
    } else {
        "Rivet's framework has, the nearest first:\n\n"
    });
    for (part, _) in parts.iter().take(PARTS) {
        let file = files.iter().find(|f| module_of(&f.name) == *part)?;
        out.push_str(&format!("{part}: {}\n", file.purpose()));
        for (_, a) in things.iter().filter(|(_, a)| a.part == *part).take(THINGS) {
            out.push_str(&format!("    {}\n", a.said));
        }
        out.push('\n');
    }
    if !guides.is_empty() {
        out.push_str("In the guides:\n");
        for (_, a) in guides.iter().take(SECTIONS) {
            out.push_str(&format!("    rivet doc {}\n", a.said));
        }
        out.push('\n');
    }
    if let Some((_, a)) = forms.first() {
        out.push_str(&format!(
            "How Rivet is written:\n    rivet doc {}\n\n",
            a.said
        ));
    }
    out.push_str(
        "`rivet doc <name>` shows each of these names, and `rivet doc rivet` lists every part.\n",
    );
    Some(out)
}

/// The answers that share a word with the question, the best first.
fn weighed<'a>(all: &'a [Answer], asked: &HashSet<String>) -> Vec<(f64, &'a Answer)> {
    let many = all.len() as f64;
    let mean = all.iter().map(|a| a.length).sum::<f64>() / many.max(1.0);
    let rare: HashMap<&String, f64> = asked
        .iter()
        .map(|w| {
            let with = all.iter().filter(|a| a.count.contains_key(w)).count() as f64;
            (w, (1.0 + (many - with + 0.5) / (with + 0.5)).ln())
        })
        .collect();
    let mut out: Vec<(f64, &Answer)> = all
        .iter()
        .map(|a| {
            let weight: f64 = rare
                .iter()
                .filter_map(|(w, rare)| {
                    let n = a.count.get(*w)?;
                    Some(rare * n * 2.2 / (n + 1.2 * (0.4 + 0.6 * a.length / mean)))
                })
                .sum();
            (weight, a)
        })
        .filter(|(weight, _)| *weight > 0.0)
        .collect();
    out.sort_by(|a, b| b.0.total_cmp(&a.0));
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_word_in_each_of_its_forms() {
        for w in ["throw", "throws", "thrown", "thrower", "throwing"] {
            assert_eq!(stem(w), "throw");
        }
        assert_eq!(stem("running"), stem("run"));
        assert_eq!(stem("bodies"), stem("body"));
        assert_eq!(stem("moved"), stem("move"));
        assert_eq!(words("RifleHands turn_from"), ["rifl", "hand", "turn"]);
    }
}
