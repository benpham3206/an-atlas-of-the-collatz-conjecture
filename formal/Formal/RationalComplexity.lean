import Formal.Pigeonhole

/-!
# Rational-state factor-complexity obstructions — plain Lean 4 core, no mathlib

**Sources.**
* `REFEREE_NOTE.md` (2026-07-25, strengthened 2026-09-04): Lemmas 1–2,
  Growth bound (2.2), Corollary 4 (all-`k` `liminf` form), Corollary 5
  (Sturmian rationality obstruction, including the critical slope `log_3 2`).
* `contribution/packets/2026-07-22-landmark-pointwise/`
  `COLLATZ_RATIONAL_COMPLEXITY_LEAN_BLUEPRINT.md` and
  `COLLATZ_LANDMARK_STRATEGY_AND_POINTWISE_THEOREM.md`: integer-scaled `Int`
  formulation for all rational 2-adic states `a / d ∈ ℚ_odd`, Theorem 3, and
  Corollary 6 (bounded critical discrepancy forces full binary entropy).
* `contribution/packets/2026-08-01-corollary-7-proof/COROLLARY_7_PROOF.md`:
  exact Green segment unrolling (3.1), ones-cap growth bound, and Corollary 7
  (all-`k` `liminf` form).
* `contribution/packets/2026-08-01-automatic-density-closure/`: irrationality
  of `log_3 2` (`two_pow_ne_three_pow`).

**What is formalized.** Every infinite theorem in the complexity-obstruction
family, over `Int` for all rational 2-adic states `a / d ∈ ℚ_odd` (`d > 0` odd,
including negative numerators `a`):

1. `scaled_affine_block` — exact segment unrolling (Green identity):
   `2 ^ k * y_{i+k} = 3 ^ s * y_i + d * greenOffset(block)`.
2. `same_block_congruent` (Lemma 1) — equal length-`k` parity blocks at `i, j`
   force `(2 ^ k : Int) ∣ (y_i - y_j)`.
3. `height_block_injective` & `height_complexity_lower` (Lemma 2) — if `q` is
   not eventually periodic and `2 * H_N < 2 ^ k`, the first `N + 1` length-`k`
   blocks are pairwise distinct and any finite cover of all length-`k` factors
   has length `≥ N + 1`.
4. `scaled_growth_bound` — `2 ^ n * (|y_n| + d) ≤ 3 ^ n * (|a| + d)`.
5. `corollary4_liminf_complexity` (Corollary 4, full `liminf` form) — for every
   rational cut `p / r < 1 / log_2(3/2)` (exact integer condition
   `3 ^ p < 2 ^ (p + r)`), there exists `K₀` such that `p * k ≤ r * p_q(k)`
   for all `k ≥ K₀`. Since `ℚ` is dense in `ℝ`, this is mathematically
   equivalent to `liminf_{k → ∞} p_q(k) / k ≥ 1 / log_2(3/2)`.
6. `sturmian_not_rational_terras_parity` (Corollary 5) — no aperiodic word with
   `p_q(k) ≤ k + 1` (in particular, no Sturmian word of any slope, including
   `log_3 2`) is the Terras parity transcript of any `a / d ∈ ℚ_odd`.
7. `corollary6_bounded_discrepancy_full_entropy` (Corollary 6) — bounded
   supercritical block discrepancy `3 ^ s(i, j) ≤ M * 2 ^ (j - i)` forces
   `2 ^ k ≤ (2 * M * d) * p_q(k)` for all sufficiently large `k` (positive
   constant fraction of all `2 ^ k` words, hence topological entropy `1`).
8. `corollary7_ones_cap_liminf_complexity` (Corollary 7, full `liminf` form) —
   if every length-`ℓ` factor has at most `(u / v) * ℓ + C` ones with
   `2 ^ v < 3 ^ u` (i.e. `β = u / v > log_3 2`), then for every rational cut
   `p / r < 1 / (β log_2 3 - 1)` (exact integer condition
   `3 ^ (p * u) < 2 ^ ((p + r) * v)`), there exists `K₀` such that
   `p * k ≤ r * p_q(k)` for all `k ≥ K₀`.
9. `two_pow_ne_three_pow` — `2 ^ b ≠ 3 ^ a` for `b > 0` (irrationality of
   `log_3 2`, the arithmetic core of automatic-density closure).

**Exactness & scope.** Plain Lean 4 core (v4.31.0), zero mathlib, zero floats,
all proof terms checked by the kernel. This file does not prove or disprove the Collatz conjecture.
-/

namespace CollatzAtlas.RationalComplexity

/-! ## 1. Integer-scaled rational Terras dynamics -/

/-- Terras step on numerator `y` with fixed odd denominator `d`:
`x ↦ x/2` (even) or `(3x+1)/2` (odd), scaled by `d` so `y = d * x ∈ ℤ`. -/
def scaledT (d : Nat) (y : Int) : Int :=
  if y % 2 = 0 then y / 2 else (3 * y + (d : Int)) / 2

/-- Orbit of `a / d` scaled by `d`: `scaledOrbit d a n = d * T^n(a / d)`. -/
def scaledOrbit (d : Nat) (a : Int) : Nat → Int
  | 0 => a
  | n + 1 => scaledT d (scaledOrbit d a n)

/-- Parity transcript of `a / d`: `true` iff `y_n` is odd. Since `d` is odd,
`y_n ≡ x_n (mod 2)` in `ℤ₂`. -/
def scaledParity (d : Nat) (a : Int) (n : Nat) : Bool :=
  decide (scaledOrbit d a n % 2 ≠ 0)

/-- Length-`k` contiguous factor of `q` starting at index `i`. -/
def blockOf (q : Nat → Bool) (i : Nat) : Nat → List Bool
  | 0 => []
  | k + 1 => q i :: blockOf q (i + 1) k

/-- Number of `true` (odd) bits in a parity word. -/
def countOnes : List Bool → Nat
  | [] => 0
  | b :: bs => (if b then 1 else 0) + countOnes bs

/-- Exact inhomogeneous Green offset `Σ_{t=0}^{k-1} q_t * 3^{s - s(t+1)} * 2^t`. -/
def greenOffset : List Bool → Nat
  | [] => 0
  | b :: bs => (if b then 3 ^ countOnes bs else 0) + 2 * greenOffset bs

/-- Eventual periodicity of an infinite binary word. -/
def EventuallyPeriodic (q : Nat → Bool) : Prop :=
  ∃ h p, 0 < p ∧ ∀ t, q (h + p + t) = q (h + t)

/-- `HasComplexityAtMost q k B` says `p_q(k) ≤ B`: all length-`k` factors of `q`
belong to a finite list of at most `B` words. -/
def HasComplexityAtMost (q : Nat → Bool) (k B : Nat) : Prop :=
  ∃ L : List (List Bool), L.length ≤ B ∧ ∀ i, blockOf q i k ∈ L

/-- `ComplexityAtLeast q k M` says `p_q(k) ≥ M`: every finite list covering all
length-`k` factors of `q` has length at least `M`. -/
def ComplexityAtLeast (q : Nat → Bool) (k M : Nat) : Prop :=
  ∀ L : List (List Bool), (∀ i, blockOf q i k ∈ L) → M ≤ L.length

theorem blockOf_length (q : Nat → Bool) (i k : Nat) :
    (blockOf q i k).length = k := by
  induction k generalizing i with
  | zero => rfl
  | succ k ih =>
    simp [blockOf, ih]

theorem scaledOrbit_add (d : Nat) (a : Int) (m n : Nat) :
    scaledOrbit d a (m + n) = scaledOrbit d (scaledOrbit d a m) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    show scaledT d (scaledOrbit d a (m + n)) = scaledT d (scaledOrbit d (scaledOrbit d a m) n)
    rw [ih]

/-- One-step cleared-denominator identity for `scaledT`. -/
theorem two_mul_scaledT (d : Nat) (hdodd : d % 2 = 1) (y : Int) :
    2 * scaledT d y = if y % 2 = 0 then y else 3 * y + (d : Int) := by
  unfold scaledT
  split
  · omega
  · omega

theorem scaledParity_eq_true_iff (d : Nat) (a : Int) (n : Nat) :
    scaledParity d a n = true ↔ scaledOrbit d a n % 2 ≠ 0 := by
  simp [scaledParity]

theorem scaledParity_eq_false_iff (d : Nat) (a : Int) (n : Nat) :
    scaledParity d a n = false ↔ scaledOrbit d a n % 2 = 0 := by
  simp [scaledParity]

/-! ## 2. Exact segment unrolling (Green identity) & Lemma 1 -/

