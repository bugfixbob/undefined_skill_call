module dual_thread_reading {
  type Phase = | Segment | Read | Differential | Link | Check | Overflow | Done
  type Governor = | Caller | Store
  type Outcome = | Univocal | Located | Structural

  const Segments: Set[str]
  const MaxRetention: int

  var phase: Phase
  var pending: Set[str]
  var located: Set[str]
  var timeFrame: int
  var retentionCap: int
  var governor: Governor

  action init = all {
    phase' = Segment,
    pending' = Segments,
    located' = Set(),
    timeFrame' = 0,
    retentionCap' = MaxRetention,
    governor' = Caller,
  }

  action segment = all {
    phase == Segment,
    phase' = Read,
    pending' = pending,
    located' = located,
    timeFrame' = timeFrame,
    retentionCap' = retentionCap,
    governor' = governor,
  }

  // Located is a sink: the differential removes from pending and adds to
  // located, and no action reverses that. Set difference, matching TLA+.
  action differential = {
    nondet s = pending.oneOf()
    all {
      phase == Read,
      pending' = pending.exclude(Set(s)),
      located' = located.union(Set(s)),
      phase' = Link,
      timeFrame' = timeFrame,
      retentionCap' = retentionCap,
      governor' = governor,
    }
  }

  action overflow = {
    nondet newCap = 1.to(MaxRetention).oneOf()
    all {
      phase == Check,
      timeFrame > retentionCap,
      governor' = Caller,
      retentionCap' = newCap,
      phase' = Overflow,
      pending' = pending,
      located' = located,
      timeFrame' = timeFrame,
    }
  }

  action terminate = all {
    phase == Check,
    pending == Set(),
    pending' = pending,
    phase' = Done,
    located' = located,
    timeFrame' = timeFrame,
    retentionCap' = retentionCap,
    governor' = governor,
  }

  action step = any { segment, differential, overflow, terminate }

  temporal sinkInvariant = always(located.intersect(pending) == Set())
  temporal storeBound = always(governor == Store implies timeFrame <= retentionCap)
}
