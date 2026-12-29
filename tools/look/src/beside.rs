//! Ours beside Roblox's own picture of the same view, and under them what each was made with.
//!
//! Headless Studio lights and places some things otherwise than Studio with its window does, and a picture of either
//! looks like "Studio" a week later. So Roblox's pictures lie in a folder with a `from.txt`, and without it none is used:
//!
//! ```text
//! Program: Roblox Studio 0.752.0.7521760
//! Window: yes, 2195 x 794
//! Level: 21
//! Betas: 27 of 32 on
//! ```
//!
//! A picture there has the name of ours, and `hidden.txt` says what lies over it (`fit.rs`).

use crate::fit::Real;
use crate::words::Words;
use image::{RgbaImage, imageops};

const HIGH: u32 = 540;
const LINE: u32 = 30;
const GAP: u32 = 4;

/// What Roblox's pictures in a folder were made with, in a line, or why they may not be used.
pub fn made_with(folder: &str) -> Result<String, String> {
    let path = format!("{folder}/from.txt");
    let text = std::fs::read_to_string(&path).map_err(|_| {
        format!("{path} is missing. It says what made these pictures: Program, Window, Level and Betas, a line each.")
    })?;
    made(&text).map_err(|why| format!("{path}: {why}"))
}

fn made(text: &str) -> Result<String, String> {
    let said = |what: &str| {
        let line = text
            .lines()
            .find_map(|l| l.strip_prefix(what)?.strip_prefix(':'));
        let line = line.map(str::trim).filter(|l| !l.is_empty());
        line.ok_or_else(|| format!("it has no line `{what}: …`."))
    };
    let (program, window, level, betas) = (
        said("Program")?,
        said("Window")?,
        said("Level")?,
        said("Betas")?,
    );
    if program.to_lowercase().contains("headless") || !window.starts_with("yes") {
        return Err(format!(
            "{program}, window: {window}. Headless Studio isn't what a player sees: take them from Studio with its \
             window, or from the Roblox app."
        ));
    }
    let window = window
        .trim_start_matches("yes")
        .trim_start_matches([',', ' ']);
    let window = if window.is_empty() {
        String::new()
    } else {
        format!(", {window}")
    };
    Ok(format!(
        "{program}, with its window{window}, graphics level {level}, beta features: {betas}"
    ))
}

/// The picture of a view in a folder, whichever kind of file it is.
pub fn picture(folder: &str, name: &str) -> Result<RgbaImage, String> {
    let path = ["jpg", "png"].map(|kind| format!("{folder}/{name}.{kind}"));
    let path = path.iter().find(|p| std::path::Path::new(p).exists());
    let path = path.ok_or_else(|| format!("{folder} has no picture {name}.jpg or {name}.png"))?;
    Ok(image::open(path)
        .map_err(|e| format!("{path}: {e}"))?
        .to_rgba8())
}

/// The middle of a picture, as wide for its height as asked. How far a camera sees is given for the height, so the
/// middle of a wide window is what a narrower one shows.
pub fn middle(of: &RgbaImage, wide: u32, high: u32) -> RgbaImage {
    let (w, h) = of.dimensions();
    let keep = (w as u64).min(h as u64 * wide as u64 / high as u64) as u32;
    imageops::crop_imm(of, (w - keep) / 2, 0, keep, h).to_image()
}

