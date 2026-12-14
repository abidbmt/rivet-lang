//! TOML, as much as `rivet.toml` and `rivet.lock` use (`parse`), and whole
//! documents (`document`). `parse` takes: tables, arrays of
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

// ---- Whole TOML documents ---------------------------------------------------

/// A value of a whole TOML document, as `document` reads it: what pesde's
/// index holds, and a package's `.toml` files.
#[derive(Debug, Clone, PartialEq)]
pub enum Doc {
    Str(String),
    Int(i64),
    Float(f64),
    Bool(bool),
    /// A date or time, as written.
    Date(String),
    Arr(Vec<Doc>),
    /// Keys in the order they are written.
    Table(Vec<(String, Doc)>),
}

impl Doc {
    pub fn get(&self, key: &str) -> Option<&Doc> {
        match self {
            Doc::Table(t) => t.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }

    pub fn str(&self, key: &str) -> Option<&str> {
        match self.get(key) {
            Some(Doc::Str(s)) => Some(s),
            _ => None,
        }
    }
}

/// Reads a whole TOML 1.0 document: tables and arrays of tables with dotted
/// and quoted names, inline tables, arrays over several lines, the four
/// kinds of string, numbers with `_`, `0x`, `0o` and `0b`, `inf` and `nan`,
/// and dates kept as their text.
pub fn document(text: &str) -> Result<Doc, String> {
    let mut r = Reader {
        s: text.as_bytes(),
        text,
        i: 0,
    };
    let mut root = Doc::Table(Vec::new());
    // The path of the table keys go into now.
    let mut current: Vec<String> = Vec::new();
    // Tables made by a header, which can't be made twice.
    let mut made: Vec<Vec<String>> = Vec::new();
    loop {
        r.blank_lines();
        if r.i >= r.s.len() {
            return Ok(root);
        }
        let line = r.line();
        let at = |e: String| format!("line {line}: {e}");
        if r.peek() == Some(b'[') {
            r.i += 1;
            let array = r.peek() == Some(b'[');
            if array {
                r.i += 1;
            }
            let path = r.key().map_err(at)?;
            r.spaces();
            let close: &[u8] = if array { b"]]" } else { b"]" };
            if !r.s[r.i..].starts_with(close) {
                return Err(at("a table's name with no `]`".into()));
            }
            r.i += close.len();
            r.end_of_line().map_err(at)?;
            if array {
                let (last, parents) = path.split_last().unwrap();
                let parent = table_at(&mut root, parents).map_err(at)?;
                match entry(parent, last) {
                    Some(Doc::Arr(items)) => items.push(Doc::Table(Vec::new())),
                    Some(_) => {
                        return Err(at(format!(
                            "`{}` is not an array of tables",
                            path.join(".")
                        )));
                    }
                    None => push(parent, last, Doc::Arr(vec![Doc::Table(Vec::new())])),
                }
            } else {
                if made.contains(&path) {
                    return Err(at(format!("`[{}]` is there twice", path.join("."))));
                }
                made.push(path.clone());
                table_at(&mut root, &path).map_err(at)?;
            }
            current = path;
            continue;
        }
        let key = r.key().map_err(at)?;
        r.spaces();
        if r.peek() != Some(b'=') {
            return Err(at("a key with no `=`".into()));
        }
        r.i += 1;
        let value = r.value().map_err(at)?;
        r.end_of_line().map_err(at)?;
        let table = table_at(&mut root, &current).map_err(at)?;
        let (last, parents) = key.split_last().unwrap();
        let table = table_at_in(table, parents).map_err(at)?;
        if entry(table, last).is_some() {
            return Err(at(format!("`{}` is there twice", key.join("."))));
        }
        push(table, last, value);
    }
}

fn entry<'a>(table: &'a mut Doc, key: &str) -> Option<&'a mut Doc> {
    match table {
        Doc::Table(t) => t.iter_mut().find(|(k, _)| k == key).map(|(_, v)| v),
        _ => None,
    }
}

fn push(table: &mut Doc, key: &str, value: Doc) {
    if let Doc::Table(t) = table {
        t.push((key.to_string(), value));
    }
}

