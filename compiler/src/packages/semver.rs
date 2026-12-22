//! Versions and version requirements, as Wally writes them (Cargo's rules):
//! `1.2.3` alone asks for `^1.2.3`, so any later version that keeps the
//! same first non-zero number fits.

use std::cmp::Ordering;
use std::fmt;

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct Version {
    pub major: u64,
    pub minor: u64,
    pub patch: u64,
    /// What follows `-`: `rc7` in `0.5.0-rc7`. Empty for a release.
    pub pre: String,
}

impl Version {
    pub fn parse(text: &str) -> Result<Version, String> {
        let bad = || format!("`{text}` is not a version like 1.2.3");
        let text = text.trim();
        // Build metadata (`+...`) says nothing about order.
        let text = text.split('+').next().unwrap_or(text);
        let (nums, pre) = match text.split_once('-') {
            Some((n, p)) if !p.is_empty() => (n, p.to_string()),
            Some(_) => return Err(bad()),
            None => (text, String::new()),
        };
        let parts: Vec<&str> = nums.split('.').collect();
        if parts.len() != 3 {
            return Err(bad());
        }
        let n = |s: &str| s.parse::<u64>().map_err(|_| bad());
        Ok(Version {
            major: n(parts[0])?,
            minor: n(parts[1])?,
            patch: n(parts[2])?,
            pre,
        })
    }

    /// Versions that share this key can stand in for each other, so a game
    /// holds one of them: `1.x.y` for 1, `0.3.y` for 0.3, `0.0.4` alone.
    /// Versions with different keys can sit side by side.
    pub fn line(&self) -> String {
        if self.major > 0 {
            format!("{}", self.major)
        } else if self.minor > 0 {
            format!("0.{}", self.minor)
        } else {
            format!("0.0.{}", self.patch)
        }
    }
}

impl fmt::Display for Version {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "{}.{}.{}", self.major, self.minor, self.patch)?;
        if !self.pre.is_empty() {
            write!(f, "-{}", self.pre)?;
        }
        Ok(())
    }
}

impl Ord for Version {
    fn cmp(&self, other: &Version) -> Ordering {
        (self.major, self.minor, self.patch)
            .cmp(&(other.major, other.minor, other.patch))
            .then_with(|| match (self.pre.is_empty(), other.pre.is_empty()) {
                (true, true) => Ordering::Equal,
                (true, false) => Ordering::Greater,
                (false, true) => Ordering::Less,
                (false, false) => pre_cmp(&self.pre, &other.pre),
            })
    }
}

