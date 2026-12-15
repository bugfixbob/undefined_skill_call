module Termination where

open import Data.Nat using (ℕ; zero; suc; _<_; _>_)
open import Data.Nat.Properties using (n<1+n)
open import Data.Product using (_×_; _,_)
open import Induction.WellFounded using (Acc; acc; WellFounded)

record Session : Set where
  constructor mkSession
  field
    pending : ℕ
    located : ℕ

-- Option 3 as premise: the components are not commensurable, so they are
-- ranked rather than summed. This is the same operation as the differential
-- (never average A and B) and the boundary model (never equate a mark with a
-- governance shift).
data _≺_ : ℕ × ℕ → ℕ × ℕ → Set where
  primary   : ∀ {p p' l l'} → p' < p → (p' , l') ≺ (p , l)
  secondary : ∀ {p l l'}     → l' < l → (p , l') ≺ (p , l)

measure : Session → ℕ × ℕ
measure (mkSession p l) = p , l

-- OBLIGATION, not proved here. _≺_ is well-founded; order type ω². Standard
-- route is double induction: <-wellFounded on the first component, then on
-- the second within each fiber. Stated as a postulate so the artifact does
-- not claim more than it establishes.
postulate
  ≺-wellFounded : WellFounded _≺_

data Step : Session → Session → Set where
  productive : ∀ {s s'} → measure s' ≺ measure s → Step s s'

-- The real transition: one segment leaves pending, one tension enters
-- located. Productive because the primary component decreases.
drain : Session → Session
drain (mkSession zero    l) = mkSession zero l
drain (mkSession (suc p) l) = mkSession p (suc l)

drain-productive : ∀ s → Session.pending s > 0 → Step s (drain s)
drain-productive (mkSession (suc p) l) _ = productive (primary (n<1+n p))

run : (s : Session) → Acc _≺_ (measure s) → Session
run (mkSession zero    l) _        = mkSession zero l
run (mkSession (suc p) l) (acc rs) =
  run (mkSession p (suc l)) (rs (measure (mkSession p (suc l))) (primary (n<1+n p)))

run₀ : Session → Session
run₀ s = run s (≺-wellFounded (measure s))

-- WHAT THIS DOES NOT ESTABLISH, stated in the artifact rather than left to
-- the comment:
--
--   1. `located` is bounded. It grows by one per drain step and the order
--      does not constrain it.
--   2. The p = 0 fiber terminates. No step is productive there: `primary`
--      needs a pending segment to shrink and there is none. This fiber is
--      the drift regime, and it is outside the measure's reach.
--   3. The open process terminates. If `pending` can be replenished — which
--      the novelty motive requires — the measure increases and this proof
--      does not apply. It covers the closed drain, not the reading process.
