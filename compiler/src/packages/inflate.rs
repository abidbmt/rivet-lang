//! DEFLATE (RFC 1951), read only: what a ZIP entry compressed with method 8
//! holds. Wally's packages come as such ZIP files.

/// The bytes a DEFLATE stream holds. `limit` stops a stream that would grow
/// past it, so a small download can't fill the disk.
pub fn inflate(data: &[u8], limit: usize) -> Result<Vec<u8>, String> {
    let mut r = Bits {
        data,
        at: 0,
        bit: 0,
    };
    let mut out: Vec<u8> = Vec::new();
    loop {
        let last = r.bits(1)? == 1;
        match r.bits(2)? {
            0 => {
                r.align();
                let len = r.u16()?;
                let nlen = r.u16()?;
                if len != !nlen {
                    return Err("a stored block's length fails its check".into());
                }
                let end = r.at + len as usize;
                let bytes = data
                    .get(r.at..end)
                    .ok_or("a stored block runs past the end")?;
                out.extend_from_slice(bytes);
                r.at = end;
            }
            1 => {
                let (lit, dist) = fixed();
                block(&mut r, &mut out, &lit, &dist, limit)?;
            }
            2 => {
                let (lit, dist) = dynamic(&mut r)?;
                block(&mut r, &mut out, &lit, &dist, limit)?;
            }
            _ => return Err("a block of an unknown kind".into()),
        }
        if out.len() > limit {
            return Err(format!("it holds more than {limit} bytes"));
        }
        if last {
            return Ok(out);
        }
    }
}

struct Bits<'a> {
    data: &'a [u8],
    at: usize,
    bit: u32,
}

impl Bits<'_> {
    fn bits(&mut self, n: u32) -> Result<u32, String> {
        let mut v = 0;
        for i in 0..n {
            let byte = *self.data.get(self.at).ok_or("the stream ends early")?;
            v |= (((byte >> self.bit) & 1) as u32) << i;
            self.bit += 1;
            if self.bit == 8 {
                self.bit = 0;
                self.at += 1;
            }
        }
        Ok(v)
    }

    fn align(&mut self) {
        if self.bit != 0 {
            self.bit = 0;
            self.at += 1;
        }
    }

    fn u16(&mut self) -> Result<u16, String> {
        let b = self
            .data
            .get(self.at..self.at + 2)
            .ok_or("the stream ends early")?;
        self.at += 2;
        Ok(u16::from_le_bytes([b[0], b[1]]))
    }
}

/// A canonical Huffman code: how many codes of each length, and the
/// symbols in code order.
struct Code {
    counts: [u16; 16],
    symbols: Vec<u16>,
}

impl Code {
    fn new(lengths: &[u8]) -> Result<Code, String> {
        let mut counts = [0u16; 16];
        for &l in lengths {
            counts[l as usize] += 1;
        }
        counts[0] = 0;
        let mut left: i32 = 1;
        for &c in &counts[1..] {
            left = left * 2 - c as i32;
            if left < 0 {
                return Err("a Huffman code with too many codes".into());
            }
        }
        let mut offs = [0u16; 16];
        for i in 1..15 {
            offs[i + 1] = offs[i] + counts[i];
        }
        let mut symbols = vec![0u16; lengths.len()];
        for (s, &l) in lengths.iter().enumerate() {
            if l != 0 {
                symbols[offs[l as usize] as usize] = s as u16;
                offs[l as usize] += 1;
            }
        }
        Ok(Code { counts, symbols })
    }

    fn decode(&self, r: &mut Bits) -> Result<u16, String> {
        let (mut code, mut first, mut index) = (0i32, 0i32, 0i32);
        for len in 1..16 {
            code |= r.bits(1)? as i32;
            let count = self.counts[len] as i32;
            if code - count < first {
                return Ok(self.symbols[(index + (code - first)) as usize]);
            }
            index += count;
            first += count;
            first <<= 1;
            code <<= 1;
        }
        Err("a code that is not in the block's table".into())
    }
}

fn fixed() -> (Code, Code) {
    let mut lengths = [0u8; 288];
    for (i, l) in lengths.iter_mut().enumerate() {
        *l = match i {
            0..=143 => 8,
            144..=255 => 9,
            256..=279 => 7,
            _ => 8,
        };
    }
    (Code::new(&lengths).unwrap(), Code::new(&[5u8; 30]).unwrap())
}

fn dynamic(r: &mut Bits) -> Result<(Code, Code), String> {
    const ORDER: [usize; 19] = [
        16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15,
    ];
    let nlen = r.bits(5)? as usize + 257;
    let ndist = r.bits(5)? as usize + 1;
    let ncode = r.bits(4)? as usize + 4;
    if nlen > 286 || ndist > 30 {
        return Err("a block with too many codes".into());
    }
    let mut lengths = [0u8; 19];
    for &i in ORDER.iter().take(ncode) {
        lengths[i] = r.bits(3)? as u8;
    }
    let lencode = Code::new(&lengths)?;
    let mut all = vec![0u8; nlen + ndist];
    let mut i = 0;
    while i < nlen + ndist {
        let sym = lencode.decode(r)?;
        let (value, times) = match sym {
            0..=15 => (sym as u8, 1),
            16 => {
                let prev = *all
                    .get(i.wrapping_sub(1))
                    .filter(|_| i > 0)
                    .ok_or("a repeat with nothing before it")?;
                (prev, 3 + r.bits(2)? as usize)
            }
            17 => (0, 3 + r.bits(3)? as usize),
            _ => (0, 11 + r.bits(7)? as usize),
        };
        if i + times > all.len() {
            return Err("code lengths run past their count".into());
        }
        all[i..i + times].fill(value);
        i += times;
    }
    if all[256] == 0 {
        return Err("a block with no end code".into());
    }
    Ok((Code::new(&all[..nlen])?, Code::new(&all[nlen..])?))
}

fn block(
    r: &mut Bits,
    out: &mut Vec<u8>,
    lit: &Code,
    dist: &Code,
    limit: usize,
) -> Result<(), String> {
    const LEN_BASE: [u16; 29] = [
        3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115,
        131, 163, 195, 227, 258,
    ];
    const LEN_EXTRA: [u8; 29] = [
        0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0,
    ];
    const DIST_BASE: [u16; 30] = [
        1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537,
        2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577,
    ];
    const DIST_EXTRA: [u8; 30] = [
        0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12,
        13, 13,
    ];
    loop {
        let sym = lit.decode(r)? as usize;
        if sym < 256 {
            out.push(sym as u8);
        } else if sym == 256 {
            return Ok(());
        } else {
            let s = sym - 257;
            if s >= 29 {
                return Err("a length code past the table".into());
            }
            let len = LEN_BASE[s] as usize + r.bits(LEN_EXTRA[s] as u32)? as usize;
            let d = dist.decode(r)? as usize;
            if d >= 30 {
                return Err("a distance code past the table".into());
            }
            let back = DIST_BASE[d] as usize + r.bits(DIST_EXTRA[d] as u32)? as usize;
            if back > out.len() {
                return Err("a distance back past the start".into());
            }
            let from = out.len() - back;
            for k in 0..len {
                let b = out[from + k];
                out.push(b);
            }
        }
        if out.len() > limit {
            return Err(format!("it holds more than {limit} bytes"));
        }
    }
}
