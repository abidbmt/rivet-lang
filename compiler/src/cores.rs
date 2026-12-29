//! Work shared among the machine's cores.
//!
//! Each test and story runs in a Luau of its own, so a game's tests can run
//! side by side. However many callers ask at once, as the case tests do for
//! every game, no more pieces run at a time than the machine has cores.

use std::hash::{Hash, Hasher};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::{Condvar, Mutex};

/// How many pieces run now, over every caller.
static RUNNING: Mutex<usize> = Mutex::new(0);
static ENDED: Condvar = Condvar::new();

/// A piece's place among those that run, given back when it is dropped.
struct Place;

impl Place {
    fn take() -> Place {
        let mut running = RUNNING.lock().unwrap();
        while *running >= count() {
            running = ENDED.wait(running).unwrap();
        }
        *running += 1;
        Place
    }
}

impl Drop for Place {
    fn drop(&mut self) {
        *RUNNING.lock().unwrap() -= 1;
        ENDED.notify_one();
    }
}

fn count() -> usize {
    std::thread::available_parallelism().map_or(1, |n| n.get())
}

/// `each` of 0 up to `pieces`, side by side, and what each gave in their
/// order. A piece must not call this itself: it holds its place meanwhile.
pub fn on_each<T: Send>(pieces: usize, each: impl Fn(usize) -> T + Sync) -> Vec<T> {
    in_order((0..pieces).collect(), each)
}

/// `on_each` for the tests named so, in the order of `longest_first`: a long
/// one that starts last keeps every other core waiting for it.
pub fn on_each_named<T: Send>(names: &[String], each: impl Fn(usize) -> T + Sync) -> Vec<T> {
    let mut order: Vec<usize> = (0..names.len()).collect();
    longest_first(&mut order, |i| &names[i]);
    in_order(order, |i| {
        let start = std::time::Instant::now();
        let gave = each(i);
        lasted(&names[i], start.elapsed().as_millis());
        gave
    })
}

/// Puts first what lasted longest the last time, and before that whatever
/// never ran here. How long each lasted is kept beside the machine's other
/// passing files, and nothing but the order hangs on it.
pub fn longest_first<'a>(order: &mut [usize], name: impl Fn(usize) -> &'a str) {
    order.sort_by_cached_key(|&i| {
        let said = std::fs::read_to_string(kept_at(name(i))).ok();
        let before = said.and_then(|s| s.trim().parse::<u128>().ok());
        std::cmp::Reverse(before.unwrap_or(u128::MAX))
    });
}

/// Notes how long something lasted, for `longest_first`.
pub fn lasted(name: &str, ms: u128) {
    let at = kept_at(name);
    let _ = std::fs::create_dir_all(at.parent().unwrap());
    let _ = std::fs::write(at, ms.to_string());
}

fn kept_at(name: &str) -> std::path::PathBuf {
    let mut hash = std::hash::DefaultHasher::new();
    name.hash(&mut hash);
    std::env::temp_dir()
        .join("rivet-lasted")
        .join(format!("{:016x}", hash.finish()))
}

/// `each` of the pieces of `order`, begun in that order, side by side, and
/// what each gave by its number.
fn in_order<T: Send>(order: Vec<usize>, each: impl Fn(usize) -> T + Sync) -> Vec<T> {
    let pieces = order.len();
    let next = AtomicUsize::new(0);
    let done = Mutex::new(Vec::with_capacity(pieces));
    std::thread::scope(|s| {
        for _ in 0..pieces.min(count()) {
            s.spawn(|| {
                while let Some(&i) = order.get(next.fetch_add(1, Ordering::Relaxed)) {
                    let place = Place::take();
                    let gave = each(i);
                    drop(place);
                    done.lock().unwrap().push((i, gave));
                }
            });
        }
    });
    let mut done = done.into_inner().unwrap();
    done.sort_by_key(|(i, _)| *i);
    done.into_iter().map(|(_, gave)| gave).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pieces_come_back_in_their_order_and_never_outnumber_the_cores() {
        let (now, most) = (AtomicUsize::new(0), AtomicUsize::new(0));
        let all = || {
            on_each(40, |i| {
                most.fetch_max(now.fetch_add(1, Ordering::SeqCst) + 1, Ordering::SeqCst);
                std::thread::sleep(std::time::Duration::from_millis((40 - i as u64) % 3));
                now.fetch_sub(1, Ordering::SeqCst);
                i * i
            })
        };
        std::thread::scope(|s| {
            let runs: Vec<_> = (0..4).map(|_| s.spawn(all)).collect();
            for run in runs {
                let squares: Vec<usize> = (0..40).map(|i| i * i).collect();
                assert_eq!(run.join().unwrap(), squares);
            }
        });
        assert!(most.into_inner() <= count());
    }

    #[test]
    fn the_longest_begins_first_the_next_time() {
        let names: Vec<String> = [30, 1, 90, 10]
            .iter()
            .map(|ms| format!("{ms} ms of cores.rs, {}", std::process::id()))
            .collect();
        let long = |i: usize| -> u64 { names[i].split(' ').next().unwrap().parse().unwrap() };
        let gave = on_each_named(&names, |i| {
            std::thread::sleep(std::time::Duration::from_millis(long(i)));
            i
        });
        assert_eq!(gave, [0, 1, 2, 3]);
        for (i, name) in names.iter().enumerate() {
            let noted = std::fs::read_to_string(kept_at(name)).unwrap();
            assert!(noted.parse::<u64>().unwrap() >= long(i));
            // A busy machine may have kept the short ones for longer than the long one, so the
            // order is tried with times of its own.
            lasted(name, long(i).into());
        }
        let mut order = vec![0, 1, 2, 3];
        longest_first(&mut order, |i| &names[i]);
        assert_eq!(order, [2, 0, 3, 1]);
    }
}
