//! Draws a game from what was written down of a player's side, without Roblox and without a graphics card.
//!
//!     look <files> <record> <out folder> [<wide> <high> [<views>]]
//!
//! `files` says which shapes, materials and pictures the game has, and `record` is what `tools/watch/seen.luau` writes. It
//! may still be growing: each look that was asked for is drawn as soon as it is there, until the input is closed.
//!
//! `views` is for a record that is whole. A line of it is `<name> <second>`, and then nothing for the game's own camera, or
//! `<where from> <where to> [<how wide it sees>]`.
//!
//!     look beside <folder of ours> <folder of Roblox's> <out.jpg>
//!
//! lays the pictures of the same names beside each other (`beside.rs`).
//!
//!     look live <files> <folder of the game> <wide> <high> <luau> <what it is called with>...
//!
//! opens a window in which somebody plays it (`live.rs`, `tools/window.py`).

mod bent;
mod beside;
mod clock;
mod draw;
mod early;
mod fit;
mod flies;
mod hears;
mod height;
mod hidden;
mod live;
mod marked;
mod measured;
mod mirror;
mod over;
mod pack;
mod ribbons;
mod scene;
mod shapes;
mod skies;
mod stack;
mod start;
mod tune;
mod words;

use clock::Clock;
use draw::{Drawer, Drawn};
use scene::{Asked, Camera, Files, Placed, Record, Scene};
use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::mpsc::{Receiver, SyncSender, sync_channel};
use std::thread::JoinHandle;
use std::time::Instant;
use words::Words;

fn main() {
    let packed = match pack::unpacked() {
        Ok(None) => None,
        Ok(Some(folder)) if start::first() => Some(start::watched(&folder)),
        Ok(Some(folder)) => Some(live::packed(&folder)),
        Err(why) => Some(Err(why)),
    };
    let done = match packed {
        // Whoever started it by a click sees no console.
        Some(done) => done.inspect_err(|why| live::tell(why)),
        None => run(),
    };
    if let Err(why) = done {
        eprintln!("{why}");
        std::process::exit(1);
    }
}

struct View {
    name: String,
    second: f32,
    at: Vec<f32>,
}

fn views(text: &str) -> Vec<View> {
    text.lines()
        .filter(|l| !l.trim().is_empty() && !l.starts_with('#'))
        .map(|l| {
            let w: Vec<&str> = l.split_whitespace().collect();
            let n: Vec<f32> = w[1..].iter().filter_map(|v| v.parse().ok()).collect();
            View {
                name: w[0].into(),
                second: n.first().copied().unwrap_or(0.),
                at: n.get(1..).unwrap_or(&[]).to_vec(),
            }
        })
        .collect()
}

fn camera(view: &View, scene: &Scene) -> Camera {
    let own = scene.camera.unwrap_or(Camera {
        placed: Placed {
            at: glam::Vec3::Y * 10.,
            right: glam::Vec3::X,
            up: glam::Vec3::Y,
        },
        sees: 70.,
    });
    let [x, y, z, a, b, c, sees @ ..] = &view.at[..] else {
        return own;
    };
    let at = glam::Vec3::new(*x, *y, *z);
    let ahead = (glam::Vec3::new(*a, *b, *c) - at).normalize_or(-glam::Vec3::Z);
    let right = ahead.cross(glam::Vec3::Y).normalize_or(glam::Vec3::X);
    Camera {
        placed: Placed {
            at,
            right,
            up: right.cross(ahead),
        },
        sees: sees.first().copied().unwrap_or(own.sees),
    }
}