/-- **Exact segment unrolling (eq. 3.1).** Along any length-`k` parity block
`w = blockOf (scaledParity d a) i k`,
`2^k * y_{i+k} = 3^(countOnes w) * y_i + d * greenOffset w`. -/
theorem scaled_affine_block (d : Nat) (hdodd : d % 2 = 1) (a : Int) (i k : Nat) :
    (2 ^ k : Int) * scaledOrbit d a (i + k) =
      (3 ^ countOnes (blockOf (scaledParity d a) i k) : Int) * scaledOrbit d a i +
      (d : Int) * (greenOffset (blockOf (scaledParity d a) i k) : Int) := by
  induction k generalizing i with
  | zero =>
    simp [blockOf, countOnes, greenOffset]
  | succ k ih =>
    have hstep : i + (k + 1) = (i + 1) + k := by omega
    rw [hstep]
    have hih := ih (i + 1)
    have htwo := two_mul_scaledT d hdodd (scaledOrbit d a i)
    have hnext : scaledOrbit d a (i + 1) = scaledT d (scaledOrbit d a i) := rfl
    let bs := blockOf (scaledParity d a) (i + 1) k
    let b := scaledParity d a i
    have hblk : blockOf (scaledParity d a) i (k + 1) = b :: bs := rfl
    rw [hblk]
    have h2 : (2 ^ (k + 1) : Int) * scaledOrbit d a ((i + 1) + k) =
        2 * ((2 ^ k : Int) * scaledOrbit d a ((i + 1) + k)) := by
      have hp : (2 ^ (k + 1) : Int) = 2 * (2 ^ k : Int) := by
        rw [Int.pow_succ, Int.mul_comm]
      rw [hp, Int.mul_assoc]
    rw [h2, hih, hnext]
    cases hb : b with
    | false =>
      have hev : scaledOrbit d a i % 2 = 0 := (scaledParity_eq_false_iff d a i).1 hb
      rw [if_pos hev] at htwo
      simp only [countOnes, greenOffset, Bool.false_eq_true, ↓reduceIte, Nat.zero_add]
      have hmul : 2 * ((3 ^ countOnes bs : Int) * scaledT d (scaledOrbit d a i) +
          (d : Int) * (greenOffset bs : Int)) =
          (3 ^ countOnes bs : Int) * (2 * scaledT d (scaledOrbit d a i)) +
          (d : Int) * ((2 * greenOffset bs : Nat) : Int) := by
        simp only [Int.natCast_mul, Int.cast_ofNat_Int]
        have e1 : 2 * ((3 ^ countOnes bs : Int) * scaledT d (scaledOrbit d a i)) =
            (3 ^ countOnes bs : Int) * (2 * scaledT d (scaledOrbit d a i)) := by
          rw [← Int.mul_assoc, Int.mul_comm 2 (3 ^ countOnes bs : Int), Int.mul_assoc]
        have e2 : 2 * ((d : Int) * (greenOffset bs : Int)) =
            (d : Int) * (2 * (greenOffset bs : Int)) := by
          rw [← Int.mul_assoc, Int.mul_comm 2 (d : Int), Int.mul_assoc]
        rw [Int.mul_add, e1, e2]
      rw [hmul, htwo]
    | true =>
      have hodd : scaledOrbit d a i % 2 ≠ 0 := (scaledParity_eq_true_iff d a i).1 hb
      rw [if_neg hodd] at htwo
      simp only [countOnes, greenOffset, ↓reduceIte]
      have h3pow : (3 ^ (1 + countOnes bs) : Int) = (3 ^ countOnes bs : Int) * 3 := by
        have h1 : 1 + countOnes bs = countOnes bs + 1 := by omega
        rw [h1, Int.pow_succ]
      have hmul : 2 * ((3 ^ countOnes bs : Int) * scaledT d (scaledOrbit d a i) +
          (d : Int) * (greenOffset bs : Int)) =
          (3 ^ countOnes bs : Int) * (2 * scaledT d (scaledOrbit d a i)) +
          (d : Int) * (2 * (greenOffset bs : Int)) := by
        rw [Int.mul_add]
        have e1 : 2 * ((3 ^ countOnes bs : Int) * scaledT d (scaledOrbit d a i)) =
            (3 ^ countOnes bs : Int) * (2 * scaledT d (scaledOrbit d a i)) := by
          rw [← Int.mul_assoc, Int.mul_comm 2 (3 ^ countOnes bs : Int), Int.mul_assoc]
        have e2 : 2 * ((d : Int) * (greenOffset bs : Int)) =
            (d : Int) * (2 * (greenOffset bs : Int)) := by
          rw [← Int.mul_assoc, Int.mul_comm 2 (d : Int), Int.mul_assoc]
        rw [e1, e2]
      rw [hmul, htwo, h3pow]
      simp only [Int.natCast_mul, Int.natCast_pow, Int.natCast_add, Int.cast_ofNat_Int]
      rw [Int.mul_add, Int.mul_add, ← Int.mul_assoc, Int.mul_comm (3 ^ countOnes bs : Int) (d : Int)]
      have hcomm : (3 ^ countOnes bs : Int) * (3 * scaledOrbit d a i) =
          (3 ^ countOnes bs : Int) * 3 * scaledOrbit d a i := by
        rw [Int.mul_assoc]
      exact Int.add_assoc _ _ _

/-- Oddness of `3 ^ s`. -/
theorem three_pow_mod_two (s : Nat) : 3 ^ s % 2 = 1 := by
  induction s with
  | zero => decide
  | succ s ih =>
    rw [Nat.pow_succ]
    omega

/-- If `2 ^ k ∣ 3 ^ s * z` in `Int`, then `2 ^ k ∣ z`. -/
theorem pow2_dvd_of_pow2_dvd_three_pow_mul (k s : Nat) (z : Int)
    (h : ((2 ^ k : Nat) : Int) ∣ ((3 ^ s : Nat) : Int) * z) :
    ((2 ^ k : Nat) : Int) ∣ z := by
  induction k generalizing z with
  | zero =>
    exact ⟨z, by simp⟩
  | succ k ih =>
    obtain ⟨q, hq⟩ := h
    have h3odd : (3 ^ s : Nat) % 2 = 1 := three_pow_mod_two s
    have h2div_prod : ((3 ^ s : Nat) : Int) * z % 2 = 0 := by
      have hp : ((2 ^ (k + 1) : Nat) : Int) = 2 * ((2 ^ k : Nat) : Int) := by
        rw [Nat.pow_succ]; simp only [Int.natCast_mul, Int.natCast_pow, Int.cast_ofNat_Int]; omega
      rw [hp, Int.mul_assoc] at hq
      omega
    have hz_even : z % 2 = 0 := by
      have h3m : (((3 ^ s : Nat) : Int) * z) % 2 =
          ((((3 ^ s : Nat) : Int) % 2) * (z % 2)) % 2 := Int.mul_emod _ _ 2
      have h3i : ((3 ^ s : Nat) : Int) % 2 = 1 := by omega
      rw [h3i, Int.one_mul] at h3m
      omega
    have hz_eq : z = 2 * (z / 2) := by omega
    have hsub : ((2 ^ k : Nat) : Int) ∣ ((3 ^ s : Nat) : Int) * (z / 2) := by
      refine ⟨q, ?_⟩
      have hp : ((2 ^ (k + 1) : Nat) : Int) = 2 * ((2 ^ k : Nat) : Int) := by
        rw [Nat.pow_succ]; simp only [Int.natCast_mul, Int.natCast_pow, Int.cast_ofNat_Int]; omega
      rw [hz_eq, hp] at hq
      have h1 : ((3 ^ s : Nat) : Int) * (2 * (z / 2)) =
          2 * (((3 ^ s : Nat) : Int) * (z / 2)) := by
        rw [← Int.mul_assoc, Int.mul_comm ((3 ^ s : Nat) : Int) 2, Int.mul_assoc]
      have h2 : 2 * ((2 ^ k : Nat) : Int) * q = 2 * (((2 ^ k : Nat) : Int) * q) := by
        rw [Int.mul_assoc]
      rw [h1, h2] at hq
      omega
    obtain ⟨q', hq'⟩ := ih (z / 2) hsub
    refine ⟨q', ?_⟩
    have hp : ((2 ^ (k + 1) : Nat) : Int) = 2 * ((2 ^ k : Nat) : Int) := by
      rw [Nat.pow_succ]; simp only [Int.natCast_mul, Int.natCast_pow, Int.cast_ofNat_Int]; omega
    rw [hp, hz_eq, hq', Int.mul_assoc]

/-- **Lemma 1 (equal factors force a congruence mod `2^k`).** -/
theorem same_block_congruent (d : Nat) (hdodd : d % 2 = 1) (a : Int) (i j k : Nat)
    (heq : blockOf (scaledParity d a) i k = blockOf (scaledParity d a) j k) :
    ((2 ^ k : Nat) : Int) ∣ (scaledOrbit d a i - scaledOrbit d a j) := by
  have hi := scaled_affine_block d hdodd a i k
  have hj := scaled_affine_block d hdodd a j k
  rw [heq] at hi
  let w := blockOf (scaledParity d a) j k
  have hdiff : (3 ^ countOnes w : Int) * (scaledOrbit d a i - scaledOrbit d a j) =
      ((2 ^ k : Nat) : Int) * (scaledOrbit d a (i + k) - scaledOrbit d a (j + k)) := by
    rw [Int.mul_sub, Int.mul_sub]
    simp only [Int.natCast_pow, Int.cast_ofNat_Int] at hi hj ⊢
    dsimp [w]; omega
  exact pow2_dvd_of_pow2_dvd_three_pow_mul k (countOnes w) _
    ⟨scaledOrbit d a (i + k) - scaledOrbit d a (j + k), by simpa using hdiff⟩

/-! ## 3. Lemma 2: height–complexity collision principle -/

/-- Equal scaled orbit states at distinct indices force eventual periodicity of
the parity transcript. -/
theorem eventuallyPeriodic_of_orbit_eq (d : Nat) (a : Int) {i j : Nat}
    (hij : i < j) (heq : scaledOrbit d a i = scaledOrbit d a j) :
    EventuallyPeriodic (scaledParity d a) := by
  refine ⟨i, j - i, by omega, ?_⟩
  intro t
  have h1 : i + (j - i) = j := by omega
  have horb : scaledOrbit d a (i + (j - i) + t) = scaledOrbit d a (i + t) := by
    rw [h1, scaledOrbit_add, scaledOrbit_add, heq]
  simp [scaledParity, horb]

/-- **Lemma 2 (injectivity part).** If the parity transcript of `a / d` is not
eventually periodic and `|y_m| ≤ H` for all `m ≤ N` with `2 * H < 2^k`, then
the `N + 1` length-`k` blocks at `0, …, N` are pairwise distinct. -/
theorem height_block_injective (d : Nat) (hdodd : d % 2 = 1) (a : Int) (N H k : Nat)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hH : ∀ m, m ≤ N → (scaledOrbit d a m).natAbs ≤ H)
    (hk : 2 * H < 2 ^ k) :
    ∀ i j, i ≤ N → j ≤ N →
      blockOf (scaledParity d a) i k = blockOf (scaledParity d a) j k → i = j := by
  intro i j hi hj hblk
  have hdvd := same_block_congruent d hdodd a i j k hblk
  have hbi : (scaledOrbit d a i).natAbs ≤ H := hH i hi
  have hbj : (scaledOrbit d a j).natAbs ≤ H := hH j hj
  obtain ⟨q, hq⟩ := hdvd
  have habs : (scaledOrbit d a i - scaledOrbit d a j).natAbs ≤ 2 * H := by omega
  have hzero : scaledOrbit d a i - scaledOrbit d a j = 0 := by
    by_cases hq0 : q = 0
    · rw [hq0, Int.mul_zero] at hq; exact hq
    · have hq1 : 1 ≤ q.natAbs := by omega
      have hge : 2 ^ k ≤ (scaledOrbit d a i - scaledOrbit d a j).natAbs := by
        rw [hq, Int.natAbs_mul, Int.natAbs_natCast]
        calc 2 ^ k = 2 ^ k * 1 := (Nat.mul_one _).symm
          _ ≤ 2 ^ k * q.natAbs := Nat.mul_le_mul_left _ hq1
      omega
  have horb : scaledOrbit d a i = scaledOrbit d a j := by omega
  rcases (by omega : i < j ∨ i = j ∨ j < i) with hlt | heq | hgt
  · exact absurd (eventuallyPeriodic_of_orbit_eq d a hlt horb) haper
  · exact heq
  · exact absurd (eventuallyPeriodic_of_orbit_eq d a hgt horb.symm) haper

