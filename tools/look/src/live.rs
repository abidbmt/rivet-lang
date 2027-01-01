//! A window in which somebody plays a game that runs beside it in our test server, without Roblox (`tools/window.py`).
//!
//! The game writes what its player sees after each of its frames (`tools/watch/live.luau`). It hears in one line what their
//! hands did, and that line comes when the next frame is due: 60 or 120 a second, whatever the pictures take. Three threads take part:
//! one reads what the game writes, one tells it about the hands, one draws. The window itself has the fourth, so that no key
//! waits for a picture.
//!
//! `LOOK_HANDS=<file>` plays it without a window: each line of the file is what the hands did in one frame, in the words of
//! `live.luau`. `shot <name>` among them draws the frame after it into `<name>.png`, and the same looks go into `shots.seen`, so
//! that the picture tool can draw them too: then both pictures have to be the same. `paint` draws the frame after it and only
//! says how long that took. What was heard lies in `heard.f32`: both ears, 44,100 of each in a second.

use crate::clock::{Clock, Marks};
use crate::draw::{Card, Drawer, device, instance};
use crate::hears::{self, Sounds};
use crate::over::{Over, Page};
use crate::scene::{Files, Scene};
use crate::start::{SEEN, step};
use crate::words::Words;
use std::collections::VecDeque;
use std::io::{BufRead, BufReader, Write};
use std::path::Path;
use std::process::{Child, ChildStderr, ChildStdin, Command, Stdio};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Condvar, Mutex, MutexGuard};
use std::time::{Duration, Instant};
use wgpu::{TextureFormat as Format, TextureUsages as For};
use winit::application::ApplicationHandler;
use winit::dpi::PhysicalSize;
use winit::event::{
    DeviceEvent, DeviceId, ElementState, MouseButton, MouseScrollDelta, WindowEvent,
};
use winit::event_loop::{ActiveEventLoop, EventLoop, EventLoopProxy};
use winit::keyboard::{KeyCode, PhysicalKey};
use winit::window::{CursorGrabMode, Fullscreen, Window, WindowId};

/// Frames of the game's server in a second. The player's side has as many, or twice as many where the screen shows them.
const FRAMES: f64 = 60.;
/// So many seconds of the game are made up for, once something has taken long. What is later than that is lost, or the game
/// would run on without a picture.
const LATEST: f64 = 0.1;
/// So many frames may wait for a picture. A slow card then shows fewer pictures, and a very slow one a slower game.
const AHEAD: u64 = 6;
/// So many milliseconds the card may take for a picture, if there are to be 60 in a second.
const SLOW: f32 = 15.;
/// How many of the window's dots are drawn across and down, as a share, until the card is fast enough.
const SHARES: [f32; 5] = [1., 0.83, 0.67, 0.58, 0.5];

#[derive(Clone)]
struct Play {
    name: String,
    files: String,
    folder: String,
    /// How large the player's screen is. In a window on the whole screen it is as large as that.
    size: [u32; 2],
    /// How many frames the player's side has in one of the server's.
    beats: u32,
    whole: bool,
    luau: Vec<String>,
    /// Where it says afterwards how fast it ran.
    times: String,
    /// Where what the game prints goes. What somebody keeps with U stands in it (`tools/here.py`).
    said: String,
}

pub fn live(args: &[String]) -> Result<(), String> {
    let [files, folder, wide, high, luau @ ..] = args else {
        return Err("look live <files> <folder of the game> <wide> <high> <luau> ...".into());
    };
    let number = |v: &String| v.parse().map_err(|e| format!("{v}: {e}"));
    let play = Play {
        name: "Anvil".into(),
        files: files.clone(),
        folder: folder.clone(),
        size: [number(wide)?, number(high)?],
        beats: beats_of(None),
        whole: std::env::var_os("LOOK_WHOLE").is_some(),
        luau: luau.to_vec(),
        times: format!("{folder}/times.txt"),
        said: format!("{folder}/said.txt"),
    };
    if let Ok(hands) = std::env::var("LOOK_HANDS") {
        return tried(play, &hands);
    }
    open(play)
}

/// Plays what was packed into this program (`pack.rs`): on the whole screen, or in a window as large as it is told.
pub fn packed(folder: &Path) -> Result<(), String> {
    let at = |name: &str| folder.join(name).to_string_lossy().into_owned();
    let start = std::fs::read_to_string(at("start.txt")).map_err(|e| e.to_string())?;
    let mut lines = start.lines();
    let name = lines.next().unwrap_or_default();
    let size: Vec<u32> = std::env::args()
        .skip(1)
        .filter_map(|n| n.parse().ok())
        .collect();
    let mut luau: Vec<String> = lines.map(String::from).collect();
    let program = luau.first_mut().ok_or("the pack names no Luau")?;
    *program = at(program);
    // The files of the game are named from here on.
    std::env::set_current_dir(folder).map_err(|e| e.to_string())?;
    let own = std::env::current_exe().map_err(|e| e.to_string())?;
    let beside = |name| own.with_extension(name).to_string_lossy().into_owned();
    let play = Play {
        name: name.into(),
        files: at("files.txt"),
        folder: at("game"),
        size: [
            size.first().map_or(1280, |n| *n),
            size.get(1).map_or(720, |n| *n),
        ],
        beats: beats_of(None),
        whole: size.len() < 2 && std::env::var_os("ANVIL_SMALL").is_none(),
        luau,
        times: beside("times.txt"),
        said: beside("said.txt"),
    };
    if let Ok(hands) = std::env::var("LOOK_HANDS") {
        return tried(play, &hands);
    }
    // A card that refuses something stops a thread, and without this nobody would see why.
    let written = own.with_extension("error.txt");
    std::panic::set_hook(Box::new(move |why| {
        let _ = std::fs::write(&written, format!("{why}\n"));
        tell(&format!(
            "It stopped.\n\n{why}\n\nThis stands in {} too.",
            written.display()
        ));
        std::process::exit(1);
    }));
    open(play)
}

