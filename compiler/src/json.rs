//! JSON, as much as Rivet reads and writes: an archive's manifest, Open
//! Cloud's answers (`cloud`), the language server's messages (`editor`) and a
//! Script Profiler export (`profile`). Read and written by hand, since the
//! compiler has no dependencies.

use std::fmt::Write;

/// A JSON value. Objects keep their keys in order and numbers keep their
/// text, so a record written back reads as it was.
#[derive(Clone, Debug, PartialEq)]
pub enum Json {
    Null,
    Bool(bool),
    Num(String),
    Str(String),
    Arr(Vec<Json>),
    Obj(Vec<(String, Json)>),
}

/// What [`Json::at`] gives for a key that isn't there.
pub const NULL: Json = Json::Null;

impl Json {
    pub fn get(&self, key: &str) -> Option<&Json> {
        match self {
            Json::Obj(fields) => fields.iter().find(|(k, _)| k == key).map(|(_, v)| v),
            _ => None,
        }
    }

    pub fn get_str(&self, key: &str) -> Option<&str> {
        match self.get(key) {
            Some(Json::Str(s)) => Some(s),
            _ => None,
        }
    }

    /// `a.b.c`, or `Null` where a key is missing: `m.at("params.position")`.
    pub fn at(&self, path: &str) -> &Json {
        path.split('.').fold(self, |j, k| j.get(k).unwrap_or(&NULL))
    }

    pub fn str(&self) -> Option<&str> {
        match self {
            Json::Str(s) => Some(s),
            _ => None,
        }
    }

    pub fn num(&self) -> Option<f64> {
        match self {
            Json::Num(n) => n.parse().ok(),
            _ => None,
        }
    }

    /// An array's items, or none for anything else.
    pub fn arr(&self) -> &[Json] {
        match self {
            Json::Arr(a) => a,
            _ => &[],
        }
    }

    pub fn is_null(&self) -> bool {
        *self == Json::Null
    }

    pub fn set(&mut self, key: &str, value: Json) {
        if let Json::Obj(fields) = self {
            match fields.iter_mut().find(|(k, _)| k == key) {
                Some(field) => field.1 = value,
                None => fields.push((key.to_string(), value)),
            }
        }
    }

    pub fn write(&self) -> String {
        let mut out = String::new();
        self.write_to(&mut out);
        out
    }

    pub fn write_to(&self, out: &mut String) {
        match self {
            Json::Null => out.push_str("null"),
            Json::Bool(b) => out.push_str(if *b { "true" } else { "false" }),
            Json::Num(n) => out.push_str(n),
            Json::Str(s) => write_string(s, out),
            Json::Arr(items) => {
                out.push('[');
                for (i, v) in items.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    v.write_to(out);
                }
                out.push(']');
            }
            Json::Obj(fields) => {
                out.push('{');
                for (i, (k, v)) in fields.iter().enumerate() {
                    if i > 0 {
                        out.push(',');
                    }
                    write_string(k, out);
                    out.push(':');
                    v.write_to(out);
                }
                out.push('}');
            }
        }
    }

    pub fn parse(text: &str) -> Result<Json, String> {
        let mut p = JsonParser {
            b: text.as_bytes(),
            at: 0,
        };
        let v = p.value(0)?;
        p.space();
        if p.at != p.b.len() {
            return Err(format!("unexpected text at byte {}", p.at));
        }
        Ok(v)
    }
}

impl std::fmt::Display for Json {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.write())
    }
}

impl From<&str> for Json {
    fn from(s: &str) -> Json {
        Json::Str(s.to_string())
    }
}

impl From<String> for Json {
    fn from(s: String) -> Json {
        Json::Str(s)
    }
}

impl From<bool> for Json {
    fn from(b: bool) -> Json {
        Json::Bool(b)
    }
}

impl From<u32> for Json {
    fn from(n: u32) -> Json {
        Json::Num(n.to_string())
    }
}

impl From<i32> for Json {
    fn from(n: i32) -> Json {
        Json::Num(n.to_string())
    }
}

impl From<usize> for Json {
    fn from(n: usize) -> Json {
        Json::Num(n.to_string())
    }
}

