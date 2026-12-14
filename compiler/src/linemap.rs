//! The line map: for each line of written Luau, the Rivet line it came from.
//!
//! Written beside each Luau module as `<module>.luau.map`, a small JSON file:
//!
//! ```json
//! {"version":1,"source":"main.rivet","lines":[0,1,3,0]}
//! ```
//!
//! `lines[i]` is the Rivet line of Luau line `i + 1`, and 0 where a Luau line
//! comes from no Rivet line, such as the header. Tools that read Luau errors,
//! from the Luau command line or from Roblox, use it to name the Rivet line.
//!
//! A project of several files counts lines through all of them, in the order
//! they run, and names where each file starts:
//!
//! ```json
//! {"version":1,"source":"main.rivet","files":[["look.rivet",0],["main.rivet",12]],"lines":[0,13]}
//! ```
//!
//! Line 13 is then `main.rivet:1`: the file's name and the line less the
//! lines before it.

use crate::source::SourceFile;

pub struct LineMap {
    pub source: String,
    pub lines: Vec<u32>,
    /// Each file, with the lines before it, when there is more than one.
    pub files: Vec<(String, u32)>,
}

impl LineMap {
    pub fn new(source: &str) -> LineMap {
        LineMap {
            source: source.to_string(),
            lines: Vec::new(),
            files: Vec::new(),
        }
    }

    pub fn for_file(file: &SourceFile) -> LineMap {
        let mut map = LineMap::new(&file.name);
        if file.parts.len() > 1 {
            map.files = file
                .parts
                .iter()
                .map(|p| (p.name.clone(), p.lines_before))
                .collect();
        }
        map
    }

    /// A line as the map keeps it, as `file:line`.
    pub fn place(&self, line: u32) -> String {
        match self.files.iter().rev().find(|(_, before)| *before < line) {
            Some((name, before)) => format!("{name}:{}", line - before),
            None => format!("{}:{line}", self.source),
        }
    }

    pub fn push(&mut self, rivet_line: u32) {
        self.lines.push(rivet_line);
    }

    /// The Rivet line for a 1-based Luau line. A Luau line that comes from no
    /// Rivet line gives the nearest Rivet line above it.
    pub fn rivet_line(&self, luau_line: u32) -> Option<u32> {
        let i = (luau_line as usize).checked_sub(1)?;
        self.lines
            .get(..=i.min(self.lines.len().checked_sub(1)?))?
            .iter()
            .rev()
            .copied()
            .find(|&l| l != 0)
    }

    pub fn to_json(&self) -> String {
        let lines: Vec<String> = self.lines.iter().map(u32::to_string).collect();
        let quote = |s: &str| format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""));
        let files = if self.files.is_empty() {
            String::new()
        } else {
            let fs: Vec<String> = self
                .files
                .iter()
                .map(|(n, b)| format!("[{},{b}]", quote(n)))
                .collect();
            format!("\"files\":[{}],", fs.join(","))
        };
        format!(
            "{{\"version\":1,\"source\":{},{files}\"lines\":[{}]}}\n",
            quote(&self.source),
            lines.join(",")
        )
    }

    /// Rewrites every `<chunk>:<luau line>` in `text` as `<source>:<rivet line>`.
    /// `chunk` is the name Luau gave the module, such as `build/luau/main.luau`
    /// off Roblox or `ServerScriptService.Rivet.main` on it.
    pub fn translate(&self, text: &str, chunk: &str) -> String {
        let mut out = String::with_capacity(text.len());
        let mut rest = text;
        let pattern = format!("{chunk}:");
        while let Some(at) = rest.find(&pattern) {
            out.push_str(&rest[..at]);
            let after = &rest[at + pattern.len()..];
            let digits = after.bytes().take_while(u8::is_ascii_digit).count();
            match after[..digits]
                .parse::<u32>()
                .ok()
                .and_then(|n| self.rivet_line(n))
            {
                Some(line) => {
                    out.push_str(&self.place(line));
                    rest = &after[digits..];
                }
                // A line of Rivet's own Luau, such as a helper at the top.
                None if digits > 0
                    && after[..digits]
                        .parse::<usize>()
                        .is_ok_and(|n| n >= 1 && n <= self.lines.len()) =>
                {
                    out.push_str("Rivet's own Luau");
                    rest = &after[digits..];
                }
                None => {
                    out.push_str(&pattern);
                    rest = after;
                }
            }
        }
        out.push_str(rest);
        out
    }
}
