import Formal.RationalComplexity

/-!
# Theorem 3 of the landmark memo, in its exact finite form

`contribution/packets/2026-07-22-landmark-pointwise/COLLATZ_LANDMARK_STRATEGY_AND_POINTWISE_THEOREM.md`,
Theorem 3. Let `q` be the parity word of `a / d` (`d` odd), not eventually periodic. Let `D_N` be the
largest excess of ones over `log_3 2` times the length, over all blocks inside the first `N` symbols, or
`0`. With `B_N = 3^{D_N} (|a| + d N / 2)` and `2^k ≥ 2 B_N + 1`, the memo proves `p_q(k) ≥ N + 1`.

**How `D_N` is written without real numbers.** For a block of length `ℓ` with `s` ones,
`3^{s - ℓ log_3 2} = 3^s / 2^ℓ`. So `3^{D_N}` is the largest of `1` and the fractions `3^s / 2^ℓ`, and is
itself a fraction `M / c`. The hypothesis `hdisc` says `3^s / 2^ℓ ≤ M / c` for every block inside the first
`N` symbols, and `hk` says `(M / c)(2 |a| + d N) < 2^k`. When `M / c = 3^{D_N}`, that is exactly `2 B_N < 2^k`, and
the theorem is the memo's statement.

`Formal.RationalComplexity` has the version with one bound for all blocks of the whole word. Here the bound is
needed only up to `N`, which is what makes the theorem follow the drift the orbit really has.
-/

namespace CollatzAtlas.DriftSensitive

open CollatzAtlas.RationalComplexity

/-- If every suffix of `w` has `c * 3^ones ≤ M * 2^length`, then `2 c greenOffset w ≤ M |w| 2^|w|`. -/
theorem greenOffset_bound_scaled (c M : Nat) (w : List Bool)
    (hdisc : ∀ k, k ≤ w.length → c * 3 ^ countOnes (w.drop k) ≤ M * 2 ^ (w.length - k)) :
    2 * (c * greenOffset w) ≤ M * w.length * 2 ^ w.length := by
  induction w with
  | nil => simp [greenOffset]
  | cons b bs ih =>
    have hih := ih (by
      intro k hk
      have h := hdisc (k + 1) (by simp; omega)
      simpa using h)
    have hhead : c * 3 ^ countOnes bs ≤ M * 2 ^ bs.length := by
      have h := hdisc 1 (by simp)
      simpa using h
    have hterm : c * (if b then 3 ^ countOnes bs else 0) ≤ M * 2 ^ bs.length := by
      split
      · exact hhead
      · simp
    simp only [greenOffset, List.length_cons]
    have e1 : c * ((if b then 3 ^ countOnes bs else 0) + 2 * greenOffset bs) =
        c * (if b then 3 ^ countOnes bs else 0) + 2 * (c * greenOffset bs) := by
      rw [Nat.mul_add]; ac_rfl
    have e2 : M * (bs.length + 1) * 2 ^ (bs.length + 1) =
        2 * (M * bs.length * 2 ^ bs.length) + 2 * (M * 2 ^ bs.length) := by
      rw [Nat.pow_succ, Nat.mul_add, Nat.mul_one, Nat.add_mul]
      have h1 : M * bs.length * (2 ^ bs.length * 2) = 2 * (M * bs.length * 2 ^ bs.length) := by ac_rfl
      have h2 : M * (2 ^ bs.length * 2) = 2 * (M * 2 ^ bs.length) := by ac_rfl
      rw [h1, h2]
    rw [e1, e2]
    omega

