//! What only Studio has. Roblox gives a new class or property to Studio
//! first, as a beta feature a developer turns on, and to players months
//! later. Its API lists both alike, so a game that uses one is fine wherever
//! its developer looks, and lacks it for everyone who plays. The list is
//! `roblox/studio-only.txt`, which the daily watch keeps.

use std::sync::OnceLock;

use super::{Lint, Linter};
use crate::source::Span;
use crate::typed::*;

const STUDIO_ONLY: &str = include_str!("../../roblox/studio-only.txt");

/// A class, a property, or a property set to one item of its enum, that only
/// Studio has.
struct Only {
    class: &'static str,
    prop: Option<&'static str>,
    item: Option<&'static str>,
    /// Its beta feature's name in Studio, and Roblox's post about it.
    beta: &'static str,
    post: &'static str,
    /// What to write today, where Rivet has something.
    instead: Option<&'static str>,
}

fn listed() -> &'static [Only] {
    static LISTED: OnceLock<Vec<Only>> = OnceLock::new();
    LISTED.get_or_init(|| {
        let mut out: Vec<Only> = Vec::new();
        let (mut beta, mut post, mut first) = ("", "", 0);

        for line in STUDIO_ONLY.lines().filter(|l| !l.starts_with("--")) {
            let (word, rest) = line.trim().split_once(' ').unwrap_or_default();
            let mut add = |class, prop, item| {
                out.push(Only {
                    class,
                    prop,
                    item,
                    beta,
                    post,
                    instead: None,
                });
            };

            match word {
                "beta" => {
                    let mut parts = rest.split(" | ");
                    beta = parts.next().unwrap_or_default();
                    post = parts.next().unwrap_or_default();
                    first = out.len();
                }
                "class" => add(rest, None, None),
                "prop" => {
                    let (name, item) = match rest.split_once(' ') {
                        Some((name, item)) => (name, Some(item)),
                        None => (rest, None),
                    };
                    let (class, prop) = name.split_once('.').unwrap_or_default();
                    add(class, Some(prop), item);
                }
                "instead" => {
                    for o in &mut out[first..] {
                        o.instead = Some(rest);
                    }
                }
                _ => {}
            }
        }

        out
    })
}

impl<'a> Linter<'a> {
    /// Each Instance made and each property set that a player's Roblox lacks.
    /// A plugin runs in Studio, so nothing is said of one.
    pub(super) fn studio_only(&mut self) {
        if self.file.api().is_some_and(|a| a.plugin) {
            return;
        }

        let p = self.p;

        for x in &p.exprs {
            if let TExprKind::NewInstance(class, props) = &x.kind {
                if let Some(only) = listed()
                    .iter()
                    .find(|o| o.class == class && o.prop.is_none())
                {
                    // The class's name alone, not the whole tree in it.
                    let end = x.span.start + class.len() as u32;
                    self.only_in_studio(&format!("`{class}`"), only, Span { end, ..x.span });
                }

                for (name, value) in props {
                    self.studio_prop(class, name, *value, p.expr(*value).span);
                }
            }
        }

        for &b in self.blocks().iter() {
            for s in &b.stmts {
                if let TStmt::Assign {
                    place: Place::Field(object, name),
                    value,
                    span,
                } = s
                    && let Some(class) = p.types.class_of(p.expr(*object).ty)
                {
                    let class = &crate::roblox::api().classes[class as usize].name;
                    self.studio_prop(class, name, *value, *span);
                }
            }
        }
    }

    fn studio_prop(&mut self, class: &str, name: &str, value: TExprId, at: Span) {
        let value = &self.p.expr(value).kind;
        let api = crate::roblox::api();
        let is = |ancestor: &str| match (api.class(class), api.class(ancestor)) {
            (Some(c), Some(a)) => api.is_a(c, a),
            _ => false,
        };
        let only = listed().iter().find(|o| {
            o.prop == Some(name)
                && is(o.class)
                && match o.item {
                    Some(item) => matches!(value, TExprKind::EnumItem(_, i) if i == item),
                    None => !matches!(value, TExprKind::Bool(false)),
                }
        });

        if let Some(only) = only {
            let what = match only.item {
                Some(item) => format!("`{name}` set to `.{item}`"),
                None => format!("`{name}`"),
            };
            self.only_in_studio(&what, only, at);
        }
    }

    fn only_in_studio(&mut self, what: &str, only: &Only, at: Span) {
        let help = match only.instead {
            Some(instead) => instead.to_string(),
            None => format!(
                "leave it out until Roblox gives it to players: https://devforum.roblox.com/t/{}",
                only.post
            ),
        };
        self.warn(
            Lint::StudioOnly,
            at,
            format!(
                "{what} works only in Studio, with its beta \"{}\" on: players don't have it",
                only.beta
            ),
            &help,
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::roblox::{Member, base};

    /// Every line names something Roblox's API has, so a slip in the list
    /// can't make it say nothing.
    #[test]
    fn the_list_names_what_roblox_has() {
        assert!(listed().len() > 10);

        for o in listed() {
            let api = crate::roblox::plugin_base();
            let class = api
                .class(o.class)
                .unwrap_or_else(|| panic!("no class {}", o.class));
            assert!(o.post.parse::<u32>().is_ok(), "{}: post {}", o.beta, o.post);

            if let Some(prop) = o.prop {
                let Some((_, Member::Prop { .. })) = api.member(class, prop) else {
                    panic!("no property {}.{prop}", o.class);
                };
            }
        }
    }

    /// The warning passes over Rivet's framework, as every lint does, so the
    /// framework is held to the list here.
    #[test]
    fn the_framework_makes_nothing_only_studio_has() {
        let dir = concat!(env!("CARGO_MANIFEST_DIR"), "/../framework");

        for file in std::fs::read_dir(dir).unwrap() {
            let path = file.unwrap().path();
            if path.extension().is_none_or(|e| e != "rivet") {
                continue;
            }
            let text = std::fs::read_to_string(&path).unwrap();

            for o in listed().iter().filter(|o| o.prop.is_none()) {
                let made = format!("{}(", o.class);
                assert!(
                    !text.contains(&made),
                    "{} makes a {}",
                    path.display(),
                    o.class
                );
            }
        }
    }
}
