//! Written by tools/cldr.py from CLDR 48.0.0: change that, not this.

/// A language a `text` block can be in: its case of `Language`, the plural
/// categories a whole count takes in it, and whether CLDR gives it a short
/// ordinal.
pub struct Lang {
    pub name: &'static str,
    pub plurals: &'static [&'static str],
    pub ordinal: bool,
}

pub const LANGUAGES: &[Lang] = &[
    Lang {
        name: "Albanian",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Arabic",
        plurals: &["Zero", "One", "Two", "Few", "Many", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Bengali",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Bokmal",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Bosnian",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Bulgarian",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Burmese",
        plurals: &["Other"],
        ordinal: false,
    },
    Lang {
        name: "ChineseSimplified",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "ChineseTraditional",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Croatian",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Czech",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Danish",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Dutch",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "English",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Estonian",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Filipino",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Finnish",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "French",
        plurals: &["One", "Many", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Georgian",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "German",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Greek",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Hindi",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Hungarian",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Indonesian",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Italian",
        plurals: &["One", "Many", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Japanese",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Kazakh",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Khmer",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Korean",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Latvian",
        plurals: &["Zero", "One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Lithuanian",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Malay",
        plurals: &["Other"],
        ordinal: false,
    },
    Lang {
        name: "Polish",
        plurals: &["One", "Few", "Many"],
        ordinal: false,
    },
    Lang {
        name: "Portuguese",
        plurals: &["One", "Many", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Romanian",
        plurals: &["One", "Few", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Russian",
        plurals: &["One", "Few", "Many"],
        ordinal: true,
    },
    Lang {
        name: "Serbian",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Sinhala",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Slovak",
        plurals: &["One", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Slovenian",
        plurals: &["One", "Two", "Few", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Spanish",
        plurals: &["One", "Many", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Swedish",
        plurals: &["One", "Other"],
        ordinal: true,
    },
    Lang {
        name: "Thai",
        plurals: &["Other"],
        ordinal: true,
    },
    Lang {
        name: "Turkish",
        plurals: &["One", "Other"],
        ordinal: false,
    },
    Lang {
        name: "Ukrainian",
        plurals: &["One", "Few", "Many"],
        ordinal: true,
    },
    Lang {
        name: "Vietnamese",
        plurals: &["Other"],
        ordinal: true,
    },
];