/// Says it to somebody who has no console before them.
pub fn tell(why: &str) {
    #[cfg(windows)]
    {
        #[link(name = "user32")]
        unsafe extern "system" {
            fn MessageBoxW(window: isize, text: *const u16, title: *const u16, kind: u32) -> i32;
        }
        let wide = |text: &str| text.encode_utf16().chain([0]).collect::<Vec<u16>>();
        let (text, title) = (wide(why), wide("Anvil"));
        // Both end with a zero, and both live until it is closed.
        unsafe { MessageBoxW(0, text.as_ptr(), title.as_ptr(), 0x10) };
    }
    #[cfg(not(windows))]
    let _ = why;
}

/// A screen that shows 100 pictures a second or more gets 120 of them. `LOOK_BEATS` says otherwise.
fn beats_of(screen: Option<u32>) -> u32 {
    let asked = std::env::var("LOOK_BEATS")
        .ok()
        .and_then(|n| n.parse().ok());
    asked.unwrap_or(match screen {
        Some(thousandths) if thousandths >= 100_000 => 2,
        _ => 1,
    })
}

fn open(play: Play) -> Result<(), String> {
    step("it runs");
    let events = EventLoop::with_user_event()
        .build()
        .map_err(|e| e.to_string())?;
    let mut app = App {
        play,
        shared: Arc::default(),
        tell: events.create_proxy(),
        window: None,
        painter: None,
        wants: false,
        lets: true,
        failed: None,
    };
    events.run_app(&mut app).map_err(|e| e.to_string())?;
    app.shared.end();
    if let Some(painter) = app.painter.take() {
        painter.join().map_err(|_| "the drawing stopped")?;
    }
    app.failed.map_or(Ok(()), Err)
}

/// What the threads know of each other.
#[derive(Default)]
struct Shared {
    now: Mutex<Now>,
    changed: Condvar,
    hands: Mutex<Hands>,
    size: AtomicU64,
    /// Whether the numbers of `Times` are on the screen.
    numbers: AtomicBool,
    /// Whether the player has taken the mouse back from the game.
    loose: AtomicBool,
    /// Whether somebody has closed the window.
    closed: AtomicBool,
}

#[derive(Default)]
struct Now {
    /// What the game wrote and no picture shows yet, one text for each frame.
    looks: VecDeque<String>,
    written: u64,
    taken: u64,
    /// Somebody closed the window, or the game has ended by itself.
    over: bool,
    /// The last that it said which is nothing to see: why it ended.
    said: VecDeque<String>,
    /// Since when it works on its frame, and how long each frame took since somebody asked.
    since: Option<Instant>,
    steps: Vec<f32>,
}

impl Shared {
    fn now(&self) -> MutexGuard<'_, Now> {
        self.now.lock().unwrap()
    }

    fn until(&self, ready: impl Fn(&Now) -> bool) -> MutexGuard<'_, Now> {
        let wait = |now: &mut Now| !now.over && !ready(now);
        self.changed.wait_while(self.now(), wait).unwrap()
    }

    fn end(&self) {
        self.now().over = true;
        self.changed.notify_all();
    }
}

/// What somebody's hands did since the game last asked.
#[derive(Default)]
struct Hands {
    events: Vec<String>,
    went: [f64; 2],
    down: Vec<&'static str>,
}

impl Hands {
    fn key(&mut self, name: &'static str, down: bool) {
        let held = self.down.contains(&name);
        if held != down {
            self.down.retain(|one| *one != name);
            if down {
                self.down.push(name);
            }
            self.events.push(format!("k {name} {}", u8::from(down)));
        }
    }

    fn let_go(&mut self) {
        for name in std::mem::take(&mut self.down) {
            self.events.push(format!("k {name} 0"));
        }
    }

    fn line(&mut self) -> String {
        let [x, y] = std::mem::take(&mut self.went);
        if x != 0. || y != 0. {
            self.events.push(format!("m {x} {y}"));
        }
        let mut line = self.events.join("\t");
        self.events.clear();
        line.push('\n');
        line
    }
}

/// The files behind the sounds of a game, whose list lies beside what the drawer needs.
fn sounds(play: &Play) -> Arc<Sounds> {
    let list = Path::new(&play.files).with_file_name("sounds.txt");
    Arc::new(Sounds::read(
        &std::fs::read_to_string(list).unwrap_or_default(),
    ))
}

/// Starts the game in its folder: what it is to see goes in, and what its player sees comes out.
fn start(play: &Play) -> Result<(Child, ChildStdin, ChildStderr), String> {
    let [wide, high] = play.size;
    let at = |name: &str| format!("{}/{name}", play.folder);
    let size = format!("return {{ {wide}, {high} }}\n");
    let beats = format!("return {}\n", play.beats);
    std::fs::write(at("watch-size.luau"), size)
        .and_then(|()| std::fs::write(at("watch-beats.luau"), beats))
        .map_err(|e| format!("{}: {e}", play.folder))?;
    // What U kept in an earlier game stays.
    let log = std::fs::File::options()
        .create(true)
        .append(true)
        .open(&play.said)
        .map_err(|e| format!("{}: {e}", play.said))?;
    let (program, rest) = play.luau.split_first().ok_or("no Luau to run it with")?;
    // Else the folder would be looked for from inside itself.
    let program = std::path::absolute(program).map_err(|e| e.to_string())?;
    let mut command = Command::new(&program);
    command
        .args(rest)
        .current_dir(&play.folder)
        .stdin(Stdio::piped())
        .stderr(Stdio::piped())
        .stdout(log);
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        command.creation_flags(0x0800_0000); // no window of its own
    }
    let mut child = command
        .spawn()
        .map_err(|e| format!("{}: {e}", program.display()))?;
    let (to, from) = (child.stdin.take(), child.stderr.take());
    Ok((child, to.expect("it is piped"), from.expect("it is piped")))
}

