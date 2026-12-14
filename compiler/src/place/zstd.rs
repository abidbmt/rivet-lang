//! Zstandard decompression, as RFC 8878 describes it
//! (<https://www.rfc-editor.org/rfc/rfc8878>). Roblox Studio saves a place's
//! chunks with it (a test place saved by Studio 0.750, downloaded 2026-12-14:
//! every chunk but `END`). Only decompression: Rivet writes LZ4.
//!
//! Section numbers below are the RFC's.

/// Decompresses one or more frames into the bytes they hold.
pub fn decompress(data: &[u8]) -> Result<Vec<u8>, String> {
    let mut out = Vec::new();
    let mut r = Reader { data, at: 0 };
    while r.at < data.len() {
        let magic = r.u32()?;
        if magic & 0xFFFF_FFF0 == 0x184D_2A50 {
            // 3.1.2: a skippable frame.
            let size = r.u32()? as usize;
            r.take(size)?;
            continue;
        }
        if magic != 0xFD2F_B528 {
            return Err(format!("not a Zstandard frame (magic {magic:#x})"));
        }
        frame(&mut r, &mut out)?;
    }
    Ok(out)
}

struct Reader<'a> {
    data: &'a [u8],
    at: usize,
}

impl<'a> Reader<'a> {
    fn take(&mut self, n: usize) -> Result<&'a [u8], String> {
        let s = self
            .data
            .get(self.at..self.at + n)
            .ok_or("a Zstandard frame ends early")?;
        self.at += n;
        Ok(s)
    }
    fn u8(&mut self) -> Result<u8, String> {
        Ok(self.take(1)?[0])
    }
    fn le(&mut self, n: usize) -> Result<u64, String> {
        Ok(self
            .take(n)?
            .iter()
            .rev()
            .fold(0u64, |v, &b| (v << 8) | b as u64))
    }
    fn u32(&mut self) -> Result<u32, String> {
        Ok(self.le(4)? as u32)
    }
}

/// What carries from one block to the next within a frame.
#[derive(Default)]
struct State {
    huffman: Option<Huffman>,
    tables: [Option<Fse>; 3],
    repeat: [usize; 3],
}

/// 3.1.1: one frame, appended to `out`.
fn frame(r: &mut Reader, out: &mut Vec<u8>) -> Result<(), String> {
    let start = out.len();
    let descriptor = r.u8()?;
    let fcs_flag = descriptor >> 6;
    let single_segment = descriptor & 0x20 != 0;
    let checksum = descriptor & 0x04 != 0;
    let dict_flag = descriptor & 3;
    if descriptor & 0x08 != 0 {
        return Err("a Zstandard frame sets its reserved bit".into());
    }
    if !single_segment {
        r.u8()?; // Window_Descriptor: the whole output is kept, so it is not needed.
    }
    let dict_size = [0, 1, 2, 4][dict_flag as usize];
    if dict_size > 0 && r.le(dict_size)? != 0 {
        return Err("a Zstandard frame needs a dictionary".into());
    }
    let fcs_size = match fcs_flag {
        0 if single_segment => 1,
        0 => 0,
        1 => 2,
        2 => 4,
        _ => 8,
    };
    let content_size = if fcs_size == 0 {
        None
    } else {
        let v = r.le(fcs_size)?;
        Some(if fcs_size == 2 { v + 256 } else { v })
    };
    let mut state = State {
        repeat: [1, 4, 8],
        ..State::default()
    };
    loop {
        let header = r.le(3)? as u32;
        let last = header & 1 != 0;
        let kind = (header >> 1) & 3;
        let size = (header >> 3) as usize;
        match kind {
            0 => out.extend_from_slice(r.take(size)?),
            1 => {
                let b = r.u8()?;
                out.resize(out.len() + size, b);
            }
            2 => block(r.take(size)?, &mut state, out)?,
            _ => return Err("a Zstandard block of the reserved type".into()),
        }
        if last {
            break;
        }
    }
    if checksum {
        r.take(4)?; // The low 32 bits of XXH64; the chunk's length is checked instead.
    }
    if let Some(size) = content_size
        && (out.len() - start) as u64 != size
    {
        return Err("a Zstandard frame holds another size than it says".into());
    }
    Ok(())
}

