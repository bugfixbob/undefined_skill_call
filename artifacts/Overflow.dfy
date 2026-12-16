datatype Governor = Caller | Store

// Authority moves outward to the caller when the session exceeds retention.
// It never moves upward to the store.
method Restructure(
    timeFrame: nat,
    retentionCap: nat,
    differential: nat
) returns (newCap: nat, governor: Governor)
    requires retentionCap > 0
    ensures timeFrame > retentionCap ==> governor == Caller
    ensures newCap > 0
{
    if timeFrame > retentionCap {
        governor := Caller;
        newCap := Adjust(retentionCap, differential);
    } else {
        governor := Store;
        newCap := retentionCap;
    }
}

// Capacity is bidirectional. It is a variable, not a growth curve.
function Adjust(cap: nat, d: nat): nat
    requires cap > 0
{
    if d > cap then cap * 2
    else if d * 2 < cap then cap / 2
    else cap
}

// CONFLICT X6: this lemma is unprovable as stated.
//
// It asserts the store governs only within retention. Rust (A8) asserts the
// store cannot hold authority at all, because `Store` has no field of type
// `Authority`. The two are not the same claim.
//
// The likely resolution is that these are different objects: `governor` here
// is a ROLE (who is acting), while Rust's `Authority` is a CAPABILITY (who is
// permitted to act). A store can hold the role and still hold no capability.
// That reading is coherent but is not established by either artifact.
lemma StoreGovernsOnlyWithinRetention(
    timeFrame: nat, retentionCap: nat, governor: Governor
)
    requires governor == Store
    ensures timeFrame <= retentionCap
{}
