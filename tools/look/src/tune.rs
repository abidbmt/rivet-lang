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
    sun: 0.5065, 0.05, 3.;
    /// Its color beside white.
    sun_green: 1., 0.7, 1.2;
    sun_blue: 1., 0.5, 1.2;
    /// What `Ambient`, `OutdoorAmbient` and the sky itself add.
    inside: 1., 0., 3.;
    outside: 1., 0., 3.;
    sky_light: 1., 0., 3.;
    /// How bright the sky's picture is shown.
    sky_shown: 0.975, 0.3, 3.;
    /// How strongly things mirror the sky, and the sun.
    mirror: 1., 0., 6.;
    spark: 1., 0., 12.;
    /// How soon the air hides things: times the density four times over, a stud.
    air: 0.104, 0.01, 1.;
    /// How much of the sky the haze covers, and how bright it is.
    haze: 0.0205, 0.001, 0.1;
    haze_light: 1.015, 0.1, 2.;
    /// How much of the sky has to be left over a place for its whole light. Roblox reckons this in blocks of about four
    /// studs, where light also comes in through doors and thin walls. Ours knows only what stands above.
    covered: 0.08, 0., 1.;
    /// How much brighter the ground's own materials are than their pictures and colors say.
    ground: 1., 0.5, 2.;
    /// How high the bumps of a picture stand.
    bumps: 1., 0., 3.;
    /// One part of the light alone, by its number in `lit`, written as `<view>.light`: 0 is all of it.
    part: 0., 0., 0.;
    lamps: 1., 0.2, 5.;
    /// How strongly a thing shines in the light of a lamp, beside its shine in the sun: six views of the crypt in Studio.
    lamp_spark: 0.75, 0., 3.;
    /// How bright Neon is: this, times the light of its color twice over.
    neon: 12.9, 1., 30.;
    /// The camera: how much light it takes in.
    light: 1., 0.2, 3.;
}