/-- Index of the first occurrence of `x` in `L`. -/
def indexIn [DecidableEq α] : List α → α → Nat
  | [], _ => 0
  | y :: ys, x => if x = y then 0 else 1 + indexIn ys x

theorem indexIn_lt_length [DecidableEq α] (L : List α) (x : α) (hx : x ∈ L) :
    indexIn L x < L.length := by
  induction L with
  | nil => cases hx
  | cons y ys ih =>
    simp only [indexIn, List.length_cons]
    split
    · omega
    · next hne =>
      have hmem : x ∈ ys := by
        rcases List.mem_cons.1 hx with rfl | hm
        · exact absurd rfl hne
        · exact hm
      have := ih hmem
      omega

theorem getElem?_indexIn [DecidableEq α] (L : List α) (x : α) (hx : x ∈ L) :
    L[indexIn L x]? = some x := by
  induction L with
  | nil => cases hx
  | cons y ys ih =>
    simp only [indexIn]
    split
    · next h => subst h; rfl
    · next hne =>
      have hmem : x ∈ ys := by
        rcases List.mem_cons.1 hx with rfl | hm
        · exact absurd rfl hne
        · exact hm
      have h1 : (y :: ys)[1 + indexIn ys x]? = ys[indexIn ys x]? := by
        have : 1 + indexIn ys x = indexIn ys x + 1 := by omega
        rw [this]; rfl
      rw [h1]
      exact ih hmem

/-- **Pigeonhole bridge.** If `f` is injective on `{0, …, N}` and every `f i`
(`i ≤ N`) belongs to `L`, then `N + 1 ≤ L.length`. -/
theorem length_ge_of_injective_mem [DecidableEq α] (N : Nat) (f : Nat → α)
    (L : List α) (hmem : ∀ i, i ≤ N → f i ∈ L)
    (hinj : ∀ i j, i ≤ N → j ≤ N → f i = f j → i = j) :
    N + 1 ≤ L.length := by
  by_cases hle : N + 1 ≤ L.length
  · exact hle
  · exfalso
    have hlt : L.length ≤ N := by omega
    have hg : ∀ i, i ≤ N → indexIn L (f i) < N := by
      intro i hi
      have h1 := indexIn_lt_length L (f i) (hmem i hi)
      omega
    obtain ⟨i, j, hij, hj, hidx⟩ := CollatzAtlas.exists_eq_of_forall_lt N (fun i => indexIn L (f i)) hg
    have hi : i ≤ N := by omega
    have hgi := getElem?_indexIn L (f i) (hmem i hi)
    have hgj := getElem?_indexIn L (f j) (hmem j hj)
    rw [hidx] at hgi
    have hfeq : f i = f j := Option.some.inj (hgi.symm.trans hgj)
    have := hinj i j hi hj hfeq
    omega

/-- **Lemma 2 (factor-complexity form).** Under the hypotheses of Lemma 2,
`p_q(k) ≥ N + 1`. -/
theorem height_complexity_lower (d : Nat) (hdodd : d % 2 = 1) (a : Int) (N H k : Nat)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hH : ∀ m, m ≤ N → (scaledOrbit d a m).natAbs ≤ H)
    (hk : 2 * H < 2 ^ k) :
    ComplexityAtLeast (scaledParity d a) k (N + 1) := by
  intro L hL
  exact length_ge_of_injective_mem N (fun i => blockOf (scaledParity d a) i k) L
    (fun i _ => hL i)
    (height_block_injective d hdodd a N H k haper hH hk)

/-! ## 4. Growth bound (2.2) & Corollary 4 (all-`k` `liminf` form) -/

/-- One-step growth bound: `2 * (|T_d(y)| + d) ≤ 3 * (|y| + d)`. -/
theorem scaled_growth_step (d : Nat) (hdodd : d % 2 = 1) (y : Int) :
    2 * ((scaledT d y).natAbs + d) ≤ 3 * (y.natAbs + d) := by
  have h := two_mul_scaledT d hdodd y
  split at h <;> omega

/-- Iterated growth bound: `2^n * (|y_n| + d) ≤ 3^n * (|a| + d)`. -/
theorem scaled_growth_bound (d : Nat) (hdodd : d % 2 = 1) (a : Int) (n : Nat) :
    2 ^ n * ((scaledOrbit d a n).natAbs + d) ≤ 3 ^ n * (a.natAbs + d) := by
  induction n with
  | zero => simp [scaledOrbit]
  | succ n ih =>
    have hstep := scaled_growth_step d hdodd (scaledOrbit d a n)
    have h1 : 2 ^ (n + 1) * ((scaledOrbit d a (n + 1)).natAbs + d) =
        2 ^ n * (2 * ((scaledT d (scaledOrbit d a n)).natAbs + d)) := by
      rw [Nat.pow_succ]; exact Nat.mul_assoc _ _ _
    rw [h1]
    calc 2 ^ n * (2 * ((scaledT d (scaledOrbit d a n)).natAbs + d))
        ≤ 2 ^ n * (3 * ((scaledOrbit d a n).natAbs + d)) := Nat.mul_le_mul_left _ hstep
      _ = 3 * (2 ^ n * ((scaledOrbit d a n).natAbs + d)) := by
          rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ n) 3, Nat.mul_assoc]
      _ ≤ 3 * (3 ^ n * (a.natAbs + d)) := Nat.mul_le_mul_left 3 ih
      _ = 3 ^ (n + 1) * (a.natAbs + d) := by
          rw [Nat.pow_succ, ← Nat.mul_assoc, Nat.mul_comm 3 (3 ^ n)]

/-- Monotone prefix height bound: for all `m ≤ N`,
`2^N * |y_m| < 3^N * (|a| + d)` (when `0 < d`). -/
theorem scaled_prefix_height_lt (d : Nat) (hd : 0 < d) (hdodd : d % 2 = 1)
    (a : Int) (N m : Nat) (hm : m ≤ N) :
    2 ^ N * (scaledOrbit d a m).natAbs < 3 ^ N * (a.natAbs + d) := by
  have h1 := scaled_growth_bound d hdodd a m
  have h2le3 : 2 ^ (N - m) ≤ 3 ^ (N - m) := Nat.pow_le_pow_left (by omega) _
  have hpow2 : 2 ^ m * 2 ^ (N - m) = 2 ^ N := by
    rw [← Nat.pow_add]; congr 1; omega
  have hpow3 : 3 ^ m * 3 ^ (N - m) = 3 ^ N := by
    rw [← Nat.pow_add]; congr 1; omega
  have hpos2 : 0 < 2 ^ N := Nat.pow_pos (by omega)
  have hlt : 2 ^ N * (scaledOrbit d a m).natAbs < 2 ^ N * ((scaledOrbit d a m).natAbs + d) := by
    exact Nat.mul_lt_mul_of_pos_left (by omega) hpos2
  have hle : 2 ^ N * ((scaledOrbit d a m).natAbs + d) ≤ 3 ^ N * (a.natAbs + d) := by
    calc 2 ^ N * ((scaledOrbit d a m).natAbs + d)
        = 2 ^ (N - m) * (2 ^ m * ((scaledOrbit d a m).natAbs + d)) := by
          rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ (N - m)) (2 ^ m), hpow2]
      _ ≤ 3 ^ (N - m) * (3 ^ m * (a.natAbs + d)) := Nat.mul_le_mul h2le3 h1
      _ = 3 ^ N * (a.natAbs + d) := by
          rw [← Nat.mul_assoc, Nat.mul_comm (3 ^ (N - m)) (3 ^ m), hpow3]
  exact Nat.lt_of_lt_of_le hlt hle

/-! ### Elementary exponential-dominance helpers (pure `Nat`) -/

