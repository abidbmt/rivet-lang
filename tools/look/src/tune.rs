//! What Roblox writes nothing about: how strong its light is, how its air thickens, how its camera bends light into a
//! picture. Every number here was fitted to pictures from Studio by `look fit`, on some of the views, and judged on others.

macro_rules! tune {
    ($($(#[$doc:meta])* $name:ident: $usual:expr, $low:expr, $high:expr;)*) => {
        #[derive(Clone, Copy, Debug)]
        pub struct Tune { $($(#[$doc])* pub $name: f32,)* }

        impl Default for Tune {
            fn default() -> Tune { Tune { $($name: $usual,)* } }
        }

        impl Tune {
            /// Each number's name, the least and the most it may be.
            pub const ALL: &[(&str, f32, f32)] = &[$((stringify!($name), $low, $high),)*];

            pub fn get(&self, name: &str) -> Option<f32> {
                match name { $(stringify!($name) => Some(self.$name),)* _ => None }
            }

            pub fn set(&mut self, name: &str, value: f32) {
                match name { $(stringify!($name) => self.$name = value,)* _ => {} }
            }
        }
    };
}

tune! {
    /// How much light the sun gives for a `Brightness` of 1.
    sun: 0.36, 0.05, 3.;
    /// Its color beside white.
    sun_green: 1., 0.7, 1.2;
    sun_blue: 1., 0.5, 1.2;
    /// What `Ambient`, `OutdoorAmbient` and the sky itself add.
    inside: 1., 0., 3.;
    outside: 1.73, 0., 3.;
    sky_light: 0.83, 0., 3.;
    /// How bright the sky's picture is shown.
    sky_shown: 1., 0.3, 3.;
    /// How strongly things mirror the sky, and the sun.
    mirror: 1.36, 0., 6.;
    spark: 6., 0., 12.;
    /// How soon the air hides things, how steeply, and how bright it is.
    air: 1.85, 0.1, 40.;
    air_bend: 1., 0.4, 3.;
    air_light: 1.38, 0.1, 2.;
    /// How soon the haze ends over the horizon.
    haze_ends: 60., 0.5, 600.;
    offset: 1., 0., 4.;
    /// How much what stands over a place takes of the sky's light.
    covered: 0.4, 0., 1.;
    /// How much brighter the ground's own materials are than their pictures and colors say.
    ground: 1.17, 0.5, 2.;
    /// How high the bumps of a picture stand.
    bumps: 1., 0., 3.;
    /// How sharp the border between two materials of the ground is, and how little their pictures' brightness moves it.
    border: 3., 1., 40.;
    border_even: 0.25, 0., 4.;
    /// How much of a picture of the ground is seen far away: less than 1 is sharper.
    fine: 1., 0.2, 2.;
    /// One part of the light alone, by its number in `lit`, written as `<view>.light`: 0 is all of it.
    part: 0., 0., 0.;
    lamps: 1.6, 0.2, 5.;
    neon: 1.6, 0.5, 4.;
    /// The camera: how much light it takes in, and how much of a film's curve it has.
    light: 0.69, 0.2, 3.;
    curve: 1., 0., 1.;
}
