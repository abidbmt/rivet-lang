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
//!
//! How far two pictures are apart says something of the drawer only if both show one moment: a soldier who took a step
//! meanwhile counts as a fault. So there is a number only with the line `Moment: the same`, which is true of what
//! `tools/still.py` took, and only for pictures of the same size: every dot against its own.

use crate::fit::Real;
use crate::words::Words;
use image::{RgbaImage, imageops};
use std::collections::HashMap;

const HIGH: u32 = 540;
const LINE: u32 = 30;
const GAP: u32 = 4;
/// Rows of the sheet.
const SHOWN: usize = 6;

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

/// How far two pictures of one size lie apart, in hundredths of the way from black to white: dot by dot, and once more as
/// small as a stamp, where only light and color are left.
fn apart(ours: &RgbaImage, real: &RgbaImage) -> (f32, f32) {
    let sum: u64 = ours.pixels().zip(real.pixels()).fold(0, |sum, (a, b)| {
        sum + (0..3).map(|k| a[k].abs_diff(b[k]) as u64).sum::<u64>()
    });
    let dots = ours.width() as u64 * ours.height() as u64 * 3;
    (
        (sum as f64 / dots.max(1) as f64 / 2.55) as f32,
        Real::of(real, "", "").far(ours) / 2.55,
    )
}

/// Where they lie apart, four times as bright as it is.
fn differs(ours: &RgbaImage, real: &RgbaImage) -> RgbaImage {
    RgbaImage::from_fn(ours.width(), ours.height(), |x, y| {
        let (a, b) = (ours.get_pixel(x, y), real.get_pixel(x, y));
        let [r, g, b] = [0, 1, 2].map(|k| a[k].abs_diff(b[k]).saturating_mul(4));
        image::Rgba([r, g, b, 255])
    })
}

/// What a thing adds to how far two pictures are apart.
#[derive(Default)]
struct Adds {
    dots: u64,
    off: u64,
    mine: [u64; 3],
    theirs: [u64; 3],
}

/// Whose the difference is, those that add the most first: `whose` has a number for each dot, and `names` what the numbers
/// from 1 on are. The same shape in several cuts, `Wall|1` and `Wall|2`, is one thing.
fn blamed(ours: &RgbaImage, real: &RgbaImage, whose: &[u32], names: &str) -> Vec<(String, Adds)> {
    let names: Vec<String> = std::iter::once("the sky")
        .chain(names.lines())
        .map(|name| {
            let cut = |word: &str| match word.rsplit_once('|') {
                Some((shape, n)) if n.parse::<u32>().is_ok() => shape.to_string(),
                _ => word.to_string(),
            };
            name.split(' ').map(cut).collect::<Vec<_>>().join(" ")
        })
        .collect();
    let mut all: HashMap<&str, Adds> = HashMap::new();
    for ((a, b), n) in ours.pixels().zip(real.pixels()).zip(whose) {
        let name = names.get(*n as usize).map_or("?", |n| n.as_str());
        let one = all.entry(name).or_default();
        one.dots += 1;
        for k in 0..3 {
            one.off += a[k].abs_diff(b[k]) as u64;
            one.mine[k] += a[k] as u64;
            one.theirs[k] += b[k] as u64;
        }
    }
    let mut all: Vec<_> = all.into_iter().map(|(n, a)| (n.to_string(), a)).collect();
    all.sort_by_key(|(name, a)| (std::cmp::Reverse(a.off), name.clone()));
    all
}