/// 3.1.1.3: a compressed block: its literals, then the sequences that copy
/// them and earlier output.
fn block(data: &[u8], state: &mut State, out: &mut Vec<u8>) -> Result<(), String> {
    let (literals, used) = literals(data, state)?;
    let rest = &data[used..];
    let sequences = sequences(rest, state)?;
    let mut lit = 0;
    for (ll, offset_value, ml) in sequences {
        let lits = literals
            .get(lit..lit + ll)
            .ok_or("a Zstandard sequence reads past its literals")?;
        out.extend_from_slice(lits);
        lit += ll;
        // 3.1.1.5: the three most recent offsets.
        let rep = &mut state.repeat;
        let offset = if offset_value > 3 {
            let o = offset_value - 3;
            *rep = [o, rep[0], rep[1]];
            o
        } else {
            match offset_value - 1 + usize::from(ll == 0) {
                0 => rep[0],
                1 => {
                    *rep = [rep[1], rep[0], rep[2]];
                    rep[0]
                }
                2 => {
                    *rep = [rep[2], rep[0], rep[1]];
                    rep[0]
                }
                _ => {
                    let o = rep[0].wrapping_sub(1);
                    *rep = [o, rep[0], rep[1]];
                    o
                }
            }
        };
        if offset == 0 || offset > out.len() {
            return Err("a Zstandard match points before its start".into());
        }
        let from = out.len() - offset;
        for i in 0..ml {
            let b = out[from + i];
            out.push(b);
        }
    }
    out.extend_from_slice(&literals[lit..]);
    Ok(())
}

/// 3.1.1.3.1: the literals section, and how many bytes it took.
fn literals(data: &[u8], state: &mut State) -> Result<(Vec<u8>, usize), String> {
    let short = || "a Zstandard literals section ends early".to_string();
    let b0 = *data.first().ok_or_else(short)?;
    let kind = b0 & 3;
    let format = (b0 >> 2) & 3;
    let header = |n: usize| -> Result<u64, String> {
        Ok(data
            .get(..n)
            .ok_or_else(short)?
            .iter()
            .rev()
            .fold(0u64, |v, &b| (v << 8) | b as u64))
    };
    if kind < 2 {
        let (size, at) = match format {
            0 | 2 => ((b0 >> 3) as usize, 1),
            1 => ((header(2)? >> 4) as usize, 2),
            _ => ((header(3)? >> 4) as usize, 3),
        };
        return if kind == 0 {
            Ok((
                data.get(at..at + size).ok_or_else(short)?.to_vec(),
                at + size,
            ))
        } else {
            Ok((vec![*data.get(at).ok_or_else(short)?; size], at + 1))
        };
    }
    let (at, bits, streams) = match format {
        0 => (3, 10, 1),
        1 => (3, 10, 4),
        2 => (4, 14, 4),
        _ => (5, 18, 4),
    };
    let h = header(at)?;
    let mask = (1u64 << bits) - 1;
    let regenerated = ((h >> 4) & mask) as usize;
    let compressed = ((h >> (4 + bits)) & mask) as usize;
    let body = data.get(at..at + compressed).ok_or_else(short)?;
    let mut body_at = 0;
    if kind == 2 {
        let (table, used) = Huffman::read(body)?;
        state.huffman = Some(table);
        body_at = used;
    }
    let table = state
        .huffman
        .as_ref()
        .ok_or("Zstandard literals reuse a Huffman table that was never given")?;
    let body = &body[body_at..];
    let mut out = Vec::with_capacity(regenerated);
    if streams == 1 {
        table.decode(body, regenerated, &mut out)?;
    } else {
        if body.len() < 6 {
            return Err(short());
        }
        let s1 = u16::from_le_bytes([body[0], body[1]]) as usize;
        let s2 = u16::from_le_bytes([body[2], body[3]]) as usize;
        let s3 = u16::from_le_bytes([body[4], body[5]]) as usize;
        let each = regenerated.div_ceil(4);
        let mut at = 6;
        for (i, size) in [Some(s1), Some(s2), Some(s3), None].into_iter().enumerate() {
            let size = size.unwrap_or(body.len().saturating_sub(at));
            let stream = body.get(at..at + size).ok_or_else(short)?;
            let count = if i < 3 { each } else { regenerated - 3 * each };
            table.decode(stream, count, &mut out)?;
            at += size;
        }
    }
    Ok((out, at + compressed))
}