/// The table at `path` from the document's top, made as needed; through an
/// array of tables, its last table.
fn table_at<'a>(root: &'a mut Doc, path: &[String]) -> Result<&'a mut Doc, String> {
    let mut at = root;
    for k in path {
        if entry(at, k).is_none() {
            push(at, k, Doc::Table(Vec::new()));
        }
        at = match entry(at, k).unwrap() {
            Doc::Arr(items) => match items.last_mut() {
                Some(t @ Doc::Table(_)) => t,
                _ => return Err(format!("`{k}` is not a table")),
            },
            t @ Doc::Table(_) => t,
            _ => return Err(format!("`{k}` is not a table")),
        };
    }
    Ok(at)
}

/// The table a dotted key names inside `table`, made as needed.
fn table_at_in<'a>(table: &'a mut Doc, path: &[String]) -> Result<&'a mut Doc, String> {
    let mut at = table;
    for k in path {
        if entry(at, k).is_none() {
            push(at, k, Doc::Table(Vec::new()));
        }
        at = match entry(at, k).unwrap() {
            t @ Doc::Table(_) => t,
            _ => return Err(format!("`{k}` is not a table")),
        };
    }
    Ok(at)
}

struct Reader<'a> {
    s: &'a [u8],
    text: &'a str,
    i: usize,
}