fn run() -> Result<(), String> {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if let [what, ours, real, out] = &args[..]
        && what == "beside"
    {
        return beside::beside(ours, real, out);
    }
    if args.first().is_some_and(|what| what == "live") {
        return live::live(&args[1..]);
    }
    let [files, record, out, size @ ..] = &args[..] else {
        return Err(
            "look <files> <record> <out folder> [<wide> <high> [<views> | <from> <to> <a second>]]"
                .into(),
        );
    };
    let wide: u32 = size.first().and_then(|v| v.parse().ok()).unwrap_or(1280);
    let high: u32 = size.get(1).and_then(|v| v.parse().ok()).unwrap_or(720);
    let begun = Instant::now();
    // Whoever writes the record closes our input when it is whole.
    let whole = Arc::new(AtomicBool::new(size.len() > 2));
    if size.len() < 3 {
        let whole = whole.clone();
        std::thread::spawn(move || {
            let _ = std::io::copy(&mut std::io::stdin(), &mut std::io::sink());
            whole.store(true, Ordering::Release);
        });
    }
    let files = Files::read(&std::fs::read_to_string(files).map_err(|e| format!("{files}: {e}"))?);
    let record = Record::open(record, whole).map_err(|e| format!("{record}: {e}"))?;
    let words = Arc::new(Words::new());
    let mut drawer = Drawer::new(&files, words.clone())?;
    for (name, _, _) in tune::Tune::ALL {
        let set = std::env::var(format!("LOOK_{}", name.to_uppercase()));
        if let Some(value) = set.ok().and_then(|v| v.parse().ok()) {
            drawer.tune.set(name, value);
        }
    }
    println!(
        "{} · ready after {:.1} s",
        drawer.driver,
        begun.elapsed().as_secs_f32()
    );
    std::fs::create_dir_all(out).map_err(|e| format!("{out}: {e}"))?;
    // One picture may wait here while the one before it is written down and the next one is drawn.
    let (gives, takes) = sync_channel(1);
    let to = out.clone();
    let mut studio = Studio {
        drawer,
        scene: Scene::default(),
        out: out.clone(),
        wide,
        high,
        gives,
        writes: std::thread::spawn(move || write_all(takes, &words, &to)),
    };
    let film = size.get(2..5).map(|f| [&f[0], &f[1], &f[2]]);
    let done = match (film, size.get(2)) {
        (Some([from, to, rate]), _) => {
            let n = |v: &str| v.parse::<f32>().map_err(|e| format!("{v}: {e}"));
            studio.film(record, n(from)?, n(to)?, n(rate)?)
        }
        (_, Some(list)) => studio.views(record, list),
        _ => studio.asked(record),
    };
    let Studio { gives, writes, .. } = studio;
    drop(gives);
    // What went wrong with the writing is why no more was drawn.
    writes.join().expect("the writer ends")?;
    done?;
    println!("{:.1} s in all", begun.elapsed().as_secs_f32());
    Ok(())
}

/// A picture on its way to its file.
struct Page {
    name: String,
    second: f32,
    from: Instant,
    /// Waits until it is drawn.
    drawn: Box<dyn FnOnce() -> Drawn + Send>,
    /// How far its colors lay apart, where something was laid over them already.
    spread: Option<f32>,
    /// What of the scene is words, if they are wanted.
    over: Option<Scene>,
    missing: Vec<(String, usize)>,
    torn: Vec<(String, f32)>,
}

/// Writes each picture down while the next ones are drawn: the driver uses all cores for a picture, and one for its file.
fn write_all(pages: Receiver<Page>, words: &Words, out: &str) -> Result<(), String> {
    for page in pages {
        page.write(words, out)?;
    }
    Ok(())
}

