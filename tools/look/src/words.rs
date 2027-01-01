//! What lies over the picture: signs in the world, and the player's screen, both laid out by the stand-in as Roblox does.
//! Roblox's own letters aren't free: Figtree stands in for them, as wide as theirs would be. Those of its letters that are
//! free are here as they are (`fonts/OFL.txt`).

use crate::scene::{Scene, Sign};
use image::RgbaImage;
use resvg::{tiny_skia, usvg};
use std::sync::Arc;

pub struct Words {
    with: usvg::Options<'static>,
}

/// A picture, how far each of its points is from the eye, and by how much it is larger than the player's screen.
struct Page<'a> {
    picture: &'a mut RgbaImage,
    far: Option<&'a [f32]>,
    larger: f32,
}

impl Words {
    pub fn new() -> Words {
        let mut fonts = usvg::fontdb::Database::new();
        for font in [
            include_bytes!("../fonts/Figtree_400Regular.ttf").as_slice(),
            include_bytes!("../fonts/Figtree_500Medium.ttf"),
            include_bytes!("../fonts/Figtree_600SemiBold.ttf"),
            include_bytes!("../fonts/Figtree_700Bold.ttf"),
            include_bytes!("../fonts/Figtree_800ExtraBold.ttf"),
            include_bytes!("../fonts/EBGaramond_400Regular.ttf"),
            include_bytes!("../fonts/Inconsolata_400Regular.ttf"),
            include_bytes!("../fonts/RobotoMono_400Regular.ttf"),
            include_bytes!("../fonts/RobotoMono_700Bold.ttf"),
            include_bytes!("../fonts/Sarpanch_400Regular.ttf"),
        ] {
            fonts.load_font_data(font.to_vec());
        }
        // For every font that isn't here.
        fonts.set_sans_serif_family("Figtree");
        fonts.set_serif_family("EB Garamond");
        fonts.set_monospace_family("Roboto Mono");
        fonts.set_cursive_family("Figtree");
        fonts.set_fantasy_family("Figtree");
        Words {
            with: usvg::Options {
                font_family: "Figtree".into(),
                fontdb: Arc::new(fonts),
                ..Default::default()
            },
        }
    }

    /// Lays a scene's words over its picture. `far` is needed only by a sign that something may stand before.
    pub fn over(
        &self,
        scene: &Scene,
        picture: &mut RgbaImage,
        far: Option<&[f32]>,
    ) -> Result<(), String> {
        let larger = picture.width() as f32 / scene.size[0].max(1.);
        let mut page = Page {
            picture,
            far,
            larger,
        };
        let mut signs: Vec<&Sign> = scene.signs.iter().collect();
        signs.sort_by(|a, b| b.far.total_cmp(&a.far));
        for sign in signs {
            let behind = (!sign.on_top).then_some(sign.far);
            self.lay(&mut page, &sign.svg, sign.at, behind)?;
        }
        self.lay(&mut page, &scene.screen, [0., 0.], None)
    }

    /// A page by itself, as large as it says and no longer than `most`, clear where nothing is.
    pub fn alone(&self, svg: &str, most: u32) -> Result<RgbaImage, String> {
        let tree = usvg::Tree::from_str(svg, &self.with)
            .map_err(|e| format!("a screen that can't be read: {e}"))?;
        let [wide, high] =
            [tree.size().width(), tree.size().height()].map(|v| (v.round() as u32).clamp(1, most));
        let mut own = tiny_skia::Pixmap::new(wide, high).ok_or("a screen without a size")?;
        let put = tiny_skia::Transform::from_scale(
            wide as f32 / tree.size().width(),
            high as f32 / tree.size().height(),
        );
        resvg::render(&tree, put, &mut own.as_mut());
        Ok(RgbaImage::from_fn(wide, high, |x, y| {
            let p = own.pixels()[(y * wide + x) as usize].demultiply();
            image::Rgba([p.red(), p.green(), p.blue(), p.alpha()])
        }))
    }

    /// A page for the graphics card, so many times as large as it says, and moved by less than a dot: how wide and high it is,
    /// and its dots, each color with its share of them.
    pub fn page(&self, svg: &str, larger: f32, by: [f32; 2]) -> Option<(u32, u32, Vec<u8>)> {
        let tree = usvg::Tree::from_str(svg, &self.with).ok()?;
        let size = tree.size();
        let [wide, high] = [size.width(), size.height()].map(|n| (n * larger).ceil() as u32 + 1);
        let mut own = tiny_skia::Pixmap::new(wide, high)?;
        let put = tiny_skia::Transform::from_scale(larger, larger).post_translate(by[0], by[1]);
        resvg::render(&tree, put, &mut own.as_mut());
        Some((wide, high, own.take()))
    }

    /// Lays one page of words over a picture of the same size.
    pub fn write(&self, picture: &mut RgbaImage, svg: &str) -> Result<(), String> {
        let mut page = Page {
            picture,
            far: None,
            larger: 1.,
        };
        self.lay(&mut page, svg, [0., 0.], None)
    }

    fn lay(
        &self,
        page: &mut Page,
        svg: &str,
        at: [f32; 2],
        behind: Option<f32>,
    ) -> Result<(), String> {
        if svg.is_empty() {
            return Ok(());
        }
        let tree = usvg::Tree::from_str(svg, &self.with)
            .map_err(|e| format!("words that can't be read: {e}"))?;
        let k = page.larger;
        let (left, top) = ((at[0] * k).floor(), (at[1] * k).floor());
        let size = tree.size();
        let (wide, high) = (
            (size.width() * k).ceil() as u32 + 1,
            (size.height() * k).ceil() as u32 + 1,
        );
        let Some(mut own) = tiny_skia::Pixmap::new(wide, high) else {
            return Ok(());
        };
        let put = tiny_skia::Transform::from_scale(k, k)
            .post_translate(at[0] * k - left, at[1] * k - top);
        resvg::render(&tree, put, &mut own.as_mut());
        let (long, tall) = page.picture.dimensions();
        for (i, p) in own.pixels().iter().enumerate() {
            let (x, y) = (
                left as i64 + (i as u32 % wide) as i64,
                top as i64 + (i as u32 / wide) as i64,
            );
            if p.alpha() == 0 || x < 0 || y < 0 || x >= long as i64 || y >= tall as i64 {
                continue;
            }
            if let (Some(sign), Some(far)) = (behind, page.far)
                && far[(y * long as i64 + x) as usize] < sign - 0.05
            {
                continue;
            }
            let under = page.picture.get_pixel_mut(x as u32, y as u32);
            let rest = 255 - p.alpha() as u32;
            for (c, own) in under.0.iter_mut().zip([p.red(), p.green(), p.blue()]) {
                *c = (own as u32 + *c as u32 * rest / 255).min(255) as u8;
            }
        }
        Ok(())
    }
}
