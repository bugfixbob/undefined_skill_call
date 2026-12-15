# Conflicts

Unresolved matter from `skill.yaml`. Status is as the manifest states it (v1.1.0, draft_unverified).

## Cross-artifact conflicts

- `X1`: {status: open,   about: acyclicity,   detail: "checked invariant (TLA+/Alloy) vs structural guarantee (Rust) vs insertion precondition (Python)"}
- `X2`: {status: open,   about: dedup,        detail: "four mechanisms; only Rust's is load-bearing for termination"}
- `X3`: {status: open,   about: termination,  detail: "fairness liveness vs measure decrease vs hash stability may disagree"}
- `X4`: {status: open,   about: explosion_bound, detail: "Coq bounds nodes only; edge bound under fan-out unstated"}
- `X5`: {status: open,   about: citability,   detail: "coherent is load-bearing and non-citable"}
- `X6`: {status: open,   about: store_authority, detail: "Dafny permits store governance within retention; Rust forbids it entirely"}
- `X7`: {status: premised, about: agda_measure, premise: lexicographic_ordering, residual: X9}
- `X8`: {status: closed, about: erase_vs_filter, detail: "filter is normative; erase sound only under Nodup; TLA+/Quint agree with filter"}
- `X9`: {status: open,   about: secondary_component_governance, detail: "second component never governs; the one candidate regime is p = 0, which the measure cannot govern"}
- `X10`: {status: open,  about: rank_justification, detail: "pending primary is assumed, not derived; inverting the rank governs drift and leaves the drain ungoverned"}

## Design conflicts

- `C1`: {status: open, about: novelty_comparison_set}
- `C2`: {status: open, about: external_anchor_unauditable}
- `C3`: {status: open, about: governance_boundary_detector}
- `C4`: {status: open, about: frame_capture}
- `C5`: {status: open, about: absence_blindness}
- `C6`: {status: open, about: reopening_located_tension}
