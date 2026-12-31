//! A record of a few lines becomes a picture: what is red is red, what stands in the way of the sun throws a shadow, and
//! the same record gives the same picture. And it does so when there is far too much of everything.

use image::RgbImage;
use std::process::Command;

/// A part as `tools/watch/seen.luau` writes it: no turn, all plastic.
fn part(name: &str, shape: &str, at: [f32; 3], size: [f32; 3], color: [f32; 3]) -> String {
    let three = |v: [f32; 3]| format!("{} {} {}", v[0], v[1], v[2]);
    format!(
        "+\t{name}\t{} 1 0 0 0 1 0\t{}\t{}\t0\t{shape}\t\tPlastic\t\t1\n",
        three(at),
        three(size),
        three(color)
    )
}

/// The picture of a record from a place to another, and how many seconds all of it took.
fn drawn(name: &str, record: &str, from_to: &str) -> (RgbImage, f32) {
    drawn_with(name, "", record, from_to)
}

fn drawn_with(name: &str, files: &str, record: &str, from_to: &str) -> (RgbImage, f32) {
    let folder = std::env::temp_dir().join(format!("look-{}-{name}", std::process::id()));
    std::fs::create_dir_all(&folder).unwrap();
    let file = |what: &str, text: &str| {
        let path = folder.join(what);
        std::fs::write(&path, text).unwrap();
        path
    };
    let begun = std::time::Instant::now();
    let ran = Command::new(env!("CARGO_BIN_EXE_look"))
        .arg(file("files", files))
        .arg(file("record", record))
        .arg(&folder)
        .args(["320", "180"])
        .arg(file("views", &format!("one 0 {from_to}\n")))
        .output()
        .unwrap();
    assert!(
        ran.status.success(),
        "{}",
        String::from_utf8_lossy(&ran.stderr)
    );
    let picture = image::open(folder.join("one.jpg")).unwrap().to_rgb8();
    std::fs::remove_dir_all(&folder).unwrap();
    (picture, begun.elapsed().as_secs_f32())
}

fn light(picture: &RgbImage, x: u32, y: u32) -> [f32; 3] {
    let mut sum = [0.; 3];
    for dx in 0..5 {
        for dy in 0..5 {
            for (s, c) in sum
                .iter_mut()
                .zip(picture.get_pixel(x + dx - 2, y + dy - 2).0)
            {
                *s += f32::from(c) / 25.;
            }
        }
    }
    sum
}

fn floor() -> String {
    part(
        "floor",
        "Block",
        [0., -1., 0.],
        [400., 2., 400.],
        [0.6, 0.6, 0.6],
    )
}

#[test]
fn a_red_block_on_a_floor() {
    let record = format!(
        "T\t0\n{}{}T\t1\n",
        floor(),
        part(
            "red",
            "Block",
            [0., 5., 0.],
            [10., 10., 10.],
            [0.9, 0.1, 0.1]
        )
    );
    let (one, _) = drawn("red", &record, "0 12 40 0 5 0");
    let [r, g, b] = light(&one, 160, 90);
    assert!(r > 2. * g && r > 2. * b, "the block is {r} {g} {b}");
    let [r, g, b] = light(&one, 20, 170);
    assert!(
        (r - g).abs() < 25. && (g - b).abs() < 25.,
        "the floor is {r} {g} {b}"
    );
    let (again, _) = drawn("red-again", &record, "0 12 40 0 5 0");
    assert!(
        one.as_raw() == again.as_raw(),
        "the same record gives another picture"
    );
}

