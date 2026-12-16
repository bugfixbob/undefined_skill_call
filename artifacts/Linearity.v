Require Import List Arith Lia.
Import ListNotations.

Inductive Mark : Type :=
  | Period | Comma | Question | Bang | Semicolon | Colon.

Record Segment : Type := { marks : list Mark }.

Definition mark_count (s : Segment) : nat := length (marks s).
Definition node_count (ss : list Segment) : nat := length ss.
Definition total_marks (ss : list Segment) : nat :=
  fold_right (fun s acc => mark_count s + acc) 0 ss.

(* A segment with six marks is one node with six boundary checks, never six
   nodes. The recursion bound is therefore linear in marks, not exponential. *)
Theorem nodes_linear_in_marks :
  forall ss, node_count ss <= 1 + total_marks ss.
Proof.
  intro ss.
  induction ss as [| s rest IH].
  - simpl. lia.
  - simpl. lia.
Qed.

(* WHAT THIS DOES NOT ESTABLISH (X4):
   This bounds NODES. It says nothing about EDGES. Under fan-out, edges are
   superlinear even when nodes are linear. The explosion bound on the edge
   set is unstated and may not be linear. *)