/// Gathers what the game writes, until it ends. `hold` hears whether the game wants the mouse for looking round.
fn listen(from: ChildStderr, shared: &Shared, sounds: &Sounds, hold: impl Fn(bool)) {
    let mut from = BufReader::with_capacity(1 << 20, from);
    let (mut look, mut line) = (String::new(), vec![]);
    loop {
        line.clear();
        if !matches!(from.read_until(b'\n', &mut line), Ok(1..)) {
            break;
        }
        let text = String::from_utf8_lossy(&line);
        if text.starts_with("A\t") {
            // Before the picture of it is drawn: one hears a shot that is a picture too late.
            sounds.hear(&look);
            let mut now = shared.now();
            now.looks.push_back(std::mem::take(&mut look));
            now.written += 1;
            if let Some(since) = now.since.take() {
                now.steps.push(since.elapsed().as_secs_f32() * 1e3);
            }
            shared.changed.notify_all();
        } else if let Some(held) = text.strip_prefix("g\t") {
            hold(held.trim() == "1");
        } else if text.as_bytes().get(1) == Some(&b'\t') {
            look.push_str(&text);
        } else {
            let mut now = shared.now();
            now.said.push_back(text.trim_end().into());
            if now.said.len() > 12 {
                now.said.pop_front();
            }
        }
    }
    shared.end();
}

/// Tells the game about the hands when its next frame is due. When frames have come too late, the player's side leaves out as
/// many: fewer pictures are seen then, and the game is as fast as the clock.
fn pace(mut to: impl Write, shared: &Shared, beats: u32) {
    let step = 1. / (FRAMES * f64::from(beats));
    let mut due = Instant::now();
    for frame in 1.. {
        let now = shared.until(|now| now.written >= frame && now.written < now.taken + AHEAD);
        if now.over {
            return;
        }
        drop(now);
        std::thread::sleep(due.saturating_duration_since(Instant::now()));
        let late = due.elapsed().as_secs_f64();
        let out = (late.min(LATEST) / step) as u32;
        let mut line = shared.hands.lock().unwrap().line();
        if out > 0 {
            line.insert_str(0, &format!("z {out}\t"));
        }
        shared.now().since = Some(Instant::now());
        if to.write_all(line.as_bytes()).is_err() {
            return;
        }
        due += Duration::from_secs_f64(step * f64::from(out + 1) + (late - LATEST).max(0.));
    }
}

/// How the last second went, for whoever wants to know (F2), and all of them for a file.
struct Times {
    from: Instant,
    last: Instant,
    /// Milliseconds from one picture to the next, and what the processor and the card need for one.
    between: Vec<f32>,
    ours: Vec<f32>,
    /// Which of `SHARES` is drawn, and for how many seconds it was fast enough for the next larger one.
    share: usize,
    well: u32,
    told: Vec<String>,
    all: String,
}

impl Times {
    fn new() -> Times {
        let now = Instant::now();
        Times {
            from: now,
            last: now,
            between: vec![],
            ours: vec![],
            share: 0,
            well: 0,
            told: vec![],
            all: "second\tpictures\tlongest\tshare\tours\tcard\tframes\tgame\tlongest\n".into(),
        }
    }

    fn share(&self) -> f32 {
        SHARES[self.share]
    }

    /// A card that is too slow for 60 pictures draws fewer dots, and the window makes them larger. It tries more again once it
    /// has been fast enough for so long that it would be with them too.
    fn fit(&mut self, card: f32) {
        let more = self
            .share
            .checked_sub(1)
            .map(|k| (SHARES[k] / self.share()).powi(2));
        if card > SLOW && self.share + 1 < SHARES.len() {
            self.share += 1;
            self.well = 0;
        } else if more.is_some_and(|more| card * more < SLOW * 0.9) {
            self.well += 1;
            if self.well >= 5 {
                self.share -= 1;
                self.well = 0;
            }
        } else {
            self.well = 0;
        }
    }

    /// Says whether there is something new to read.
    fn picture(&mut self, began: Instant, shared: &Shared, marks: Option<&Marks>) -> bool {
        self.ours.push(began.elapsed().as_secs_f32() * 1e3);
        self.between.push(self.last.elapsed().as_secs_f32() * 1e3);
        self.last = Instant::now();
        let passed = self.between.iter().sum::<f32>() / 1e3;
        if passed < 1. {
            return false;
        }
        let steps = std::mem::take(&mut shared.now().steps);
        let card = marks.map(Marks::taken).unwrap_or_default();
        let mean = |all: &[f32]| all.iter().sum::<f32>() / all.len().max(1) as f32;
        let most = |all: &[f32]| all.iter().copied().fold(0., f32::max);
        let pictures = self.between.len() as f32 / passed;
        let (longest, ours, card) = (most(&self.between), mean(&self.ours), mean(&card));
        let (frames, game, slowest) = (steps.len() as f32 / passed, mean(&steps), most(&steps));
        let share = self.share();
        self.told = vec![
            format!("{pictures:.0} pictures a second, the longest {longest:.0} ms"),
            format!("each: our program {ours:.1} ms, the graphics card {card:.1} ms"),
            format!("dots drawn across and down: {:.0} %", share * 100.),
            format!(
                "{frames:.0} frames of the game, each {game:.1} ms, the longest {slowest:.0} ms"
            ),
        ];
        let second = self.from.elapsed().as_secs();
        self.all += &format!(
            "{second}\t{pictures:.1}\t{longest:.1}\t{share:.2}\t{ours:.2}\t{card:.2}\t{frames:.1}\t{game:.2}\t{slowest:.1}\n"
        );
        self.fit(card);
        self.between.clear();
        self.ours.clear();
        true
    }
}

