//! Developer products through Open Cloud: `rivet products` and `rivet
//! publish` make each product a game declares, `@product("250 coins",
//! robux: 25)`, in a Roblox game, and keep its id in rivet.lock, where the
//! build reads it.
//!
//! A product is found by the id rivet.lock holds for that game, or else by
//! its name among the game's products, so one made by hand on Creator Hub is
//! taken up rather than made again. One found whose name, price or
//! description differs from the code is changed to match, and put on sale.
//! One rivet.lock names that the code no longer declares is taken off sale,
//! never removed (Open Cloud can't remove one), and nothing else in the game
//! is touched.
//!
//! Reference: `openapi.json` in github.com/Roblox/creator-docs, read
//! 2026-12-15 (Developer products v2, Beta: List, Create and Update).

use std::path::Path;

use crate::cloud::{self, Body, Part};
use crate::json::Json;
use crate::packages::{Lock, LockedProducts};
use crate::typed::Product;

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
                    "List gave a developer product Rivet can't read: {}",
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
/// `universe`, and writes their ids into rivet.lock. Says what it did on
/// `log`, one line a product it made or changed.
pub fn sync(dir: &Path, universe: u64, log: &mut dyn FnMut(&str)) -> Result<(), String> {
    crate::packages::install(dir, log)?;
    let file = crate::project::load(dir)?;
    let declared = crate::products(&file).map_err(|d| crate::diag::render_all(&d, &file))?;
    let mut lock = Lock::read(dir)?.unwrap_or_default();
    let before = lock.products.clone();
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
    lock.products = (!ids.is_empty()).then_some(LockedProducts {
        game: universe,
        ids,
    });
    if lock.products != before {
        lock.write(dir)?;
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
