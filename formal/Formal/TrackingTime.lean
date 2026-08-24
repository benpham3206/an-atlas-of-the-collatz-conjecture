import Formal.TerrasBijection

/-!
# Tracking time equals 2-adic proximity (Theorem A)

Machine-checked formalization of Theorem A and Corollary A1 of the
amplification-cylinder-nogo packet
(`contribution/packets/2026-08-01-amplification-cylinder-nogo`), in plain
Lean 4 core: no mathlib, no floats, no `sorry`, no new axioms.

Packet statement (adapted to subtraction-free `Nat` form): if `y = x + 2^v·u`
— so `v` is the 2-adic valuation of the difference whenever `u` is odd —
then for every `i ≤ v` the first `i` parity bits of `x` and `y` agree and

    iterT i y = iterT i x + 3^(s_i) · (2^(v-i) · u),

with `s_i` the number of ones in the shared prefix (`tracking_identity`).
At `i = v` the difference `3^(s_v) · u` is odd when `u` is, so the
`(v+1)`-th parity bits differ and no further tracking is forced
(`handoff_differs`). Under supercritical prefixes (`2^j ≤ 3^(s_j)`) the
tracked start stays at or above the perturbation size `2^v · u` through
step `w ≤ v` (`supercritical_floor`, Corollary A1; with `u ≥ 1` this is the
packet's `T^i(x) ≥ x − y`).

Proof engine. Everything rests on `terras_affine` of this module's library:
on a cylinder `r + 2^k·t` the first `k` parity bits agree with `r`'s and the
`k`-th iterate is affine in `t` with slope `3^(ones of the word)`. Applying
it at depth `i` with `r = x`, `t = 2^(v-i)·u` — legitimate because
`2^i · (2^(v-i)·u) = 2^v·u` for `i ≤ v` — is the whole proof. The identity
holds for *arbitrary* `u`; oddness of `u` is needed only where the claim is
about parity (`handoff_differs`), which is exactly how the packet scopes it.
-/


namespace Terras

/-- **The tracking identity** (packet Theorem A, affine form). For
`y = x + 2^v·u` and every `i ≤ v`: the length-`i` parity words of `x` and `y`
coincide, and the state gap after `i` Terras steps is exactly
`3^(ones of the shared word) · (2^(v-i) · u)`. No parity hypothesis on `u`
is needed at this level. -/
theorem tracking_identity (v i u x y : Nat) (hiv : i ≤ v)
    (hy : y = x + 2 ^ v * u) :
    parityWord i y = parityWord i x ∧
    iterT i y = iterT i x + 3 ^ countOnes (parityWord i x) * (2 ^ (v - i) * u) := by
  subst hy
  have h1 : 2 ^ i * 2 ^ (v - i) = 2 ^ v := by
    have hv : i + (v - i) = v := by omega
    rw [← Nat.pow_add, hv]
  have key : x + 2 ^ v * u = x + 2 ^ i * (2 ^ (v - i) * u) := by
    calc x + 2 ^ v * u = x + (2 ^ i * 2 ^ (v - i)) * u := by rw [h1]
      _ = x + 2 ^ i * (2 ^ (v - i) * u) := by rw [Nat.mul_assoc]
  rw [key]
  exact terras_affine i x (2 ^ (v - i) * u)

/-- The first `i < v` parity symbols of the two starts coincide: tracking is
forced strictly inside the 2-adic proximity scale. -/
theorem shared_prefix (v i u x y : Nat) (hiv : i < v)
    (hy : y = x + 2 ^ v * u) : parityWord i y = parityWord i x :=
  (tracking_identity v i u x y (by omega) hy).1

/-- **Handoff** (packet Theorem A, terminal claim). For `u` odd, after
exactly `v` shared steps the two states have *different* parities: the gap
has reached valuation 0, and no `(v+1)`-st symbol is forced. This is
"tracking expires at unit 2-adic distance". -/
theorem handoff_differs (v u x y : Nat) (hu : u % 2 = 1)
    (hy : y = x + 2 ^ v * u) : iterT v y % 2 ≠ iterT v x % 2 := by
  have hid := (tracking_identity v v u x y (Nat.le_refl v) hy).2
  rw [Nat.sub_self, Nat.pow_zero, Nat.one_mul] at hid
  -- `hid : iterT v y = iterT v x + 3 ^ countOnes (parityWord v x) * u`
  rw [hid, Nat.add_mod]
  have hb : (3 ^ countOnes (parityWord v x) * u) % 2 = 1 % 2 := by
    rw [Nat.mul_mod, hu, Nat.mul_one, odd3pow]
  rw [hb]
  omega

/-- **Supercritical floor** (packet Corollary A1). If every shared prefix up
to `w ≤ v` is supercritical in the packet's sense — `2^j ≤ 3^(number of ones
in the first `j` bits)` — then through step `w` the tracked start stays at
or above the perturbation size `2^v · u`. With `u ≥ 1` (in particular `u`
odd and `x < y`) this is the packet's `T^i(x) ≥ x − y`. -/
theorem supercritical_floor (v u x y : Nat)
    (hy : y = x + 2 ^ v * u) (w : Nat) (hw : w ≤ v)
    (hsup : ∀ j : Nat, j ≤ w → 2 ^ j ≤ 3 ^ countOnes (parityWord j x)) :
    ∀ i : Nat, i ≤ w → 2 ^ v * u ≤ iterT i y := by
  intro i hi
  have h1 : 2 ^ i * 2 ^ (v - i) = 2 ^ v := by
    have hv : i + (v - i) = v := by omega
    rw [← Nat.pow_add, hv]
  have hs := hsup i hi
  rw [hy]
  have hid := (tracking_identity v i u x (x + 2 ^ v * u) (Nat.le_trans hi hw)
    rfl).2
  -- `hid : iterT i (x + 2^v*u) = iterT i x + 3^c * (2^(v-i) * u)`
  calc 2 ^ v * u = 2 ^ i * (2 ^ (v - i) * u) := by
        rw [← Nat.mul_assoc, h1]
    _ ≤ 3 ^ countOnes (parityWord i x) * (2 ^ (v - i) * u) :=
      Nat.mul_le_mul hs (Nat.le_refl (2 ^ (v - i) * u))
    _ ≤ iterT i x + 3 ^ countOnes (parityWord i x) * (2 ^ (v - i) * u) := by
        omega
    _ = iterT i (x + 2 ^ v * u) := hid.symm

#print axioms Terras.tracking_identity
#print axioms Terras.shared_prefix
#print axioms Terras.handoff_differs
#print axioms Terras.supercritical_floor

end Terras