/// In Roblox no side of a stone wall shows its picture mirrored. Three of the six did here, until a wall of the farm was laid
/// beside the same wall in the app.
#[test]
fn no_side_shows_a_picture_mirrored() {
    let folder = std::env::temp_dir().join(format!("look-{}-sides", std::process::id()));
    std::fs::create_dir_all(&folder).unwrap();
    // Above red and green, below blue. On a block a picture begins at the upper left corner of a side, and one is as large.
    let color = RgbImage::from_fn(64, 64, |x, y| {
        image::Rgb(match (x < 32, y < 32) {
            (_, false) => [30, 30, 200],
            (true, true) => [200, 30, 30],
            (false, true) => [30, 200, 30],
        })
    });
    let save = |name: &str, picture: &RgbImage| {
        let path = folder.join(name);
        picture.save(&path).unwrap();
        path.display().to_string()
    };
    let color = save("color.png", &color);
    let even = save(
        "even.png",
        &RgbImage::from_pixel(64, 64, image::Rgb([128, 128, 255])),
    );
    let files = format!(
        "Q\tpicture\t1\t{color}\nQ\tpicture\t2\t{even}\nQ\tmaterial\tOurs\t1\t2\t2\t10\t0\n"
    );
    let block = part("block", "Block", [0.; 3], [10.; 3], [1.; 3]);
    let record = format!(
        "T\t0\nZ\tAmbient=0.8 0.8 0.8;OutdoorAmbient=0.8 0.8 0.8;Brightness=0\n{}T\t1\n",
        block.replace("Plastic\t\t1", "Slate\t\t1\tOurs")
    );
    // Above and below one stands so that `z` points up.
    for (side, from) in [
        ("right", "20 0 0"),
        ("left", "-20 0 0"),
        ("back", "0 0 20"),
        ("front", "0 0 -20"),
        ("top", "0 20 -0.01"),
        ("below", "0 -20 0.01"),
    ] {
        let (one, _) = drawn_with(side, &files, &record, &format!("{from} 0 0 0"));
        let [r, g, _] = light(&one, 138, 68);
        assert!(r > 1.5 * g, "{side}: red isn't at the left, {r} {g}");
        let [r, g, _] = light(&one, 182, 68);
        assert!(g > 1.5 * r, "{side}: green isn't at the right, {r} {g}");
        let [r, _, b] = light(&one, 182, 112);
        assert!(b > 1.5 * r, "{side}: blue isn't below, {r} {b}");
    }
    std::fs::remove_dir_all(&folder).unwrap();
}

#[test]
fn what_hangs_in_the_sun_throws_a_shadow() {
    // Seen from straight above but for a little, at the floor under a roof beside the camera's line.
    let bare = format!("T\t0\n{}T\t1\n", floor());
    let roof = part(
        "roof",
        "Block",
        [0., 60., 0.],
        [90., 1., 90.],
        [0.5, 0.5, 0.5],
    );
    let under = format!("T\t0\n{}{roof}T\t1\n", floor());
    let from = "0 20 30 0 0 0";
    let (sun, shade) = (drawn("sun", &bare, from).0, drawn("shade", &under, from).0);
    let (sun, shade) = (light(&sun, 160, 90)[1], light(&shade, 160, 90)[1]);
    assert!(
        shade < sun * 0.85,
        "in the sun {sun}, under the roof {shade}"
    );
}

#[test]
fn far_below_the_sun_shines_everywhere() {
    // An aircraft's sea lies deeper than the pictures of the sun reach. It was darker there, in a square.
    let sea = part("sea", "Block", [0., -2500., 0.], [1e6, 1., 1e6], [0.3; 3]);
    let (seen, _) = drawn("sea", &format!("T\t0\n{sea}T\t1\n"), "0 0 1 0 -100 0");
    let bright = |x: u32, y: u32| seen.get_pixel(x, y)[1];
    let steps = (0..180).flat_map(|y| (4..320).map(move |x| (x, y)));
    let edge = steps.map(|(x, y)| bright(x, y).abs_diff(bright(x - 4, y)));
    let edge = edge.max().unwrap();
    assert!(edge < 10, "an edge of {edge} on an empty sea");
}

/// Far more than a game has. It may take long, but it has to come out whole.
#[test]
fn fifty_thousand_parts_and_a_wall_before_the_eye() {
    let mut record = format!("T\t0\n{}", floor());
    for i in 0..50_000 {
        let (x, z) = ((i % 250) as f32 * 1.6 - 200., (i / 250) as f32 * 2. - 200.);
        let shape = ["Block", "Ball", "Cylinder", "Wedge"][i % 4];
        record += &part(
            &format!("p{i}"),
            shape,
            [x, 1., z],
            [1., 2., 1.],
            [0.2, 0.7, 0.2],
        );
    }
    record += "T\t1\n";
    let (many, took) = drawn("many", &record, "0 40 150 0 0 0");
    let [r, g, b] = light(&many, 160, 110);
    assert!(g > r && g > b, "so many green parts are {r} {g} {b}");
    println!("50,000 parts in {took:.1} s");

    // Four centimetres before a wall there is nothing but the wall. Nearer than 0.1 studs nothing is drawn (`NEAR`).
    let wall = part(
        "wall",
        "Block",
        [0., 5., -1.],
        [50., 50., 2.],
        [0.1, 0.1, 0.9],
    );
    let (near, _) = drawn(
        "near",
        &format!("T\t0\n{}{wall}T\t1\n", floor()),
        "0 5 0.15 0 5 -1",
    );
    for (x, y) in [(10, 10), (160, 90), (310, 170)] {
        let [r, g, b] = light(&near, x, y);
        assert!(
            b > 1.5 * r && b > 1.5 * g,
            "at {x} {y} the wall is {r} {g} {b}"
        );
    }
}

