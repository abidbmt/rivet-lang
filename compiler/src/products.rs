//! Developer products through Open Cloud: `anvil products` and `anvil
//! publish` make each product a game declares, `@product("250 coins",
//! robux: 25)`, in a Roblox game, and keep its id in the game's
//! `products.lock`, where the build reads it, as `assets.lock` keeps the ids
//! of uploaded files:
//!
//! ```toml
//! game = 10787179085
//!
//! [products]
//! "250 coins" = 3746135600
//! ```
//!
//! A product is found by the id the lock holds for that game, or else by
//! its name among the game's products, so one made by hand on Creator Hub is
//! taken up rather than made again. One found whose name, price or
//! description differs from the code is changed to match, and put on sale.
//! One the lock names that the code no longer declares is taken off sale,
//! never removed (Open Cloud can't remove one), and nothing else in the game
//! is touched.
//!
//! Reference: `openapi.json` in github.com/Roblox/creator-docs, read
//! 2026-12-15 (Developer products v2, Beta: List, Create and Update).

use std::path::Path;

use crate::cloud::{self, Body, Part};
use crate::json::Json;
use crate::packages::toml;
use crate::typed::Product;

/// The file beside `anvil.toml` that keeps the ids.
pub const LOCK: &str = "products.lock";

/// The products made in one Roblox game, by the name players see.
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Locked {
    pub game: u64,
    pub ids: Vec<(String, u64)>,
}

/// The lock, or `None` when there is none.
pub fn read(dir: &Path) -> Result<Option<Locked>, String> {
    let path = dir.join(LOCK);
    let Ok(text) = std::fs::read_to_string(&path) else {
        return Ok(None);
    };
    let at = |e: String| format!("{}: {e}", path.display());
    let whole = |v: &toml::Val| match v {
        toml::Val::Num(n) => n.parse::<u64>().ok(),
        _ => None,
    };
    let mut locked = Locked::default();
    for t in toml::parse(&text).map_err(at)? {
        match (t.name.as_str(), t.array) {
            ("", false) => {
                for (k, v, line) in &t.entries {
                    match (k.as_str(), whole(v)) {
                        ("game", Some(g)) => locked.game = g,
                        _ => {
                            return Err(at(format!(
                                "line {line}: products.lock begins with `game = <game id>`"
                            )));
                        }
                    }
                }
            }
            ("products", false) => {
                for (k, v, line) in &t.entries {
                    let id = whole(v).ok_or_else(|| {
                        at(format!(
                            "line {line}: `{k}` takes the product's id, a whole number"
                        ))
                    })?;
                    locked.ids.push((k.clone(), id));
                }
            }
            (name, _) => {
                return Err(at(format!(
                    "line {}: `[{name}]` is not a table products.lock has",
                    t.line
                )));
            }
        }
    }
    if locked.game == 0 {
        return Err(at("it names no game: `game = <game id>`".into()));
    }
    Ok(Some(locked))
}

fn write(dir: &Path, locked: Option<&Locked>) -> Result<(), String> {
    let path = dir.join(LOCK);
    let Some(locked) = locked else {
        return match std::fs::remove_file(&path) {
            Err(e) if e.kind() != std::io::ErrorKind::NotFound => {
                Err(format!("{}: {e}", path.display()))
            }
            _ => Ok(()),
        };
    };
    let mut out = String::from(
        "# Written by anvil: each developer product, by the name players see, and its id in the game. Keep it beside anvil.toml.\n\n",
    );
    out.push_str(&format!("game = {}\n\n[products]\n", locked.game));
    for (name, id) in &locked.ids {
        out.push_str(&format!("{} = {id}\n", toml::key(name)));
    }
    std::fs::write(&path, out).map_err(|e| format!("{}: {e}", path.display()))
}

const READ: &str = "developer-product:read";
const WRITE: &str = "developer-product:write";

/// A product as the game on Roblox has it.
#[derive(Debug, Clone, PartialEq)]
struct OnRoblox {
    id: u64,
    name: String,
    description: String,
    robux: Option<u64>,
    for_sale: bool,
    immutable: bool,
}

impl OnRoblox {
    fn read(j: &Json) -> Option<OnRoblox> {
        Some(OnRoblox {
            id: cloud::number(j.get("productId"))?,
            name: j.get_str("name")?.to_string(),
            description: j.get_str("description").unwrap_or("").to_string(),
            robux: cloud::number(j.at("priceInformation").get("defaultPriceInRobux")),
            for_sale: matches!(j.get("isForSale"), Some(Json::Bool(true))),
            immutable: matches!(j.get("isImmutable"), Some(Json::Bool(true))),
        })
    }
}

