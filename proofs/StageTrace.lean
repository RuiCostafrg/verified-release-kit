import Std

namespace StageTrace
structure Step where
  preHead : Bool
  preClean : Bool
  commandOK : Bool
  postHead : Bool
  postClean : Bool
  deriving DecidableEq, Repr

def eligible (offline : Bool) (s : Step) : Bool :=
  s.preHead && (offline || s.preClean) && s.commandOK &&
    s.postHead && (offline || s.postClean)

/-- True for each completed stage's successful signoff call. This models
    calls, not successful delivery of the remote status. -/
def successes (offline : Bool) : List Step → List Step
  | [] => []
  | s :: more =>
    if eligible offline s then
      if offline then [] else s :: successes offline more
    else []

theorem offline_no_successes (xs : List Step) : successes true xs = [] := by
  cases xs with
  | nil => rfl
  | cons s more => simp [successes]

theorem posts_only_eligible {xs : List Step} {s : Step}
    (h : s ∈ successes false xs) : eligible false s = true := by
  induction xs with
  | nil => simp [successes] at h
  | cons first rest ih =>
    cases he : eligible false first <;> simp [successes, he] at h
    rcases h with same | after
    · simpa [same] using he
    · exact ih after

theorem stops_at_first_rejected (first : Step) (rest : List Step)
    (h : eligible false first = false) :
    successes false (first :: rest) = [] := by
  simp [successes, h]

theorem successful_prefix (xs : List Step)
    (h : ∀ s ∈ xs, eligible false s = true) :
    successes false xs = xs := by
  induction xs with
  | nil => rfl
  | cons first rest ih =>
    rw [successes, ite_eq_left (h first (by simp))]
    simp only [Bool.false_eq_true, ite_false, List.cons.injEq, true_and]
    exact ih (fun s hs => h s (by simp [hs]))
end StageTrace