/// Lines of text on a dark field, in the middle of the lower part of the picture or in its upper left corner.
fn lines(text: &[String], [wide, high]: [u32; 2], middle: bool) -> String {
    let (wide, high) = (wide as f32, high as f32);
    let size = high / if middle { 36. } else { 60. };
    let (x, anchor) = if middle {
        (wide / 2., "middle")
    } else {
        (size, "start")
    };
    let tall = size * 1.5 * (text.len() as f32 + 0.6);
    let from = if middle { high * 0.8 - tall / 2. } else { 0. };
    let across = if middle { wide } else { size * 34. };
    let all = text.iter().enumerate().map(|(k, line)| {
        let line = line.replace('&', "&amp;").replace('<', "&lt;");
        let y = from + (k as f32 * 1.5 + 1.55) * size;
        format!("<text x=\"{x}\" y=\"{y}\" text-anchor=\"{anchor}\">{line}</text>")
    });
    format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{wide}\" height=\"{high}\" font-family=\"Figtree\" \
         font-size=\"{size}\" fill=\"#fff\"><rect y=\"{from}\" width=\"{across}\" height=\"{tall}\" fill=\"#000\" \
         fill-opacity=\"0.6\"/>{}</svg>",
        all.collect::<String>()
    )
}

/// The player's screen as dots. Painting it takes longer than a picture, so it is done beside them, and always the newest.
#[derive(Default)]
struct Screens {
    wanted: Mutex<Option<(String, f32)>>,
    changed: Condvar,
    made: Mutex<Option<Dots>>,
    over: AtomicBool,
}

type Dots = (u32, u32, Vec<u8>);

impl Screens {
    fn want(&self, svg: &str, larger: f32) {
        *self.wanted.lock().unwrap() = Some((svg.into(), larger));
        self.changed.notify_all();
    }

    fn paint(&self, words: &Words) {
        loop {
            let wait = |one: &mut Option<_>| one.is_none() && !self.over.load(Ordering::Acquire);
            let wanted = self.changed.wait_while(self.wanted.lock().unwrap(), wait);
            let Some((svg, larger)) = wanted.unwrap().take() else {
                return;
            };
            let made = words.page(&svg, larger, [0.; 2]);
            *self.made.lock().unwrap() = Some(made.unwrap_or((1, 1, vec![0; 4])));
        }
    }

    fn end(&self) {
        // Under the lock, else whoever is about to wait would miss it.
        let _held = self.wanted.lock().unwrap();
        self.over.store(true, Ordering::Release);
        self.changed.notify_all();
    }
}

/// Draws the looks of a game.
struct Painter {
    drawer: Drawer,
    over: Over,
    words: Arc<Words>,
    scene: Scene,
    /// How long the card needs, if it says so.
    marks: Option<Marks>,
}

impl Painter {
    fn new(card: &Card, play: &Play, words: Arc<Words>, format: Format) -> Result<Painter, String> {
        let files =
            std::fs::read_to_string(&play.files).map_err(|e| format!("{}: {e}", play.files))?;
        let card = Card {
            device: card.device.clone(),
            queue: card.queue.clone(),
            adapter: card.adapter.clone(),
        };
        let over = Over::new(&card.device, format);
        let marks = Marks::new(&card.device, &card.queue);
        let mut drawer = Drawer::on(|| Ok(card), &Files::read(&files), words.clone())?;
        drawer.keep();
        Ok(Painter {
            drawer,
            over,
            words,
            scene: Scene::default(),
            marks,
        })
    }

    /// The signs over things, the farthest first.
    fn signs(&self, card: &Card, larger: f32) -> Vec<Page> {
        let mut signs: Vec<_> = self.scene.signs.iter().collect();
        signs.sort_by(|a, b| b.far.total_cmp(&a.far));
        let page = |sign| Page::of_sign(&card.device, &card.queue, &self.words, sign, larger);
        signs.into_iter().filter_map(page).collect()
    }

    /// So much of the window's width and height is drawn, and what lies over it in full.
    fn paint(&mut self, pages: &[&Page], to: &wgpu::Texture, share: f32) {
        let Some(camera) = self.scene.camera else {
            return;
        };
        let [wide, high] = [to.width(), to.height()].map(|n| (n as f32 * share).round() as u32);
        let ready = self.drawer.ready(&mut self.scene, &camera, wide, high);
        let (over, marks) = (&self.over, self.marks.as_ref());
        self.drawer
            .show(&self.scene, &ready, over, pages, to, marks);
    }
}