/// A lamp that hangs at the eye once left half of the picture's points black.
#[test]
fn a_lamp_at_the_eye_lights_every_point() {
    let night = "Z\tBrightness=0;Ambient=0 0 0;OutdoorAmbient=0 0 0\n";
    let lamp = "Y\tPointLight\t0 12 40 0 -1 0 80 3 90\t1 0.9 0.8\t0\n";
    let record = format!(
        "T\t0\n{night}{}{}{lamp}T\t1\n",
        floor(),
        part(
            "wall",
            "Block",
            [0., 20., -5.],
            [200., 60., 2.],
            [0.8, 0.8, 0.8]
        )
    );
    let (picture, _) = drawn("lamp", &record, "0 12 40 0 12 0");
    let black = (100..220).flat_map(|x| (40..100).map(move |y| (x, y)));
    let black = black.filter(|&(x, y)| picture.get_pixel(x, y).0.iter().all(|c| *c < 12));
    assert_eq!(black.count(), 0, "points without light");
}

/// Whether the red block is in the middle, to the left or to the right of each picture of a film.
#[test]
fn a_film_shows_looks_and_nothing_between_them() {
    let red = |x: f32| part("red", "Block", [x, 5., 0.], [4., 10., 4.], [0.9, 0.1, 0.1]);
    // It walks from the left to the right.
    let record = format!(
        "T\t0.00\n{}{}C\t0 6 40 1 0 0 0 1 0 60 320 180\nT\t0.50\n@\tred\t0 5 0 1 0 0 0 1 0\nT\t1.00\n@\tred\t5 5 0 1 0 0 0 1 0\nT\t1.50\n",
        floor(),
        red(-5.),
    );
    let folder = std::env::temp_dir().join(format!("look-{}-film", std::process::id()));
    std::fs::create_dir_all(&folder).unwrap();
    for (name, text) in [("files", ""), ("record", record.as_str())] {
        std::fs::write(folder.join(name), text).unwrap();
    }
    let film = |rate: &str| {
        Command::new(env!("CARGO_BIN_EXE_look"))
            .args(["files", "record", "out"].map(|name| folder.join(name)))
            .args(["320", "180", "0", "1", rate])
            .output()
            .unwrap()
    };
    let ran = film("2");
    assert!(
        ran.status.success(),
        "{}",
        String::from_utf8_lossy(&ran.stderr)
    );
    let place = |n: u32| {
        let picture = image::open(folder.join(format!("out/{n:06}.jpg")))
            .unwrap()
            .to_rgb8();
        let red: Vec<u32> = (0..320)
            .filter(|x| {
                let [r, g, _] = light(&picture, (*x).clamp(2, 317), 95);
                r > 2. * g
            })
            .collect();
        red[red.len() / 2]
    };
    let (left, middle, right) = (place(1), place(2), place(3));
    assert!(
        left < 145 && (150..170).contains(&middle) && right > 175,
        "it is at {left}, {middle} and {right}"
    );
    let more = film("4");
    let said = String::from_utf8_lossy(&more.stderr).to_string();
    assert!(
        !more.status.success() && said.contains("no look at second 0.25"),
        "{said}"
    );
    std::fs::remove_dir_all(&folder).unwrap();
}

/// Somebody who plays by hand begins with picture 0 (`play.py`), and nobody sees the one that only makes ready.
#[test]
fn picture_0_is_drawn_and_an_early_look_is_not() {
    let folder = std::env::temp_dir().join(format!("look-{}-asked", std::process::id()));
    std::fs::create_dir_all(&folder).unwrap();
    let record = format!(
        "T\t0.00\n{}C\t0 6 40 1 0 0 0 1 0 60 320 180\na\t \nT\t0.50\nA\t0 \nT\t1.00\nA\t1 \n",
        floor(),
    );
    for (name, text) in [("files", ""), ("record", record.as_str())] {
        std::fs::write(folder.join(name), text).unwrap();
    }
    let ran = Command::new(env!("CARGO_BIN_EXE_look"))
        .args(["files", "record", "out"].map(|name| folder.join(name)))
        .args(["320", "180"])
        .output()
        .unwrap();
    let said = String::from_utf8_lossy(&ran.stdout);
    let drawn: Vec<&str> = said
        .lines()
        .filter_map(|line| line.strip_prefix("drawn\t")?.split('\t').next())
        .collect();
    assert_eq!(
        drawn,
        ["0", "1"],
        "{said}{}",
        String::from_utf8_lossy(&ran.stderr)
    );
    std::fs::remove_dir_all(&folder).unwrap();
}