impl PartialOrd for Version {
    fn partial_cmp(&self, other: &Version) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

/// SemVer's order of pre-release parts: numbers by value and below words.
fn pre_cmp(a: &str, b: &str) -> Ordering {
    let mut x = a.split('.');
    let mut y = b.split('.');
    loop {
        match (x.next(), y.next()) {
            (None, None) => return Ordering::Equal,
            (None, Some(_)) => return Ordering::Less,
            (Some(_), None) => return Ordering::Greater,
            (Some(p), Some(q)) => {
                let o = match (p.parse::<u64>(), q.parse::<u64>()) {
                    (Ok(m), Ok(n)) => m.cmp(&n),
                    (Ok(_), Err(_)) => Ordering::Less,
                    (Err(_), Ok(_)) => Ordering::Greater,
                    (Err(_), Err(_)) => p.cmp(q),
                };
                if o != Ordering::Equal {
                    return o;
                }
            }
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
enum Op {
    Exact,
    Greater,
    GreaterEq,
    Less,
    LessEq,
    Tilde,
    Caret,
    /// `1.*`, `1.2.*` or `*`: what the written parts say.
    Wild,
}

#[derive(Debug, Clone, PartialEq)]
struct Comparator {
    op: Op,
    major: u64,
    minor: Option<u64>,
    patch: Option<u64>,
    pre: String,
}

/// A version requirement: comparators joined by `,`, all of which must hold.
#[derive(Debug, Clone, PartialEq)]
pub struct Req {
    text: String,
    parts: Vec<Comparator>,
}

impl fmt::Display for Req {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        f.write_str(&self.text)
    }
}

impl Req {
    pub fn parse(text: &str) -> Result<Req, String> {
        let bad = || format!("`{text}` is not a version requirement like 1.2 or >=1.2, <2");
        let mut parts = Vec::new();
        let trimmed = text.trim();
        if trimmed == "*" || trimmed.is_empty() {
            return Ok(Req {
                text: "*".into(),
                parts,
            });
        }
        for piece in trimmed.split(',') {
            let piece = piece.trim();
            let (op, rest) = [
                (">=", Op::GreaterEq),
                ("<=", Op::LessEq),
                (">", Op::Greater),
                ("<", Op::Less),
                ("=", Op::Exact),
                ("~", Op::Tilde),
                ("^", Op::Caret),
            ]
            .iter()
            .find_map(|(s, op)| piece.strip_prefix(s).map(|r| (*op, r.trim())))
            .unwrap_or((Op::Caret, piece));
            let (nums, pre) = match rest.split_once('-') {
                Some((n, p)) => (n, p.to_string()),
                None => (rest, String::new()),
            };
            let mut it = nums.split('.');
            let mut num = |required: bool| -> Result<Option<u64>, String> {
                match it.next() {
                    None if !required => Ok(None),
                    Some("*" | "x" | "X") if !required => Ok(None),
                    Some(s) => s.parse::<u64>().map(Some).map_err(|_| bad()),
                    None => Err(bad()),
                }
            };
            let major = num(true)?.ok_or_else(bad)?;
            let minor = num(false)?;
            let patch = if minor.is_some() { num(false)? } else { None };
            if it.next().is_some() {
                return Err(bad());
            }
            let wild = rest.contains('*') || rest.contains('x') || rest.contains('X');
            let op = if wild && op == Op::Caret {
                Op::Wild
            } else {
                op
            };
            parts.push(Comparator {
                op,
                major,
                minor,
                patch,
                pre,
            });
        }
        Ok(Req {
            text: trimmed.to_string(),
            parts,
        })
    }

    /// The requirement that takes this version and every later one in its
    /// line: what `anvil add` writes for the newest version it found.
    pub fn caret(v: &Version) -> Req {
        Req::parse(&v.to_string()).unwrap()
    }

    pub fn matches(&self, v: &Version) -> bool {
        if !self.parts.iter().all(|c| c.matches(v)) {
            return false;
        }
        // A pre-release fits only a requirement that names one of the same
        // version, as Cargo has it: `^1.0.0` never picks `2.0.0-rc1`.
        v.pre.is_empty()
            || self.parts.iter().any(|c| {
                !c.pre.is_empty()
                    && c.major == v.major
                    && c.minor == Some(v.minor)
                    && c.patch == Some(v.patch)
            })
    }
}

impl Comparator {
    fn matches(&self, v: &Version) -> bool {
        let low = Version {
            major: self.major,
            minor: self.minor.unwrap_or(0),
            patch: self.patch.unwrap_or(0),
            pre: self.pre.clone(),
        };
        let (minor, patch) = (self.minor, self.patch);
        let below = |major: u64, minor: u64, patch: u64| {
            (v.major, v.minor, v.patch) < (major, minor, patch)
        };
        match self.op {
            Op::Exact | Op::Wild => {
                v.major == self.major
                    && minor.is_none_or(|m| v.minor == m)
                    && patch.is_none_or(|p| v.patch == p)
                    && (self.op == Op::Wild || patch.is_none() || v.pre == self.pre)
            }
            Op::Greater => match (minor, patch) {
                (None, _) => v.major > self.major,
                (Some(m), None) => (v.major, v.minor) > (self.major, m),
                _ => *v > low,
            },
            Op::GreaterEq => *v >= low,
            Op::Less => *v < low,
            Op::LessEq => match (minor, patch) {
                (None, _) => v.major <= self.major,
                (Some(m), None) => (v.major, v.minor) <= (self.major, m),
                _ => *v <= low,
            },
            Op::Tilde => {
                *v >= low
                    && match minor {
                        None => below(self.major + 1, 0, 0),
                        Some(m) => below(self.major, m + 1, 0),
                    }
            }
            Op::Caret => {
                *v >= low
                    && match (self.major, minor, patch) {
                        (0, None, _) => below(1, 0, 0),
                        (0, Some(0), None) => below(0, 1, 0),
                        (0, Some(0), Some(p)) => below(0, 0, p + 1),
                        (0, Some(m), _) => below(0, m + 1, 0),
                        (major, _, _) => below(major + 1, 0, 0),
                    }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fits(req: &str, v: &str) -> bool {
        Req::parse(req)
            .unwrap()
            .matches(&Version::parse(v).unwrap())
    }

    #[test]
    fn requirements() {
        assert!(fits("1.2.3", "1.9.0"));
        assert!(!fits("1.2.3", "2.0.0"));
        assert!(!fits("1.2.3", "1.2.2"));
        assert!(fits("0.3.1", "0.3.9"));
        assert!(!fits("0.3.1", "0.4.0"));
        assert!(fits("0.0.4", "0.0.4"));
        assert!(!fits("0.0.4", "0.0.5"));
        assert!(fits("=1.5.1", "1.5.1"));
        assert!(!fits("=1.5.1", "1.5.2"));
        assert!(fits(">=2.5.0, <4", "3.1.0"));
        assert!(!fits(">=2.5.0, <4", "4.1.0"));
        assert!(fits("~1.2", "1.2.7"));
        assert!(!fits("~1.2", "1.3.0"));
        assert!(fits("1.*", "1.8.0"));
        assert!(fits("*", "0.0.1"));
        assert!(!fits("1.0", "2.0.0-rc1"));
        assert!(fits("0.5.0-rc7", "0.5.0-rc7"));
        assert!(!fits("0.5.0", "0.5.0-rc7"));
        assert!(Version::parse("0.5.0-rc.10").unwrap() > Version::parse("0.5.0-rc.9").unwrap());
        assert!(Version::parse("1.0.0").unwrap() > Version::parse("1.0.0-rc1").unwrap());
    }
}
