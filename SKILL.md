---
name: claim-reading-under-frame
description: Use when a claim is abstract, metaphorical, or aphoristic, mixes observation with interpretation, or is being used as authority rather than input. Draft v1.1.0.
---

# claim-reading-under-frame

Draft v1.1.0 (`status: draft_unverified`). The full manifest is in `skill.yaml`; open conflicts are in `CONFLICTS.md`; formal and executable artifacts are in `artifacts/`.

## Premise

Measure is prior to substance. A claim is what its terms permit, not what its cadence suggests.

Rule: separate frame from finding before responding to either.

## When to use it

- The claim is abstract, metaphorical, or aphoristic.
- The claim mixes observation with interpretation.
- Cadence does more work than the terms.
- The claim is being used as authority rather than as input.

## Procedure

1. **Segment.** Split the claim at boundary marks (`.`, `,`, `?`, `!`, `;`, `:`). Each segment is one node. Marks are boundary events inside a segment, never extra nodes.
2. **Read on two threads.** Thread A reads at face value and adversarially and ends in a verdict. Thread B refuses a verdict and ends in a located tension. Report the differential: univocal, located, or structural. Never average A and B.
3. **Assign a status to every segment** using the status table in `skill.yaml`. Only `verified`, `supported`, and `contested` are citable. `coherent` is a frame, not a finding, and cannot be cited. `derived` must be labelled at creation to avoid laundering.
4. **Check the rationals before responding:**
   - R1: every segment has a status, or an explicit `no_status`.
   - R2: every answer states where it stops holding.
   - R3: no unfalsifiable claim is cited as evidence.
   - R4: the output points at the objective, not at prior output.
5. **Stop when there is no novel content.** If the root is stable and a rational still fails, the failure is in the rationals. Escalate rather than loop.

## Limits

- The measure `(pending, located)` establishes drain termination for a closed set. It does not bound `located`, does not govern the p = 0 fiber, and does not cover an open process where `pending` is replenished.
- Open conflicts X1–X10 are recorded in `CONFLICTS.md`. Treat the artifacts as unverified except where a check has been run; the Python and Rust tests are the only ones that pass.
