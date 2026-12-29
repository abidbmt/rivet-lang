//! The texture packs of a game's materials: what the pictures of each
//! `MaterialVariant` and `SurfaceAppearance` are called together on Roblox.
//!
//! A pack is an asset of its own (type 63), a few lines of XML that name the
//! pictures. A player's Roblox asks for the pack alone and never puts the
//! pictures together by itself: without one the ground is white and a shape
//! shows its color alone, "Failed to load MaterialService.Mud. PBR textures
//! may not be visible in game." (seen in the app on 2026-12-29). Studio makes
//! the packs of a place that is opened there, so nothing looks wrong in it.
//! A place built here goes to Roblox without Studio, so its packs are made
//! here: Open Cloud takes one as a file (tried 2026-12-29).

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::path::Path;

use crate::place::{Content, Dom, Instance, Value};

/// Its name in a saved place.
const PROP: &str = "TexturePackContent";

/// The pictures of a material, by the names a pack and a property have.
const MAPS: [(&str, &str); 5] = [
    ("color", "ColorMap"),
    ("normal", "NormalMap"),
    ("metalness", "MetalnessMap"),
    ("roughness", "RoughnessMap"),
    ("emissive", "EmissiveMask"),
];

/// What one pack says. Two materials with the same pictures share it.
#[derive(Clone, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct Pack {
    /// Of a `MaterialVariant`, which repeats over a surface, or of a
    /// `SurfaceAppearance`, which lies on a shape once.
    pub repeats: bool,
    /// `Enum.AlphaMode`, as its number.
    pub alpha: u32,
    /// In the order of `MAPS`.
    pub maps: [Option<u64>; 5],
}

impl Pack {
    /// The pack an instance needs; `None` when it has one, shows no picture,
    /// or shows one that is only on this computer.
    fn of(inst: &Instance) -> Option<Pack> {
        let repeats = match inst.class.as_str() {
            "MaterialVariant" | "TerrainDetail" => true,
            "SurfaceAppearance" => false,
            _ => return None,
        };
        let text = |name: &str| match inst.get(name)? {
            Value::String(s) | Value::Content(Content::Uri(s)) if !s.is_empty() => {
                Some(String::from_utf8_lossy(s).into_owned())
            }
            _ => None,
        };
        if text(PROP).or_else(|| text("TexturePack")).is_some() {
            return None;
        }
        let mut maps = [None; 5];
        for (slot, (_, prop)) in maps.iter_mut().zip(MAPS) {
            if let Some(address) = text(&format!("{prop}Content")).or_else(|| text(prop)) {
                *slot = Some(super::pasted(&address)?.0);
            }
        }
        maps.iter().any(Option::is_some).then_some(())?;
        let alpha = match inst.get("AlphaMode") {
            Some(Value::Enum(n)) => *n,
            // Roblox's own for each: Opaque and Overlay.
            _ if repeats => 3,
            _ => 0,
        };
        Some(Pack {
            repeats,
            alpha,
            maps,
        })
    }

    /// The file, byte for byte as Studio writes it for the same pictures.
    pub fn file(&self) -> String {
        let (usage, tiling) = match self.repeats {
            true => ("<usage version=\"1\">3</usage>", 1),
            false => ("<usage>0</usage>", 0),
        };
        let mut out = format!(
            "<roblox>\n  <texturepack_version>2</texturepack_version>\n  \
             <propset_version>2</propset_version>\n  {usage}\n  \
             <alphamode>{}</alphamode>\n  <tiling>{tiling}</tiling>\n",
            self.alpha
        );
        for (id, (name, _)) in self.maps.iter().zip(MAPS) {
            if let Some(id) = id {
                out.push_str(&format!("  <{name}>{id}</{name}>\n"));
            }
        }
        out + "</roblox>"
    }

    /// Its lines in `assets.lock`.
    pub fn lines(&self) -> String {
        let mut out = format!(
            "of = \"{}\"\nalpha = {}\n",
            if self.repeats { MATERIAL } else { SURFACE },
            self.alpha
        );
        for (id, (name, _)) in self.maps.iter().zip(MAPS) {
            if let Some(id) = id {
                out.push_str(&format!("{name} = {id}\n"));
            }
        }
        out
    }

    /// Read from those lines.
    pub fn read(
        of: &str,
        alpha: u32,
        map: impl Fn(&str) -> Result<Option<u64>, String>,
    ) -> Result<Option<Pack>, String> {
        let repeats = match of {
            MATERIAL => true,
            SURFACE => false,
            _ => return Ok(None),
        };
        let mut maps = [None; 5];
        for (slot, (name, _)) in maps.iter_mut().zip(MAPS) {
            *slot = map(name)?;
        }
        Ok(Some(Pack {
            repeats,
            alpha,
            maps,
        }))
    }
}

const MATERIAL: &str = "material";
const SURFACE: &str = "surface";

/// What a `[[pack]]` of the lock holds.
pub const KEYS: [&str; 8] = [
    "id",
    "of",
    "alpha",
    "color",
    "normal",
    "metalness",
    "roughness",
    "emissive",
];

