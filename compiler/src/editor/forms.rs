//! What the docs say of a word of Rivet's own, `until` or `synced`, for
//! hovering over it: the start of the section that teaches it, its first
//! sample, and a link to the page.

const LIFETIMES: &str = include_str!("../../../docs/guides/lifetimes.md");
const REMOTES: &str = include_str!("../../../docs/guides/remotes.md");
const SYNCED: &str = include_str!("../../../docs/guides/synced.md");
const PLAYERS: &str = include_str!("../../../docs/guides/players.md");
const SAVING: &str = include_str!("../../../docs/guides/saving.md");
const TAGS: &str = include_str!("../../../docs/guides/tags.md");
const ENTITIES: &str = include_str!("../../../docs/guides/entities.md");
const INPUT: &str = include_str!("../../../docs/guides/input.md");
const ASSETS: &str = include_str!("../../../docs/guides/assets.md");
const FLOW: &str = include_str!("../../../docs/tour/04-control-flow.md");
const STRUCTS: &str = include_str!("../../../docs/tour/05-structs.md");
const ENUMS: &str = include_str!("../../../docs/tour/06-enums.md");
const NIL: &str = include_str!("../../../docs/tour/07-nil.md");
const RESULTS: &str = include_str!("../../../docs/tour/09-results.md");
const EVENTS: &str = include_str!("../../../docs/tour/11-events.md");
const SIDES: &str = include_str!("../../../docs/tour/12-server-client.md");
const FILES: &str = include_str!("../../../docs/tour/13-files.md");
const TESTS: &str = include_str!("../../../docs/tour/14-tests.md");

/// Where the docs are read.
const DOCS: &str = "https://github.com/abidbmt/rivet-lang/blob/main/docs/";

/// A word, the word after it when that settles which form it is, and where
/// it is taught: the page, its text, and the section's heading.
type Form = (
    &'static str,
    &'static str,
    &'static str,
    &'static str,
    &'static str,
);

const FORMS: &[Form] = &[
    ("on", "", "tour/11-events.md", EVENTS, "on"),
    ("after", "", "tour/11-events.md", EVENTS, "Timers"),
    ("every", "", "tour/11-events.md", EVENTS, "Timers"),
    ("await", "", "tour/11-events.md", EVENTS, "Waiting"),
    ("spawn", "", "tour/11-events.md", EVENTS, "spawn"),
    (
        "event",
        "",
        "tour/11-events.md",
        EVENTS,
        "Events of your own",
    ),
    (
        "until",
        "",
        "guides/lifetimes.md",
        LIFETIMES,
        "until an Instance",
    ),
    ("defer", "", "guides/lifetimes.md", LIFETIMES, "defer"),
    (
        "client",
        "remote",
        "guides/remotes.md",
        REMOTES,
        "The server tells clients",
    ),
    (
        "remote",
        "",
        "guides/remotes.md",
        REMOTES,
        "A client asks the server",
    ),
    (
        "server",
        "remote",
        "guides/remotes.md",
        REMOTES,
        "A client asks the server",
    ),
    (
        "client",
        "",
        "tour/12-server-client.md",
        SIDES,
        "Which side",
    ),
    (
        "server",
        "",
        "tour/12-server-client.md",
        SIDES,
        "Which side",
    ),
    (
        "latest",
        "",
        "guides/remotes.md",
        REMOTES,
        "State that only needs its newest value",
    ),
    (
        "limit",
        "",
        "guides/remotes.md",
        REMOTES,
        "A client asks the server",
    ),
    ("product", "", "guides/saving.md", SAVING, "Robux purchases"),
    (
        "synced",
        "",
        "guides/synced.md",
        SYNCED,
        "State every client sees",
    ),
    (
        "player",
        "struct",
        "guides/players.md",
        PLAYERS,
        "What a player has while here: player struct",
    ),
    ("saved", "struct", "guides/saving.md", SAVING, "Saving"),
    (
        "saved",
        "remote",
        "guides/saving.md",
        SAVING,
        "Somebody on another server, or on none",
    ),
    (
        "tag",
        "struct",
        "guides/tags.md",
        TAGS,
        "Tags and attributes",
    ),
    (
        "entity",
        "struct",
        "guides/entities.md",
        ENTITIES,
        "Many things at once",
    ),
    ("input", "struct", "guides/input.md", INPUT, "Input"),
    (
        "asset",
        "struct",
        "guides/assets.md",
        ASSETS,
        "Models, animations, sounds and images",
    ),
    (
        "value",
        "struct",
        "tour/05-structs.md",
        STRUCTS,
        "Value structs",
    ),
    ("trait", "", "tour/05-structs.md", STRUCTS, "Traits"),
    ("impl", "", "tour/05-structs.md", STRUCTS, "Traits"),
    ("match", "", "tour/06-enums.md", ENUMS, "match"),
    ("loop", "", "tour/04-control-flow.md", FLOW, "Loops"),
    ("for", "", "tour/04-control-flow.md", FLOW, "Loops"),
    ("while", "", "tour/04-control-flow.md", FLOW, "Loops"),
    ("try", "", "tour/09-results.md", RESULTS, "try passes it on"),
    ("??", "", "tour/07-nil.md", NIL, "?? gives a value instead"),
    ("use", "", "tour/13-files.md", FILES, "A game in many files"),
    ("pub", "", "tour/13-files.md", FILES, "A game in many files"),
    ("test", "", "tour/14-tests.md", TESTS, "A test"),
];