/-- Bernoulli lower bound in `Nat`: `(B + 1)^n ≥ B^n + n * B^(n - 1)` for `n ≥ 1`. -/
theorem bernoulli_nat (B n : Nat) (hn : 1 ≤ n) :
    B ^ n + n * B ^ (n - 1) ≤ (B + 1) ^ n := by
  induction n with
  | zero => omega
  | succ n ih =>
    cases n with
    | zero => simp
    | succ n =>
      have hih := ih (by omega)
      have hsub : n + 1 + 1 - 1 = n + 1 := by omega
      have hsub' : n + 1 - 1 = n := by omega
      rw [hsub]
      rw [hsub'] at hih
      rw [Nat.pow_succ (B + 1) (n + 1)]
      have hmul : (B ^ (n + 1) + (n + 1) * B ^ n) * (B + 1) ≤
          (B + 1) ^ (n + 1) * (B + 1) := Nat.mul_le_mul_right (B + 1) hih
      have hexp : B ^ (n + 2) + (n + 2) * B ^ (n + 1) ≤
          (B ^ (n + 1) + (n + 1) * B ^ n) * (B + 1) := by
        rw [Nat.mul_add, Nat.mul_one, Nat.add_mul, Nat.add_mul]
        have h1 : B ^ (n + 1) * B = B ^ (n + 2) := (Nat.pow_succ B (n + 1)).symm
        have h2 : (n + 1) * B ^ n * B = (n + 1) * B ^ (n + 1) := by
          rw [Nat.mul_assoc, ← Nat.pow_succ]
        rw [h1, h2]
        have h3 : (n + 2) * B ^ (n + 1) = (n + 1) * B ^ (n + 1) + B ^ (n + 1) := by
          exact Nat.succ_mul _ _
        simp only [Nat.succ_mul]; omega
      exact Nat.le_trans hexp hmul

/-- If `0 < B < A`, then `2 * B ^ B ≤ A ^ B`. -/
theorem two_mul_pow_le_of_lt {A B : Nat} (hB : 0 < B) (hAB : B < A) :
    2 * B ^ B ≤ A ^ B := by
  have h1 := bernoulli_nat B B hB
  have h2 : 2 * B ^ B = B ^ B + B * B ^ (B - 1) := by
    have hpow : B * B ^ (B - 1) = B ^ B := by
      have : B - 1 + 1 = B := by omega
      exact (Nat.mul_comm _ _).trans ((Nat.pow_succ B (B - 1)).symm.trans (congrArg (B ^ ·) this))
    omega
  rw [h2]
  exact Nat.le_trans h1 (Nat.pow_le_pow_left (by omega) B)

theorem lt_two_pow (n : Nat) : n < 2 ^ n := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [Nat.pow_succ]
    omega

/-- If `0 < B < A`, then for any constant `C`, `C * B^q < A^q` for all
sufficiently large `q`. -/
theorem exp_dominates_const {A B : Nat} (hB : 0 < B) (hAB : B < A) (C : Nat) :
    ∃ Q0 : Nat, ∀ q, Q0 ≤ q → C * B ^ q < A ^ q := by
  refine ⟨B * (C + 1), ?_⟩
  intro q hq
  let m := C + 1
  have hrem : B * m ≤ q := hq
  have hstep : 2 ^ m * B ^ (B * m) ≤ A ^ (B * m) := by
    calc 2 ^ m * B ^ (B * m)
        = 2 ^ m * (B ^ B) ^ m := by rw [Nat.pow_mul]
      _ = (2 * B ^ B) ^ m := (Nat.mul_pow 2 (B ^ B) m).symm
      _ ≤ (A ^ B) ^ m := Nat.pow_le_pow_left (two_mul_pow_le_of_lt hB hAB) m
      _ = A ^ (B * m) := (Nat.pow_mul A B m).symm
  have htail : B ^ (q - B * m) ≤ A ^ (q - B * m) := Nat.pow_le_pow_left (by omega) _
  have hC : C < 2 ^ m := Nat.lt_trans (by omega) (lt_two_pow m)
  have hBpos : 0 < B ^ q := Nat.pow_pos (by omega)
  have h1 : C * B ^ q < 2 ^ m * B ^ q := Nat.mul_lt_mul_of_pos_right hC hBpos
  have h2 : 2 ^ m * B ^ q ≤ A ^ q := by
    have hqeq : B * m + (q - B * m) = q := by omega
    calc 2 ^ m * B ^ q
        = 2 ^ m * (B ^ (B * m) * B ^ (q - B * m)) := by rw [← Nat.pow_add, hqeq]
      _ = (2 ^ m * B ^ (B * m)) * B ^ (q - B * m) := (Nat.mul_assoc _ _ _).symm
      _ ≤ A ^ (B * m) * A ^ (q - B * m) := Nat.mul_le_mul hstep htail
      _ = A ^ q := by rw [← Nat.pow_add, hqeq]
  exact Nat.lt_of_lt_of_le h1 h2

/-- **Corollary 4 (universal linear-complexity lower bound, full `liminf` form).**
Let `a / d ∈ ℚ_odd` (`d > 0` odd) have an aperiodic Terras parity transcript.
Then for EVERY rational `p / r < 1 / log_2(3/2)` — expressed in exact integers
as `0 < r` and `3 ^ p < 2 ^ (p + r)` — there exists `K₀` such that for EVERY
`k ≥ K₀`, `p * k ≤ r * p_q(k)`. -/
theorem corollary4_liminf_complexity
    (a : Int) (d : Nat) (hd : 0 < d) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (p r : Nat) (hr : 0 < r) (hcut : 3 ^ p < 2 ^ (p + r)) :
    ∃ K0 : Nat, ∀ k, K0 ≤ k →
      ∀ L : List (List Bool), (∀ i, blockOf (scaledParity d a) i k ∈ L) →
        p * k ≤ r * L.length := by
  have hBpos : 0 < 3 ^ p := Nat.pow_pos (by omega)
  let C := 2 * (a.natAbs + d) * 3 ^ p
  obtain ⟨Q0, hQ0⟩ := exp_dominates_const hBpos hcut C
  refine ⟨Q0 * r, ?_⟩
  intro k hk L hL
  let q := k / r
  let N := (p * k) / r
  have hq : Q0 ≤ q := by
    have : Q0 * r / r ≤ k / r := Nat.div_le_div_right hk
    rwa [Nat.mul_div_cancel _ hr] at this
  have hqr : q * r ≤ k := by
    have := Nat.div_mul_le_self k r
    exact this
  have hk_lt : k < (q + 1) * r := by
    have hdiv := Nat.div_add_mod k r
    have hmod := Nat.mod_lt k hr
    rw [Nat.add_mul, Nat.one_mul]
    dsimp [q]; rw [Nat.mul_comm r _] at hdiv; omega
  have hN_ge : q * p ≤ N := by
    have h1 : p * (q * r) ≤ p * k := Nat.mul_le_mul_left p hqr
    have h2 : p * (q * r) = (q * p) * r := by
      rw [← Nat.mul_assoc, Nat.mul_comm p q, Nat.mul_assoc]
    rw [h2] at h1
    have h3 := Nat.div_le_div_right (c := r) h1
    rwa [Nat.mul_div_cancel _ hr] at h3
  have hN_le : N ≤ q * p + p := by
    have h1 : p * k ≤ ((q + 1) * p) * r := by
      have hlt' : p * k ≤ p * ((q + 1) * r) := Nat.mul_le_mul_left p (by omega)
      have h2 : p * ((q + 1) * r) = ((q + 1) * p) * r := by
        rw [← Nat.mul_assoc, Nat.mul_comm p (q + 1), Nat.mul_assoc]
      omega
    have h3 := Nat.div_le_div_right (c := r) h1
    rw [Nat.mul_div_cancel _ hr] at h3
    have h4 : (q + 1) * p = q * p + p := by rw [Nat.add_mul, Nat.one_mul]
    omega
  have hrN : p * k ≤ r * (N + 1) := by
    have hdiv := Nat.div_add_mod (p * k) r
    have hmod := Nat.mod_lt (p * k) hr
    rw [Nat.mul_add, Nat.mul_one]
    dsimp [N]; omega
  -- Show `2 * |y_m| < 2 ^ k` for every `m ≤ N`.
  have hbound : 2 * (a.natAbs + d) * 3 ^ N < 2 ^ (k + N) := by
    have hexp := hQ0 q hq
    have h3N : 3 ^ N ≤ 3 ^ p * (3 ^ p) ^ q := by
      rw [← Nat.pow_mul, ← Nat.pow_add]
      exact Nat.pow_le_pow_right (by omega) (by rw [Nat.mul_comm]; omega)
    have h2kN : (2 ^ (p + r)) ^ q ≤ 2 ^ (k + N) := by
      rw [← Nat.pow_mul]
      apply Nat.pow_le_pow_right (by omega)
      have : (p + r) * q = q * p + q * r := by
        rw [Nat.add_mul, Nat.mul_comm p q, Nat.mul_comm r q]
      omega
    calc 2 * (a.natAbs + d) * 3 ^ N
        ≤ 2 * (a.natAbs + d) * (3 ^ p * (3 ^ p) ^ q) := Nat.mul_le_mul_left _ h3N
      _ = C * (3 ^ p) ^ q := by rw [← Nat.mul_assoc]
      _ < (2 ^ (p + r)) ^ q := hexp
      _ ≤ 2 ^ (k + N) := h2kN
  have hk_pos : 0 < k := by
    by_cases hk0 : k = 0
    · subst hk0
      have hN0 : N = 0 := by simp [N]
      rw [hN0] at hbound
      simp at hbound
      omega
    · omega
  let H := 2 ^ (k - 1) - 1
  have h2H : 2 * H < 2 ^ k := by
    have hpow : 2 ^ k = 2 * 2 ^ (k - 1) := by
      have : k - 1 + 1 = k := by omega
      conv => lhs;  rw [← this, Nat.pow_succ, Nat.mul_comm]
    have hpos : 1 ≤ 2 ^ (k - 1) := Nat.pow_pos (by omega)
    omega
  have hH : ∀ m, m ≤ N → (scaledOrbit d a m).natAbs ≤ H := by
    intro m hm
    have hlt := scaled_prefix_height_lt d hd hdodd a N m hm
    have h2m : 2 ^ N * (2 * (scaledOrbit d a m).natAbs) < 2 ^ N * 2 ^ k := by
      calc 2 ^ N * (2 * (scaledOrbit d a m).natAbs)
          = 2 * (2 ^ N * (scaledOrbit d a m).natAbs) := by
            rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ N) 2, Nat.mul_assoc]
        _ < 2 * (3 ^ N * (a.natAbs + d)) := Nat.mul_lt_mul_of_pos_left hlt (by omega)
        _ = 2 * (a.natAbs + d) * 3 ^ N := by
            rw [Nat.mul_comm (3 ^ N) (a.natAbs + d), ← Nat.mul_assoc]
        _ < 2 ^ (k + N) := hbound
        _ = 2 ^ N * 2 ^ k := by rw [Nat.pow_add, Nat.mul_comm]
    have hlt2 : 2 * (scaledOrbit d a m).natAbs < 2 ^ k :=
      Nat.lt_of_mul_lt_mul_left h2m
    have hpow : 2 ^ k = 2 * 2 ^ (k - 1) := by
      have : k - 1 + 1 = k := by omega
      conv => lhs;  rw [← this, Nat.pow_succ, Nat.mul_comm]
    omega
  have hcomp := height_complexity_lower d hdodd a N H k haper hH h2H L hL
  calc p * k ≤ r * (N + 1) := hrN
    _ ≤ r * L.length := Nat.mul_le_mul_left r hcomp