/// Writes the packs that are known into a place, and gives those that aren't,
/// each with the name of a material that needs it.
pub fn fill(dom: &mut Dom, known: &HashMap<Pack, u64>) -> BTreeMap<Pack, String> {
    let mut missing = BTreeMap::new();
    for inst in &mut dom.instances {
        let Some(pack) = Pack::of(inst) else { continue };
        match known.get(&pack) {
            Some(id) => inst.set(
                PROP,
                Value::Content(Content::Uri(format!("rbxassetid://{id}").into_bytes())),
            ),
            None => {
                let name = inst.name();
                missing.entry(pack).or_insert(name);
            }
        }
    }
    missing
}

/// Every pack that a file's instances need.
pub fn needed(dom: &Dom) -> BTreeSet<Pack> {
    dom.instances.iter().filter_map(Pack::of).collect()
}

/// Every pack that the game or one of its packages made.
pub fn known(dir: &Path) -> Result<HashMap<Pack, u64>, String> {
    let root = crate::project::root_of(dir)?;
    let installed = crate::packages::installed(&root)?;
    let mut out = super::lock::read(dir)?.packs;
    for kit in super::found::kits(dir, &root, &installed)? {
        for (pack, id) in super::lock::read(&dir.join(&kit.at))?.packs {
            out.entry(pack).or_insert(id);
        }
    }
    Ok(out)
}

/// What a build says of materials that have no pack.
pub fn warning(missing: &BTreeMap<Pack, String>) -> Option<String> {
    let name = missing.values().next()?;
    let (which, they) = match missing.len() {
        1 => (format!("the material `{name}` has"), "it"),
        n => (format!("{n} materials, `{name}` among them, have"), "they"),
    };
    Some(format!(
        "warning: {which} no texture pack yet, so {they} would be white for players, though not in Studio\n\
         \x20  help: `rivet assets <game> <place id>` makes it; `rivet publish` does too\n"
    ))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn surface(class: &str, pictures: &[(&str, &str)]) -> Instance {
        let mut inst = Instance::new(class, "Mud");
        for (prop, id) in pictures {
            inst.set(prop, Value::Content(Content::Uri(id.as_bytes().to_vec())));
        }
        inst
    }

    /// The packs that Studio made on 2026-12-29 of a surface (71479380309936,
    /// by a published model) and of a material (106640582928438).
    #[test]
    fn a_pack_says_what_studio_s_own_says() {
        let mut inst = surface(
            "SurfaceAppearance",
            &[
                ("ColorMapContent", "rbxassetid://78825810542134"),
                ("NormalMapContent", ""),
                ("RoughnessMapContent", "rbxassetid://101872661847370"),
                ("MetalnessMapContent", "rbxassetid://127605261779112"),
            ],
        );
        inst.set("AlphaMode", Value::Enum(1));
        assert_eq!(
            Pack::of(&inst).unwrap().file(),
            "<roblox>\n  <texturepack_version>2</texturepack_version>\n  <propset_version>2</propset_version>\n  <usage>0</usage>\n  <alphamode>1</alphamode>\n  <tiling>0</tiling>\n  <color>78825810542134</color>\n  <metalness>127605261779112</metalness>\n  <roughness>101872661847370</roughness>\n</roblox>"
        );
        let inst = surface(
            "MaterialVariant",
            &[
                ("ColorMap", "rbxassetid://83880542285834"),
                ("NormalMap", "rbxassetid://117797005468358"),
                ("RoughnessMap", "rbxassetid://124555455555814"),
            ],
        );
        assert_eq!(
            Pack::of(&inst).unwrap().file(),
            "<roblox>\n  <texturepack_version>2</texturepack_version>\n  <propset_version>2</propset_version>\n  <usage version=\"1\">3</usage>\n  <alphamode>3</alphamode>\n  <tiling>1</tiling>\n  <color>83880542285834</color>\n  <normal>117797005468358</normal>\n  <roughness>124555455555814</roughness>\n</roblox>"
        );
    }

    #[test]
    fn a_place_gets_the_packs_that_are_known() {
        let mut dom = Dom::default();
        dom.add(
            surface("MaterialVariant", &[("ColorMap", "rbxassetid://5")]),
            None,
        );
        dom.add(
            surface("SurfaceAppearance", &[("ColorMap", "rbxassetid://5")]),
            None,
        );
        // Nothing to pack, one that has its pack, and one of this computer's.
        dom.add(surface("MaterialVariant", &[]), None);
        let has = [
            ("ColorMap", "rbxassetid://5"),
            ("TexturePack", "rbxassetid://9"),
        ];
        dom.add(surface("MaterialVariant", &has), None);
        let here = [("ColorMap", "rbxasset://rivet/farm/mud.png")];
        dom.add(surface("SurfaceAppearance", &here), None);
        assert_eq!(needed(&dom).len(), 2);
        let material = Pack::of(&dom.instances[0]).unwrap();
        let missing = fill(&mut dom, &HashMap::from([(material, 77)]));
        assert_eq!(missing.values().collect::<Vec<_>>(), ["Mud"]);
        assert!(!missing.keys().next().unwrap().repeats);
        let of = |i: usize| dom.instances[i].get(PROP).cloned();
        let pack = Value::Content(Content::Uri(b"rbxassetid://77".to_vec()));
        assert_eq!(of(0), Some(pack));
        assert_eq!((of(1), of(2), of(4)), (None, None, None));
        assert!(
            warning(&missing)
                .unwrap()
                .contains("the material `Mud` has no")
        );
        assert_eq!(warning(&BTreeMap::new()), None);
    }
}
