// Where a game makes a thing: `Paces(walk: 9, run: 15)`. build.rs reads this
// file too, for a line of our own games, so it stands alone.

/// The longest line, and the most lines of one that goes on over several.
const LONG: usize = 120;
const MOST: usize = 12;

/// Where `text` shows best how a `name` is made: the line's number, and what
/// it says, with the lines it goes on over.
pub fn making(text: &str, name: &str) -> Option<(usize, String)> {
    let mut best: Option<(usize, usize, String)> = None;
    let lines: Vec<&str> = text.lines().collect();
    for (i, line) in lines.iter().enumerate() {
        if line.len() > LONG || !line.contains(name) || line.trim().starts_with("--") {
            continue;
        }
        let mut said = line.trim().to_string();
        if said.ends_with(&format!("{name}(")) {
            let by = line.len() - line.trim_start().len();
            let mut more = lines[i + 1..].iter().take(MOST);
            for next in more.by_ref() {
                said.push('\n');
                said.push_str(next.get(by..).unwrap_or(next.trim_start()));
                if worth(&said, name).is_some() {
                    break;
                }
            }
        }
        let Some(worth) = worth(&said, name) else {
            continue;
        };
        if best.as_ref().is_none_or(|b| worth > b.0) {
            best = Some((worth, i + 1, said));
        }
    }
    best.map(|(_, line, said)| (line, said))
}

/// How much a line says of how a `name` is made: each field it gives by
/// name. None when it makes none, or doesn't end there.
pub fn worth(said: &str, name: &str) -> Option<usize> {
    let mut from = 0;
    while let Some(at) = said[from..].find(name).map(|i| i + from) {
        from = at + name.len();
        let before = said[..at].chars().next_back();
        if before.is_some_and(|c| c.is_alphanumeric() || c == '_' || c == '.')
            || said[..at].ends_with("fn ")
        {
            continue;
        }
        let Some(rest) = said[from..].strip_prefix('(') else {
            continue;
        };
        let (mut depth, mut named) = (1, 0);
        for (i, c) in rest.char_indices() {
            match c {
                '(' | '[' => depth += 1,
                ')' | ']' => depth -= 1,
                ':' if depth == 1 => named += 1,
                _ => {}
            }
            if depth == 0 {
                let given = &rest[..i];
                // `Move(place: int)` is a case of an enum, with its types.
                let case = at == 0 && given.split(", ").all(a_type);
                return (!given.is_empty() && !case).then_some(named + 1);
            }
        }
    }
    None
}

/// Whether a value is a type: `place: int`, `clash: Clash`.
fn a_type(value: &str) -> bool {
    let value = value.split(": ").last().unwrap_or(value);
    let plain = value.trim_end_matches('?');
    matches!(plain, "int" | "number" | "string" | "bool")
        || (plain.starts_with(|c: char| c.is_ascii_uppercase())
            && plain.chars().all(|c| c.is_alphanumeric()))
}