/-! ## 5. Corollary 5: Sturmian rationality obstruction -/

/-- Minimal interface for a Sturmian word: aperiodic with `p_q(k) ≤ k + 1`. -/
structure SturmianData (q : Nat → Bool) : Prop where
  not_eventually_periodic : ¬ EventuallyPeriodic q
  complexity_le : ∀ k, HasComplexityAtMost q k (k + 1)

/-- **Corollary 5 (Sturmian rationality obstruction).** No Sturmian word of any
slope (including the critical slope `log_3 2`) is the Terras parity transcript
of any rational 2-adic integer `a / d ∈ ℚ_odd`. -/
theorem sturmian_not_rational_terras_parity
    (q : Nat → Bool) (hs : SturmianData q)
    (a : Int) (d : Nat) (hd : 0 < d) (hdodd : d % 2 = 1)
    (hq : q = scaledParity d a) : False := by
  subst hq
  have hcut : 3 ^ 3 < 2 ^ (3 + 2) := by decide
  obtain ⟨K0, hK0⟩ :=
    corollary4_liminf_complexity a d hd hdodd hs.not_eventually_periodic 3 2 (by omega) hcut
  let k := max K0 3
  obtain ⟨L, hLlen, hLmem⟩ := hs.complexity_le k
  have hge := hK0 k (Nat.le_max_left K0 3) L hLmem
  have hk3 : 3 ≤ k := Nat.le_max_right K0 3
  omega

/-! ## 6. Corollary 6: bounded critical discrepancy forces full binary entropy -/

/-- Exact bound on `greenOffset` under bounded supercritical block discrepancy:
if every suffix of `w` satisfies `3 ^ countOnes(suf) ≤ M * 2 ^ suf.length`, then
`2 * greenOffset w ≤ M * w.length * 2 ^ w.length`. -/
theorem greenOffset_bound_of_discrepancy (M : Nat) (w : List Bool)
    (hdisc : ∀ k, k ≤ w.length → 3 ^ countOnes (w.drop k) ≤ M * 2 ^ (w.length - k)) :
    2 * greenOffset w ≤ M * w.length * 2 ^ w.length := by
  induction w with
  | nil => simp [greenOffset]
  | cons b bs ih =>
    have hdisc_bs : ∀ k, k ≤ bs.length →
        3 ^ countOnes (bs.drop k) ≤ M * 2 ^ (bs.length - k) := by
      intro k hk
      have h := hdisc (k + 1) (by simp; omega)
      simpa using h
    have hih := ih hdisc_bs
    have hhead : 3 ^ countOnes bs ≤ M * 2 ^ bs.length := by
      have h := hdisc 1 (by simp)
      simpa using h
    simp only [greenOffset, List.length_cons]
    have hpow : 2 ^ (bs.length + 1) = 2 * 2 ^ bs.length := by
      rw [Nat.pow_succ, Nat.mul_comm]
    rw [hpow]
    have hterm : (if b then 3 ^ countOnes bs else 0) ≤ M * 2 ^ bs.length := by
      split
      · exact hhead
      · omega
    calc 2 * ((if b then 3 ^ countOnes bs else 0) + 2 * greenOffset bs)
        = 2 * (if b then 3 ^ countOnes bs else 0) + 2 * (2 * greenOffset bs) := by omega
      _ ≤ 2 * (M * 2 ^ bs.length) + 2 * (M * bs.length * 2 ^ bs.length) := by
          exact Nat.add_le_add (Nat.mul_le_mul_left 2 hterm) (Nat.mul_le_mul_left 2 hih)
      _ = M * (bs.length + 1) * (2 * 2 ^ bs.length) := by
          rw [Nat.mul_add, Nat.mul_one, Nat.add_mul]
          have e1 : 2 * (M * 2 ^ bs.length) = M * (2 * 2 ^ bs.length) := by
            rw [← Nat.mul_assoc, Nat.mul_comm 2 M, Nat.mul_assoc]
          have e2 : 2 * (M * bs.length * 2 ^ bs.length) =
              M * bs.length * (2 * 2 ^ bs.length) := by
            rw [← Nat.mul_assoc, Nat.mul_comm 2 (M * bs.length), Nat.mul_assoc]
          omega

theorem blockOf_drop (q : Nat → Bool) (i L k : Nat) (hk : k ≤ L) :
    (blockOf q i L).drop k = blockOf q (i + k) (L - k) := by
  induction k generalizing i L with
  | zero => simp
  | succ k ih =>
    cases L with
    | zero => omega
    | succ L =>
      simp only [blockOf, List.drop_succ_cons]
      have h1 : i + (k + 1) = (i + 1) + k := by omega
      have h2 : L + 1 - (k + 1) = L - k := by omega
      rw [h1, h2]
      exact ih (i + 1) L (by omega)

/-- **Theorem 3 (height bound under bounded supercritical discrepancy).**
If `3 ^ s(i, j) ≤ M * 2 ^ (j - i)` for all `i ≤ j`, then
`2 * |y_L| ≤ M * (2 * |a| + d * L)` for every `L`. -/
theorem height_bound_of_discrepancy (a : Int) (d M : Nat) (hdodd : d % 2 = 1)
    (hdisc : ∀ i ℓ, 3 ^ countOnes (blockOf (scaledParity d a) i ℓ) ≤ M * 2 ^ ℓ)
    (L : Nat) :
    2 * (scaledOrbit d a L).natAbs ≤ M * (2 * a.natAbs + d * L) := by
  have hid := scaled_affine_block d hdodd a 0 L
  simp only [Nat.zero_add, scaledOrbit] at hid
  let w := blockOf (scaledParity d a) 0 L
  have hwlen : w.length = L := blockOf_length _ 0 L
  have hgo : 2 * greenOffset w ≤ M * L * 2 ^ L := by
    have h := greenOffset_bound_of_discrepancy M w (by
      intro k hk
      rw [hwlen] at hk ⊢
      rw [blockOf_drop _ 0 L k hk]
      exact hdisc (0 + k) (L - k))
    rwa [hwlen] at h
  have hhom : 3 ^ countOnes w ≤ M * 2 ^ L := hdisc 0 L
  have habs_le : 2 ^ L * (scaledOrbit d a L).natAbs ≤
      3 ^ countOnes w * a.natAbs + d * greenOffset w := by
    have h1 : (2 ^ L * (scaledOrbit d a L).natAbs : Nat) =
        ((2 ^ L : Int) * scaledOrbit d a L).natAbs := by
      rw [Int.natAbs_mul]; simp
    rw [h1, hid]
    have h2 : ((3 ^ countOnes w : Int) * a + (d : Int) * (greenOffset w : Int)).natAbs ≤
        ((3 ^ countOnes w : Int) * a).natAbs + ((d : Int) * (greenOffset w : Int)).natAbs :=
      Int.natAbs_add_le _ _
    simp only [Int.natAbs_mul, Int.natAbs_natCast] at h2
    exact h2
  have h2mul : 2 ^ L * (2 * (scaledOrbit d a L).natAbs) ≤
      2 ^ L * (M * (2 * a.natAbs + d * L)) := by
    calc 2 ^ L * (2 * (scaledOrbit d a L).natAbs)
        = 2 * (2 ^ L * (scaledOrbit d a L).natAbs) := by
          rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ L) 2, Nat.mul_assoc]
      _ ≤ 2 * (3 ^ countOnes w * a.natAbs + d * greenOffset w) :=
          Nat.mul_le_mul_left 2 habs_le
      _ = 2 * (3 ^ countOnes w * a.natAbs) + d * (2 * greenOffset w) := by
          rw [Nat.mul_add]; ac_rfl
      _ ≤ 2 * (M * 2 ^ L * a.natAbs) + d * (M * L * 2 ^ L) := by
          exact Nat.add_le_add
            (Nat.mul_le_mul_left 2 (Nat.mul_le_mul_right a.natAbs hhom))
            (Nat.mul_le_mul_left d hgo)
      _ = 2 ^ L * (M * (2 * a.natAbs + d * L)) := by
          rw [Nat.mul_add, Nat.mul_add]
          have e1 : 2 * (M * 2 ^ L * a.natAbs) = 2 ^ L * (M * (2 * a.natAbs)) := by
            calc 2 * (M * 2 ^ L * a.natAbs)
                = 2 * (2 ^ L * (M * a.natAbs)) := by
                  rw [Nat.mul_comm M (2 ^ L), Nat.mul_assoc]
              _ = 2 ^ L * (2 * (M * a.natAbs)) := by
                  rw [← Nat.mul_assoc, Nat.mul_comm 2 (2 ^ L), Nat.mul_assoc]
              _ = 2 ^ L * (M * (2 * a.natAbs)) := by
                  rw [← Nat.mul_assoc 2 M, Nat.mul_comm 2 M, Nat.mul_assoc]
          have e2 : d * (M * L * 2 ^ L) = 2 ^ L * (M * (d * L)) := by
            calc d * (M * L * 2 ^ L)
                = (d * (M * L)) * 2 ^ L := (Nat.mul_assoc _ _ _).symm
              _ = 2 ^ L * (d * (M * L)) := Nat.mul_comm _ _
              _ = 2 ^ L * (M * (d * L)) := by
                  rw [← Nat.mul_assoc d M L, Nat.mul_comm d M, Nat.mul_assoc]
          rw [e1, e2]
  have hpos2 : 0 < 2 ^ L := Nat.pow_pos (by omega)
  exact Nat.le_of_mul_le_mul_left h2mul hpos2