/// Plays it by what stands in a file, one frame after the other.
fn tried(play: Play, hands: &str) -> Result<(), String> {
    let hands = std::fs::read_to_string(hands).map_err(|e| format!("{hands}: {e}"))?;
    let card = device(&instance(), None)?;
    let words = Arc::new(Words::new());
    let mut painter = Painter::new(&card, &play, words.clone(), Format::Rgba8Unorm)?;
    let [wide, high] = play.size;
    let to = card.device.create_texture(&wgpu::TextureDescriptor {
        label: None,
        size: wgpu::Extent3d {
            width: wide,
            height: high,
            depth_or_array_layers: 1,
        },
        mip_level_count: 1,
        sample_count: 1,
        dimension: wgpu::TextureDimension::D2,
        format: Format::Rgba8Unorm,
        usage: For::RENDER_ATTACHMENT | For::COPY_SRC,
        view_formats: &[],
    });
    let bad = |e: std::io::Error| e.to_string();
    let mut seen = std::io::BufWriter::new(std::fs::File::create("shots.seen").map_err(bad)?);
    let (mut child, mut hear, from) = start(&play)?;
    let shared = Arc::new(Shared::default());
    let sounds = sounds(&play);
    let listens = {
        // What is heard is mixed below, as long as a frame of the game is.
        let (shared, none) = (shared.clone(), Sounds::read(""));
        std::thread::spawn(move || listen(from, &shared, &none, |_| {}))
    };
    let mut heard: Vec<u8> = vec![];
    let (mut frames, mut shots) = (hands.lines(), 0);
    let mut shot: Option<&str> = None;
    let (mut paint, mut took, mut looks) = (false, vec![], 0);
    loop {
        let Some(look) = shared.until(|now| !now.looks.is_empty()).looks.pop_front() else {
            break;
        };
        let mut clock = Clock::begin();
        painter.scene.hear(&look);
        clock.at("hear");
        sounds.hear(&look);
        looks += 1;
        let of_look = |n: u64| (n as f64 * 44100. / (FRAMES * f64::from(play.beats))) as usize;
        let mut moment = vec![0.; 2 * (of_look(looks) - of_look(looks - 1))];
        sounds.fill(&mut moment, 44100.);
        heard.extend(moment.iter().flat_map(|one| one.to_le_bytes()));
        seen.write_all(look.as_bytes()).map_err(bad)?;
        if let Some(name) = shot.take() {
            shots += 1;
            writeln!(seen, "A\t{shots}").map_err(bad)?;
            let began = Instant::now();
            let larger = wide as f32 / painter.scene.size[0].max(1.);
            let mut pages = painter.signs(&card, larger);
            let screen = words.page(&painter.scene.screen, larger, [0.; 2]);
            let screen =
                screen.map(|dots| Page::new(&card.device, &card.queue, &dots, [0.; 2], None));
            pages.extend(screen);
            painter.drawer.waits = true;
            painter.paint(&pages.iter().collect::<Vec<_>>(), &to, 1.);
            let picture = painter.drawer.read(&to);
            let name = format!("{name}.png");
            picture.save(&name).map_err(|e| format!("{name}: {e}"))?;
            println!(
                "shot\t{shots}\t{name}\t{:.1}",
                began.elapsed().as_secs_f32()
            );
        }
        if std::mem::take(&mut paint) {
            let began = Instant::now();
            let larger = wide as f32 / painter.scene.size[0].max(1.);
            let pages = painter.signs(&card, larger);
            clock.at("signs");
            painter.drawer.waits = took.is_empty();
            painter.paint(&pages.iter().collect::<Vec<_>>(), &to, 1.);
            took.push(began.elapsed().as_secs_f32() * 1e3);
        }
        let Some(line) = frames.next() else {
            break;
        };
        let (own, rest): (Vec<&str>, Vec<&str>) = line
            .split('\t')
            .partition(|e| e.starts_with("shot ") || *e == "paint");
        shot = own.iter().find_map(|e| e.strip_prefix("shot "));
        paint = own.contains(&"paint");
        shared.now().since = Some(Instant::now());
        hear.write_all((rest.join("\t") + "\n").as_bytes())
            .map_err(bad)?;
    }
    drop(hear);
    std::fs::write("heard.f32", heard).map_err(bad)?;
    let ended = frames.next().is_some();
    let _ = child.wait();
    let _ = listens.join();
    let now = shared.now();
    if std::env::var_os("LOOK_CLOCK").is_some() {
        for took in &now.steps {
            eprintln!("game\t{took:.2}");
        }
    }
    let mean = |all: &[f32]| all.iter().sum::<f32>() / all.len().max(1) as f32;
    // With the first one all that the place wears comes to the card.
    let took = took.get(1..).unwrap_or_default();
    println!(
        "{} looks, each after {:.1} ms; {} pictures, each after {:.1} ms",
        now.written,
        mean(&now.steps),
        took.len(),
        mean(took)
    );
    if ended {
        let said: Vec<_> = now.said.iter().cloned().collect();
        return Err(format!("the game ended: {}", said.join("\n")));
    }
    Ok(())
}

/// A window's side of the drawing.
struct Canvas {
    card: Card,
    surface: wgpu::Surface<'static>,
    format: Format,
    at_once: wgpu::PresentMode,
    shared: Arc<Shared>,
    words: Arc<Words>,
    /// How large the window was when the surface was last made for it, as in `Shared::size`.
    size: u64,
}

impl Canvas {
    fn new(
        card: Card,
        surface: wgpu::Surface<'static>,
        shared: Arc<Shared>,
    ) -> Result<Canvas, String> {
        let able = surface.get_capabilities(&card.adapter);
        let plain = [Format::Bgra8Unorm, Format::Rgba8Unorm];
        let format = able.formats.iter().find(|f| plain.contains(f));
        use wgpu::PresentMode::{Fifo, Immediate, Mailbox};
        let at_once = [Mailbox, Immediate];
        let at_once = at_once.into_iter().find(|m| able.present_modes.contains(m));
        Ok(Canvas {
            format: *format.ok_or("the card has no window with plain colors")?,
            at_once: at_once.unwrap_or(Fifo),
            card,
            surface,
            shared,
            words: Arc::new(Words::new()),
            size: 0,
        })
    }

    /// The next picture of the window, as large as the window is now.
    fn next(&mut self) -> Option<wgpu::SurfaceTexture> {
        let size = self.shared.size.load(Ordering::Acquire);
        if size != self.size {
            self.size = size;
            let as_now = wgpu::SurfaceConfiguration {
                usage: For::RENDER_ATTACHMENT,
                format: self.format,
                width: (size >> 32) as u32,
                height: size as u32,
                present_mode: self.at_once,
                desired_maximum_frame_latency: 2,
                alpha_mode: wgpu::CompositeAlphaMode::Auto,
                view_formats: vec![],
            };
            self.surface.configure(&self.card.device, &as_now);
        }
        let next = self.surface.get_current_texture();
        if let Err(wgpu::SurfaceError::Outdated | wgpu::SurfaceError::Lost) = next {
            self.size = 0;
        }
        next.ok()
    }

    fn page(&self, dots: &Dots) -> Page {
        Page::new(&self.card.device, &self.card.queue, dots, [0.; 2], None)
    }

    fn text(&self, text: &[String], middle: bool) -> Option<Page> {
        let size = [(self.size >> 32) as u32, self.size as u32];
        let dots = self.words.page(&lines(text, size, middle), 1., [0.; 2])?;
        Some(self.page(&dots))
    }

    /// Nothing but a few lines.
    fn only(&mut self, text: &[String]) {
        let Some(frame) = self.next() else {
            return;
        };
        let page = self.text(text, true);
        let over = Over::new(&self.card.device, self.format);
        let mut todo = self.card.device.create_command_encoder(&Default::default());
        let pages: Vec<&Page> = page.iter().collect();
        over.lay(&self.card.device, &mut todo, None, &pages, &frame.texture);
        self.card.queue.submit([todo.finish()]);
        frame.present();
    }