impl Page {
    fn write(self, words: &Words, out: &str) -> Result<(), String> {
        let name = &self.name;
        let mut drawn = (self.drawn)();
        // How light it is, and how far its colors lie apart where no words are.
        let spread = self.spread.unwrap_or_else(|| told(&drawn.picture).1);
        if let Some(scene) = &self.over {
            words.over(scene, &mut drawn.picture, drawn.far.as_deref())?;
        }
        let light = told(&drawn.picture).0;
        // A JPEG is up to 1.2 % off the picture it was made of, where that is grainy. Whoever measures wants each dot as it is.
        let exact = std::env::var("LOOK_EXACT").is_ok();
        let path = format!("{out}/{name}.{}", if exact { "png" } else { "jpg" });
        let mut file = std::io::BufWriter::new(
            std::fs::File::create(&path).map_err(|e| format!("{path}: {e}"))?,
        );
        let picture = image::DynamicImage::ImageRgba8(drawn.picture).to_rgb8();
        if exact {
            use image::codecs::png::{CompressionType, FilterType, PngEncoder};
            let to = PngEncoder::new_with_quality(&mut file, CompressionType::Fast, FilterType::Up);
            picture.write_with_encoder(to)
        } else {
            image::codecs::jpeg::JpegEncoder::new_with_quality(&mut file, 92).encode_image(&picture)
        }
        .map_err(|e| format!("{path}: {e}"))?;
        drop(file);
        if let Some(light) = &drawn.light {
            let to = format!("{out}/{name}.light");
            std::fs::write(&to, light).map_err(|e| format!("{to}: {e}"))?;
        }
        if let Some(count) = &drawn.count {
            let to = format!("{out}/{name}.count");
            let all = count.iter().map(|(what, [corners, threes, dots])| {
                format!("{what}\t{corners}\t{threes}\t{dots}\n")
            });
            std::fs::write(&to, all.collect::<String>()).map_err(|e| format!("{to}: {e}"))?;
        }
        println!(
            "drawn\t{name}\t{:.2}\t{light:.4}\t{spread:.4}\t{:.1}",
            self.second,
            self.from.elapsed().as_secs_f32()
        );
        for (what, n) in &self.missing {
            println!("missing\t{name}\t{n}\t{what}");
        }
        for (who, studs) in &self.torn {
            println!("torn\t{name}\t{studs:.1}\t{who}");
        }
        Ok(())
    }
}

struct Studio {
    drawer: Drawer,
    scene: Scene,
    out: String,
    wide: u32,
    high: u32,
    gives: SyncSender<Page>,
    writes: JoinHandle<Result<(), String>>,
}

impl Studio {
    /// Every look that somebody asked the recorder for, as soon as it is written down.
    fn asked(&mut self, mut record: Record) -> Result<(), String> {
        while let Some(asked) = record.asked(&mut self.scene) {
            let Asked::Picture(which) = asked else {
                let camera = self.scene.camera.ok_or("a look without a camera")?;
                let scene = &mut self.scene;
                let ready = self.drawer.ready(scene, &camera, self.wide, self.high);
                self.drawer.begin(&self.scene, &ready);
                continue;
            };
            let view = View {
                name: which.to_string(),
                second: 0.,
                at: vec![],
            };
            self.one(&view)?;
        }
        Ok(())
    }

    fn views(&mut self, mut record: Record, list: &str) -> Result<(), String> {
        let mut list = views(&std::fs::read_to_string(list).map_err(|e| format!("{list}: {e}"))?);
        list.sort_by(|a, b| a.second.total_cmp(&b.second));
        if let Ok(real) = std::env::var("LOOK_FIT") {
            return self.fit(record, &list, &real);
        }
        let mut second = f32::MIN;
        for view in &list {
            if view.second > second {
                record.until(view.second, &mut self.scene);
                second = view.second;
            }
            self.one(view)?;
        }
        Ok(())
    }

    /// So many pictures a second from one second of the record to another, `000001.jpg` and on. Each is a look of the
    /// record: what lies between two of them nobody knows, and half the way between two poses is a pose of nobody.
    fn film(&mut self, mut record: Record, from: f32, to: f32, rate: f32) -> Result<(), String> {
        for n in 0..=((to - from) * rate).round() as usize {
            let second = from + n as f32 / rate;
            let mut clock = Clock::begin();
            record.until(second - 0.006, &mut self.scene);
            clock.at("read");
            if (self.scene.second - second).abs() > 0.4 / rate {
                return Err(format!(
                    "the record has no look at second {second:.2}, only at {:.2}: {rate} pictures a second need as many looks",
                    self.scene.second
                ));
            }
            self.one(&View {
                name: format!("{:06}", n + 1),
                second,
                at: vec![],
            })?;
        }
        Ok(())
    }

