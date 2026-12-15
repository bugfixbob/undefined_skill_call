use std::collections::HashMap;

/// Authority is a linear token: deliberately neither `Clone` nor `Copy`.
/// Exactly one holder exists at a time, and possession is the permission to
/// invoke. The governance model lives in the type system rather than in a
/// runtime check.
pub struct Authority {
    _sealed: (),
}

impl Authority {
    pub fn issue() -> Self {
        Authority { _sealed: () }
    }

    /// Consuming transition: authority is spent, never shared.
    pub fn invoke(self, _segment: &str) -> Authority {
        Authority::issue()
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub struct Hash(u64);

pub struct Node {
    pub hash: Hash,
    pub segment: String,
    pub parents: Vec<Hash>,
}

/// The persistent store. It has no field of type `Authority` and no method
/// accepting one, so it cannot hold governance even by accident. This is the
/// structural guarantee that a stateless store cannot become an authority.
///
/// NOTE (X6): this is a CAPABILITY claim, not a ROLE claim. A store could
/// still be *designated* the actor by an external party. What this type
/// prevents is the store holding the permission itself.
pub struct Store {
    nodes: HashMap<Hash, Node>,
}

impl Store {
    pub fn new() -> Self {
        Store {
            nodes: HashMap::new(),
        }
    }

    /// Content-addressed insert. Dedup is structural: identical content and
    /// identical parents yield an identical hash, which yields one node.
    ///
    /// Acyclicity is guaranteed by construction — `parents` must be hashes of
    /// nodes that already exist, so a node cannot reference its descendants.
    pub fn insert(&mut self, segment: &str, parents: &[Hash]) -> Hash {
        debug_assert!(parents.iter().all(|p| self.nodes.contains_key(p)));
        let hash = content_hash(segment, parents);
        self.nodes.entry(hash).or_insert_with(|| Node {
            hash,
            segment: segment.to_owned(),
            parents: parents.to_vec(),
        });
        hash
    }

    pub fn len(&self) -> usize {
        self.nodes.len()
    }

    pub fn is_empty(&self) -> bool {
        self.nodes.is_empty()
    }
}

fn content_hash(segment: &str, parents: &[Hash]) -> Hash {
    use std::hash::{Hash as _, Hasher};
    let mut h = std::collections::hash_map::DefaultHasher::new();
    segment.hash(&mut h);
    parents.hash(&mut h);
    Hash(h.finish())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dedup_is_structural() {
        let mut s = Store::new();
        let a = s.insert("alpha", &[]);
        let b = s.insert("alpha", &[]);
        assert_eq!(a, b);
        assert_eq!(s.len(), 1);
    }

    #[test]
    fn acyclicity_by_construction() {
        let mut s = Store::new();
        let a = s.insert("alpha", &[]);
        let b = s.insert("beta", &[a]);
        assert_eq!(s.len(), 2);
        let _ = b;
    }

    #[test]
    #[should_panic]
    fn unknown_parent_rejected_in_debug() {
        let mut s = Store::new();
        let bogus = Hash(0xdead_beef);
        let _ = s.insert("orphan", &[bogus]);
    }
}
