//! Which Rivet this is, and which Rivet a game needs: `rivet --version`, and
//! `rivet = "0.2.14"` at the top of a game's `rivet.toml`.

use std::path::Path;

/// The numbered release CI built this rivet as, such as `0.2.14`; none for a
/// rivet built by hand.
pub const RELEASE: Option<&str> = option_env!("RIVET_VERSION");

/// The commit this rivet was built from, when CI built it.
pub const COMMIT: Option<&str> = option_env!("RIVET_COMMIT");

/// A version's three numbers, `0.2.14` as `[0, 2, 14]`; a leading `v` is
/// left out.
pub fn parse(text: &str) -> Option<[u64; 3]> {
    let mut parts = text.trim().trim_start_matches('v').split('.');
    let mut out = [0; 3];
    for slot in &mut out {
        *slot = parts.next()?.parse().ok()?;
    }
    parts.next().is_none().then_some(out)
}

/// `rivet --version`.
pub fn describe() -> String {
    let commit = COMMIT.map(|c| format!(", main at {}", &c[..c.len().min(12)]));
    match RELEASE {
        Some(v) => format!("rivet {v}{}\n", commit.unwrap_or_default()),
        None => "rivet, built by hand (not a release)\n".to_string(),
    }
}

/// The Rivet a game's `rivet.toml` names, if it names one.
pub fn needed(dir: &Path) -> Result<Option<String>, String> {
    let path = dir.join(crate::packages::MANIFEST);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let tables =
        crate::packages::toml::parse(&text).map_err(|e| format!("{}: {e}", path.display()))?;
    let Some(root) = tables.iter().find(|t| t.name.is_empty() && !t.array) else {
        return Ok(None);
    };
    let Some(v) = root.get("rivet") else {
        return Ok(None);
    };
    match v {
        crate::packages::toml::Val::Str(s) if parse(s).is_some() => Ok(Some(s.clone())),
        _ => Err(format!(
            "{}: `rivet` takes the Rivet the game needs, as three numbers in quotes: rivet = \"0.2.14\"",
            path.display()
        )),
    }
}

/// Stops when the game needs a newer Rivet than this one, saying what to run.
/// A rivet built by hand is taken to be new enough.
pub fn check(dir: &Path) -> Result<(), String> {
    check_against(dir, RELEASE)
}

pub fn check_against(dir: &Path, have: Option<&str>) -> Result<(), String> {
    let Some(need) = needed(dir)? else {
        return Ok(());
    };
    let Some(have) = have else {
        return Ok(());
    };
    match (parse(&need), parse(have)) {
        (Some(n), Some(h)) if h < n => Err(format!(
            "this game needs Rivet {need} or newer, and this is Rivet {have}: run `rivet update`"
        )),
        _ => Ok(()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn versions_compare_by_number() {
        assert_eq!(parse("0.2.14"), Some([0, 2, 14]));
        assert_eq!(parse("v1.0.3"), Some([1, 0, 3]));
        assert_eq!(parse("0.2"), None);
        assert_eq!(parse("0.2.x"), None);
        assert!(parse("0.2.9") < parse("0.2.10"));
    }

    #[test]
    fn an_older_rivet_says_what_to_run() {
        let dir = std::env::temp_dir().join(format!("rivet-version-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(dir.join("rivet.toml"), "rivet = \"0.2.10\"\n").unwrap();
        let e = check_against(&dir, Some("0.2.9")).unwrap_err();
        assert_eq!(
            e,
            "this game needs Rivet 0.2.10 or newer, and this is Rivet 0.2.9: run `rivet update`"
        );
        assert!(check_against(&dir, Some("0.2.10")).is_ok());
        assert!(check_against(&dir, Some("0.3.0")).is_ok());
        assert!(check_against(&dir, None).is_ok());
        std::fs::write(dir.join("rivet.toml"), "rivet = \"new\"\n").unwrap();
        assert!(check_against(&dir, Some("0.2.9")).is_err());
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
