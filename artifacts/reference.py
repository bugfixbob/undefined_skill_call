"""Reference implementation of the dual-thread reading procedure.

Executable specification. The property tests in tests/test_reference.py
cross-check the formal artifacts empirically.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import Enum
from hashlib import blake2b
from typing import Iterable

MARKS = ".?!;:,"


class Status(Enum):
    VERIFIED = "verified"
    SUPPORTED = "supported"
    CONTESTED = "contested"
    COHERENT = "coherent"
    NOT_SUPPORTED = "not_supported"
    CONTRADICTED = "contradicted"
    INCOHERENT = "incoherent"
    DERIVED = "derived"
    LOCATED = "located"
    NO_STATUS = "no_status"


CITABLE = frozenset({Status.VERIFIED, Status.SUPPORTED, Status.CONTESTED})


class Outcome(Enum):
    UNIVOCAL = "univocal"
    LOCATED = "located"
    STRUCTURAL = "structural"


@dataclass(frozen=True)
class Node:
    hash: str
    segment: str
    parents: tuple[str, ...]


class Store:
    """Content-addressed DAG. Dedup is structural, not an optimization."""

    def __init__(self) -> None:
        self.nodes: dict[str, Node] = {}

    def insert(self, segment: str, parents: Iterable[str] = ()) -> str:
        parents = tuple(sorted(parents))
        for p in parents:
            if p not in self.nodes:
                raise ValueError(f"unknown parent {p!r}: acyclicity by construction")
        h = blake2b(
            (segment + "|" + "|".join(parents)).encode(), digest_size=16
        ).hexdigest()
        self.nodes.setdefault(h, Node(h, segment, parents))
        return h

    def __len__(self) -> int:
        return len(self.nodes)


def segment(text: str) -> list[str]:
    """Split at boundaries. Marks are boundary events, never new segments."""
    out: list[str] = []
    buf: list[str] = []
    for ch in text:
        buf.append(ch)
        if ch in MARKS:
            out.append("".join(buf).strip())
            buf = []
    if buf and "".join(buf).strip():
        out.append("".join(buf).strip())
    return [s for s in out if s]


def differential(a_verdict: bool | None, b_tension: str | None) -> Outcome:
    """Thread A evaluates; thread B refuses to. The output is the divergence."""
    if a_verdict is not None and b_tension is None:
        return Outcome.UNIVOCAL
    if a_verdict is not None and b_tension is not None:
        return Outcome.LOCATED
    return Outcome.STRUCTURAL


def is_citable(status: Status) -> bool:
    """Laundering guard. Derived is never citable."""
    return status in CITABLE


@dataclass
class Session:
    pending: list[str]
    located: list[str]
    time_frame: int = 0
    retention_cap: int = 100
    governor: str = "caller"


def drain(s: Session) -> Session:
    """One segment leaves pending, one tension enters located."""
    if not s.pending:
        return s
    seg = s.pending[0]
    return Session(
        pending=[p for p in s.pending if p != seg],
        located=[seg] + s.located,
        time_frame=s.time_frame + 1,
        retention_cap=s.retention_cap,
        governor=s.governor,
    )


def overflow(s: Session) -> Session:
    """Authority moves outward to the caller when retention is exceeded."""
    if s.time_frame <= s.retention_cap:
        return s
    return Session(
        pending=s.pending,
        located=s.located,
        time_frame=s.time_frame,
        retention_cap=max(1, s.retention_cap * 2),
        governor="caller",
    )