    /// Shows the game until it ends or somebody closes the window.
    fn play(&mut self, play: &Play, tell: EventLoopProxy<Told>) -> Result<(), String> {
        self.only(&["The game is being set up.".into()]);
        let sounds = sounds(play);
        let _heard = hears::play(sounds.clone());
        let (mut child, hear, from) = start(play)?;
        step("the game runs");
        let screens = Arc::new(Screens::default());
        let beats = play.beats;
        let threads = {
            let (one, two) = (self.shared.clone(), self.shared.clone());
            let (screens, words) = (screens.clone(), self.words.clone());
            let sounds = sounds.clone();
            [
                std::thread::spawn(move || {
                    listen(from, &one, &sounds, |held| {
                        // Nobody hears it once the window is closed.
                        let _ = tell.send_event(Told::Hold(held));
                    })
                }),
                std::thread::spawn(move || pace(hear, &two, beats)),
                std::thread::spawn(move || screens.paint(&words)),
            ]
        };
        let mut times = Times::new();
        let drawn = Painter::new(&self.card, play, self.words.clone(), self.format)
            .inspect(|_| step("the drawing is ready"))
            .map(|painter| self.draw(play, painter, &screens, &mut times));
        // By itself, or because nobody is at the window any more.
        let by_itself = self.shared.now().over && !self.shared.closed.load(Ordering::Acquire);
        self.shared.end();
        screens.end();
        // Nobody tells it about the hands any more, so it ends by itself and writes what it has printed into its file. What it
        // had of that would be lost if it were ended from outside: up to 4 KB, as the end of what U keeps.
        let latest = Instant::now() + Duration::from_secs(3);
        while matches!(child.try_wait(), Ok(None)) && Instant::now() < latest {
            std::thread::sleep(Duration::from_millis(10));
        }
        let _ = child.kill();
        let _ = child.wait();
        for thread in threads {
            let _ = thread.join();
        }
        let mut said: Vec<_> = self.shared.now().said.iter().cloned().collect();
        if !by_itself {
            said.clear();
        }
        self.keep(play, &times, &said);
        drawn?;
        if by_itself {
            return Err(format!(
                "The game has ended by itself.\n{}",
                said.join("\n")
            ));
        }
        Ok(())
    }

    /// Writes down how fast it was: what drew it, a line for each second, and what the game said last.
    fn keep(&self, play: &Play, times: &Times, said: &[String]) {
        let on = format!(
            "{}\t{} x {}\t{:?}\n",
            self.card.adapter.get_info().name,
            self.size >> 32,
            self.size as u32,
            self.at_once
        );
        let _ = std::fs::write(&play.times, on + &times.all + &said.join("\n"));
    }

    fn draw(&mut self, play: &Play, mut painter: Painter, screens: &Screens, times: &mut Times) {
        let shared = self.shared.clone();
        let [mut screen, mut numbers, mut loose]: [Option<Page>; 3] = Default::default();
        let (mut laid, mut seen) = ((String::new(), 0), false);
        // While the game is being set up.
        let waits = || {
            let now = shared.now();
            now.looks.is_empty() && !now.over
        };
        while waits() && painter.drawer.gathers(Duration::from_millis(10)) {}
        painter.drawer.plays();
        loop {
            let mut now = shared.until(|now| !now.looks.is_empty());
            let looks = std::mem::take(&mut now.looks);
            now.taken += looks.len() as u64;
            if now.over {
                return;
            }
            drop(now);
            shared.changed.notify_all();
            let began = Instant::now();
            for look in &looks {
                painter.scene.hear(look);
            }
            let Some(frame) = self.next() else {
                continue;
            };
            let larger = frame.texture.width() as f32 / painter.scene.size[0].max(1.);
            if laid.0 != painter.scene.screen || laid.1 != self.size {
                laid = (painter.scene.screen.clone(), self.size);
                screens.want(&laid.0, larger);
                loose = None;
            }
            if let Some(dots) = screens.made.lock().unwrap().take() {
                screen = Some(self.page(&dots));
            }
            if !shared.loose.load(Ordering::Acquire) {
                loose = None;
            } else if loose.is_none() {
                let text = [
                    "Click to go on.",
                    "F11: a window or the whole screen. F2: how fast it runs. Alt and F4: the end.",
                ];
                loose = self.text(&text.map(String::from), true);
            }
            let signs = painter.signs(&self.card, larger);
            let over = signs.iter().chain(&screen).chain(&numbers).chain(&loose);
            painter.paint(&over.collect::<Vec<_>>(), &frame.texture, times.share());
            frame.present();
            let _ = self.card.device.poll(wgpu::PollType::Poll);
            if !std::mem::replace(&mut seen, true) {
                step(SEEN);
                // From now on a thing is drawn without its picture until that has been read.
                painter.drawer.waits = false;
            }
            let told = times.picture(began, &shared, painter.marks.as_ref());
            // Now and then, for nobody may get to close it as it should be closed.
            if told && times.all.lines().count() % 5 == 2 {
                self.keep(play, times, &[]);
            }
            if !shared.numbers.load(Ordering::Acquire) {
                numbers = None;
            } else if told || numbers.is_none() {
                numbers = self.text(&times.told, false);
            }
        }
    }
}

/// What the other threads tell the window.
enum Told {
    /// The game wants the mouse for looking round, or a menu is open and wants its pointer.
    Hold(bool),
    /// The drawing has ended.
    Ended(Result<(), String>),
}

struct App {
    play: Play,
    shared: Arc<Shared>,
    tell: EventLoopProxy<Told>,
    window: Option<Arc<Window>>,
    painter: Option<std::thread::JoinHandle<()>>,
    /// Whether the game wants the mouse, and whether the player lets it have the mouse: Escape takes it back.
    wants: bool,
    lets: bool,
    failed: Option<String>,
}

