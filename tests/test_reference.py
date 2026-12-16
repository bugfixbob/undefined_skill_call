"""Property tests cross-checking the formal artifacts empirically."""

from hypothesis import given, strategies as st

from artifacts.reference import (
    CITABLE,
    MARKS,
    Outcome,
    Session,
    Status,
    Store,
    differential,
    drain,
    is_citable,
    overflow,
    segment,
)


@given(st.text())
def test_dedup_is_idempotent(text: str) -> None:
    """Alloy's Dedup fact, checked empirically."""
    store = Store()
    h1, h2 = store.insert(text), store.insert(text)
    assert h1 == h2 and len(store) == 1


@given(st.text())
def test_nodes_linear_in_marks(text: str) -> None:
    """Coq's linearity theorem, checked empirically."""
    assert len(segment(text)) <= 1 + sum(text.count(m) for m in MARKS)


@given(st.text())
def test_acyclicity_by_construction(text: str) -> None:
    """Rust's insertion-order guarantee, checked empirically."""
    store = Store()
    h = store.insert(text)
    store.insert("child", parents=[h])
    assert all(p in store.nodes for n in store.nodes.values() for p in n.parents)


@given(st.text())
def test_unknown_parent_rejected(text: str) -> None:
    """Python's insertion precondition, checked empirically."""
    store = Store()
    try:
        store.insert(text, parents=["nonexistent"])
    except ValueError:
        return
    raise AssertionError("unknown parent was accepted")


def test_derived_never_citable() -> None:
    """Lean's laundering guard, checked empirically."""
    assert Status.DERIVED not in CITABLE
    assert Status.COHERENT not in CITABLE
    assert not is_citable(Status.DERIVED)
    assert not is_citable(Status.COHERENT)
    assert is_citable(Status.VERIFIED)


@given(st.booleans(), st.one_of(st.none(), st.text()))
def test_differential_never_averages(a: bool, b: str | None) -> None:
    """The differential reports divergence, never a midpoint."""
    out = differential(a, b)
    assert out in (Outcome.UNIVOCAL, Outcome.LOCATED, Outcome.STRUCTURAL)
    if b is None:
        assert out is Outcome.UNIVOCAL
    else:
        assert out is Outcome.LOCATED


@given(st.lists(st.text(min_size=1), min_size=0, max_size=10))
def test_drain_is_sink(segments: list[str]) -> None:
    """Lean's sink preservation, checked empirically."""
    s = Session(pending=list(segments), located=[])
    s2 = drain(s)
    assert not set(s2.located) & set(s2.pending)


@given(st.lists(st.text(min_size=1), min_size=0, max_size=10))
def test_drain_decreases_pending(segments: list[str]) -> None:
    """Agda's measure, first component, checked empirically."""
    s = Session(pending=list(segments), located=[])
    s2 = drain(s)
    assert len(s2.pending) < len(s.pending) or not s.pending


def test_overflow_moves_authority_outward() -> None:
    """Dafny's overflow contract, checked empirically."""
    s = Session(pending=[], located=[], time_frame=200, retention_cap=100)
    s2 = overflow(s)
    assert s2.governor == "caller"
    assert s2.retention_cap > s.retention_cap