impl Reader<'_> {
    fn peek(&self) -> Option<u8> {
        self.s.get(self.i).copied()
    }

    fn line(&self) -> usize {
        self.s[..self.i].iter().filter(|&&c| c == b'\n').count() + 1
    }

    fn spaces(&mut self) {
        while matches!(self.peek(), Some(b' ' | b'\t')) {
            self.i += 1;
        }
    }

    fn comment(&mut self) {
        if self.peek() == Some(b'#') {
            while !matches!(self.peek(), None | Some(b'\n')) {
                self.i += 1;
            }
        }
    }

    /// Spaces, comments and line ends.
    fn blank_lines(&mut self) {
        loop {
            self.spaces();
            self.comment();
            match self.peek() {
                Some(b'\n') | Some(b'\r') => self.i += 1,
                _ => return,
            }
        }
    }

    fn end_of_line(&mut self) -> Result<(), String> {
        self.spaces();
        self.comment();
        match self.peek() {
            None | Some(b'\n') => Ok(()),
            Some(b'\r') if self.s.get(self.i + 1) == Some(&b'\n') => Ok(()),
            Some(_) => Err(format!("`{}` after a value", self.rest_of_line())),
        }
    }

    fn rest_of_line(&self) -> String {
        self.text[self.i..]
            .lines()
            .next()
            .unwrap_or("")
            .trim()
            .to_string()
    }

    /// `a`, `"a b"`, `a.b.'c'`.
    fn key(&mut self) -> Result<Vec<String>, String> {
        let mut path = Vec::new();
        loop {
            self.spaces();
            let part = match self.peek() {
                Some(b'"') => {
                    self.i += 1;
                    self.basic(false)?
                }
                Some(b'\'') => {
                    self.i += 1;
                    self.literal(false)?
                }
                _ => {
                    let start = self.i;
                    while matches!(self.peek(), Some(c) if c.is_ascii_alphanumeric() || c == b'_' || c == b'-')
                    {
                        self.i += 1;
                    }
                    if start == self.i {
                        return Err(format!("`{}` is not a key", self.rest_of_line()));
                    }
                    self.text[start..self.i].to_string()
                }
            };
            path.push(part);
            self.spaces();
            if self.peek() == Some(b'.') {
                self.i += 1;
            } else {
                return Ok(path);
            }
        }
    }

    fn value(&mut self) -> Result<Doc, String> {
        self.spaces();
        let three = |r: &Self, q: &[u8]| r.s[r.i..].starts_with(q);
        match self.peek() {
            Some(b'"') if three(self, b"\"\"\"") => {
                self.i += 3;
                Ok(Doc::Str(self.basic(true)?))
            }
            Some(b'"') => {
                self.i += 1;
                Ok(Doc::Str(self.basic(false)?))
            }
            Some(b'\'') if three(self, b"'''") => {
                self.i += 3;
                Ok(Doc::Str(self.literal(true)?))
            }
            Some(b'\'') => {
                self.i += 1;
                Ok(Doc::Str(self.literal(false)?))
            }
            Some(b'[') => {
                self.i += 1;
                let mut items = Vec::new();
                loop {
                    self.blank_lines();
                    if self.peek() == Some(b']') {
                        self.i += 1;
                        return Ok(Doc::Arr(items));
                    }
                    items.push(self.value()?);
                    self.blank_lines();
                    match self.peek() {
                        Some(b',') => self.i += 1,
                        Some(b']') => {}
                        _ => return Err("an array with no `]`".into()),
                    }
                }
            }
            Some(b'{') => {
                self.i += 1;
                let mut table = Doc::Table(Vec::new());
                self.spaces();
                if self.peek() == Some(b'}') {
                    self.i += 1;
                    return Ok(table);
                }
                loop {
                    let key = self.key()?;
                    self.spaces();
                    if self.peek() != Some(b'=') {
                        return Err("a key with no `=` in an inline table".into());
                    }
                    self.i += 1;
                    let v = self.value()?;
                    let (last, parents) = key.split_last().unwrap();
                    let t = table_at_in(&mut table, parents)?;
                    if entry(t, last).is_some() {
                        return Err(format!("`{}` is there twice", key.join(".")));
                    }
                    push(t, last, v);
                    self.spaces();
                    match self.peek() {
                        Some(b',') => self.i += 1,
                        Some(b'}') => {
                            self.i += 1;
                            return Ok(table);
                        }
                        _ => return Err("an inline table with no `}`".into()),
                    }
                }
            }
            _ => {
                let start = self.i;
                while matches!(self.peek(), Some(c) if !matches!(c, b',' | b']' | b'}' | b'#' | b'\n' | b'\r'))
                {
                    self.i += 1;
                }
                // A date and time may have one space inside.
                let word = self.text[start..self.i].trim_end();
                self.i = start + word.len();
                scalar(word)
            }
        }
    }

    /// A `"` string's text after its opening quote or quotes.
    fn basic(&mut self, multi: bool) -> Result<String, String> {
        let mut out = String::new();
        if multi {
            self.first_newline();
        }
        loop {
            let rest = &self.text[self.i..];
            let c = rest.chars().next().ok_or("a string with no end")?;
            if multi && rest.starts_with("\"\"\"") {
                // Up to two quotes may end the text before the closing three.
                let mut n = 3;
                while n < 5 && rest[n..].starts_with('"') {
                    n += 1;
                }
                out.push_str(&rest[3..n]);
                self.i += n;
                return Ok(out);
            }
            if !multi && c == '"' {
                self.i += 1;
                return Ok(out);
            }
            if !multi && c == '\n' {
                return Err("a string with no end".into());
            }
            self.i += c.len_utf8();
            if c != '\\' {
                out.push(c);
                continue;
            }
            let e = self.text[self.i..]
                .chars()
                .next()
                .ok_or("a string with no end")?;
            self.i += e.len_utf8();
            match e {
                '"' => out.push('"'),
                '\\' => out.push('\\'),
                'n' => out.push('\n'),
                't' => out.push('\t'),
                'r' => out.push('\r'),
                'b' => out.push('\u{8}'),
                'f' => out.push('\u{c}'),
                'e' => out.push('\u{1b}'),
                'u' | 'U' => {
                    let n = if e == 'u' { 4 } else { 8 };
                    let hex = self
                        .text
                        .get(self.i..self.i + n)
                        .ok_or("a short `\\u` escape")?;
                    self.i += n;
                    let c = u32::from_str_radix(hex, 16)
                        .ok()
                        .and_then(char::from_u32)
                        .ok_or("a `\\u` escape that is not a character")?;
                    out.push(c);
                }
                ' ' | '\t' | '\n' | '\r' if multi => {
                    // A `\` at a line's end joins it to the next.
                    while matches!(self.peek(), Some(b' ' | b'\t' | b'\n' | b'\r')) {
                        self.i += 1;
                    }
                }
                _ => return Err(format!("`\\{e}`, an escape TOML doesn't have")),
            }
        }
    }

    /// A `'` string's text after its opening quote or quotes.
    fn literal(&mut self, multi: bool) -> Result<String, String> {
        if multi {
            self.first_newline();
        }
        let rest = &self.text[self.i..];
        let (text, n) = if multi {
            let end = rest.find("'''").ok_or("a string with no end")?;
            let mut n = end + 3;
            let mut text = rest[..end].to_string();
            while n < end + 5 && rest[n..].starts_with('\'') {
                text.push('\'');
                n += 1;
            }
            (text, n)
        } else {
            let end = rest.find('\'').ok_or("a string with no end")?;
            if rest[..end].contains('\n') {
                return Err("a string with no end".into());
            }
            (rest[..end].to_string(), end + 1)
        };
        self.i += n;
        Ok(text)
    }

    /// A line end right after a multi-line string's opening quotes is not
    /// part of its text.
    fn first_newline(&mut self) {
        if self.peek() == Some(b'\n') {
            self.i += 1;
        } else if self.s[self.i..].starts_with(b"\r\n") {
            self.i += 2;
        }
    }
}

