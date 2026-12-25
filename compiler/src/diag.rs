//! Compile errors and warnings. Each names the Rivet line and column, shows
//! the line, and marks the span under it.

use crate::lints::Lint;
use crate::source::{SourceFile, Span};

#[derive(Debug, Clone)]
pub struct Diagnostic {
    pub span: Span,
    pub message: String,
    pub help: Option<String>,
    /// For a warning, the lint that gave it (`crate::lints`); `None` for an
    /// error, which stops the build.
    pub lint: Option<Lint>,
    /// The edits that make the fix `help` names, when it names one edit:
    /// the editor offers each as a quick fix.
    fixes: Vec<Fix>,
    /// Whether `rivet fix` makes its first fix (`crate::fix`): an error's
    /// for a form Rivet changed, which writes the form that replaced it, or
    /// a warning's that is sure, which writes what the code means.
    rewrite: bool,
    /// The code a message whose words come from the program carries
    /// (`crate::opening`), which no pattern of `crate::codes` can fit.
    given: Option<&'static str>,
}

/// One fix a diagnostic offers, as edits to the file. Those that need the
/// file's text to place (a line's indent, where its `use`s end) are worked
/// out by the editor, which has it (`editor::fixes`).
#[derive(Debug, Clone, PartialEq)]
pub enum Fix {
    /// Write `text` in place of `span`.
    Replace {
        title: String,
        span: Span,
        text: String,
    },
    /// Write each text in place of its span, first to last in the file.
    Several {
        title: String,
        edits: Vec<(Span, String)>,
    },
    /// Add an arm for each of these patterns at the end of the `match` the
    /// diagnostic marks, each giving `error("...")` until written.
    Arms(Vec<String>),
    /// Take out the statement whose first line holds `span`, when the
    /// statement is that one line.
    RemoveLine { title: String, span: Span },
    /// Take out the lines from `span`'s first to its last, with the
    /// comment lines just above them and a blank line beside them: a
    /// function inside a struct or enum.
    RemoveLines { title: String, span: Span },
    /// Keep the value of the `let` or `var` whose name is at `span`, as a
    /// line of its own, without the name.
    Unname(Span),
    /// Add `use <name>` above the file's first line of code.
    Use(String),
    /// Say the struct whose name is at `name` is `what` too: `: what`
    /// after its name, or `+ what` after the traits it already names.
    Is {
        title: String,
        name: Span,
        what: String,
    },
}

impl Fix {
    /// What the editor's menu says.
    pub fn title(&self) -> String {
        match self {
            Fix::Replace { title, .. }
            | Fix::Several { title, .. }
            | Fix::RemoveLine { title, .. }
            | Fix::RemoveLines { title, .. }
            | Fix::Is { title, .. } => title.clone(),
            Fix::Arms(pats) => match pats.as_slice() {
                [one] => format!("Add `{one} => ...`"),
                _ => format!("Add the {} missing arms", pats.len()),
            },
            Fix::Unname(_) => "Keep the value without the name".to_string(),
            Fix::Use(name) => format!("Add `use {name}`"),
        }
    }
}

impl Diagnostic {
    pub fn new(span: Span, message: impl Into<String>) -> Diagnostic {
        Diagnostic {
            span,
            message: message.into(),
            help: None,
            lint: None,
            fixes: Vec::new(),
            rewrite: false,
            given: None,
        }
    }

    /// A warning: code that checks, and is likely a mistake.
    pub fn warning(lint: Lint, span: Span, message: impl Into<String>) -> Diagnostic {
        Diagnostic {
            lint: Some(lint),
            ..Diagnostic::new(span, message)
        }
    }

    pub fn is_warning(&self) -> bool {
        self.lint.is_some()
    }

    /// An error's code (`crate::codes`), which `rivet explain` gives the
    /// page of; `None` for a warning, or a message no code fits yet.
    pub fn code(&self) -> Option<&'static str> {
        if self.is_warning() {
            return None;
        }
        self.given.or_else(|| crate::codes::of(&self.message))
    }

    /// The code of an error whose message the program wrote.
    pub fn coded(mut self, code: &'static str) -> Diagnostic {
        self.given = Some(code);
        self
    }

    pub fn help(mut self, help: impl Into<String>) -> Diagnostic {
        self.help = Some(help.into());
        self
    }

    /// A fix the editor offers.
    pub fn fix(mut self, fix: Fix) -> Diagnostic {
        self.fixes.push(fix);
        self
    }

    /// This, with every place it names moved by `to`.
    pub fn moved(mut self, to: impl Fn(Span) -> Span + Copy) -> Diagnostic {
        self.span = to(self.span);
        for f in &mut self.fixes {
            *f = crate::editor::fixes::moved(f, to);
        }
        self
    }

    /// The fixes the editor offers, the first the one `help` names.
    pub fn fixes(&self) -> &[Fix] {
        &self.fixes
    }

    /// An error for a form Rivet changed, or one another language writes and
    /// Rivet writes in just one way (`!ready`), with the fix that writes the form
    /// that replaced it: the editor offers it first, and `rivet fix` makes
    /// it in every file of a game.
    pub fn old_form(mut self, fix: Fix) -> Diagnostic {
        self.fixes.insert(0, fix);
        self.rewrite = true;
        self
    }

    /// The fixes of `other`, a part of the same mistake, in place of its own.
    pub fn take_fix(&mut self, other: &Diagnostic) {
        self.fixes = other.fixes.clone();
        self.rewrite = other.rewrite;
    }

    /// A warning's fix that is sure: it writes what the code means, with
    /// no choice left to the person, as `>` for a sort's `>=`. The editor
    /// offers it first, and `rivet fix` makes it in every file of a game.
    pub fn sure(mut self, fix: Fix) -> Diagnostic {
        self.fixes.insert(0, fix);
        self.rewrite = true;
        self
    }

    /// The fix `rivet fix` makes, if this carries one: an old form written
    /// as Rivet writes it now, or a warning's sure fix.
    pub fn rewrite(&self) -> Option<&Fix> {
        self.fixes.first().filter(|_| self.rewrite)
    }

    /// `help: did you mean `near`?`, with the fix that writes `near` in
    /// place of the name the diagnostic marks.
    pub fn did_you_mean(self, near: impl std::fmt::Display) -> Diagnostic {
        let near = near.to_string();
        let span = self.span;
        self.help(format!("did you mean `{near}`?"))
            .fix(Fix::Replace {
                title: format!("Change to `{near}`"),
                span,
                text: near,
            })
    }

    /// The error as the `rivet` command prints it:
    ///
    /// ```text
    /// main.rivet:3:7: error[no-name]: no name `coin` here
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
            "{}:{}:{}: {}: {}\n{:>g$} | {}\n{:>g$} | {}{}\n",
            file.parts[file.part_at(self.span.start)].name,
            line,
            col,
            match (self.is_warning(), self.code()) {
                (true, _) => "warning".to_string(),
                (false, Some(code)) => format!("error[{code}]"),
                (false, None) => "error".to_string(),
            },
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