    fn one(&mut self, view: &View) -> Result<(), String> {
        let from = Instant::now();
        let camera = camera(view, &self.scene);
        let ready = self
            .drawer
            .ready(&mut self.scene, &camera, self.wide, self.high);
        let mut clock = Clock::begin();
        let drawing = self.drawer.begin(&self.scene, &ready);
        clock.at("begin");
        let mut spread = None;
        let drawn: Box<dyn FnOnce() -> Drawn + Send> = if self.scene.lit.is_empty() {
            Box::new(move || drawing.end())
        } else {
            let mut drawn = drawing.end();
            spread = Some(told(&drawn.picture).1);
            self.drawer
                .light_up(&self.scene, &ready, &mut drawn.picture);
            Box::new(move || drawn)
        };
        if std::env::var("LOOK_WHOSE").is_ok() {
            let (which, names) = self.drawer.whose(&self.scene, &ready);
            let to = format!("{}/{}.whose", self.out, view.name);
            let bytes: Vec<u8> = which.iter().flat_map(|n| n.to_le_bytes()).collect();
            std::fs::write(&to, bytes).map_err(|e| format!("{to}: {e}"))?;
            std::fs::write(format!("{to}.txt"), names.join("\n"))
                .map_err(|e| format!("{to}: {e}"))?;
        }
        let page = Page {
            name: view.name.clone(),
            second: self.scene.second,
            from,
            drawn,
            spread,
            // Whoever looks from elsewhere doesn't look at the player's screen.
            over: view.at.is_empty().then(|| self.scene.words()),
            missing: self
                .drawer
                .missing
                .iter()
                .map(|(what, n)| (what.clone(), *n))
                .collect(),
            torn: std::mem::take(&mut self.drawer.torn),
        };
        self.gives
            .send(page)
            .map_err(|_| "the pictures can't be written".into())
    }

    /// Fits the light to real pictures of the same views.
    fn fit(&mut self, mut record: Record, list: &[View], real: &str) -> Result<(), String> {
        println!("fitted to {}", beside::made_with(real)?);
        let hidden = std::fs::read_to_string(format!("{real}/hidden.txt")).unwrap_or_default();
        let mut all = vec![];
        for view in list {
            record.until(view.second, &mut self.scene);
            let camera = camera(view, &self.scene);
            let ready = self
                .drawer
                .ready(&mut self.scene, &camera, self.wide, self.high);
            let theirs = beside::middle(&beside::picture(real, &view.name)?, self.wide, self.high);
            all.push(fit::Try {
                scene: self.scene.clone(),
                ready,
                real: fit::Real::of(&theirs, &view.name, &hidden),
            });
        }
        let says = |drawer: &Drawer| {
            for (view, far) in list.iter().zip(fit::far(drawer, &all)) {
                println!("{} is off by {far:.2}", view.name);
            }
        };
        says(&self.drawer);
        let only: Vec<String> = std::env::var("LOOK_ONLY")
            .map(|o| o.split(',').map(str::to_string).collect())
            .unwrap_or_default();
        let time = std::env::var("LOOK_TIME").ok().and_then(|t| t.parse().ok());
        let time = std::time::Duration::from_secs(time.unwrap_or(60));
        fit::fit(&mut self.drawer, &all, &only, time);
        says(&self.drawer);
        Ok(())
    }
}

/// How light a picture is, and how far its colors lie from their middle, both of 1.
fn told(picture: &image::RgbaImage) -> (f32, f32) {
    let small = image::imageops::thumbnail(picture, 64, 36);
    let count = 64. * 36.;
    let mut middle = [0.; 3];
    for p in small.pixels() {
        for (m, c) in middle.iter_mut().zip(p.0) {
            *m += c as f32 / 255. / count;
        }
    }
    let apart: f32 = small
        .pixels()
        .flat_map(|p| p.0.into_iter().zip(middle))
        .map(|(c, m)| (c as f32 / 255. - m).abs())
        .sum();
    (middle.iter().sum::<f32>() / 3., apart / count / 3.)
}
