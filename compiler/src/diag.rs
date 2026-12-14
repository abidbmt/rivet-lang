//! Compile errors. Each names the Rivet line and column, shows the line, and
//! marks the span under it.

use crate::source::{SourceFile, Span};

#[derive(Debug, Clone)]
pub struct Diagnostic {
    pub span: Span,
    pub message: String,
    pub help: Option<String>,
}

impl Diagnostic {
    pub fn new(span: Span, message: impl Into<String>) -> Diagnostic {
        Diagnostic {
            span,
            message: message.into(),
            help: None,
        }
    }

    pub fn help(mut self, help: impl Into<String>) -> Diagnostic {
        self.help = Some(help.into());
        self
    }

    /// The error as the `rivet` command prints it:
    ///
    /// ```text
    /// main.rivet:3:7: error: no name `coin` here
    ///   3 | print(coin)
    ///     |       ^^^^
    ///   help: did you mean `coins`?
    /// ```
    pub fn render(&self, file: &SourceFile) -> String {
        let (line, col) = file.line_col(self.span.start);
        let text = file.line_text_at(self.span.start);
        let width = {
            let end_line = file.text_line(self.span.end.max(self.span.start));
            let chars = if end_line == file.text_line(self.span.start) {
                let (_, end_col) = file.line_col(self.span.end);
                end_col.saturating_sub(col)
            } else {
                text.chars().count() as u32 + 1 - col
            };
            chars.max(1) as usize
        };
        let gutter = line.to_string().len();
        let mut out = format!(
            "{}:{}:{}: error: {}\n{:>g$} | {}\n{:>g$} | {}{}\n",
            file.parts[file.part_at(self.span.start)].name,
            line,
            col,
            self.message,
            line,
            text,
            "",
            " ".repeat(col as usize - 1),
            "^".repeat(width),
            g = gutter + 2,
        );
        if let Some(help) = &self.help {
            out.push_str(&format!("{:>g$}help: {}\n", "", help, g = gutter + 2));
        }
        out
    }
}

pub fn render_all(diags: &[Diagnostic], file: &SourceFile) -> String {
    diags.iter().map(|d| d.render(file)).collect()
}
