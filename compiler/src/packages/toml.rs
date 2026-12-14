//! TOML, as much as `rivet.toml` and `rivet.lock` use: tables, arrays of
//! tables, and keys holding a string, a true or false, a number, or a list
//! of strings. Anything else is an error that names its line.

#[derive(Debug, Clone, PartialEq)]
pub enum Val {
    Str(String),
    Bool(bool),
    /// A number, as written.
    Num(String),
    List(Vec<String>),
}

/// One `[name]` or `[[name]]` and the keys under it. The keys before any
/// header are in a table with an empty name.
#[derive(Debug, Clone, PartialEq)]
pub struct Table {
    pub name: String,
    pub array: bool,
    /// Its line in the file, from 1.
    pub line: usize,
    pub entries: Vec<(String, Val, usize)>,
}

impl Table {
    pub fn get(&self, key: &str) -> Option<&Val> {
        self.entries
            .iter()
            .find(|(k, _, _)| k == key)
            .map(|(_, v, _)| v)
    }

    pub fn str(&self, key: &str) -> Option<&str> {
        match self.get(key) {
            Some(Val::Str(s)) => Some(s),
            _ => None,
        }
    }
}

pub fn parse(text: &str) -> Result<Vec<Table>, String> {
    let mut tables = vec![Table {
        name: String::new(),
        array: false,
        line: 0,
        entries: Vec::new(),
    }];
    let lines: Vec<&str> = text.lines().collect();
    let mut i = 0;
    while i < lines.len() {
        let n = i + 1;
        let at = |e: String| format!("line {n}: {e}");
        let line = strip_comment(lines[i]).trim().to_string();
        i += 1;
        if line.is_empty() {
            continue;
        }
        if let Some(name) = line.strip_prefix("[[").and_then(|l| l.strip_suffix("]]")) {
            tables.push(Table {
                name: name.trim().to_string(),
                array: true,
                line: n,
                entries: Vec::new(),
            });
            continue;
        }
        if let Some(name) = line.strip_prefix('[').and_then(|l| l.strip_suffix(']')) {
            let name = name.trim().to_string();
            if tables.iter().any(|t| !t.array && t.name == name) {
                return Err(at(format!("`[{name}]` is there twice")));
            }
            tables.push(Table {
                name,
                array: false,
                line: n,
                entries: Vec::new(),
            });
            continue;
        }
        let Some((key, value)) = split_key(&line) else {
            return Err(at(format!("`{line}` is not `name = value`")));
        };
        let mut value = value.trim().to_string();
        // A list may go on over several lines.
        if value.starts_with('[') {
            while !closed(&value) && i < lines.len() {
                value.push(' ');
                value.push_str(strip_comment(lines[i]).trim());
                i += 1;
            }
        }
        let v = value_of(&value).map_err(at)?;
        let table = tables.last_mut().unwrap();
        if table.get(&key).is_some() {
            return Err(at(format!("`{key}` is there twice")));
        }
        table.entries.push((key, v, n));
    }
    Ok(tables)
}

/// The line without a `#` comment, minding `#` inside strings.
fn strip_comment(line: &str) -> &str {
    let mut quote = None;
    let mut escaped = false;
    for (i, c) in line.char_indices() {
        match quote {
            Some(q) => {
                if escaped {
                    escaped = false;
                } else if c == '\\' && q == '"' {
                    escaped = true;
                } else if c == q {
                    quote = None;
                }
            }
            None if c == '"' || c == '\'' => quote = Some(c),
            None if c == '#' => return &line[..i],
            None => {}
        }
    }
    line
}

fn closed(list: &str) -> bool {
    let mut depth = 0i32;
    let mut quote = None;
    let mut escaped = false;
    for c in list.chars() {
        match quote {
            Some(q) => {
                if escaped {
                    escaped = false;
                } else if c == '\\' && q == '"' {
                    escaped = true;
                } else if c == q {
                    quote = None;
                }
            }
            None if c == '"' || c == '\'' => quote = Some(c),
            None if c == '[' => depth += 1,
            None if c == ']' => depth -= 1,
            None => {}
        }
    }
    depth <= 0
}