/// Reads a bit stream backwards from its end, as FSE and Huffman streams are
/// read (4.1, 4.2.2): the last byte's highest set bit marks where it starts,
/// and bits below the stream's first byte read as zero.
struct Backward<'a> {
    data: &'a [u8],
    /// Bits not yet read; below 0 once the stream has run out.
    left: i64,
}

impl<'a> Backward<'a> {
    fn new(data: &'a [u8]) -> Result<Self, String> {
        let last = *data.last().ok_or("an empty Zstandard bit stream")?;
        if last == 0 {
            return Err("a Zstandard bit stream ends in a zero byte".into());
        }
        let left = (data.len() as i64 - 1) * 8 + (7 - last.leading_zeros() as i64);
        Ok(Backward { data, left })
    }
    fn peek(&self, n: u32) -> u64 {
        if n == 0 {
            return 0;
        }
        let start = self.left - n as i64;
        let mut v = 0u64;
        for i in 0..n as i64 {
            let bit = start + i;
            if bit >= 0 {
                let b = self.data[(bit / 8) as usize] >> (bit % 8) & 1;
                v |= (b as u64) << i;
            }
        }
        v
    }
    fn read(&mut self, n: u32) -> u64 {
        let v = self.peek(n);
        self.left -= n as i64;
        v
    }
}

/// An FSE decoding table (4.1): for each state, its symbol, and the bits to
/// read and the baseline to add for the next state.
#[derive(Clone)]
struct Fse {
    log: u32,
    cells: Vec<(u16, u8, u32)>,
}

impl Fse {
    /// 4.1.1: a table description, read forward; also the bytes it took.
    fn read(data: &[u8], max_symbol: usize) -> Result<(Fse, usize), String> {
        let mut bit = 0usize;
        let get = |bit: usize, n: u32| -> u32 {
            let mut v = 0u32;
            for i in 0..n as usize {
                let at = bit + i;
                let b = data.get(at / 8).map_or(0, |b| b >> (at % 8) & 1);
                v |= (b as u32) << i;
            }
            v
        };
        let log = get(0, 4) + 5;
        bit += 4;
        let mut remaining: i32 = (1 << log) + 1;
        let mut threshold: i32 = 1 << log;
        let mut nb = log + 1;
        let mut counts: Vec<i32> = Vec::new();
        while remaining > 1 && counts.len() <= max_symbol {
            let max = (2 * threshold - 1) - remaining;
            let low = get(bit, nb - 1) as i32;
            let value = if low < max {
                bit += nb as usize - 1;
                low
            } else {
                let mut v = get(bit, nb) as i32;
                if v >= threshold {
                    v -= max;
                }
                bit += nb as usize;
                v
            };
            let count = value - 1;
            remaining -= count.abs();
            counts.push(count);
            if count == 0 {
                loop {
                    let repeat = get(bit, 2);
                    bit += 2;
                    counts.extend(std::iter::repeat_n(0, repeat as usize));
                    if repeat != 3 {
                        break;
                    }
                }
            }
            while remaining < threshold && nb > 1 {
                nb -= 1;
                threshold >>= 1;
            }
        }
        if remaining != 1 || counts.len() > max_symbol + 1 {
            return Err("a Zstandard FSE table is corrupt".into());
        }
        let used = bit.div_ceil(8);
        if used > data.len() {
            return Err("a Zstandard FSE table ends early".into());
        }
        Ok((Fse::build(&counts, log), used))
    }

    /// 4.1.1: the decoding table for a distribution.
    fn build(counts: &[i32], log: u32) -> Fse {
        let size = 1usize << log;
        let mut cells = vec![(0u16, 0u8, 0u32); size];
        let mut next = vec![0u32; counts.len()];
        let mut high = size - 1;
        for (s, &c) in counts.iter().enumerate() {
            if c == -1 {
                cells[high].0 = s as u16;
                high = high.wrapping_sub(1);
                next[s] = 1;
            } else {
                next[s] = c.max(0) as u32;
            }
        }
        let step = (size >> 1) + (size >> 3) + 3;
        let mask = size - 1;
        let mut pos = 0usize;
        for (s, &c) in counts.iter().enumerate() {
            for _ in 0..c.max(0) {
                cells[pos].0 = s as u16;
                loop {
                    pos = (pos + step) & mask;
                    if high == usize::MAX || pos <= high {
                        break;
                    }
                }
            }
        }
        for cell in cells.iter_mut() {
            let s = cell.0 as usize;
            let state = next[s];
            next[s] += 1;
            let bits = log - (31 - state.leading_zeros());
            cell.1 = bits as u8;
            cell.2 = (state << bits) - size as u32;
        }
        Fse { log, cells }
    }

