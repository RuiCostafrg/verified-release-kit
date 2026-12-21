import Cleanup

-- Emit the trap inputs and expected deletion decision for each acquisition.
def main : IO Unit := do
  for a in [Acquisition.existing, .mkdirFailed, .created] do
    for failed in [false, true] do
      for keep in [false, true] do
        IO.println s!"{(owned a).toNat} {failed.toNat} {keep.toNat} {(deleteWork a failed keep).toNat}"
