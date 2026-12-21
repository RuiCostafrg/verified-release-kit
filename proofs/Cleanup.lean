-- Model the point at which the EXIT trap acquires a path. A failed
-- exclusive mkdir includes a concurrent creator winning the race.
inductive Acquisition where
  | existing | mkdirFailed | created

def owned : Acquisition → Bool
  | .created => true
  | _ => false

def deleteWork (a : Acquisition) (failed keep : Bool) : Bool :=
  owned a && (failed || !keep)

theorem deletion_requires_creation (a : Acquisition) (failed keep : Bool)
    (h : deleteWork a failed keep = true) : a = .created := by
  cases a <;> simp_all [deleteWork, owned]

theorem failed_owned_removed (keep : Bool) :
    deleteWork .created true keep = true := by
  simp [deleteWork, owned]

theorem successful_handoff_preserved (a : Acquisition) :
    deleteWork a false true = false := by
  simp [deleteWork]
