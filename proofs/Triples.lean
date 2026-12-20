import Lean

-- Mirrors semver_gt after the verifier has validated three decimal fields.
def gtCore (a b c x y z : Nat) : Prop :=
  a > x ∨ (a = x ∧ b > y) ∨ (a = x ∧ b = y ∧ c > z)

theorem irreflexiveCore (a b c : Nat) : ¬ gtCore a b c a b c := by
  unfold gtCore
  omega

theorem transitiveCore (a b c d e f g h i : Nat)
    (l : gtCore a b c d e f) (r : gtCore d e f g h i) :
    gtCore a b c g h i := by
  unfold gtCore at *
  omega

-- With fields bounded by the source regex to at most nine digits, ordering
-- agrees with an injective radix encoding (the encoding is not run in Bash).
theorem radixCore (a b c x y z : Nat)
    (hb : b < 1000000000) (hc : c < 1000000000)
    (hy : y < 1000000000) (hz : z < 1000000000) :
    gtCore a b c x y z ↔
      a * 1000000000000000000 + b * 1000000000 + c >
        x * 1000000000000000000 + y * 1000000000 + z := by
  unfold gtCore
  omega
