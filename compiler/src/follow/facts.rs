//! What each step of `follow` asks of the program again, worked out once:
//! nothing changes the program until all of them are done.

use std::collections::BTreeSet;
use std::sync::{Arc, Mutex, OnceLock};

use super::lets;
use crate::fast::{HashMap, HashSet};
use crate::typed::{Block, LocalId, Program, ShowKey};
use crate::types::TypeId;

pub struct Facts<'a> {
    pub p: &'a Program,
    blocks: OnceLock<Vec<&'a Block>>,
    holding: OnceLock<HashSet<LocalId>>,
    keys: Mutex<HashMap<TypeId, Arc<BTreeSet<ShowKey>>>>,
}

impl<'a> Facts<'a> {
    pub fn new(p: &'a Program) -> Facts<'a> {
        Facts {
            p,
            blocks: OnceLock::new(),
            holding: OnceLock::new(),
            keys: Mutex::default(),
        }
    }

    /// Every block of the program (`lets::blocks`).
    pub fn blocks(&self) -> &[&'a Block] {
        self.blocks.get_or_init(|| lets::blocks(self.p))
    }

    /// Every `let` that holds a struct, list or map.
    pub fn holding(&self) -> &HashSet<LocalId> {
        self.holding.get_or_init(|| lets::holding(self))
    }

    /// What a value of a type holds, as keys (`type_keys`).
    pub fn keys(&self, ty: TypeId) -> Arc<BTreeSet<ShowKey>> {
        let mut keys = self.keys.lock().unwrap();
        let of = keys.entry(ty);
        of.or_insert_with(|| Arc::new(super::type_keys(self.p, ty)))
            .clone()
    }

    /// What a name holds, as keys.
    pub fn held(&self, l: LocalId) -> Arc<BTreeSet<ShowKey>> {
        self.keys(self.p.locals[l as usize].ty)
    }
}
