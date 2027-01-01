//! Which sources this was made of, as one number. The Luau program carries
//! it (`rivet_native.made_of`) and so does the compiler (`standin.rs`), whose
//! tests stop when the two aren't of the same.

pub const MADE_OF: u64 = {
    let files: [&[u8]; 9] = [
        include_bytes!("dice.rs"),
        include_bytes!("float.rs"),
        include_bytes!("frame.rs"),
        include_bytes!("lib.rs"),
        include_bytes!("lua.rs"),
        include_bytes!("near.rs"),
        include_bytes!("overdue.rs"),
        include_bytes!("told.rs"),
        include_bytes!("../luau.patch"),
    ];
    // FNV-1a.
    let (mut sum, mut f) = (0xcbf2_9ce4_8422_2325_u64, 0);
    while f < files.len() {
        let mut i = 0;
        while i < files[f].len() {
            sum = (sum ^ files[f][i] as u64).wrapping_mul(0x100_0000_01b3);
            i += 1;
        }
        f += 1;
    }
    sum
};