/// Lays every picture of `ours` that `real` has too beside it, and says how far they are from each other.
pub fn beside(ours: &str, real: &str, out: &str) -> Result<(), String> {
    let with = made_with(real)?;
    let hidden = std::fs::read_to_string(format!("{real}/hidden.txt")).unwrap_or_default();
    let mut names: Vec<String> = std::fs::read_dir(ours)
        .map_err(|e| format!("{ours}: {e}"))?
        .filter_map(|f| f.ok()?.path().file_stem()?.to_str().map(str::to_string))
        .filter(|name| picture(real, name).is_ok())
        .collect();
    names.sort_by_key(|n| (n.len(), n.clone()));
    names.dedup();
    if names.is_empty() {
        return Err(format!(
            "No picture in {ours} has the name of one in {real}"
        ));
    }
    let mut rows = vec![];
    for name in &names {
        let (mine, theirs) = (picture(ours, name)?, picture(real, name)?);
        // Both as wide as the narrower of the two.
        let (a, b) = (mine.dimensions(), theirs.dimensions());
        let least = if a.0 * b.1 < b.0 * a.1 { a } else { b };
        let (mine, theirs) = (
            middle(&mine, least.0, least.1),
            middle(&theirs, least.0, least.1),
        );
        println!(
            "{name} is off by {:.2}",
            Real::of(&theirs, name, &hidden).far(&mine)
        );
        let wide = HIGH * least.0 / least.1;
        rows.push(
            [mine, theirs]
                .map(|p| imageops::resize(&p, wide, HIGH, imageops::FilterType::Triangle)),
        );
    }
    let wide = rows.iter().map(|r| r[0].width()).max().unwrap_or(0);
    let mut sheet = RgbaImage::from_pixel(
        wide * 2 + GAP,
        rows.len() as u32 * (HIGH + LINE),
        image::Rgba([16, 16, 18, 255]),
    );
    let mut says = String::new();
    for (i, row) in rows.iter().enumerate() {
        let top = i as u32 * (HIGH + LINE);
        for (k, p) in row.iter().enumerate() {
            let left = k as u32 * (wide + GAP);
            imageops::replace(&mut sheet, p, left as i64, top as i64);
            let line = [
                format!("{}: ours, drawn by tools/look without Roblox", names[i]),
                with.clone(),
            ];
            let (x, y) = (left + 10, top + HIGH + 20);
            says += &format!(
                "<text x=\"{x}\" y=\"{y}\">{}</text>",
                line[k].replace('&', "&amp;").replace('<', "&lt;")
            );
        }
    }
    let (w, h) = sheet.dimensions();
    let svg = format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{w}\" height=\"{h}\"><g font-family=\"Figtree\" \
         font-size=\"15\" fill=\"#ddd\">{says}</g></svg>"
    );
    Words::new().write(&mut sheet, &svg)?;
    let sheet = image::DynamicImage::ImageRgba8(sheet).to_rgb8();
    sheet.save(out).map_err(|e| format!("{out}: {e}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    const GOOD: &str = "Program: Roblox Studio 0.752.0.7521760\nWindow: yes, 2195 x 794\nLevel: 21\nBetas: 27 of 32 on\n";

    #[test]
    fn a_picture_says_what_made_it() {
        assert_eq!(
            made(GOOD).unwrap(),
            "Roblox Studio 0.752.0.7521760, with its window, 2195 x 794, graphics level 21, beta features: 27 of 32 on"
        );
        for line in GOOD.lines() {
            let what = line.split(':').next().unwrap();
            let why = made(&GOOD.replace(line, "")).unwrap_err();
            assert_eq!(why, format!("it has no line `{what}: …`."));
        }
    }

    #[test]
    fn headless_studio_is_refused() {
        for (was, is) in [
            ("yes, 2195 x 794", "no"),
            ("Roblox Studio", "Headless Studio"),
            ("yes", "none, headless"),
        ] {
            assert!(
                made(&GOOD.replace(was, is))
                    .unwrap_err()
                    .contains("isn't what a player sees")
            );
        }
    }

    #[test]
    fn the_middle_of_a_wide_window_is_what_a_narrower_one_shows() {
        let mut wide = RgbaImage::new(2195, 794);
        wide.put_pixel(2195 / 2, 0, image::Rgba([255; 4]));
        let middle = middle(&wide, 1920, 1080);
        assert_eq!(middle.dimensions(), (1411, 794));
        assert!((704..=706).any(|x| middle.get_pixel(x, 0).0 == [255; 4]));
    }
}