impl App {
    fn open(&mut self, events: &ActiveEventLoop) -> Result<(), String> {
        let whole = self.play.whole;
        let screen = events
            .primary_monitor()
            .or_else(|| events.available_monitors().next());
        let shows = screen.as_ref();
        self.play.beats = beats_of(shows.and_then(|one| one.refresh_rate_millihertz()));
        if let Some(screen) = screen.filter(|_| whole) {
            self.play.size = screen.size().into();
        }
        let [wide, high] = self.play.size;
        let attributes = Window::default_attributes()
            .with_title(&self.play.name)
            .with_inner_size(PhysicalSize::new(wide, high))
            .with_resizable(false)
            .with_fullscreen(whole.then_some(Fullscreen::Borderless(None)));
        let window = events
            .create_window(attributes)
            .map_err(|e| e.to_string())?;
        let window = Arc::new(window);
        self.window = Some(window.clone());
        self.sized(window.inner_size());
        step(&format!(
            "a window of {:?}, {} frames in one of the server's",
            window.inner_size(),
            self.play.beats
        ));
        let instance = instance();
        step("it asks for the card");
        let surface = instance.create_surface(window);
        let surface = surface.map_err(|e| {
            format!("There is no Vulkan here, which our drawing needs. The newest driver of the graphics card brings it.\n\n{e}")
        })?;
        let card = device(&instance, Some(&surface))?;
        step(&format!("{:?}", card.adapter.get_info()));
        let mut canvas = Canvas::new(card, surface, self.shared.clone())?;
        let (play, tell) = (self.play.clone(), self.tell.clone());
        // The driver of a card translates what it is to draw on the thread that asks for it, and some want much room for that.
        let roomy = std::thread::Builder::new().stack_size(64 << 20);
        let painter = roomy.spawn(move || {
            let ended = canvas.play(&play, tell.clone());
            if let Err(why) = &ended {
                let why: Vec<_> = why.lines().map(String::from).collect();
                canvas.only(&why);
            }
            // Nobody hears it once the window is closed.
            let _ = tell.send_event(Told::Ended(ended));
        });
        self.painter = Some(painter.map_err(|e| e.to_string())?);
        Ok(())
    }

    fn sized(&self, size: PhysicalSize<u32>) {
        if size.width > 0 && size.height > 0 {
            let both = u64::from(size.width) << 32 | u64::from(size.height);
            self.shared.size.store(both, Ordering::Release);
        }
    }

    fn holds(&self) -> bool {
        self.wants && self.lets
    }

    /// Takes the mouse for looking round, or gives its pointer back.
    fn hold(&self) {
        let Some(window) = &self.window else {
            return;
        };
        let held = self.holds();
        self.shared
            .loose
            .store(self.wants && !self.lets, Ordering::Release);
        let grabbed = if held {
            // Windows can't hold it in one place, but it can keep it inside the window.
            window
                .set_cursor_grab(CursorGrabMode::Locked)
                .or_else(|_| window.set_cursor_grab(CursorGrabMode::Confined))
        } else {
            window.set_cursor_grab(CursorGrabMode::None)
        };
        // A window without the focus gets no mouse. It gets it with the next click.
        window.set_cursor_visible(!(held && grabbed.is_ok()));
    }

    fn free(&mut self) {
        self.lets = false;
        self.shared.hands.lock().unwrap().let_go();
        self.hold();
    }

    fn key(&mut self, code: KeyCode, down: bool) {
        match (code, down) {
            (KeyCode::Escape, true) if self.holds() => return self.free(),
            (KeyCode::F2, true) => {
                self.shared.numbers.fetch_xor(true, Ordering::AcqRel);
                return;
            }
            (KeyCode::F11, true) => {
                let Some(window) = &self.window else {
                    return;
                };
                let whole = window.fullscreen().is_none();
                window.set_fullscreen(whole.then_some(Fullscreen::Borderless(None)));
                if !whole {
                    let [wide, high] = self.play.size.map(|n| n * 2 / 3);
                    let _ = window.request_inner_size(PhysicalSize::new(wide, high));
                }
                return;
            }
            _ => {}
        }
        if let Some(name) = name_of(code)
            && (self.lets || !down)
        {
            self.shared.hands.lock().unwrap().key(name, down);
        }
    }
}

impl ApplicationHandler<Told> for App {
    fn resumed(&mut self, events: &ActiveEventLoop) {
        if self.window.is_none()
            && let Err(why) = self.open(events)
        {
            self.failed = Some(why);
            events.exit();
        }
    }

    fn user_event(&mut self, _: &ActiveEventLoop, told: Told) {
        match told {
            Told::Hold(wants) => {
                self.wants = wants;
                self.hold();
            }
            Told::Ended(how) => {
                // Why it ended stays on the screen until somebody closes it.
                self.wants = false;
                self.hold();
                self.failed = how.err();
            }
        }
    }

    fn device_event(&mut self, _: &ActiveEventLoop, _: DeviceId, event: DeviceEvent) {
        if let DeviceEvent::MouseMotion { delta: (x, y) } = event
            && self.holds()
        {
            let went = &mut self.shared.hands.lock().unwrap().went;
            went[0] += x;
            went[1] += y;
        }
    }