    /// A table with one symbol, for RLE mode.
    fn single(symbol: u8) -> Fse {
        Fse {
            log: 0,
            cells: vec![(symbol as u16, 0, 0)],
        }
    }
}

/// A Huffman decoding table (4.2.1): indexed by the next `bits` bits.
struct Huffman {
    bits: u32,
    cells: Vec<(u8, u8)>,
}

impl Huffman {
    /// 4.2.1: a tree description, and the bytes it took.
    fn read(data: &[u8]) -> Result<(Huffman, usize), String> {
        let header = *data.first().ok_or("a Zstandard Huffman tree is missing")? as usize;
        let mut weights: Vec<u8> = Vec::new();
        let used = if header >= 128 {
            let n = header - 127;
            let bytes = data
                .get(1..1 + n.div_ceil(2))
                .ok_or("a Zstandard Huffman tree ends early")?;
            for i in 0..n {
                let b = bytes[i / 2];
                weights.push(if i % 2 == 0 { b >> 4 } else { b & 15 });
            }
            1 + n.div_ceil(2)
        } else {
            // 4.2.1.2: weights compressed with FSE, two states taking turns.
            let body = data
                .get(1..1 + header)
                .ok_or("a Zstandard Huffman tree ends early")?;
            let (table, at) = Fse::read(body, 255)?;
            if table.log > 6 {
                return Err("a Zstandard Huffman tree's FSE table is too fine".into());
            }
            let mut bits = Backward::new(&body[at..])?;
            let mut s1 = bits.read(table.log) as usize;
            let mut s2 = bits.read(table.log) as usize;
            loop {
                if weights.len() > 255 {
                    return Err("a Zstandard Huffman tree has too many weights".into());
                }
                let (sym, nb, base) = table.cells[s1];
                weights.push(sym as u8);
                s1 = base as usize + bits.read(nb as u32) as usize;
                if bits.left < 0 {
                    weights.push(table.cells[s2].0 as u8);
                    break;
                }
                let (sym, nb, base) = table.cells[s2];
                weights.push(sym as u8);
                s2 = base as usize + bits.read(nb as u32) as usize;
                if bits.left < 0 {
                    weights.push(table.cells[s1].0 as u8);
                    break;
                }
            }
            1 + header
        };
        // The last weight completes the sum to a power of 2.
        let total: u32 = weights
            .iter()
            .filter(|&&w| w > 0)
            .map(|&w| 1u32 << (w - 1))
            .sum();
        if total == 0 {
            return Err("a Zstandard Huffman tree has no weights".into());
        }
        let bits = 32 - total.leading_zeros();
        let left = (1u32 << bits) - total;
        if !left.is_power_of_two() || bits > 11 {
            return Err("a Zstandard Huffman tree is corrupt".into());
        }
        weights.push(left.trailing_zeros() as u8 + 1);
        // 4.2.1.3: codes go out by weight, lowest first, then by symbol.
        let size = 1usize << bits;
        let mut cells = vec![(0u8, 0u8); size];
        let mut pos = 0usize;
        for w in 1..=bits as u8 {
            for (s, _) in weights.iter().enumerate().filter(|&(_, &x)| x == w) {
                let len = 1usize << (w - 1);
                let nb = (bits + 1 - w as u32) as u8;
                for cell in cells.iter_mut().skip(pos).take(len) {
                    *cell = (s as u8, nb);
                }
                pos += len;
            }
        }
        if pos != size {
            return Err("a Zstandard Huffman tree does not fill its table".into());
        }
        Ok((Huffman { bits, cells }, used))
    }

    /// 4.2.2: `count` symbols from one stream.
    fn decode(&self, stream: &[u8], count: usize, out: &mut Vec<u8>) -> Result<(), String> {
        let mut bits = Backward::new(stream)?;
        for _ in 0..count {
            let (sym, nb) = self.cells[bits.peek(self.bits) as usize];
            out.push(sym);
            bits.left -= nb as i64;
        }
        if bits.left != 0 {
            return Err("a Zstandard Huffman stream is not read exactly".into());
        }
        Ok(())
    }
}

