/-
  Status lattice, citability, and sink preservation.

  The laundering guard lives here: `derived` is never citable. A claim the set
  implies but does not state must never be cited as a finding.
-/

inductive Status where
  | verified | supported | contested | coherent
  | notSupported | contradicted | incoherent
  | derived | located | noStatus
  deriving DecidableEq, Repr

/-- Citability decides whether a status may be cited as evidence. -/
def citable : Status → Bool
  | .verified     => true
  | .supported    => true
  | .contested    => true
  | .coherent     => false   -- a frame, not a finding
  | .notSupported => false
  | .contradicted => false
  | .incoherent   => false
  | .derived      => false   -- laundering guard
  | .located      => false   -- the tension is the finding, not a claim
  | .noStatus     => false

theorem derived_never_citable : citable .derived = false := rfl
theorem coherent_never_citable : citable .coherent = false := rfl

inductive Outcome where
  | univocal | located | structural
  deriving DecidableEq, Repr

theorem outcome_exhaustive (o : Outcome) :
    o = .univocal ∨ o = .located ∨ o = .structural := by
  cases o <;> simp

structure Session where
  pending : List String
  located : List String

def IsSink (s : Session) : Prop :=
  ∀ x, x ∈ s.located → x ∉ s.pending

/-- Move `seg` out of `pending` entirely (every copy) and into `located`.

    `filter`, not `erase`. Set difference semantics, matching TLA+
    (`pending \ {s}`) and Quint (`pending.exclude(Set(s))`). This closes X8. -/
def differential (s : Session) (seg : String) : Session :=
  ⟨s.pending.filter (· != seg), seg :: s.located⟩

theorem differential_preserves_sink (s : Session) (seg : String)
    (h : IsSink s) : IsSink (differential s seg) := by
  intro x hx hxp
  simp only [differential, List.mem_cons, List.mem_filter] at hx hxp
  rcases hx with rfl | hx
  · simp at hxp
  · exact h x hx hxp.1

/-- Keeping `erase`: sound only when `pending` has no duplicates.

    Retained as a contrast case. `erase` removes one occurrence; a duplicate
    survives and violates the sink. The `Nodup` hypothesis is load-bearing. -/
theorem erase_preserves_sink (s : Session) (seg : String)
    (h : IsSink s) (hnd : s.pending.Nodup) :
    IsSink ⟨s.pending.erase seg, seg :: s.located⟩ := by
  intro x hx hxp
  simp only [List.mem_cons] at hx
  rcases hx with rfl | hx
  · exact (List.Nodup.mem_erase_iff hnd).mp hxp |>.1 rfl
  · exact h x hx (List.mem_of_mem_erase hxp)

/-
  UNVERIFIED. Neither proof has been run through Lean. The assumption most
  likely to fail is the `simp only` normal form of `List.mem_filter`, on which
  `hxp.1` depends.
-/
