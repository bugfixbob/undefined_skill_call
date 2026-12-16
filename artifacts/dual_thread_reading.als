module dual_thread_reading

sig Hash {}

abstract sig Boundary {}
sig Segmentation extends Boundary {}
sig Governance extends Boundary {}

sig Segment {
  bounded_by: set Boundary,
  content: one Hash
}

sig Node {
  hash: one Hash,
  seg: one Segment,
  parents: set Node
}

// Content addressing: equal content and equal parent hashes imply equal hash.
fact ContentAddressed {
  all disj n, m: Node |
    n.seg = m.seg and n.parents.hash = m.parents.hash
    implies n.hash = m.hash
}

// Dedup: no two distinct nodes share a hash.
fact Dedup {
  all disj n, m: Node | n.hash != m.hash
}

// Acyclicity.
pred Acyclic { no n: Node | n in n.^parents }

// Segmentation and governance boundaries need not align, and the misalignment
// is itself a finding. The model must therefore permit it.
fact BoundariesMayMisalign {
  some s: Segment | #(s.bounded_by & Governance) > 0
}

// A segment straddling more than one governance boundary is a finding.
pred Straddles { some s: Segment | #(s.bounded_by & Governance) > 1 }

assert NoCycle { Acyclic }
assert DedupHolds { all disj n, m: Node | n.hash != m.hash }
assert StraddleIsPossible { some s: Segment | #(s.bounded_by & Governance) > 1 }

check NoCycle for 6
check DedupHolds for 6
check StraddleIsPossible for 6