/-- The height bound, using only blocks inside the first `N` symbols: `2 c |y_L| ≤ M (2 |a| + d L)` for `L ≤ N`. -/
theorem height_bound_upto (a : Int) (d c M N : Nat) (hdodd : d % 2 = 1)
    (hdisc : ∀ i ℓ, i + ℓ ≤ N → c * 3 ^ countOnes (blockOf (scaledParity d a) i ℓ) ≤ M * 2 ^ ℓ)
    (L : Nat) (hL : L ≤ N) :
    c * (2 * (scaledOrbit d a L).natAbs) ≤ M * (2 * a.natAbs + d * L) := by
  have hid := scaled_affine_block d hdodd a 0 L
  simp only [Nat.zero_add, scaledOrbit] at hid
  let w := blockOf (scaledParity d a) 0 L
  have hwlen : w.length = L := blockOf_length _ 0 L
  have hgo : 2 * (c * greenOffset w) ≤ M * L * 2 ^ L := by
    have h := greenOffset_bound_scaled c M w (by
      intro k hk
      rw [hwlen] at hk ⊢
      rw [blockOf_drop _ 0 L k hk]
      exact hdisc (0 + k) (L - k) (by omega))
    rwa [hwlen] at h
  have hhom : c * 3 ^ countOnes w ≤ M * 2 ^ L := hdisc 0 L (by omega)
  have habs : 2 ^ L * (scaledOrbit d a L).natAbs ≤ 3 ^ countOnes w * a.natAbs + d * greenOffset w := by
    have h1 : (2 ^ L * (scaledOrbit d a L).natAbs : Nat) = ((2 ^ L : Int) * scaledOrbit d a L).natAbs := by
      rw [Int.natAbs_mul]; simp
    rw [h1, hid]
    have h2 : ((3 ^ countOnes w : Int) * a + (d : Int) * (greenOffset w : Int)).natAbs ≤
        ((3 ^ countOnes w : Int) * a).natAbs + ((d : Int) * (greenOffset w : Int)).natAbs := Int.natAbs_add_le _ _
    simp only [Int.natAbs_mul, Int.natAbs_natCast] at h2
    exact h2
  have hmain : 2 ^ L * (c * (2 * (scaledOrbit d a L).natAbs)) ≤ 2 ^ L * (M * (2 * a.natAbs + d * L)) := by
    calc 2 ^ L * (c * (2 * (scaledOrbit d a L).natAbs))
        = 2 * c * (2 ^ L * (scaledOrbit d a L).natAbs) := by ac_rfl
      _ ≤ 2 * c * (3 ^ countOnes w * a.natAbs + d * greenOffset w) := Nat.mul_le_mul_left _ habs
      _ = 2 * a.natAbs * (c * 3 ^ countOnes w) + d * (2 * (c * greenOffset w)) := by
          rw [Nat.mul_add]
          have h1 : 2 * c * (3 ^ countOnes w * a.natAbs) = 2 * a.natAbs * (c * 3 ^ countOnes w) := by ac_rfl
          have h2 : 2 * c * (d * greenOffset w) = d * (2 * (c * greenOffset w)) := by ac_rfl
          rw [h1, h2]
      _ ≤ 2 * a.natAbs * (M * 2 ^ L) + d * (M * L * 2 ^ L) :=
          Nat.add_le_add (Nat.mul_le_mul_left _ hhom) (Nat.mul_le_mul_left _ hgo)
      _ = 2 ^ L * (M * (2 * a.natAbs + d * L)) := by
          rw [Nat.mul_add, Nat.mul_add]
          have h1 : 2 * a.natAbs * (M * 2 ^ L) = 2 ^ L * (M * (2 * a.natAbs)) := by ac_rfl
          have h2 : d * (M * L * 2 ^ L) = 2 ^ L * (M * (d * L)) := by ac_rfl
          rw [h1, h2]
  exact Nat.le_of_mul_le_mul_left hmain (Nat.pow_pos (by omega))

/-- **Theorem 3 (drift-sensitive complexity inequality), exact finite form.**
If the parity word `q` of `a / d` is not eventually periodic, `M / c` bounds `3^ones / 2^length` for every
block inside the first `N` symbols, and `(M / c) (2 |a| + d N) < 2^k`, then `p_q(k) ≥ N + 1`. -/
theorem theorem3_drift_sensitive_complexity (a : Int) (d c M N k : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hdisc : ∀ i ℓ, i + ℓ ≤ N → c * 3 ^ countOnes (blockOf (scaledParity d a) i ℓ) ≤ M * 2 ^ ℓ)
    (hk : M * (2 * a.natAbs + d * N) < c * 2 ^ k) :
    ComplexityAtLeast (scaledParity d a) k (N + 1) := by
  have hpos : 0 < 2 ^ k := Nat.pow_pos (by omega)
  refine height_complexity_lower d hdodd a N ((2 ^ k - 1) / 2) k haper ?_ (by omega)
  intro m hm
  have h1 := height_bound_upto a d c M N hdodd hdisc m hm
  have h2 : M * (2 * a.natAbs + d * m) ≤ M * (2 * a.natAbs + d * N) :=
    Nat.mul_le_mul_left _ (Nat.add_le_add_left (Nat.mul_le_mul_left _ hm) _)
  have h3 : 2 * (scaledOrbit d a m).natAbs < 2 ^ k :=
    Nat.lt_of_mul_lt_mul_left (Nat.lt_of_le_of_lt (Nat.le_trans h1 h2) hk)
  omega

-- Axiom audit: must not list `sorryAx`.
#print axioms theorem3_drift_sensitive_complexity

end CollatzAtlas.DriftSensitive