const LL_BASE: [u32; 36] = [
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 22, 24, 28, 32, 40, 48, 64,
    128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536,
];
const LL_BITS: [u32; 36] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 6, 7, 8, 9, 10, 11,
    12, 13, 14, 15, 16,
];
const ML_BASE: [u32; 53] = [
    3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27,
    28, 29, 30, 31, 32, 33, 34, 35, 37, 39, 41, 43, 47, 51, 59, 67, 83, 99, 131, 259, 515, 1027,
    2051, 4099, 8195, 16387, 32771, 65539,
];
const ML_BITS: [u32; 53] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 1, 1, 1, 2, 2, 3, 3, 4, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16,
];
// 3.1.1.3.2.2: the predefined distributions.
const LL_DEFAULT: [i32; 36] = [
    4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 1, 1, 1, 1, 1,
    -1, -1, -1, -1,
];
const ML_DEFAULT: [i32; 53] = [
    1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, -1, -1,
];
const OF_DEFAULT: [i32; 29] = [
    1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1,
];

/// 3.1.1.3.2: the sequences: (literals length, offset value, match length).
fn sequences(data: &[u8], state: &mut State) -> Result<Vec<(usize, usize, usize)>, String> {
    let short = || "a Zstandard sequences section ends early".to_string();
    let mut r = Reader { data, at: 0 };
    let b0 = r.u8()? as usize;
    let count = match b0 {
        0 => return Ok(Vec::new()),
        1..=127 => b0,
        128..=254 => ((b0 - 128) << 8) + r.u8()? as usize,
        _ => r.u8()? as usize + ((r.u8()? as usize) << 8) + 0x7F00,
    };
    let modes = r.u8()?;
    // Literals lengths, offsets, then match lengths.
    let kinds: [(u8, &[i32], u32, usize, usize); 3] = [
        (modes >> 6, &LL_DEFAULT, 6, 35, 9),
        (modes >> 4 & 3, &OF_DEFAULT, 5, 31, 8),
        (modes >> 2 & 3, &ML_DEFAULT, 6, 52, 9),
    ];
    for (i, (mode, default, log, max_symbol, max_log)) in kinds.into_iter().enumerate() {
        let table = match mode {
            0 => Fse::build(default, log),
            1 => Fse::single(r.u8()?),
            2 => {
                let (t, used) = Fse::read(&data[r.at..], max_symbol)?;
                if t.log > max_log as u32 {
                    return Err("a Zstandard sequence table is too fine".into());
                }
                r.at += used;
                t
            }
            _ => state.tables[i]
                .clone()
                .ok_or("a Zstandard block repeats a table that was never given")?,
        };
        state.tables[i] = Some(table);
    }
    let [ll_t, of_t, ml_t] = &state.tables;
    let (ll_t, of_t, ml_t) = (
        ll_t.as_ref().unwrap(),
        of_t.as_ref().unwrap(),
        ml_t.as_ref().unwrap(),
    );
    let mut bits = Backward::new(data.get(r.at..).ok_or_else(short)?)?;
    let mut ll_s = bits.read(ll_t.log) as usize;
    let mut of_s = bits.read(of_t.log) as usize;
    let mut ml_s = bits.read(ml_t.log) as usize;
    let mut out = Vec::with_capacity(count);
    for i in 0..count {
        let ll_code = ll_t.cells[ll_s].0 as usize;
        let of_code = of_t.cells[of_s].0 as u32;
        let ml_code = ml_t.cells[ml_s].0 as usize;
        if ll_code > 35 || ml_code > 52 || of_code > 31 {
            return Err("a Zstandard sequence has a code out of range".into());
        }
        let offset = (1u64 << of_code) + bits.read(of_code);
        let ml = ML_BASE[ml_code] as u64 + bits.read(ML_BITS[ml_code]);
        let ll = LL_BASE[ll_code] as u64 + bits.read(LL_BITS[ll_code]);
        out.push((ll as usize, offset as usize, ml as usize));
        if i + 1 < count {
            let (_, nb, base) = ll_t.cells[ll_s];
            ll_s = base as usize + bits.read(nb as u32) as usize;
            let (_, nb, base) = ml_t.cells[ml_s];
            ml_s = base as usize + bits.read(nb as u32) as usize;
            let (_, nb, base) = of_t.cells[of_s];
            of_s = base as usize + bits.read(nb as u32) as usize;
        }
    }
    if bits.left != 0 {
        return Err("a Zstandard sequence stream is not read exactly".into());
    }
    Ok(out)
}