/// What the docs say of the word at a byte of `text`, and where the word
/// starts and ends; `None` in a comment or a string, or for a word they
/// have no section on.
pub fn at(text: &str, at: usize) -> Option<(usize, usize, String)> {
    let toks = super::analysis::lex_lenient(text);
    let i = toks
        .iter()
        .position(|t| t.span.start as usize <= at && at < t.span.end as usize)?;
    let word = |i: usize| {
        toks.get(i)
            .and_then(|t| text.get(t.span.start as usize..t.span.end as usize))
            .unwrap_or("")
    };
    // A field may be named `tag`: a word is a form only where it starts one.
    if i > 0 && word(i - 1) == "." || word(i + 1) == ":" {
        return None;
    }
    let form = FORMS
        .iter()
        .find(|f| f.0 == word(i) && (f.1.is_empty() || f.1 == word(i + 1)))?;
    let span = toks[i].span;
    Some((span.start as usize, span.end as usize, said(form)?))
}

/// The section's first words and first sample, then its link.
fn said(&(_, _, page, text, heading): &Form) -> Option<String> {
    let title = |l: &str| l.starts_with('#') && l.trim_start_matches('#').trim() == heading;
    let mut lines = text.lines().skip_while(|l| !title(l)).skip(1);
    let mut out = String::new();
    let mut sample = false;
    for l in &mut lines {
        if l.starts_with('#') {
            break;
        }
        if l.starts_with("```") {
            if sample {
                out.push_str("```\n");
                break;
            }
            sample = true;
            out.push_str("```rivet\n");
            continue;
        }
        // A long sample's first part is enough to see the form.
        let so_far = out.rsplit("```rivet\n").next().unwrap_or("");
        if sample
            && l.is_empty()
            && so_far.lines().count() > 9
            && so_far.matches('{').count() == so_far.matches('}').count()
        {
            out.push_str("```\n");
            break;
        }
        out.push_str(l);
        out.push('\n');
    }
    if !sample {
        return None;
    }
    let anchor: String = heading
        .to_lowercase()
        .chars()
        .filter(|c| c.is_ascii_alphanumeric() || matches!(c, ' ' | '-'))
        .map(|c| if c == ' ' { '-' } else { c })
        .collect();
    // A link in the docs starts from its own page.
    let out = plain(out.trim());
    Some(format!(
        "{out}\n\n[{heading}: docs/{page}]({DOCS}{page}#{anchor})"
    ))
}

/// The text with each link as its words.
fn plain(text: &str) -> String {
    let mut out = String::new();
    let mut rest = text;
    while let Some(i) = rest.find("](") {
        let (Some(open), Some(end)) = (rest[..i].rfind('['), rest[i..].find(')')) else {
            break;
        };
        out.push_str(&rest[..open]);
        out.push_str(&rest[open + 1..i]);
        rest = &rest[i + end + 1..];
    }
    out + rest
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A heading the docs change is changed here too.
    #[test]
    fn each_form_has_its_section() {
        for f in FORMS {
            let said = said(f).unwrap_or_else(|| panic!("no section `{}` in {}", f.4, f.2));
            assert!(said.contains("```rivet\n"), "{said}");
            assert!(said.lines().count() < 45, "{} is long:\n{said}", f.0);
        }
    }

    #[test]
    fn a_word_is_a_form_only_where_it_starts_one() {
        let text = "let a = b.tag\ntag struct Spinner: BasePart { until: int }\n-- until\n";
        let on = |what: &str, nth: usize| {
            let i = text.match_indices(what).nth(nth).unwrap().0;
            at(text, i).map(|(_, _, s)| s)
        };
        assert_eq!(on("tag", 0), None);
        assert!(on("tag", 1).unwrap().contains("CollectionService"));
        assert_eq!(on("until", 0), None);
        assert_eq!(on("until", 1), None);
    }
}
