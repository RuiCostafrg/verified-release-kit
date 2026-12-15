-- Abstract ownership rule, not a proof of Bash/filesystem semantics.
def deleteWork (owned failed keep : Bool) : Bool := owned && (failed || !keep)
theorem unowned_safe (failed keep : Bool) : deleteWork false failed keep = false := by cases failed <;> cases keep <;> rfl
theorem failed_owned_removed (keep : Bool) : deleteWork true true keep = true := by cases keep <;> rfl
example : deleteWork true true false = true := rfl