/-- **Corollary 6 (bounded critical discrepancy forces full binary entropy).**
If `a / d ∈ ℚ_odd` is aperiodic and satisfies bounded supercritical discrepancy
`3 ^ s(i, j) ≤ M * 2 ^ (j - i)` (`M > 0`), then for every sufficiently large
`k`, `2 ^ k ≤ (2 * M * d) * p_q(k)` — a positive constant fraction of all `2^k`
binary words occur as factors, forcing topological entropy `1`. -/
theorem corollary6_bounded_discrepancy_full_entropy
    (a : Int) (d M : Nat) (hd : 0 < d) (hdodd : d % 2 = 1) (hM : 0 < M)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hdisc : ∀ i ℓ, 3 ^ countOnes (blockOf (scaledParity d a) i ℓ) ≤ M * 2 ^ ℓ) :
    ∃ K0 : Nat, ∀ k, K0 ≤ k →
      ∀ L : List (List Bool), (∀ i, blockOf (scaledParity d a) i k ∈ L) →
        2 ^ k ≤ (2 * M * d) * L.length := by
  -- Choose `K0` so that `4 * M * a.natAbs + 2 * M * d < 2 ^ K0`.
  let B := 4 * M * a.natAbs + 2 * M * d
  refine ⟨B + 1, ?_⟩
  intro k hk L hL
  have h2k_gt : B < 2 ^ k := by
    have h1 := lt_two_pow k
    omega
  have hMd_pos : 0 < M * d := Nat.mul_pos hM hd
  -- Choose `N` so that `M * (2 * |a| + d * N) < 2 ^ k` and `2 ^ k ≤ (2 * M * d) * (N + 1)`.
  let num := 2 ^ k - 2 * M * a.natAbs - 1
  let N := num / (M * d)
  have hnum_ge : 2 * M * a.natAbs + 2 * M * d ≤ 2 ^ k := by dsimp [B] at h2k_gt; grind
  have h2k_le : 2 ^ k ≤ 2 * (M * d * (N + 1)) := by
    have hdiv := Nat.div_add_mod num (M * d)
    have hmod := Nat.mod_lt num hMd_pos
    have hle1 : num < M * d * (N + 1) := by
      dsimp [N]; rw [Nat.mul_add, Nat.mul_one]; omega
    -- `2^k = num + 2*M*|a| + 1`, and `2*M*|a| ≤ B/2 < 2^(k-1)`, so `2*num + 2 ≥ 2^k`!
    dsimp [num] at hle1; dsimp [B] at h2k_gt; grind
  have hk_pos : 0 < k := by omega
  let H := 2 ^ (k - 1) - 1
  have h2H : 2 * H < 2 ^ k := by
    have hpow : 2 ^ k = 2 * 2 ^ (k - 1) := by
      have : k - 1 + 1 = k := by omega
      conv => lhs;  rw [← this, Nat.pow_succ, Nat.mul_comm]
    have hpos : 1 ≤ 2 ^ (k - 1) := Nat.pow_pos (by omega)
    omega
  have hH : ∀ m, m ≤ N → (scaledOrbit d a m).natAbs ≤ H := by
    intro m hm
    have hbd := height_bound_of_discrepancy a d M hdodd hdisc m
    have hmono : M * (2 * a.natAbs + d * m) ≤ M * (2 * a.natAbs + d * N) :=
      Nat.mul_le_mul_left M (Nat.add_le_add_left (Nat.mul_le_mul_left d hm) _)
    have hMdN : M * d * N ≤ num := Nat.mul_div_le num (M * d)
    have hlt2 : 2 * (scaledOrbit d a m).natAbs < 2 ^ k := by
      have hexp : M * (2 * a.natAbs + d * N) = 2 * M * a.natAbs + M * d * N := by
        rw [Nat.mul_add]
        have e1 : M * (2 * a.natAbs) = 2 * M * a.natAbs := by
          rw [← Nat.mul_assoc, Nat.mul_comm M 2, Nat.mul_assoc]
        have e2 : M * (d * N) = M * d * N := (Nat.mul_assoc M d N).symm
        rw [e1, e2]
      have hh := Nat.le_trans hbd hmono; rw [hexp] at hh; change M*d*N ≤ 2^k - 2*M*a.natAbs - 1 at hMdN; have hstrict : 2*M*a.natAbs < 2^k := by dsimp [B] at h2k_gt; grind
      omega
    have hpow : 2 ^ k = 2 * 2 ^ (k - 1) := by
      have : k - 1 + 1 = k := by omega
      conv => lhs;  rw [← this, Nat.pow_succ, Nat.mul_comm]
    omega
  have hcomp := height_complexity_lower d hdodd a N H k haper hH h2H L hL
  calc 2 ^ k ≤ 2 * (M * d * (N + 1)) := h2k_le
    _ = (2 * M * d) * (N + 1) := by rw [← Nat.mul_assoc, ← Nat.mul_assoc]
    _ ≤ (2 * M * d) * L.length := Nat.mul_le_mul_left _ hcomp

/-! ## 7. Corollary 7: ones-cap refinement (full `liminf` form) -/

/-- Exact `v`-th power bound on `greenOffset` under a factorwise ones-cap
`v * countOnes(factor) ≤ u * ℓ + v * C` with `2 ^ v < 3 ^ u`. -/
theorem greenOffset_pow_bound_of_ones_cap (u v C : Nat) (hbeta : 2 ^ v ≤ 3 ^ u)
    (w : List Bool)
    (hcap : ∀ k, k ≤ w.length →
      v * countOnes (w.drop k) ≤ u * (w.length - k) + v * C) :
    (greenOffset w) ^ v ≤ (w.length * 3 ^ C) ^ v * (3 ^ u) ^ w.length := by
  have bound (s : List Bool) (hs : ∀ k, k ≤ s.length →
      v * countOnes (s.drop k) ≤ u * (s.length - k) + v * C) :
      ∃ m, greenOffset s ≤ s.length * m ∧ m ^ v ≤ (3 ^ C) ^ v * (3 ^ u) ^ s.length := by
    induction s with
    | nil => exact ⟨1, by simp [greenOffset], by simp; exact Nat.pow_pos (Nat.pow_pos (by decide))⟩
    | cons b bs ih =>
      have ht k (hk : k ≤ bs.length) := hs (k+1) (by simp; omega)
      simp only [List.drop_succ_cons, List.length_cons, Nat.succ_sub_succ_eq_sub] at ht
      obtain ⟨m, hm, hp⟩ := ih ht
      let x := if b then 3 ^ countOnes bs else 0
      refine ⟨max x (2*m), ?_, ?_⟩
      · change x + 2 * greenOffset bs ≤ (bs.length+1) * max x (2*m)
        have h := Nat.mul_le_mul_left bs.length (Nat.le_max_right x (2*m))
        have e : bs.length * (2*m) = 2*(bs.length*m) := by ac_rfl
        rw [e] at h
        have := Nat.le_max_left x (2*m)
        exact Nat.le_trans (Nat.add_le_add (Nat.le_max_left x (2*m)) (by omega : 2 * greenOffset bs ≤ bs.length * max x (2*m))) (by rw [Nat.succ_mul bs.length]; exact Nat.le_of_eq (Nat.add_comm _ _))
      · have hx : x ≤ 3 ^ countOnes bs := by cases b <;> simp [x]
        have hc := ht 0 (Nat.zero_le _)
        simp at hc
        have he : countOnes bs * v ≤ C*v + u*(bs.length+1) := by
          rw [Nat.mul_comm (countOnes bs), Nat.mul_comm C, Nat.mul_succ]; omega
        have h₁ := Nat.le_trans (Nat.pow_le_pow_left hx v)
          (show (3 ^ countOnes bs)^v ≤ (3^C)^v * (3^u)^(bs.length+1) by
            simp only [← Nat.pow_mul, ← Nat.pow_add]; exact Nat.pow_le_pow_right (by decide) he)
        have h₂ := Nat.mul_le_mul hbeta hp
        rw [List.length_cons, Nat.pow_succ (3^u)]
        cases Nat.le_total x (2*m) with
        | inl h => rw [Nat.max_eq_right h, Nat.mul_pow]; exact Nat.le_trans h₂ (Nat.le_of_eq (by ac_rfl))
        | inr h => rw [Nat.max_eq_left h]; simpa only [Nat.pow_succ (3^u)] using h₁
  obtain ⟨m, hm, hp⟩ := bound w hcap
  have h := Nat.pow_le_pow_left hm v
  rw [Nat.mul_pow] at h ⊢
  exact Nat.le_trans h (Nat.le_trans (Nat.mul_le_mul_left _ hp) (Nat.le_of_eq (by ac_rfl)))

theorem two_pow_ne_three_pow (a b : Nat) (hb : 0 < b) : 2 ^ b ≠ 3 ^ a := by
  cases b with
  | zero => contradiction
  | succ b => have := three_pow_mod_two a; rw [Nat.pow_succ]; omega