fn split_key(line: &str) -> Option<(String, &str)> {
    if let Some(rest) = line.strip_prefix('"') {
        let (key, rest) = read_string(rest, '"').ok()?;
        let rest = rest.trim_start().strip_prefix('=')?;
        return Some((key, rest));
    }
    let (key, value) = line.split_once('=')?;
    let key = key.trim();
    if key.is_empty()
        || !key
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-')
    {
        return None;
    }
    Some((key.to_string(), value))
}

/// A string's text after its opening quote, and what follows its closing one.
fn read_string(text: &str, quote: char) -> Result<(String, &str), String> {
    let mut out = String::new();
    let mut chars = text.char_indices();
    while let Some((i, c)) = chars.next() {
        if c == quote {
            return Ok((out, &text[i + 1..]));
        }
        if c == '\\' && quote == '"' {
            match chars.next().map(|(_, c)| c) {
                Some('"') => out.push('"'),
                Some('\\') => out.push('\\'),
                Some('n') => out.push('\n'),
                Some('t') => out.push('\t'),
                Some('r') => out.push('\r'),
                Some('u') => {
                    let hex: String = (0..4)
                        .filter_map(|_| chars.next().map(|(_, c)| c))
                        .collect();
                    let c = u32::from_str_radix(&hex, 16)
                        .ok()
                        .and_then(char::from_u32)
                        .ok_or("a `\\u` escape that is not a character")?;
                    out.push(c);
                }
                _ => return Err("an escape TOML doesn't have".into()),
            }
        } else {
            out.push(c);
        }
    }
    Err("a string with no end".into())
}

fn value_of(text: &str) -> Result<Val, String> {
    let text = text.trim();
    let one = |text: &str| -> Result<(String, String), String> {
        let text = text.trim_start();
        let q = text.chars().next().ok_or("a value is missing")?;
        if q != '"' && q != '\'' {
            return Err(format!("`{text}` is not a string in quotes"));
        }
        let (s, rest) = read_string(&text[1..], q)?;
        Ok((s, rest.to_string()))
    };
    match text {
        "true" => return Ok(Val::Bool(true)),
        "false" => return Ok(Val::Bool(false)),
        _ => {}
    }
    if text.starts_with('"') || text.starts_with('\'') {
        let (s, rest) = one(text)?;
        if !rest.trim().is_empty() {
            return Err(format!("`{}` after a string", rest.trim()));
        }
        return Ok(Val::Str(s));
    }
    if let Some(inner) = text.strip_prefix('[').and_then(|t| t.strip_suffix(']')) {
        let mut items = Vec::new();
        let mut rest = inner.trim().to_string();
        while !rest.is_empty() {
            let (s, after) = one(&rest)?;
            items.push(s);
            let after = after.trim_start();
            rest = match after.strip_prefix(',') {
                Some(r) => r.trim().to_string(),
                None if after.is_empty() => String::new(),
                None => return Err(format!("`{after}` in a list")),
            };
        }
        return Ok(Val::List(items));
    }
    if !text.is_empty()
        && text
            .chars()
            .all(|c| c.is_ascii_digit() || matches!(c, '.' | '-' | '+' | '_' | 'e' | 'E'))
    {
        return Ok(Val::Num(text.to_string()));
    }
    Err(format!("`{text}` is a value Rivet's TOML doesn't read"))
}

/// A string as TOML writes it.
pub fn quote(s: &str) -> String {
    let mut out = String::from('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

/// A key as TOML writes it: bare when it can be.
pub fn key(s: &str) -> String {
    if !s.is_empty()
        && s.chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '-')
    {
        s.to_string()
    } else {
        quote(s)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads() {
        let t = parse(
            "# top\nname = \"a#b\" # end\n[packages]\nastar = 'x/y@1'\n\"odd key\" = \"v\"\n[[package]]\nlist = [\n  \"a\", # one\n  \"b\",\n]\nok = true\n",
        )
        .unwrap();
        assert_eq!(t[0].str("name"), Some("a#b"));
        assert_eq!(t[1].name, "packages");
        assert_eq!(t[1].str("astar"), Some("x/y@1"));
        assert_eq!(t[1].str("odd key"), Some("v"));
        assert!(t[2].array);
        assert_eq!(
            t[2].get("list"),
            Some(&Val::List(vec!["a".into(), "b".into()]))
        );
        assert_eq!(t[2].get("ok"), Some(&Val::Bool(true)));
        assert!(parse("[a]\n[a]\n").is_err());
        assert!(parse("x = {a = 1}\n").is_err());
    }
}
