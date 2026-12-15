---------------------------- MODULE DualThreadReading ----------------------------
EXTENDS Naturals, FiniteSets, Sequences

CONSTANTS Segments, Rationals, MaxRetention

VARIABLES phase, dag, pending, located, timeFrame, retentionCap, governor, rootHash

vars == <<phase, dag, pending, located, timeFrame, retentionCap, governor, rootHash>>

Phase == {"segment", "read", "differential", "link", "check", "overflow", "done"}

\* A node is identified by its content hash. Equal content and equal parent
\* hashes are the same node. This is the dedup guarantee and the recursion bound.
Node == [hash: STRING, seg: STRING, parents: SUBSET STRING]

TypeInvariant ==
    /\ phase \in Phase
    /\ dag \in SUBSET Node
    /\ pending \subseteq Segments
    /\ located \subseteq Segments
    /\ timeFrame \in Nat
    /\ retentionCap \in Nat
    /\ governor \in {"caller", "store"}

Init ==
    /\ phase = "segment"
    /\ dag = {}
    /\ pending = Segments
    /\ located = {}
    /\ timeFrame = 0
    /\ retentionCap = MaxRetention
    /\ governor = "caller"
    /\ rootHash = "empty"

\* One node per segment. Marks are boundary events inside a segment, never
\* additional nodes. This is the linearity bound, proved in Coq (A5).
Segment ==
    /\ phase = "segment"
    /\ phase' = "read"
    /\ UNCHANGED <<dag, pending, located, timeFrame, retentionCap, governor, rootHash>>

\* Thread A evaluates; thread B refuses to. The differential is the divergence,
\* never the average.
Read ==
    /\ phase = "read"
    /\ phase' = "differential"
    /\ UNCHANGED <<dag, pending, located, timeFrame, retentionCap, governor, rootHash>>

\* Located is a sink: a located segment leaves `pending` and never re-enters.
\* Set difference, not erase — this is the filter semantics settled in X8.
Differential ==
    /\ phase = "differential"
    /\ \E s \in pending:
         /\ pending' = pending \ {s}
         /\ located' = located \cup {s}
    /\ phase' = "link"
    /\ UNCHANGED <<dag, timeFrame, retentionCap, governor, rootHash>>

\* Content-addressed insert with dedup.
Link ==
    /\ phase = "link"
    /\ \E n \in Node:
         /\ \A m \in dag: m.hash = n.hash => m = n
         /\ dag' = dag \cup {n}
    /\ phase' = "check"
    /\ UNCHANGED <<pending, located, timeFrame, retentionCap, governor, rootHash>>

\* The rationals are fixed before the loop begins and are not redefined by it.
Check ==
    /\ phase = "check"
    /\ phase' \in {"read", "overflow"}

\* Authority moves outward to the caller, never upward to the store.
Overflow ==
    /\ phase = "overflow"
    /\ timeFrame > retentionCap
    /\ governor' = "caller"
    /\ retentionCap' \in 1..MaxRetention
    /\ phase' = "done"
    /\ UNCHANGED <<dag, pending, located, timeFrame, rootHash>>

\* Novelty is the exit. No novel content means the pass was not a step.
Terminate ==
    /\ phase = "check"
    /\ pending = {}
    /\ phase' = "done"
    /\ UNCHANGED <<dag, pending, located, timeFrame, retentionCap, governor, rootHash>>

Next == Segment \/ Read \/ Differential \/ Link \/ Check \/ Overflow \/ Terminate

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* SAFETY -------------------------------------------------------------------

\* The DAG is acyclic.
Acyclic == \A n \in dag: n.hash \notin n.parents

\* The store may govern only while the session is within retention.
AuthorityNotInStore == governor = "store" => timeFrame <= retentionCap

\* No segment is both pending and located.
SinkInvariant == located \cap pending = {}

\* LIVENESS -----------------------------------------------------------------

\* Under weak fairness the session reaches "done".
\* NOTE (X3): this is fairness-based liveness. Agda proves measure decrease;
\* Python checks hash stability. The three can disagree and nothing here
\* establishes which governs.
Terminates == phase ~> "done"

\* WHAT THIS DOES NOT ESTABLISH ----------------------------------------------
\* 1. That `located` is bounded. It grows by one per differential step.
\* 2. That the p = 0 fiber terminates. No action is productive there.
\* 3. That the open process terminates. If `pending` can be replenished —
\*    which the novelty motive requires — Terminates does not apply.

=============================================================================