theorem rational_imitation_height_cost (a : Int) (d : Nat) (hd : 0 < d)
    (hdodd : d % 2 = 1) (i j K : Nat) (hij : i < j)
    (hblk : blockOf (scaledParity d a) i K = blockOf (scaledParity d a) j K)
    (hne : scaledOrbit d a i ≠ scaledOrbit d a j) :
    2 ^ K * 2 ^ j < 2 * 3 ^ j * (a.natAbs + d) := by
  obtain ⟨q, hq⟩ := same_block_congruent d hdodd a i j K hblk
  have hn : q ≠ 0 := by intro h; simp [h] at hq; omega
  have habs : 2 ^ K ≤ (scaledOrbit d a i - scaledOrbit d a j).natAbs := by
    rw [hq, Int.natAbs_mul, Int.natAbs_natCast]
    exact Nat.le_mul_of_pos_right _ (by omega)
  have hs : 2^K ≤ (scaledOrbit d a i).natAbs + (scaledOrbit d a j).natAbs := by omega
  have hm := Nat.mul_le_mul_left (2^j) hs
  rw [Nat.mul_add] at hm
  have hi := scaled_prefix_height_lt d hd hdodd a j i (by omega)
  have hj := scaled_prefix_height_lt d hd hdodd a j j (Nat.le_refl _)
  rw [Nat.mul_comm (2^K), Nat.mul_assoc]; omega

private theorem block_of_affine_eq (w : List Bool) (d : Nat) (hd : d%2=1)
    (a z : Int) (i : Nat)
    (h : (2:Int)^w.length*z = 3^countOnes w * scaledOrbit d a i + d*(greenOffset w : Int)) :
    blockOf (scaledParity d a) i w.length = w ∧ scaledOrbit d a (i+w.length) = z := by
  induction w generalizing i with
  | nil => simpa [blockOf, countOnes, greenOffset, eq_comm] using h
  | cons b bs ih =>
    let y := scaledOrbit d a i
    let P := (3:Int)^countOnes bs
    let E := (2:Int)^bs.length*z
    let G := (greenOffset bs : Int)
    have hp : P % 2 = 1 := by
      have hc := three_pow_mod_two (countOnes bs)
      have : P = ((3^countOnes bs : Nat):Int) := by simp [P]
      rw [this]; omega
    have halve (t : Int) (ht : 2*E = P*t + 2*(d*G)) : t%2=0 := by
      have hh := Int.mul_emod P t 2
      rw [hp, Int.one_mul] at hh
      omega
    have step := two_mul_scaledT d hd y
    cases b with
    | false =>
      simp only [List.length_cons, Int.pow_succ, countOnes, greenOffset, Bool.false_eq_true,
        ↓reduceIte, Nat.zero_add, Int.natCast_mul, Int.cast_ofNat_Int] at h
      have hh : 2*E = P*y + 2*(d*G) := by dsimp [E,P,y,G]; grind
      have he := halve y hh
      rw [if_pos he] at step
      have hn : scaledOrbit d a (i+1) = scaledT d y := rfl
      obtain ⟨hb, hz⟩ := ih (i+1) (by rw [hn]; change E = P * scaledT d y + d*G; grind)
      exact ⟨by simp [blockOf, (scaledParity_eq_false_iff d a i).2 he, hb], by simpa [Nat.add_assoc, Nat.add_comm 1] using hz⟩
    | true =>
      simp only [List.length_cons, Int.pow_succ, countOnes, greenOffset, ↓reduceIte,
        Int.natCast_add, Int.natCast_pow, Int.natCast_mul, Int.cast_ofNat_Int, Int.pow_add] at h
      have hh : 2*E = P*(3*y+d) + 2*(d*G) := by dsimp [E,P,y,G]; grind
      have he := halve (3*y+d) hh
      have ho : y%2 ≠ 0 := by omega
      rw [if_neg ho] at step
      have hn : scaledOrbit d a (i+1) = scaledT d y := rfl
      obtain ⟨hb, hz⟩ := ih (i+1) (by rw [hn]; change E = P * scaledT d y + d*G; grind)
      exact ⟨by simp [blockOf, (scaledParity_eq_true_iff d a i).2 ho, hb], by simpa [Nat.add_assoc, Nat.add_comm 1] using hz⟩

theorem periodic_rational_shadow (w : List Bool) (hw : 0 < w.length) :
    let d := ((2:Int)^w.length - 3^countOnes w).natAbs
    let a : Int := if (3:Nat)^countOnes w < 2^w.length then greenOffset w else -(greenOffset w : Int)
    0 < d ∧ d%2=1 ∧ blockOf (scaledParity d a) 0 w.length = w ∧ scaledOrbit d a w.length = a := by
  let P := (3:Nat)^countOnes w
  let Q := (2:Nat)^w.length
  have hp : P%2=1 := three_pow_mod_two _
  have hq : Q%2=0 := by
    obtain ⟨n, hn⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt hw)
    simp [Q, hn, Nat.pow_succ]
  have ep : (3:Int)^countOnes w = (P:Int) := by simp [P]
  have eq : (2:Int)^w.length = (Q:Int) := by simp [Q]
  rw [ep,eq]
  let d := ((Q:Int)-P).natAbs
  have hd : d%2=1 := by dsimp [d]; omega
  refine ⟨by dsimp [d] at *; omega, hd, ?_⟩
  let a : Int := if P<Q then greenOffset w else -(greenOffset w : Int)
  suffices hh : (2:Int)^w.length*a = 3^countOnes w*scaledOrbit d a 0+d*(greenOffset w : Int) by
    simpa only [Nat.zero_add] using block_of_affine_eq w d hd a a 0 hh
  dsimp only [a]
  simp only [scaledOrbit, ep, eq]
  change (Q:Int) * (if P<Q then _ else _) = _
  split <;> rename_i hc
  · have hh : (d:Int) = (Q:Int)-P := by dsimp [d]; omega
    rw [hh]; grind
  · have hh : (d:Int) = (P:Int)-Q := by dsimp [d]; omega
    rw [hh]; grind

theorem poly_exp_dominates {A B : Nat} (hB : 0 < B) (hAB : B < A) (C d : Nat) :
    ∃ Q0, ∀ q ≥ Q0, C*(q+1)^d*B^q < A^q := by
  let K := B*(d+1)
  have hK : 0<K := Nat.mul_pos hB (by omega)
  refine ⟨(C*K^d+1)*K, ?_⟩
  intro q hq
  let m := q/K
  have hm : C*K^d+1 ≤ m := (Nat.le_div_iff_mul_le hK).2 hq
  have he := lt_two_pow m
  have hsmall : q+1 ≤ K*(m+1) := by
    have := Nat.div_add_mod q K
    have := Nat.mod_lt q hK
    rw [Nat.mul_succ]; dsimp [m]; omega
  have hpoly := Nat.pow_le_pow_left
    (Nat.le_trans hsmall (Nat.mul_le_mul_left K (by omega : m+1 ≤ 2^m))) d
  rw [Nat.mul_pow] at hpoly
  have hcoeff : C*(q+1)^d < 2^((d+1)*m) := by
    rw [Nat.succ_mul, Nat.pow_add, Nat.mul_comm d m, Nat.pow_mul]
    calc C*(q+1)^d ≤ C*(K^d*(2^m)^d) := Nat.mul_le_mul_left _ hpoly
      _ = (C*K^d)*(2^m)^d := by ac_rfl
      _ < (2^m)*(2^m)^d := Nat.mul_lt_mul_of_pos_right (by omega) (Nat.pow_pos (Nat.pow_pos (by decide)))
      _ = _ := by ac_rfl
  let t := (d+1)*m
  have hBt : B*t ≤ q := by
    change B*((d+1)*m) ≤ q
    rw [← Nat.mul_assoc]
    exact Nat.mul_div_le q K
  have hstep := Nat.pow_le_pow_left (two_mul_pow_le_of_lt hB hAB) t
  rw [Nat.mul_pow, ← Nat.pow_mul, ← Nat.pow_mul] at hstep
  have htail := Nat.pow_le_pow_left (Nat.le_of_lt hAB) (q-B*t)
  have hfull := Nat.mul_le_mul hstep htail
  rw [Nat.mul_assoc, ← Nat.pow_add, ← Nat.pow_add, Nat.add_sub_of_le hBt] at hfull
  exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right hcoeff (Nat.pow_pos hB)) hfull