/// Every developer product of a game, through List.
fn list(universe: u64) -> Result<Vec<OnRoblox>, String> {
    let mut out = Vec::new();
    let mut token = String::new();
    loop {
        let mut path = format!(
            "/developer-products/v2/universes/{universe}/developer-products/creator?pageSize=50"
        );
        if !token.is_empty() {
            path.push_str(&format!("&pageToken={token}"));
        }
        let page = cloud::call("GET", &path, &Body::None, READ)?;
        for p in page.at("developerProducts").arr() {
            out.push(OnRoblox::read(p).ok_or_else(|| {
                format!(
                    "List gave a developer product Anvil can't read: {}",
                    p.write()
                )
            })?);
        }
        match page.get_str("nextPageToken") {
            Some(t) if !t.is_empty() => token = t.to_string(),
            _ => return Ok(out),
        }
    }
}

/// Makes the game's products match what `dir`'s code declares in the game
/// `universe`, and writes their ids into products.lock. Says what it did on
/// `log`, one line a product it made or changed.
pub fn sync(dir: &Path, universe: u64, log: &mut dyn FnMut(&str)) -> Result<(), String> {
    crate::packages::install(dir, log)?;
    let file = crate::project::load(dir)?;
    let declared = crate::products(&file).map_err(|d| crate::diag::render_all(&d, &file))?;
    let before = read(dir)?;
    if declared.is_empty() && before.is_none() {
        return Ok(());
    }
    let known: Vec<(String, u64)> = before
        .iter()
        .filter(|p| p.game == universe)
        .flat_map(|p| p.ids.clone())
        .collect();
    let mut there = list(universe)?;
    let mut ids = Vec::new();
    for want in &declared {
        let held = known
            .iter()
            .find(|(n, _)| *n == want.name)
            .map(|(_, id)| *id);
        let found = held
            .and_then(|id| there.iter().position(|p| p.id == id))
            .or_else(|| there.iter().position(|p| p.name == want.name));
        let id = match found {
            None => {
                let id = create(universe, want)?;
                log(&format!(
                    "made \"{}\" for {} Robux: product {id}",
                    want.name, want.robux
                ));
                id
            }
            Some(i) => {
                let have = there.remove(i);
                let differs = have.name != want.name
                    || have.robux != Some(want.robux)
                    || have.description != want.description
                    || !have.for_sale;
                if differs {
                    if have.immutable {
                        return Err(format!(
                            "product {} (\"{}\") can't be changed on Roblox, and the code asks for \"{}\" for {} Robux",
                            have.id, have.name, want.name, want.robux
                        ));
                    }
                    update(universe, have.id, want)?;
                    log(&format!(
                        "changed product {} to \"{}\" for {} Robux",
                        have.id, want.name, want.robux
                    ));
                }
                have.id
            }
        };
        ids.push((want.name.clone(), id));
    }
    // What the game sold before and the code no longer declares.
    for (name, id) in &known {
        if ids.iter().any(|(_, i)| i == id) {
            continue;
        }
        if let Some(p) = there.iter().find(|p| p.id == *id && p.for_sale) {
            cloud::call(
                "PATCH",
                &format!(
                    "/developer-products/v2/universes/{universe}/developer-products/{}",
                    p.id
                ),
                &Body::Form(vec![("isForSale", Part::Text("false".into()))]),
                WRITE,
            )?;
            log(&format!(
                "took \"{name}\" off sale: product {id}, which the code no longer sells"
            ));
        }
    }
    let after = (!ids.is_empty()).then_some(Locked {
        game: universe,
        ids,
    });
    if after != before {
        write(dir, after.as_ref())?;
    }
    Ok(())
}

/// A product's fields as Create and Update take them.
fn form(want: &Product) -> Vec<(&'static str, Part<'static>)> {
    vec![
        ("name", Part::Text(want.name.clone())),
        ("description", Part::Text(want.description.clone())),
        ("price", Part::Text(want.robux.to_string())),
        ("isForSale", Part::Text("true".into())),
    ]
}

fn create(universe: u64, want: &Product) -> Result<u64, String> {
    let made = cloud::call(
        "POST",
        &format!("/developer-products/v2/universes/{universe}/developer-products"),
        &Body::Form(form(want)),
        WRITE,
    )?;
    cloud::number(made.get("productId"))
        .ok_or_else(|| format!("Create gave no product id: {}", made.write()))
}

fn update(universe: u64, id: u64, want: &Product) -> Result<(), String> {
    cloud::call(
        "PATCH",
        &format!("/developer-products/v2/universes/{universe}/developer-products/{id}"),
        &Body::Form(form(want)),
        WRITE,
    )
    .map(|_| ())
}