/// A whole number is written without a point; one that isn't finite, which
/// JSON can't hold, as `null`.
impl From<f64> for Json {
    fn from(n: f64) -> Json {
        if !n.is_finite() {
            Json::Null
        } else if n.fract() == 0.0 && n.abs() < 9e15 {
            Json::Num((n as i64).to_string())
        } else {
            Json::Num(n.to_string())
        }
    }
}

impl From<Vec<Json>> for Json {
    fn from(a: Vec<Json>) -> Json {
        Json::Arr(a)
    }
}

/// `obj![("a", 1u32), ("b", "x")]`
macro_rules! obj {
    ($(($k:expr, $v:expr)),* $(,)?) => {
        $crate::json::Json::Obj(vec![$(($k.to_string(), $crate::json::Json::from($v))),*])
    };
}
pub(crate) use obj;

/// [`Json::parse`].
pub fn parse(text: &str) -> Result<Json, String> {
    Json::parse(text)
}

fn write_string(s: &str, out: &mut String) {
    out.push('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => {
                let _ = write!(out, "\\u{:04x}", c as u32);
            }
            c => out.push(c),
        }
    }
    out.push('"');
}

struct JsonParser<'a> {
    b: &'a [u8],
    at: usize,
}

impl JsonParser<'_> {
    fn space(&mut self) {
        while matches!(self.b.get(self.at), Some(b' ' | b'\t' | b'\r' | b'\n')) {
            self.at += 1;
        }
    }

    fn err<T>(&self, what: &str) -> Result<T, String> {
        Err(format!("{what} at byte {}", self.at))
    }

    fn eat(&mut self, word: &str) -> bool {
        if self.b[self.at..].starts_with(word.as_bytes()) {
            self.at += word.len();
            true
        } else {
            false
        }
    }

    fn value(&mut self, depth: usize) -> Result<Json, String> {
        if depth > 64 {
            return self.err("nested too deeply");
        }
        self.space();
        match self.b.get(self.at) {
            None => self.err("unexpected end"),
            Some(b'{') => {
                self.at += 1;
                let mut fields = Vec::new();
                self.space();
                if self.eat("}") {
                    return Ok(Json::Obj(fields));
                }
                loop {
                    self.space();
                    if self.b.get(self.at) != Some(&b'"') {
                        return self.err("expected a key");
                    }
                    let key = self.string()?;
                    self.space();
                    if !self.eat(":") {
                        return self.err("expected `:`");
                    }
                    let value = self.value(depth + 1)?;
                    if fields.iter().any(|(k, _)| *k == key) {
                        return self.err(&format!("the key `{key}` twice"));
                    }
                    fields.push((key, value));
                    self.space();
                    if self.eat("}") {
                        return Ok(Json::Obj(fields));
                    }
                    if !self.eat(",") {
                        return self.err("expected `,` or `}`");
                    }
                }
            }
            Some(b'[') => {
                self.at += 1;
                let mut items = Vec::new();
                self.space();
                if self.eat("]") {
                    return Ok(Json::Arr(items));
                }
                loop {
                    items.push(self.value(depth + 1)?);
                    self.space();
                    if self.eat("]") {
                        return Ok(Json::Arr(items));
                    }
                    if !self.eat(",") {
                        return self.err("expected `,` or `]`");
                    }
                }
            }
            Some(b'"') => Ok(Json::Str(self.string()?)),
            Some(b't') if self.eat("true") => Ok(Json::Bool(true)),
            Some(b'f') if self.eat("false") => Ok(Json::Bool(false)),
            Some(b'n') if self.eat("null") => Ok(Json::Null),
            Some(b'-' | b'0'..=b'9') => {
                let start = self.at;
                self.eat("-");
                let digits = |p: &mut Self| {
                    let s = p.at;
                    while matches!(p.b.get(p.at), Some(b'0'..=b'9')) {
                        p.at += 1;
                    }
                    p.at > s
                };
                if !digits(self) {
                    return self.err("expected a digit");
                }
                if self.eat(".") && !digits(self) {
                    return self.err("expected a digit");
                }
                if matches!(self.b.get(self.at), Some(b'e' | b'E')) {
                    self.at += 1;
                    if !self.eat("+") {
                        self.eat("-");
                    }
                    if !digits(self) {
                        return self.err("expected a digit");
                    }
                }
                Ok(Json::Num(
                    String::from_utf8_lossy(&self.b[start..self.at]).into_owned(),
                ))
            }
            Some(_) => self.err("unexpected character"),
        }
    }

    fn string(&mut self) -> Result<String, String> {
        self.at += 1;
        let mut out = String::new();
        loop {
            let start = self.at;
            while !matches!(self.b.get(self.at), None | Some(b'"' | b'\\')) {
                if self.b[self.at] < 0x20 {
                    return self.err("a control character in a string");
                }
                self.at += 1;
            }
            out.push_str(std::str::from_utf8(&self.b[start..self.at]).map_err(|e| e.to_string())?);
            match self.b.get(self.at) {
                None => return self.err("a string runs to the end"),
                Some(b'"') => {
                    self.at += 1;
                    return Ok(out);
                }
                _ => {}
            }
            self.at += 1;
            let c = match self.b.get(self.at) {
                Some(b'"') => '"',
                Some(b'\\') => '\\',
                Some(b'/') => '/',
                Some(b'b') => '\u{8}',
                Some(b'f') => '\u{c}',
                Some(b'n') => '\n',
                Some(b'r') => '\r',
                Some(b't') => '\t',
                Some(b'u') => {
                    let unit = |p: &Self, at: usize| -> Option<u32> {
                        let h = std::str::from_utf8(p.b.get(at..at + 4)?).ok()?;
                        u32::from_str_radix(h, 16).ok()
                    };
                    let hi = unit(self, self.at + 1).ok_or("a bad \\u escape")?;
                    self.at += 4;
                    // A lone surrogate, which an editor can send for half an
                    // emoji, reads as U+FFFD rather than failing the message.
                    let lo = (self.b.get(self.at + 1..self.at + 3) == Some(b"\\u"))
                        .then(|| unit(self, self.at + 3))
                        .flatten()
                        .filter(|lo| (0xDC00..0xE000).contains(lo));
                    match lo {
                        Some(lo) if (0xD800..0xDC00).contains(&hi) => {
                            self.at += 6;
                            char::from_u32(0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00))
                                .unwrap_or('\u{FFFD}')
                        }
                        _ => char::from_u32(hi).unwrap_or('\u{FFFD}'),
                    }
                }
                _ => return self.err("a bad escape"),
            };
            out.push(c);
            self.at += 1;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn json_reads_and_writes_back() {
        let line = r#"{"kind":"content","path":"Scripts/Main.luau","asset":{"id":1818,"version":3},"metadata":{"a":[1.5e3,true,null,"é😀\n"]}}"#;
        let v = Json::parse(line).unwrap();
        assert_eq!(v.get_str("path"), Some("Scripts/Main.luau"));
        assert_eq!(Json::parse(&v.write()).unwrap(), v);
        assert!(Json::parse(r#"{"a":1,"a":2}"#).is_err());
        assert!(Json::parse(r#"{"a":1} x"#).is_err());
        assert!(Json::parse("-").is_err());
        assert_eq!(
            Json::parse(r#""\ud800x""#).unwrap(),
            Json::from("\u{FFFD}x")
        );
    }

    #[test]
    fn json_reads_as_the_editor_and_profiler_do() {
        let v = parse(r#"{"params":{"position":{"line":3,"character":7.5}},"ids":[1,2]}"#).unwrap();
        assert_eq!(v.at("params.position.line").num(), Some(3.0));
        assert_eq!(v.at("params.position.character").num(), Some(7.5));
        assert!(v.at("params.nothing.here").is_null());
        assert_eq!(v.at("ids").arr().len(), 2);
        let made = obj![
            ("code", -32601),
            ("kind", 3u32),
            ("x", 0.5),
            ("whole", 2.0),
            ("s", "é\n")
        ];
        assert_eq!(
            made.to_string(),
            r#"{"code":-32601,"kind":3,"x":0.5,"whole":2,"s":"é\n"}"#
        );
        assert_eq!(parse(&made.to_string()).unwrap(), made);
    }
}