theorem ones_cap_height_bound (a : Int) (d u v C : Nat) (hdodd : d%2=1)
    (hbeta : 2^v ≤ 3^u)
    (hcap : ∀ i ℓ, v*countOnes (blockOf (scaledParity d a) i ℓ) ≤ u*ℓ+v*C) (n : Nat) :
    (2^n*(scaledOrbit d a n).natAbs)^v ≤ ((a.natAbs+d)*(n+1)*3^C)^v * (3^u)^n := by
  let w := blockOf (scaledParity d a) 0 n
  have hw : w.length=n := blockOf_length _ _ _
  have hg := greenOffset_pow_bound_of_ones_cap u v C hbeta w (by
    intro k hk
    rw [hw] at hk ⊢
    rw [blockOf_drop _ 0 n k hk]
    exact hcap _ _)
  rw [hw] at hg
  have hh : (3^countOnes w)^v ≤ (3^C)^v*(3^u)^n := by
    simp only [← Nat.pow_mul, ← Nat.pow_add]
    apply Nat.pow_le_pow_right (by decide)
    have h := hcap 0 n
    change v*countOnes w ≤ _ at h
    rw [Nat.mul_comm (countOnes w), Nat.mul_comm C]; omega
  let m := max (3^countOnes w) (greenOffset w)
  have hm : m^v ≤ ((n+1)*3^C)^v*(3^u)^n := by
    have hmono : ∀ x, x ≤ (n+1)*3^C → x^v*(3^u)^n ≤ ((n+1)*3^C)^v*(3^u)^n :=
      fun _ hx => Nat.mul_le_mul_right _ (Nat.pow_le_pow_left hx _)
    
    cases Nat.le_total (3^countOnes w) (greenOffset w) with
    | inl h => exact Nat.le_trans (by simpa [m,Nat.max_eq_right h] using hg) (hmono (n*3^C) (Nat.mul_le_mul_right _ (Nat.le_succ _)))
    | inr h => exact Nat.le_trans (by simpa [m,Nat.max_eq_left h] using hh) (hmono (3^C) (by rw [Nat.succ_mul]; omega))
  have hi := scaled_affine_block d hdodd a 0 n
  change (2:Int)^n * scaledOrbit d a (0+n) = (3:Int)^countOnes w*a+d*(greenOffset w : Int) at hi
  rw [Nat.zero_add] at hi
  have ha := Int.natAbs_add_le ((3:Int)^countOnes w*a) (d*(greenOffset w : Int))
  rw [← hi, Int.natAbs_mul, Int.natAbs_mul, Int.natAbs_mul] at ha
  have hsize : 2^n*(scaledOrbit d a n).natAbs ≤ (a.natAbs+d)*m := by
    rw [Nat.add_mul, Nat.mul_comm a.natAbs]
    exact Nat.le_trans (by simpa using ha)
      (Nat.add_le_add (Nat.mul_le_mul_right _ (Nat.le_max_left _ _))
        (Nat.mul_le_mul_left _ (Nat.le_max_right _ _)))
  have hz := Nat.pow_le_pow_left hsize v
  rw [Nat.mul_pow (a.natAbs+d)] at hz
  rw [Nat.mul_assoc (a.natAbs+d), Nat.mul_pow (a.natAbs+d), Nat.mul_assoc]
  exact Nat.le_trans hz (Nat.mul_le_mul_left _ hm)

theorem corollary7_ones_cap_liminf_complexity
    (a : Int) (d : Nat) (hd : 0 < d) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (u v C : Nat) (hv : 0 < v) (hbeta : 2 ^ v < 3 ^ u)
    (hcap : ∀ i ℓ, v * countOnes (blockOf (scaledParity d a) i ℓ) ≤ u * ℓ + v * C)
    (p r : Nat) (hr : 0 < r) (hcut : 3 ^ (p * u) < 2 ^ ((p + r) * v)) :
    ∃ K0 : Nat, ∀ k, K0 ≤ k → ∀ L : List (List Bool),
      (∀ i, blockOf (scaledParity d a) i k ∈ L) → p * k ≤ r * L.length := by
  let D := 3^u
  let F := 2*(a.natAbs+d)*3^C*(p+1)
  obtain ⟨Q,hQ⟩ := poly_exp_dominates (Nat.pow_pos (by decide)) hcut (F^v*D^p) v
  refine ⟨(Q+v)*r+d, ?_⟩
  intro k hk L hL
  let q := k/r
  let N := p*(q+1)
  have hqv : Q+v ≤ q := (Nat.le_div_iff_mul_le hr).2 (by omega)
  have hq : Q+1 ≤ q := Nat.le_trans (Nat.add_le_add_left hv Q) hqv
  have hqr : r*q ≤ k := Nat.mul_div_le k r
  have hk' : k ≤ r*(q+1) := by
    have := Nat.div_add_mod k r
    have := Nat.mod_lt k hr
    rw [Nat.mul_succ]; dsimp [q]; omega
  have hkpos : 0<k := Nat.lt_of_lt_of_le hd (by omega)
  have hN : p*q ≤ N := Nat.mul_le_mul_left _ (Nat.le_succ _)
  have he := hQ q (by omega)
  have hD : D^N = D^p*(3^(p*u))^q := by
    dsimp [N,D]
    rw [Nat.mul_succ, Nat.pow_add, Nat.mul_comm ((3^u)^(p*q))]
    simp only [← Nat.pow_mul]; congr 2 <;> ac_rfl
  have hA : (2^((p+r)*v))^q ≤ (2^(k+N))^v := by
    simp only [← Nat.pow_mul]
    apply Nat.pow_le_pow_right (by decide)
    have hh : (p+r)*q ≤ k+N := by rw [Nat.add_mul]; omega
    exact Nat.le_trans (Nat.le_of_eq (by ac_rfl)) (Nat.mul_le_mul_right v hh)
  let H := 2^(k-1)-1
  have hpow : 2^k = 2*2^(k-1) := by
    have h : k-1+1=k := by omega
    exact (congrArg (2^·) h.symm).trans ((Nat.pow_succ _ _).trans (Nat.mul_comm _ _))
  have hpos := Nat.pow_pos (a:=2) (n:=k-1) (by decide)
  have h2H : 2*H < 2^k := by dsimp [H]; omega
  have heights (m : Nat) (hm : m ≤ N) : (scaledOrbit d a m).natAbs ≤ H := by
    let y := (scaledOrbit d a m).natAbs
    have hb := ones_cap_height_bound a d u v C hdodd (Nat.le_of_lt hbeta) hcap m
    have ht : (2^(N-m))^v ≤ D^(N-m) := by
      rw [← Nat.pow_mul, Nat.mul_comm, Nat.pow_mul]
      exact Nat.pow_le_pow_left (Nat.le_of_lt hbeta) _
    have hw := Nat.mul_le_mul (Nat.mul_le_mul_left (2^v) hb) ht
    have hrest : m+(N-m)=N := by omega
    have hleft : 2^v*(2^m*y)^v*(2^(N-m))^v = (2^N*(2*y))^v := by
      rw [← Nat.mul_pow, ← Nat.mul_pow]
      congr 1
      have e : 2^m*2^(N-m)=2^N := by rw [← Nat.pow_add,hrest]
      rw [← e]; ac_rfl
    have hright : 2^v*(((a.natAbs+d)*(m+1)*3^C)^v * D^m)*D^(N-m) =
        (2*((a.natAbs+d)*(m+1)*3^C))^v * D^N := by
      have e : D^m*D^(N-m)=D^N := by rw [← Nat.pow_add,hrest]
      rw [← e, Nat.mul_pow 2]; ac_rfl
    have hlinear : m+1 ≤ (p+1)*(q+1) := by rw [Nat.succ_mul p]; dsimp [N] at hm; omega
    have hc := Nat.mul_le_mul_left (2*(a.natAbs+d)*3^C) hlinear
    have hf : 2*((a.natAbs+d)*(m+1)*3^C) ≤ F*(q+1) := by
      dsimp [F]; simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using hc
    have hh := Nat.mul_le_mul_right (D^N) (Nat.pow_le_pow_left hf v)
    rw [Nat.mul_pow F, hD] at hh
    have ee : F^v*(q+1)^v*(D^p*(3^(p*u))^q) = F^v*D^p*(q+1)^v*(3^(p*u))^q := by ac_rfl
    rw [ee] at hh
    change 2^v*(2^m*y)^v*(2^(N-m))^v ≤ 2^v*(_*D^m)*D^(N-m) at hw
    rw [hleft,hright,hD] at hw
    have strict := Nat.lt_of_le_of_lt (Nat.le_trans hw hh) (Nat.lt_of_lt_of_le he hA)
    have hy : 2^N*(2*y) < 2^(k+N) := by
      apply Classical.byContradiction; intro h
      have := Nat.pow_le_pow_left (Nat.le_of_not_lt h) v; omega
    rw [Nat.pow_add, Nat.mul_comm (2^k)] at hy
    have := Nat.lt_of_mul_lt_mul_left hy
    change y ≤ H
    dsimp [H]; omega
  have hlen := height_complexity_lower d hdodd a N H k haper heights h2H L hL
  have hpk := Nat.mul_le_mul_left p hk'
  have eqn : p*(r*(q+1)) = r*N := by dsimp [N]; ac_rfl
  rw [eqn] at hpk
  exact Nat.le_trans hpk (Nat.mul_le_mul_left _ (by omega))

example : greenOffset [true, false, true] = 7 := by decide
example : blockOf (scaledParity 5 1) 0 3 = [true, false, false] ∧
    scaledOrbit 5 1 3 = 1 := by decide
example : blockOf (scaledParity 1 (-1)) 0 2 = [true, true] ∧
    scaledOrbit 1 (-1) 2 = -1 := by decide
example : blockOf (scaledParity 1 1) 0 4 = [true, false, true, false] ∧
    scaledOrbit 1 1 2 = 1 ∧ scaledOrbit 1 1 4 = 1 := by decide
#print axioms blockOf_length
#print axioms scaledOrbit_add
#print axioms two_mul_scaledT
#print axioms scaledParity_eq_true_iff
#print axioms scaledParity_eq_false_iff
#print axioms scaled_affine_block
#print axioms three_pow_mod_two
#print axioms pow2_dvd_of_pow2_dvd_three_pow_mul
#print axioms same_block_congruent
#print axioms eventuallyPeriodic_of_orbit_eq
#print axioms height_block_injective
#print axioms indexIn_lt_length
#print axioms getElem?_indexIn
#print axioms length_ge_of_injective_mem
#print axioms height_complexity_lower
#print axioms scaled_growth_step
#print axioms scaled_growth_bound
#print axioms scaled_prefix_height_lt
#print axioms bernoulli_nat
#print axioms two_mul_pow_le_of_lt
#print axioms lt_two_pow
#print axioms exp_dominates_const
#print axioms corollary4_liminf_complexity
#print axioms sturmian_not_rational_terras_parity
#print axioms greenOffset_bound_of_discrepancy
#print axioms blockOf_drop
#print axioms height_bound_of_discrepancy
#print axioms corollary6_bounded_discrepancy_full_entropy
#print axioms greenOffset_pow_bound_of_ones_cap
#print axioms two_pow_ne_three_pow
#print axioms rational_imitation_height_cost
#print axioms periodic_rational_shadow
#print axioms poly_exp_dominates
#print axioms ones_cap_height_bound
#print axioms corollary7_ones_cap_liminf_complexity

end CollatzAtlas.RationalComplexity