/// The same as lines to read, for a picture that was drawn with `LOOK_WHOSE=1`.
fn blame(folder: &str, name: &str, ours: &RgbaImage, real: &RgbaImage) -> Option<String> {
    let whose = std::fs::read(format!("{folder}/{name}.whose")).ok()?;
    let names = std::fs::read_to_string(format!("{folder}/{name}.whose.txt")).ok()?;
    let numbers = whose.as_chunks::<4>().0.iter();
    let whose: Vec<u32> = numbers.map(|b| u32::from_le_bytes(*b)).collect();
    let all = ours.width() as f32 * ours.height() as f32;
    let line = |(name, a): &(String, Adds)| {
        let dots = a.dots as f32;
        let mean = |sum: [u64; 3]| sum.map(|v| format!("{:.0}", v as f32 / dots)).join(" ");
        format!(
            "  {:.2} of it: {name}, {:.1} % of the picture, {:.2} % off, {} here and {} there\n",
            a.off as f32 / all / 3. / 2.55,
            dots / all * 100.,
            a.off as f32 / dots / 3. / 2.55,
            mean(a.mine),
            mean(a.theirs)
        )
    };
    let blamed = blamed(ours, real, &whose, &names);
    Some(blamed.iter().take(10).map(line).collect())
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
    let from = std::fs::read_to_string(format!("{real}/from.txt")).unwrap_or_default();
    let same = from.lines().any(|l| l.trim() == "Moment: the same");
    let mut all = vec![];
    for name in names {
        let (mine, theirs) = (picture(ours, &name)?, picture(real, &name)?);
        if same && mine.dimensions() == theirs.dimensions() {
            let (dots, light) = apart(&mine, &theirs);
            println!("{name}: {dots:.2} % off dot by dot, {light:.2} % in light and color");
            print!("{}", blame(ours, &name, &mine, &theirs).unwrap_or_default());
            all.push((dots, name, vec![differs(&mine, &theirs), theirs, mine]));
            continue;
        }
        println!(
            "{name}: no number, since {}",
            if same {
                "the two aren't of one size"
            } else {
                "from.txt doesn't say `Moment: the same`"
            }
        );
        // Both as wide as the narrower of the two.
        let (a, b) = (mine.dimensions(), theirs.dimensions());
        let least = if a.0 * b.1 < b.0 * a.1 { a } else { b };
        let both = [&theirs, &mine].map(|p| middle(p, least.0, least.1));
        all.push((0., name, both.to_vec()));
    }
    // Of many, those that are off the most.
    all.sort_by(|a, b| b.0.total_cmp(&a.0));
    all.truncate(SHOWN);
    let wide = |p: &RgbaImage| HIGH * p.width() / p.height();
    let small = |p| imageops::resize(p, wide(p), HIGH, imageops::FilterType::Triangle);
    let mut rows = vec![];
    let mut names = vec![];
    for (_, name, pictures) in &all {
        names.push(name);
        rows.push(pictures.iter().rev().map(small).collect::<Vec<_>>());
    }
    let wide = rows.iter().map(|r| r[0].width()).max().unwrap_or(0);
    let across = rows.iter().map(|r| r.len() as u32).max().unwrap_or(0);
    let mut sheet = RgbaImage::from_pixel(
        (wide + GAP) * across - GAP,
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
                "where they differ, four times as bright".into(),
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
    fn a_difference_is_laid_at_the_right_door() {
        let dot = |c: u8| image::Rgba([c, c, c, 255]);
        let ours = RgbaImage::from_fn(4, 1, |x, _| dot(if x == 3 { 0 } else { 100 }));
        let real = RgbaImage::from_fn(4, 1, |x, _| dot([100, 110, 130, 0][x as usize]));
        let all = blamed(
            &ours,
            &real,
            &[0, 1, 2, 2],
            "Kit/a|Wall|1 Stone\nKit/a|Wall|2 Stone",
        );
        let [(wall, a), (sky, b)] = &all[..] else {
            panic!("two things, since the cuts of the wall are one");
        };
        assert_eq!((wall.as_str(), a.dots, a.off), ("Kit/a|Wall Stone", 3, 120));
        assert_eq!((sky.as_str(), b.dots, b.off), ("the sky", 1, 0));
    }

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
    fn every_dot_counts() {
        // Black and white dots by turns, against the same moved by one: as far apart as can be, and alike from afar.
        let dots = |by: u32| {
            RgbaImage::from_fn(1200, 670, |x, _| {
                let light = if (x + by).is_multiple_of(2) { 255 } else { 0 };
                image::Rgba([light, light, light, 255])
            })
        };
        let (dots_apart, light) = apart(&dots(0), &dots(1));
        assert_eq!(dots_apart, 100.);
        assert!(light < 1., "{light}");
        assert_eq!(apart(&dots(0), &dots(0)), (0., 0.));
        assert_eq!(differs(&dots(0), &dots(1)).get_pixel(5, 5).0, [255; 4]);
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
