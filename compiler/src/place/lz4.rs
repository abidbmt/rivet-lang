//! LZ4 blocks, as Roblox's binary format compresses its chunks
//! (<https://github.com/lz4/lz4/blob/dev/doc/lz4_Block_format.md>). A block
//! is a run of sequences: a token whose high four bits count literals and low
//! four bits a match's length less 4, either one followed by more length bytes
//! when it reads 15, the literals, then the match's offset back, two bytes,
//! little-endian. The last sequence has literals only.

/// Expands a block to the `size` bytes it holds.
pub fn decompress(data: &[u8], size: usize) -> Result<Vec<u8>, String> {
    let bad = || "an LZ4 chunk ends early or points before its start".to_string();
    let mut out = Vec::with_capacity(size);
    let mut at = 0;
    while at < data.len() {
        let token = data[at];
        at += 1;
        let mut literals = (token >> 4) as usize;
        if literals == 15 {
            loop {
                let more = *data.get(at).ok_or_else(bad)?;
                at += 1;
                literals += more as usize;
                if more != 255 {
                    break;
                }
            }
        }
        out.extend_from_slice(data.get(at..at + literals).ok_or_else(bad)?);
        at += literals;
        if at == data.len() {
            break;
        }
        let offset = u16::from_le_bytes([
            *data.get(at).ok_or_else(bad)?,
            *data.get(at + 1).ok_or_else(bad)?,
        ]) as usize;
        at += 2;
        let mut length = (token & 15) as usize;
        if length == 15 {
            loop {
                let more = *data.get(at).ok_or_else(bad)?;
                at += 1;
                length += more as usize;
                if more != 255 {
                    break;
                }
            }
        }
        length += 4;
        if offset == 0 || offset > out.len() {
            return Err(bad());
        }
        let from = out.len() - offset;
        // A match may overlap what it writes, so it is copied a byte at a time.
        for i in 0..length {
            let b = out[from + i];
            out.push(b);
        }
    }
    if out.len() != size {
        return Err(format!(
            "an LZ4 chunk held {} bytes where its header says {size}",
            out.len()
        ));
    }
    Ok(out)
}

/// Compresses a block. Greedy, with one table of where each 4 bytes were last
/// seen: fast and good enough for files of a few hundred KB.
pub fn compress(data: &[u8]) -> Vec<u8> {
    const MIN_MATCH: usize = 4;
    // The format's rules: the last 5 bytes are literals, and the last match
    // starts at least 12 bytes before the end.
    const LAST_LITERALS: usize = 5;
    const MF_LIMIT: usize = 12;
    let mut out = Vec::with_capacity(data.len() / 2 + 16);
    let mut table = vec![usize::MAX; 1 << 14];
    let hash = |at: usize| -> usize {
        let v = u32::from_le_bytes([data[at], data[at + 1], data[at + 2], data[at + 3]]);
        (v.wrapping_mul(2_654_435_761) >> 18) as usize
    };
    let mut anchor = 0;
    let mut at = 0;
    if data.len() >= MF_LIMIT {
        let limit = data.len() - MF_LIMIT;
        while at <= limit {
            let h = hash(at);
            let seen = table[h];
            table[h] = at;
            if seen != usize::MAX
                && at - seen <= 65535
                && data[seen..seen + MIN_MATCH] == data[at..at + MIN_MATCH]
            {
                let end = data.len() - LAST_LITERALS;
                let mut length = MIN_MATCH;
                while at + length < end && data[seen + length] == data[at + length] {
                    length += 1;
                }
                sequence(&mut out, &data[anchor..at], Some((at - seen, length)));
                at += length;
                anchor = at;
            } else {
                at += 1;
            }
        }
    }
    sequence(&mut out, &data[anchor..], None);
    out
}

fn sequence(out: &mut Vec<u8>, literals: &[u8], matched: Option<(usize, usize)>) {
    let lit = literals.len();
    let ml = matched.map_or(0, |(_, l)| l - 4);
    out.push(((lit.min(15) as u8) << 4) | ml.min(15) as u8);
    length_bytes(out, lit);
    out.extend_from_slice(literals);
    if let Some((offset, _)) = matched {
        out.extend_from_slice(&(offset as u16).to_le_bytes());
        length_bytes(out, ml);
    }
}

fn length_bytes(out: &mut Vec<u8>, n: usize) {
    if n >= 15 {
        let mut rest = n - 15;
        while rest >= 255 {
            out.push(255);
            rest -= 255;
        }
        out.push(rest as u8);
    }
}