    fn window_event(&mut self, events: &ActiveEventLoop, _: WindowId, event: WindowEvent) {
        match event {
            WindowEvent::CloseRequested => {
                self.shared.closed.store(true, Ordering::Release);
                self.shared.end();
                events.exit();
            }
            WindowEvent::Resized(size) => self.sized(size),
            WindowEvent::Focused(false) => self.free(),
            WindowEvent::KeyboardInput { event, .. } => {
                let down = event.state == ElementState::Pressed;
                if let PhysicalKey::Code(code) = event.physical_key {
                    if !event.repeat {
                        self.key(code, down);
                    } else if let KeyCode::Backspace | KeyCode::ArrowLeft | KeyCode::ArrowRight =
                        code
                        && let Some(name) = name_of(code)
                    {
                        // Held down, it goes on in a line of text. Nothing else in a game hears a key twice.
                        let events = &mut self.shared.hands.lock().unwrap().events;
                        events.push(format!("e {name} 1"));
                    }
                }
                // What stands on the key, for a line of text. The game's side takes it only where there is one.
                if down && self.lets {
                    let letters = event.text.iter().flat_map(|text| text.chars());
                    let typed = letters
                        .filter(|one| !one.is_control())
                        .map(|one| format!("t {}", one as u32));
                    self.shared.hands.lock().unwrap().events.extend(typed);
                }
            }
            WindowEvent::CursorMoved { position, .. } if !self.wants => {
                let wide = self
                    .window
                    .as_ref()
                    .map_or(1, |w| w.inner_size().width.max(1));
                let larger = f64::from(wide) / f64::from(self.play.size[0]);
                let at = format!("p {:.1} {:.1}", position.x / larger, position.y / larger);
                let events = &mut self.shared.hands.lock().unwrap().events;
                // Only where it is now counts.
                if events.last().is_some_and(|last| last.starts_with("p ")) {
                    events.pop();
                }
                events.push(at);
            }
            WindowEvent::MouseInput { state, button, .. } => {
                let down = state == ElementState::Pressed;
                if down && !self.lets {
                    self.lets = true;
                    self.hold();
                    return;
                }
                let name = match button {
                    MouseButton::Left => "MouseLeftButton",
                    MouseButton::Right => "MouseRightButton",
                    MouseButton::Middle => "MouseMiddleButton",
                    _ => return,
                };
                self.shared.hands.lock().unwrap().key(name, down);
            }
            WindowEvent::MouseWheel { delta, .. } => {
                let up = match delta {
                    MouseScrollDelta::LineDelta(_, y) => y,
                    MouseScrollDelta::PixelDelta(by) => by.y.signum() as f32,
                };
                let mut hands = self.shared.hands.lock().unwrap();
                hands.events.push(format!("w {up}"));
            }
            _ => {}
        }
    }
}

/// How Roblox names a key. Both go by where a key lies and not by what stands on it.
fn name_of(code: KeyCode) -> Option<&'static str> {
    use KeyCode::*;
    Some(match code {
        KeyA => "A",
        KeyB => "B",
        KeyC => "C",
        KeyD => "D",
        KeyE => "E",
        KeyF => "F",
        KeyG => "G",
        KeyH => "H",
        KeyI => "I",
        KeyJ => "J",
        KeyK => "K",
        KeyL => "L",
        KeyM => "M",
        KeyN => "N",
        KeyO => "O",
        KeyP => "P",
        KeyQ => "Q",
        KeyR => "R",
        KeyS => "S",
        KeyT => "T",
        KeyU => "U",
        KeyV => "V",
        KeyW => "W",
        KeyX => "X",
        KeyY => "Y",
        KeyZ => "Z",
        Digit0 => "Zero",
        Digit1 => "One",
        Digit2 => "Two",
        Digit3 => "Three",
        Digit4 => "Four",
        Digit5 => "Five",
        Digit6 => "Six",
        Digit7 => "Seven",
        Digit8 => "Eight",
        Digit9 => "Nine",
        Space => "Space",
        Tab => "Tab",
        Enter => "Return",
        Escape => "Escape",
        Backspace => "Backspace",
        ShiftLeft => "LeftShift",
        ShiftRight => "RightShift",
        ControlLeft => "LeftControl",
        ControlRight => "RightControl",
        AltLeft => "LeftAlt",
        AltRight => "RightAlt",
        CapsLock => "CapsLock",
        ArrowUp => "Up",
        ArrowDown => "Down",
        ArrowLeft => "Left",
        ArrowRight => "Right",
        Minus => "Minus",
        Equal => "Equals",
        BracketLeft => "LeftBracket",
        BracketRight => "RightBracket",
        Semicolon => "Semicolon",
        Quote => "Quote",
        Backquote => "Backquote",
        Comma => "Comma",
        Period => "Period",
        Slash => "Slash",
        F1 => "F1",
        F3 => "F3",
        F4 => "F4",
        F5 => "F5",
        F6 => "F6",
        F7 => "F7",
        F8 => "F8",
        F9 => "F9",
        F10 => "F10",
        F12 => "F12",
        _ => return None,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A game that needs so long for each of its frames, and counts those that it runs and those that it leaves out.
    struct Game<'a> {
        shared: &'a Shared,
        works: Duration,
        until: Instant,
        ran: u32,
        out: u32,
    }

    impl Write for &mut Game<'_> {
        fn write(&mut self, line: &[u8]) -> std::io::Result<usize> {
            let text = String::from_utf8_lossy(line);
            let out = text
                .strip_prefix("z ")
                .and_then(|n| n.split('\t').next()?.parse().ok());
            self.out += out.unwrap_or(0);
            self.ran += 1;
            std::thread::sleep(self.works);
            let mut now = self.shared.now();
            now.written += 1;
            now.taken += 1;
            now.over = Instant::now() > self.until;
            Ok(line.len())
        }

        fn flush(&mut self) -> std::io::Result<()> {
            Ok(())
        }
    }

    /// However long its frames take, a game is as fast as the clock, and as many pictures are seen as there is time for.
    #[test]
    fn a_slow_game_shows_less_and_gets_no_slower() {
        let played = |beats, works| {
            let shared = Shared::default();
            shared.now().written = 1;
            let mut game = Game {
                shared: &shared,
                works: Duration::from_millis(works),
                until: Instant::now() + Duration::from_secs(1),
                ran: 0,
                out: 0,
            };
            pace(&mut game, &shared, beats);
            (game.ran, game.ran + game.out)
        };
        let near = |is: u32, should: u32| is.abs_diff(should) <= should / 8;
        // A machine that does other things meanwhile shows fewer.
        let shows = |is: u32, should: u32| is <= should + should / 8 && is >= should / 2;
        for (beats, works, seen, all) in [
            (1, 1, 60, 60),
            (2, 1, 120, 120),
            (2, 12, 82, 120),
            (1, 25, 40, 60),
        ] {
            let (ran, whole) = played(beats, works);
            assert!(
                near(whole, all),
                "{beats} {works}: {whole} frames passed, and it should be {all}"
            );
            assert!(
                shows(ran, seen),
                "{beats} {works}: {ran} were seen, and it should be {seen}"
            );
        }
    }
}