/// A number, a true or false, or a date, as written.
fn scalar(word: &str) -> Result<Doc, String> {
    match word {
        "true" => return Ok(Doc::Bool(true)),
        "false" => return Ok(Doc::Bool(false)),
        "inf" | "+inf" => return Ok(Doc::Float(f64::INFINITY)),
        "-inf" => return Ok(Doc::Float(f64::NEG_INFINITY)),
        "nan" | "+nan" | "-nan" => return Ok(Doc::Float(f64::NAN)),
        "" => return Err("a value is missing".into()),
        _ => {}
    }
    let plain = word.replace('_', "");
    for (prefix, radix) in [("0x", 16), ("0o", 8), ("0b", 2)] {
        if let Some(digits) = plain.strip_prefix(prefix) {
            return i64::from_str_radix(digits, radix)
                .map(Doc::Int)
                .map_err(|_| format!("`{word}` is not a number"));
        }
    }
    if let Ok(n) = plain.parse::<i64>() {
        return Ok(Doc::Int(n));
    }
    let digits = plain.trim_start_matches(['+', '-']);
    let is_date = word.len() >= 8 && word.as_bytes().get(2) == Some(&b':')
        || word.as_bytes().get(4) == Some(&b'-');
    if !is_date
        && digits.starts_with(|c: char| c.is_ascii_digit())
        && let Ok(f) = plain.parse::<f64>()
    {
        return Ok(Doc::Float(f));
    }
    // `1979-05-27`, `07:32:00`, `1979-05-27T07:32:00Z`.
    if is_date
        && word.chars().all(|c| {
            c.is_ascii_digit() || matches!(c, '-' | ':' | 'T' | 't' | 'Z' | 'z' | '.' | '+' | ' ')
        })
    {
        return Ok(Doc::Date(word.to_string()));
    }
    Err(format!("`{word}` is a value TOML doesn't have"))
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

    #[test]
    fn reads_whole_documents() {
        let d = document(
            "title = \"x\" # c\n[\"0.1.0 roblox\"]\npublished_at = 1979-05-27T07:32:00Z\n[\"0.1.0 roblox\".target]\nenvironment = \"roblox\"\nlib = 'src/init.luau'\n[\"0.1.0 roblox\".dependencies]\nfmt = [{ name = \"a/b\", version = \"^1.0.0\", target = \"roblox\" }, \"standard\"]\nw = [\n  { wally = \"wally#s/t\" },\n  \"dev\",\n]\n[[list]]\nn = 0x1f\n[[list]]\nn = 1_000.5\nsite.\"x y\" = \"\"\"\nline\\\n   joined\"\"\"\nlit = '''\nraw \\n'''\n",
        )
        .unwrap();
        assert_eq!(d.str("title"), Some("x"));
        let v = d.get("0.1.0 roblox").unwrap();
        assert_eq!(
            v.get("published_at"),
            Some(&Doc::Date("1979-05-27T07:32:00Z".into()))
        );
        assert_eq!(v.get("target").unwrap().str("lib"), Some("src/init.luau"));
        let fmt = v.get("dependencies").unwrap().get("fmt").unwrap();
        let Doc::Arr(parts) = fmt else { panic!() };
        assert_eq!(parts[0].str("version"), Some("^1.0.0"));
        assert_eq!(parts[1], Doc::Str("standard".into()));
        let Some(Doc::Arr(list)) = d.get("list") else {
            panic!()
        };
        assert_eq!(list[0].get("n"), Some(&Doc::Int(31)));
        assert_eq!(list[1].get("n"), Some(&Doc::Float(1000.5)));
        assert_eq!(list[1].get("site").unwrap().str("x y"), Some("linejoined"));
        assert_eq!(list[1].str("lit"), Some("raw \\n"));
        assert!(document("a = 1\na = 2\n").is_err());
        assert!(document("[a]\n[a]\n").is_err());
        assert!(document("a = \"open\n").is_err());
    }
}
