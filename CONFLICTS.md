# Conflicts

Unresolved matter for the `claim-reading-under-frame` artifact set. Nothing here is resolved. This file is the record of what the artifact set does not settle.

| ID | Status | About | Detail |
|---|---|---|---|
| X1 | open | Acyclicity | Checked invariant (TLA+, Alloy) vs structural guarantee (Rust) vs insertion precondition (Python). Three mechanisms, one property. Which is normative? A structural guarantee is stronger but constrains the API; a checked invariant is weaker but permits arbitrary construction. |
| X2 | open | Dedup | Four mechanisms: action precondition (TLA+), fact (Alloy), `or_insert_with` (Rust), `setdefault` (Python). Only Rust's is load-bearing for termination. |
| X3 | open | Termination | Fairness-based liveness (TLA+) vs measure decrease (Agda) vs hash stability (Python). These can disagree. A system may satisfy one and not the others, and nothing in the set says which governs. |
| X4 | open | Explosion bound | Coq bounds nodes by marks. Edges are superlinear under fan-out. The edge bound is unstated and may not be linear. |
| X5 | open | Citability | Lean makes `coherent` non-citable. The base skill treats frames as load-bearing. A frame is load-bearing and non-citable — coherent, but it means the most important status is the one that cannot be cited. |
| X6 | open | Store authority | Dafny permits store governance within retention. Rust forbids it entirely. Likely a role/capability distinction rather than a contradiction, but neither artifact establishes that reading. |
| X7 | premised | Agda measure | Resolved to a premise, not a solution. Lexicographic ordering on `(pending, located)`. Establishes drain termination and models the real transition. Withholds three things — see X9. |
| X8 | closed | `erase` vs `filter` | `filter` is normative. `erase` is sound only under `Nodup`. TLA+ (`pending \ {s}`) and Quint (`pending.exclude(Set(s))`) use set difference, which is `filter` semantics. Lean now agrees. |
| X9 | open | Secondary component governance | A lexicographic order whose second component never governs is a unary measure wearing a pair. The premise earns its name only if `located` becomes primary somewhere. The one candidate regime is `p = 0` — which is also the regime the measure cannot govern. Question: under what condition does `located` govern? |
| X10 | open | Rank justification | `pending` primary is assumed, not derived. Inverting the rank governs the drift regime and leaves the drain ungoverned. The premise does not choose. |
