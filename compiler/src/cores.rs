//! Work shared among the machine's cores.
//!
//! Each test and story runs in a Luau of its own, so a game's tests can run
//! side by side. However many callers ask at once, as the case tests do for
//! every game, no more pieces run at a time than the machine has cores.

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
    let next = AtomicUsize::new(0);
    let done = Mutex::new(Vec::with_capacity(pieces));
    std::thread::scope(|s| {
        for _ in 0..pieces.min(count()) {
            s.spawn(|| {
                loop {
                    let i = next.fetch_add(1, Ordering::Relaxed);
                    if i >= pieces {
                        break;
                    }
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
}
