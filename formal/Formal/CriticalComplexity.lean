import Formal.RationalComplexity

namespace CollatzAtlas.RationalComplexity

private abbrev prefixOnes (d : Nat) (a : Int) (n : Nat) : Nat :=
  countOnes (blockOf (scaledParity d a) 0 n)

private abbrev height (d : Nat) (a : Int) (n : Nat) : Nat :=
  (scaledOrbit d a n).natAbs + d

private theorem blockOf_append (q : Nat → Bool) (i m n : Nat) :
    blockOf q i (m + n) = blockOf q i m ++ blockOf q (i + m) n := by
  induction m generalizing i with
  | zero => simp [blockOf]
  | succ m ih =>
    rw [show m + 1 + n = (m + n) + 1 by omega, blockOf, ih, blockOf]
    simp only [List.cons_append, List.cons.injEq, true_and]
    congr 2
    omega

private theorem countOnes_append (w z : List Bool) :
    countOnes (w ++ z) = countOnes w + countOnes z := by
  induction w with
  | nil => simp [countOnes]
  | cons b w ih => simp [countOnes, ih, Nat.add_assoc]

private theorem prefixOnes_succ (d : Nat) (a : Int) (n : Nat) :
    prefixOnes d a (n + 1) =
      prefixOnes d a n + (if scaledParity d a n then 1 else 0) := by
  unfold prefixOnes
  rw [blockOf_append, countOnes_append]
  simp [blockOf, countOnes]

private theorem prefixOnes_mono (d : Nat) (a : Int) {j L : Nat} (hj : j ≤ L) :
    prefixOnes d a j ≤ prefixOnes d a L := by
  unfold prefixOnes
  conv => rhs; rw [show L = j + (L - j) by omega, blockOf_append, countOnes_append]
  omega

private def binaryWords : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 =>
    (binaryWords n).map (false :: ·) ++ (binaryWords n).map (true :: ·)

private theorem binaryWords_length (n : Nat) : (binaryWords n).length = 2 ^ n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [binaryWords, ih, Nat.pow_succ]; omega

private theorem mem_binaryWords (w : List Bool) : w ∈ binaryWords w.length := by
  induction w with
  | nil => simp [binaryWords]
  | cons b w ih => cases b <;> simp [binaryWords, List.mem_map, ih]

private def chunkWords (chunks : List (List Bool)) : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => chunks.flatMap fun w => (chunkWords chunks n).map (w ++ ·)

private theorem chunkWords_length (chunks : List (List Bool)) (n : Nat) :
    (chunkWords chunks n).length = chunks.length ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [chunkWords, List.length_flatMap, List.length_map, ih, Nat.pow_succ]
    clear ih
    generalize chunks.length ^ n = c
    induction chunks with
    | nil => simp
    | cons w rest hrest => simp [hrest, Nat.mul_succ, Nat.add_comm]

private theorem mem_chunkWords (q : Nat → Bool) (m : Nat) (chunks : List (List Bool))
    (h : ∀ i, blockOf q i m ∈ chunks) (i n : Nat) :
    blockOf q i (m * n) ∈ chunkWords chunks n := by
  induction n generalizing i with
  | zero => simp [blockOf, chunkWords]
  | succ n ih =>
    rw [Nat.mul_succ, Nat.add_comm (m * n) m, blockOf_append]
    change _ ∈ chunks.flatMap (fun w => (chunkWords chunks n).map (w ++ ·))
    exact List.mem_flatMap.mpr ⟨_, h i, List.mem_map.mpr ⟨_, ih (i + m), rfl⟩⟩

/-- A uniform critical factor cap is incompatible with rational aperiodicity. -/
theorem no_bounded_critical_discrepancy_rational
    (a : Int) (d M : Nat) (hd : 0 < d) (hdodd : d % 2 = 1) (hM : 0 < M)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hdisc : ∀ i ℓ, 3 ^ countOnes (blockOf (scaledParity d a) i ℓ) ≤ M * 2 ^ ℓ) :
    False := by
  obtain ⟨K, hK⟩ := corollary6_bounded_discrepancy_full_entropy a d M hd hdodd hM haper hdisc
  obtain ⟨m₀, hm₀⟩ := exp_dominates_const (A := 3) (B := 2) (by decide) (by decide) M
  let m := m₀ + 1
  let forbidden := List.replicate m true
  let chunks := (binaryWords m).erase forbidden
  have hcount (n : Nat) : countOnes (List.replicate n true) = n := by
    induction n with
    | zero => rfl
    | succ n ih => simp [List.replicate_succ, countOnes, ih, Nat.add_comm]
  have havoid (i : Nat) : blockOf (scaledParity d a) i m ≠ forbidden := by
    intro he
    have h := hdisc i m
    rw [he, hcount] at h
    exact (Nat.not_lt_of_ge h) (hm₀ m (by dsimp [m]; omega))
  have hmem (i : Nat) : blockOf (scaledParity d a) i m ∈ chunks := by
    apply (List.mem_erase_of_ne (havoid i)).mpr
    simpa only [blockOf_length] using mem_binaryWords (blockOf (scaledParity d a) i m)
  have hf : forbidden ∈ binaryWords m := by
    simpa [forbidden] using mem_binaryWords forbidden
  have hlen : chunks.length = 2 ^ m - 1 := by
    simp [chunks, List.length_erase_of_mem hf, binaryWords_length]
  have h2 : 1 < 2 ^ m := by
    dsimp [m]
    rw [Nat.pow_succ]
    have := Nat.pow_pos (a := 2) (n := m₀) (by decide)
    omega
  obtain ⟨Q, hQ⟩ := exp_dominates_const (B := 2 ^ m - 1) (A := 2 ^ m)
    (by omega) (by omega) (2 * M * d)
  let n := K + Q
  have hk : K ≤ m * n := by
    have := Nat.mul_le_mul_right n (show 1 ≤ m by simp [m])
    simp only [Nat.one_mul] at this
    dsimp [n] at *
    omega
  have hlower := hK (m * n) hk (chunkWords chunks n)
    (fun i => mem_chunkWords _ m chunks hmem i n)
  rw [chunkWords_length, hlen, Nat.pow_mul] at hlower
  exact (Nat.not_lt_of_ge hlower) (hQ n (by dsimp [n]; omega))

private theorem oddStep_height_at (a : Int) (d : Nat) (hdodd : d % 2 = 1) (n : Nat) :
    2 ^ prefixOnes d a n * height d a n ≤ 3 ^ prefixOnes d a n * height d a 0 := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih =>
    rw [prefixOnes_succ]
    cases hbit : scaledParity d a n with
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte, Nat.add_zero]
      have he := (scaledParity_eq_false_iff d a n).mp hbit
      have h := two_mul_scaledT d hdodd (scaledOrbit d a n)
      rw [if_pos he] at h
      have hh : height d a (n + 1) ≤ height d a n := by
        change (scaledT d (scaledOrbit d a n)).natAbs + d ≤ (scaledOrbit d a n).natAbs + d
        omega
      exact Nat.le_trans (Nat.mul_le_mul_left _ hh) ih
    | true =>
      simp only [↓reduceIte, Nat.pow_succ]
      have hstep : 2 * height d a (n + 1) ≤ 3 * height d a n :=
        scaled_growth_step d hdodd _
      simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
        Nat.le_trans (Nat.mul_le_mul_left (2 ^ prefixOnes d a n) hstep)
          (by simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
            Nat.mul_le_mul_left 3 ih)

private theorem scale_odd_height (d : Nat) (a : Int) (j s t : Nat)
    (hst : s ≤ t) (h : 2 ^ s * height d a j ≤ 3 ^ s * height d a 0) :
    2 ^ t * height d a j ≤ 3 ^ t * height d a 0 := by
  have ht : s + (t - s) = t := by omega
  rw [← ht, Nat.pow_add, Nat.pow_add]
  simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
    Nat.mul_le_mul h (Nat.pow_le_pow_left (by decide : 2 ≤ 3) (t - s))

/-- Even steps preserve or decrease shifted height. Odd steps cost at most a factor of 3/2. -/
theorem odd_step_height_bound
    (a : Int) (d : Nat) (hdodd : d % 2 = 1) (j L : Nat) (hj : j ≤ L) :
    2 ^ countOnes (blockOf (scaledParity d a) 0 L) * ((scaledOrbit d a j).natAbs + d) ≤
      3 ^ countOnes (blockOf (scaledParity d a) 0 L) * (a.natAbs + d) := by
  exact scale_odd_height d a j _ _ (prefixOnes_mono d a hj) (oddStep_height_at a d hdodd j)

private theorem product_map_perm {xs ys : List Nat} (h : xs.Perm ys) (f : Nat → Nat) :
    (xs.map f).prod = (ys.map f).prod := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [ih]
  | swap a b xs => simp [Nat.mul_left_comm]
  | trans _ _ ih₁ ih₂ => exact ih₁.trans ih₂

private theorem shift_product_sorted (xs : List Nat) (b : Nat)
    (hs : xs.Pairwise (· < ·)) (hb : ∀ m ∈ xs, b ≤ m) :
    b * (xs.map (· + 1)).prod ≤ (b + xs.length) * xs.prod := by
  induction xs generalizing b with
  | nil => simp
  | cons m xs ih =>
    obtain ⟨hm, hxs⟩ := List.pairwise_cons.mp hs
    have ht := ih (m + 1) hxs (fun x hx => hm x hx)
    have hb' := hb m (by simp)
    have hcross : b * (m + 1 + xs.length) ≤ (b + (xs.length + 1)) * m := by
      have h := Nat.mul_le_mul_left (xs.length + 1) hb'
      rw [show m + 1 + xs.length = m + (xs.length + 1) by omega, Nat.mul_add, Nat.add_mul]
      rw [Nat.mul_comm b (xs.length + 1)]
      omega
    simp only [List.length_cons, List.map_cons, List.prod_cons]
    calc b * ((m + 1) * (xs.map (· + 1)).prod)
        ≤ b * ((m + 1 + xs.length) * xs.prod) := Nat.mul_le_mul_left _ ht
      _ = (b * (m + 1 + xs.length)) * xs.prod := by ac_rfl
      _ ≤ ((b + (xs.length + 1)) * m) * xs.prod := Nat.mul_le_mul_right _ hcross
      _ = _ := by ac_rfl

private theorem shift_product_one (xs : List Nat) (hn : xs.Nodup)
    (hp : ∀ x ∈ xs, 0 < x) :
    (xs.map (· + 1)).prod ≤ (xs.length + 1) * xs.prod := by
  let sorted := xs.mergeSort (fun x y => decide (x ≤ y))
  have hperm : sorted.Perm xs := List.mergeSort_perm _ _
  have hsorted : sorted.Pairwise (· ≤ ·) := by
    simpa only [decide_eq_true_eq] using List.pairwise_mergeSort
      (le := fun (x y : Nat) => decide (x ≤ y))
      (fun a b c hab hbc => by simp_all only [decide_eq_true_eq]; omega)
      (fun a b => by simp only [Bool.or_eq_true, decide_eq_true_eq]; omega) xs
  have hne : sorted.Nodup := hperm.nodup_iff.mpr hn
  have hstrict : sorted.Pairwise (· < ·) := by
    apply List.pairwise_iff_getElem.mpr
    intro i j hi hj hij
    have hl := List.pairwise_iff_getElem.mp hsorted i j hi hj hij
    have hneq := List.pairwise_iff_getElem.mp hne i j hi hj hij
    omega
  have h := shift_product_sorted sorted 1 hstrict (fun x hx => hp x (hperm.mem_iff.mp hx))
  rw [Nat.one_mul, product_map_perm hperm, hperm.length_eq, Nat.add_comm 1] at h
  have he := product_map_perm hperm id
  simp at he
  rwa [he] at h

private theorem shift_product (xs : List Nat) (hn : xs.Nodup)
    (hp : ∀ x ∈ xs, 0 < x) (e : Nat) :
    (xs.map (· + e)).prod ≤ (xs.length + 1) ^ e * xs.prod := by
  induction e with
  | zero => simp
  | succ e ih =>
    let ys := xs.map (· + e)
    have hyn : ys.Nodup := by
      change List.Pairwise (· ≠ ·) (xs.map (· + e))
      rw [List.pairwise_map]
      exact hn.imp (by intro a b h hab; exact h (by omega))
    have hyp : ∀ y ∈ ys, 0 < y := by
      intro y hy
      obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hy
      have := hp x hx
      omega
    have h := shift_product_one ys hyn hyp
    change ((xs.map (· + e)).map (· + 1)).prod ≤ ((xs.map (· + e)).length + 1) *
      (xs.map (· + e)).prod at h
    simp only [List.map_map, List.length_map, Function.comp_def, Nat.add_assoc] at h
    refine Nat.le_trans h (Nat.le_trans (Nat.mul_le_mul_left _ ih) ?_)
    rw [Nat.pow_succ]
    exact Nat.le_of_eq (by ac_rfl)

private def orbitPrefix (d : Nat) (a : Int) : Nat → List Int
  | 0 => []
  | n + 1 => scaledOrbit d a n :: orbitPrefix d a n

private theorem orbitPrefix_length (d : Nat) (a : Int) (n : Nat) :
    (orbitPrefix d a n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [orbitPrefix, ih]

private theorem mem_orbitPrefix {d : Nat} {a y : Int} {n : Nat} :
    y ∈ orbitPrefix d a n ↔ ∃ j < n, scaledOrbit d a j = y := by
  induction n with
  | zero => simp [orbitPrefix]
  | succ n ih =>
    rw [orbitPrefix, List.mem_cons, ih]
    constructor
    · rintro (rfl | ⟨j, hj, rfl⟩)
      · exact ⟨n, by omega, rfl⟩
      · exact ⟨j, by omega, rfl⟩
    · rintro ⟨j, hj, rfl⟩
      by_cases h : j = n
      · exact Or.inl (by rw [h])
      · exact Or.inr ⟨j, by omega, rfl⟩

private theorem orbit_nonzero (a : Int) (d : Nat)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (n : Nat) : scaledOrbit d a n ≠ 0 := by
  intro hz
  apply haper
  apply eventuallyPeriodic_of_orbit_eq d a (show n < n + 1 by omega)
  rw [scaledOrbit, hz]
  simp [scaledT]

private theorem orbitPrefix_nodup (a : Int) (d : Nat)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (n : Nat) : (orbitPrefix d a n).Nodup := by
  induction n with
  | zero => simp [orbitPrefix]
  | succ n ih =>
    apply List.nodup_cons.mpr
    refine ⟨?_, ih⟩
    intro h
    obtain ⟨j, hj, he⟩ := mem_orbitPrefix.mp h
    exact haper (eventuallyPeriodic_of_orbit_eq d a hj he)

/-- Distinct signs within one magnitude get distinct positive codes. -/
private def magnitudeCode (y : Int) : Nat :=
  if 0 < y then 2 * y.natAbs - 1 else 2 * y.natAbs

private theorem product_ratio (d : Nat) (xs : List Int) (hn : xs.Nodup)
    (h0 : ∀ x ∈ xs, x ≠ 0) :
    (xs.map (fun x => x.natAbs + d)).prod ≤
      (xs.length + 1) ^ (2 * d) * (xs.map Int.natAbs).prod := by
  let codes := xs.map magnitudeCode
  have hcn : codes.Nodup := by
    change List.Pairwise (· ≠ ·) (xs.map magnitudeCode)
    rw [List.pairwise_map]
    apply hn.imp
    intro x y hne he
    unfold magnitudeCode at he
    split at he <;> split at he <;> omega
  have hcp : ∀ x ∈ codes, 0 < x := by
    intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.mp hx
    have := h0 y hy
    unfold magnitudeCode
    split <;> omega
  have hshift := shift_product codes hcn hcp (2 * d)
  let P := (xs.map Int.natAbs).prod
  let Q := (xs.map (fun x => x.natAbs + d)).prod
  let A := codes.prod
  let B := (codes.map (· + 2 * d)).prod
  have hAB : B ≤ (xs.length + 1) ^ (2 * d) * A := by
    simpa only [B, A, codes, List.length_map] using hshift
  have hcross : Q * A ≤ B * P := by
    dsimp only [Q, A, B, P, codes]
    clear hshift hAB hcn hcp
    induction xs with
    | nil => simp
    | cons x xs ih =>
      have hx := h0 x (by simp)
      have hc := ih (List.nodup_cons.mp hn).2 (fun y hy => h0 y (by simp [hy]))
      have hcode : magnitudeCode x ≤ 2 * x.natAbs := by
        unfold magnitudeCode
        split <;> omega
      have hstep : (x.natAbs + d) * magnitudeCode x ≤
          (magnitudeCode x + 2 * d) * x.natAbs := by
        have hh := Nat.mul_le_mul_left d hcode
        rw [Nat.add_mul, Nat.add_mul]
        calc x.natAbs * magnitudeCode x + d * magnitudeCode x
            ≤ x.natAbs * magnitudeCode x + d * (2 * x.natAbs) := Nat.add_le_add_left hh _
          _ = _ := by ac_rfl
      simp only [List.map_cons, List.prod_cons] at *
      refine Nat.le_trans (Nat.le_of_eq (by ac_rfl)) (Nat.le_trans
        (Nat.mul_le_mul hstep hc) (Nat.le_of_eq (by ac_rfl)))
  have hA : 0 < A := List.prod_pos_iff_forall_pos_nat.mpr hcp
  apply Nat.le_of_mul_le_mul_right _ hA
  calc Q * A ≤ B * P := hcross
    _ ≤ ((xs.length + 1) ^ (2 * d) * A) * P := Nat.mul_le_mul_right _ hAB
    _ = _ := by dsimp only [P]; ac_rfl

private theorem orbit_product_step (a : Int) (d : Nat) (hdodd : d % 2 = 1) (n : Nat) :
    2 * (scaledOrbit d a (n + 1)).natAbs ≤
      3 ^ (if scaledParity d a n then 1 else 0) * height d a n := by
  have h := two_mul_scaledT d hdodd (scaledOrbit d a n)
  change 2 * (scaledT d (scaledOrbit d a n)).natAbs ≤
    3 ^ (if scaledParity d a n then 1 else 0) * ((scaledOrbit d a n).natAbs + d)
  cases hb : scaledParity d a n with
  | false =>
    rw [if_pos ((scaledParity_eq_false_iff d a n).mp hb)] at h
    simp only [Bool.false_eq_true, ↓reduceIte, Nat.pow_zero, Nat.one_mul]
    omega
  | true =>
    rw [if_neg ((scaledParity_eq_true_iff d a n).mp hb)] at h
    simp only [↓reduceIte, Nat.pow_one]
    omega

private theorem telescope (a : Int) (d : Nat) (hdodd : d % 2 = 1) (n : Nat) :
    2 ^ n * (scaledOrbit d a n).natAbs * ((orbitPrefix d a n).map Int.natAbs).prod ≤
      3 ^ prefixOnes d a n * a.natAbs * ((orbitPrefix d a n).map (fun x => x.natAbs + d)).prod := by
  induction n with
  | zero => simp [orbitPrefix, scaledOrbit, prefixOnes, blockOf, countOnes]
  | succ n ih =>
    have hs := orbit_product_step a d hdodd n
    unfold height at hs
    rw [prefixOnes_succ, Nat.pow_succ, Nat.pow_add]
    simp only [orbitPrefix, List.map_cons, List.prod_cons]
    refine Nat.le_trans (Nat.le_of_eq (by ac_rfl)) (Nat.le_trans
      (Nat.mul_le_mul hs ih) (Nat.le_of_eq (by ac_rfl)))

/-- Aperiodicity supplies the distinct nonzero numerators that make the error polynomial. -/
theorem telescoping_orbit_product_bound
    (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (n : Nat) :
    2 ^ n * (scaledOrbit d a n).natAbs ≤
      3 ^ countOnes (blockOf (scaledParity d a) 0 n) * a.natAbs * (n + 1) ^ (2 * d) := by
  let xs := orbitPrefix d a n
  let P := (xs.map Int.natAbs).prod
  have h0 (x : Int) (hx : x ∈ xs) : x ≠ 0 := by
    obtain ⟨j, _, rfl⟩ := mem_orbitPrefix.mp hx
    exact orbit_nonzero a d haper j
  have hP : 0 < P := List.prod_pos_iff_forall_pos_nat.mpr (by
    intro m hm
    obtain ⟨x, hx, rfl⟩ := List.mem_map.mp hm
    have := h0 x hx
    omega)
  have hr := product_ratio d xs (orbitPrefix_nodup a d haper n) h0
  change _ ≤ (xs.length + 1) ^ (2 * d) * P at hr
  rw [show xs.length = n from orbitPrefix_length d a n] at hr
  apply Nat.le_of_mul_le_mul_right _ hP
  calc 2 ^ n * (scaledOrbit d a n).natAbs * P ≤
        3 ^ prefixOnes d a n * a.natAbs * (xs.map (fun x => x.natAbs + d)).prod :=
      telescope a d hdodd n
    _ ≤ 3 ^ prefixOnes d a n * a.natAbs * ((n + 1) ^ (2 * d) * P) :=
      Nat.mul_le_mul_left _ hr
    _ = _ := by ac_rfl

private theorem small_heights_complexity (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (k N : Nat) (time : Nat → Nat)
    (hinj : ∀ i j, i ≤ N → j ≤ N → time i = time j → i = j)
    (hsmall : ∀ i ≤ N, 2 * (scaledOrbit d a (time i)).natAbs < 2 ^ k) :
    ComplexityAtLeast (scaledParity d a) k (N + 1) := by
  intro L hL
  apply length_ge_of_injective_mem N (fun i => blockOf (scaledParity d a) (time i) k) L
    (fun i _ => hL (time i))
  intro i j hi hj he
  apply hinj i j hi hj
  have hhi := hsmall i hi
  have hhj := hsmall j hj
  obtain ⟨z, hz⟩ := same_block_congruent d hdodd a (time i) (time j) k he
  have habs : (scaledOrbit d a (time i) - scaledOrbit d a (time j)).natAbs < 2 ^ k := by
    omega
  rw [hz, Int.natAbs_mul, Int.natAbs_natCast] at habs
  have hz0 : z = 0 := by
    have hlt : z.natAbs < 1 := Nat.lt_of_mul_lt_mul_left
      (by simpa only [Nat.mul_one] using habs)
    omega
  rw [hz0, Int.mul_zero] at hz
  have hy : scaledOrbit d a (time i) = scaledOrbit d a (time j) := by omega
  rcases (by omega : time i < time j ∨ time i = time j ∨ time j < time i) with h | h | h
  · exact False.elim (haper (eventuallyPeriodic_of_orbit_eq d a h hy))
  · exact h
  · exact False.elim (haper (eventuallyPeriodic_of_orbit_eq d a h hy.symm))

private theorem lt_next_div_multiple (x b : Nat) (hb : 0 < b) :
    x < b * (x / b + 1) := by
  have := Nat.div_add_mod x b
  have := Nat.mod_lt x hb
  rw [Nat.mul_succ]
  omega

/-- Arbitrarily late prefixes occur below every upper rational cut of `log₃ 2`. -/
abbrev HasCriticalPrefixes (d : Nat) (a : Int) : Prop :=
  ∀ u v : Nat, 0 < v → 2 ^ v < 3 ^ u → ∀ N₀ : Nat,
    ∃ L ≥ N₀, v * countOnes (blockOf (scaledParity d a) 0 L) ≤ u * L

private theorem log_cut (u : Nat) (hu : 0 < u) :
    let v := (3 ^ u : Nat).log2
    u ≤ v ∧ 2 ^ v < 3 ^ u ∧ 3 ^ u < 2 ^ (v + 1) := by
  let v := (3 ^ u : Nat).log2
  have hp : (3 ^ u : Nat) ≠ 0 := Nat.ne_of_gt (Nat.pow_pos (by decide))
  have hv : u ≤ v := (Nat.le_log2 hp).mpr (Nat.pow_le_pow_left (by decide) _)
  refine ⟨hv, ?_, Nat.lt_log2_self⟩
  exact Nat.lt_of_le_of_ne (Nat.log2_self_le hp)
    (two_pow_ne_three_pow u v (by omega))

private theorem odd_step_cut (p r : Nat) (hcut : 3 ^ p < 2 ^ p * 3 ^ r) :
    ∃ u v : Nat, 0 < v ∧ 2 ^ v < 3 ^ u ∧ 3 ^ (p * u) < 2 ^ (p * u + r * v) := by
  obtain ⟨Q, hQ⟩ := exp_dominates_const (Nat.pow_pos (by decide : 0 < 3)) hcut (2 ^ r)
  let u := Q + 1
  let v := (3 ^ u : Nat).log2
  obtain ⟨huv, hlo, hhi⟩ := log_cut u (by simp [u])
  refine ⟨u, v, Nat.lt_of_lt_of_le (by simp [u]) huv, hlo, ?_⟩
  have hg := hQ u (by simp [u])
  have hs : (2 ^ p * 3 ^ r) ^ u ≤ 2 ^ (p * u + r * v) * 2 ^ r := by
    rw [Nat.mul_pow, ← Nat.pow_mul 2, ← Nat.pow_mul 3, Nat.mul_comm r u, Nat.pow_mul 3]
    calc 2 ^ (p * u) * (3 ^ u) ^ r ≤ 2 ^ (p * u) * (2 ^ (v + 1)) ^ r :=
        Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (Nat.le_of_lt hhi) _)
      _ = _ := by simp only [← Nat.pow_mul, ← Nat.pow_add, Nat.add_mul]; congr 1; ac_rfl
  have hh := Nat.lt_of_lt_of_le hg hs
  rw [← Nat.pow_mul, Nat.mul_comm (2 ^ r)] at hh
  exact Nat.lt_of_mul_lt_mul_right hh

/-- Every strict rational cut below `1/(1 - log₃ 2)` is attained arbitrarily late. -/
theorem limsup_complexity_one_plus_kappa
    (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hcritical : HasCriticalPrefixes d a) (p r : Nat) (hr : 0 < r)
    (hcut : 3 ^ p < 2 ^ p * 3 ^ r) :
    ∀ K₀ : Nat, ∃ k ≥ K₀, ∀ F : List (List Bool),
      (∀ i, blockOf (scaledParity d a) i k ∈ F) → p * k ≤ r * F.length := by
  intro K₀
  by_cases hp : p = 0
  · exact ⟨K₀, Nat.le_refl _, fun _ _ => by simp [hp]⟩
  obtain ⟨u, v, hv, hlow, hgap⟩ := odd_step_cut p r hcut
  let B := 3 ^ (p * u)
  let A := 2 ^ (p * u + r * v)
  obtain ⟨Q, hQ⟩ := exp_dominates_const (B := B) (A := A)
    (Nat.pow_pos (by decide)) hgap (2 * height d a 0 * B)
  have hvp : 0 < p * v := Nat.mul_pos (by omega) hv
  obtain ⟨L, hL, hden⟩ := hcritical u v hv hlow (p * v * (Q + K₀ + 1))
  let n := L / (p * v)
  let N := p * v * n
  let k := r * v * n
  let S := p * u * (n + 1)
  have hn : Q + K₀ + 1 ≤ n := (Nat.le_div_iff_mul_le hvp).mpr (by
    simpa only [Nat.mul_comm (Q + K₀ + 1)] using hL)
  have hN : N ≤ L := Nat.mul_div_le L _
  have hkn : n ≤ k := by
    have := Nat.mul_le_mul_right n (show 1 ≤ r * v from Nat.mul_pos hr hv)
    simpa only [Nat.one_mul] using this
  have hS : prefixOnes d a L ≤ S := by
    apply Nat.le_of_mul_le_mul_left _ hv
    refine Nat.le_trans hden (Nat.le_trans
      (Nat.mul_le_mul_left u (Nat.le_of_lt (lt_next_div_multiple L (p * v) hvp))) ?_)
    dsimp [S, n]
    exact Nat.le_of_eq (by ac_rfl)
  have hpow : 2 * height d a 0 * 3 ^ S < 2 ^ (S + k) := by
    have h₁ := hQ n (by omega)
    have h₂ : (p * u + r * v) * n ≤ S + k := by
      dsimp [S, k]
      rw [Nat.add_mul, Nat.mul_succ]
      omega
    calc 2 * height d a 0 * 3 ^ S = (2 * height d a 0 * B) * B ^ n := by
          simp only [S, B, Nat.pow_mul 3 (p * u), Nat.pow_succ]
          ac_rfl
      _ < A ^ n := h₁
      _ ≤ 2 ^ (S + k) := by
          dsimp [A]
          rw [← Nat.pow_mul]
          exact Nat.pow_le_pow_right (by decide) h₂
  have hsmall (j : Nat) (hj : j ≤ N) : 2 * (scaledOrbit d a j).natAbs < 2 ^ k := by
    have h := scale_odd_height d a j _ S hS
      (odd_step_height_bound a d hdodd j L (by omega))
    apply Nat.lt_of_mul_lt_mul_left (a := 2 ^ S)
    calc 2 ^ S * (2 * (scaledOrbit d a j).natAbs) ≤ 2 * (2 ^ S * height d a j) := by
          rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ S) 2, Nat.mul_assoc]
          exact Nat.mul_le_mul_left 2 (Nat.mul_le_mul_left _ (Nat.le_add_right ..))
      _ ≤ 2 * (3 ^ S * height d a 0) := Nat.mul_le_mul_left _ h
      _ = 2 * height d a 0 * 3 ^ S := by ac_rfl
      _ < 2 ^ (S + k) := hpow
      _ = _ := Nat.pow_add _ _ _
  refine ⟨k, by omega, ?_⟩
  intro F hF
  have hcomp := small_heights_complexity a d hdodd haper k N id (fun _ _ _ _ h => h) hsmall F hF
  calc p * k = r * N := by dsimp [k, N]; ac_rfl
    _ ≤ r * F.length := Nat.mul_le_mul_left _ (by omega)

private theorem prefix_power_envelope (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (u v C j : Nat)
    (hcap : v * prefixOnes d a j ≤ u * j + C) :
    (2 ^ v) ^ j * (2 * (scaledOrbit d a j).natAbs) ^ v ≤
      (2 * a.natAbs) ^ v * 3 ^ C * (j + 1) ^ (2 * d * v) * (3 ^ u) ^ j := by
  have h := Nat.pow_le_pow_left (Nat.mul_le_mul_left 2
    (telescoping_orbit_product_bound a d hdodd haper j)) v
  rw [show 2 * (2 ^ j * (scaledOrbit d a j).natAbs) =
      2 ^ j * (2 * (scaledOrbit d a j).natAbs) by ac_rfl, Nat.mul_pow,
    ← Nat.pow_mul 2 j v, Nat.mul_comm j v, Nat.pow_mul 2 v j] at h
  have hc : (3 ^ prefixOnes d a j) ^ v ≤ (3 ^ u) ^ j * 3 ^ C := by
    simp only [← Nat.pow_mul, ← Nat.pow_add]
    apply Nat.pow_le_pow_right (by decide)
    simpa only [Nat.mul_comm (prefixOnes d a j)] using hcap
  calc _ ≤ (2 * (3 ^ prefixOnes d a j * a.natAbs * (j + 1) ^ (2 * d))) ^ v := h
    _ = (2 * a.natAbs) ^ v * (j + 1) ^ (2 * d * v) * (3 ^ prefixOnes d a j) ^ v := by
      simp only [Nat.mul_pow, Nat.pow_mul (j + 1)]
      ac_rfl
    _ ≤ (2 * a.natAbs) ^ v * (j + 1) ^ (2 * d * v) * ((3 ^ u) ^ j * 3 ^ C) :=
      Nat.mul_le_mul_left _ hc
    _ = _ := by ac_rfl

/-- A rational prefix-density upper bound implies an eventual lower complexity bound. -/
theorem liminf_complexity_of_prefix_upper_density
    (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (u v C : Nat) (hv : 0 < v) (hcap : ∀ j, v * countOnes (blockOf (scaledParity d a) 0 j) ≤ u * j + C)
    (p r : Nat) (hr : 0 < r) (hcut : 3 ^ (p * u) < 2 ^ ((p + r) * v)) :
    ∃ K₀ : Nat, ∀ k ≥ K₀, ∀ F : List (List Bool),
      (∀ i, blockOf (scaledParity d a) i k ∈ F) → p * k ≤ r * F.length := by
  let D := max (3 ^ u) (2 ^ v)
  let E := 2 * d * v
  let C₁ := (2 * a.natAbs) ^ v * 3 ^ C
  let A := 2 ^ ((p + r) * v)
  have hD₁ : 3 ^ u ≤ D := Nat.le_max_left ..
  have hD₂ : 2 ^ v ≤ D := Nat.le_max_right ..
  have hDP : D ^ p < A := by
    by_cases h : 3 ^ u ≤ 2 ^ v
    · dsimp [D, A]
      rw [Nat.max_eq_right h, ← Nat.pow_mul]
      apply Nat.pow_lt_pow_right (by decide)
      rw [Nat.mul_comm v p, Nat.add_mul]
      have := Nat.mul_pos hr hv
      omega
    · dsimp [D, A]
      rw [Nat.max_eq_left (by omega), ← Nat.pow_mul, Nat.mul_comm u p]
      exact hcut
  let C₂ := C₁ * (p + 1) ^ E * D ^ p
  obtain ⟨Q, hQ⟩ := poly_exp_dominates (B := D ^ p) (A := A)
    (Nat.pow_pos (Nat.lt_of_lt_of_le (Nat.pow_pos (by decide)) hD₁)) hDP C₂ E
  refine ⟨Q * r, ?_⟩
  intro k hk F hF
  let n := k / r
  let N := p * (n + 1)
  have hn : Q ≤ n := (Nat.le_div_iff_mul_le hr).mpr hk
  have hsmall (j : Nat) (hj : j ≤ N) : 2 * (scaledOrbit d a j).natAbs < 2 ^ k := by
    let Y := (2 * (scaledOrbit d a j).natAbs) ^ v
    have h₁ : (2 ^ v) ^ j * Y ≤ C₁ * (j + 1) ^ E * D ^ j := by
      exact Nat.le_trans (prefix_power_envelope a d hdodd haper u v C j (hcap j))
        (Nat.mul_le_mul_left _ (Nat.pow_le_pow_left hD₁ _))
    have h₂ := Nat.mul_le_mul h₁ (Nat.pow_le_pow_left hD₂ (N - j))
    have h₃ : (2 ^ v) ^ N * Y ≤ C₁ * (j + 1) ^ E * D ^ N := by
      have hsum : j + (N - j) = N := by omega
      rw [← hsum, Nat.pow_add, Nat.pow_add]
      simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using h₂
    have hlin : j + 1 ≤ (p + 1) * (n + 1) := by
      dsimp [N] at hj
      rw [Nat.succ_mul p]
      omega
    have hs : C₁ * (j + 1) ^ E * D ^ N ≤ C₂ * (n + 1) ^ E * (D ^ p) ^ n := by
      refine Nat.le_trans (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _
        (Nat.pow_le_pow_left hlin E))) (Nat.le_of_eq ?_)
      dsimp [C₂, N]
      rw [Nat.mul_pow (p + 1), Nat.pow_mul D p, Nat.pow_succ (D ^ p)]
      ac_rfl
    have hnk : (p + r) * n ≤ k + N := by
      dsimp [N]
      rw [Nat.add_mul, Nat.mul_succ]
      have hnr : r * n ≤ k := Nat.mul_div_le k r
      omega
    have hA : A ^ n ≤ (2 ^ v) ^ N * (2 ^ k) ^ v := by
      dsimp [A]
      simp only [← Nat.pow_mul, ← Nat.pow_add]
      apply Nat.pow_le_pow_right (by decide)
      calc (p + r) * v * n = ((p + r) * n) * v := by ac_rfl
        _ ≤ (k + N) * v := Nat.mul_le_mul_right _ hnk
        _ = _ := by rw [Nat.add_mul, Nat.mul_comm v N, Nat.add_comm]
    have hstrict := Nat.lt_of_le_of_lt h₃ (Nat.lt_of_le_of_lt hs
      (Nat.lt_of_lt_of_le (hQ n hn) hA))
    have hlt : Y < (2 ^ k) ^ v := Nat.lt_of_mul_lt_mul_left hstrict
    apply Nat.lt_of_not_ge
    intro h
    exact (Nat.not_le_of_lt hlt) (Nat.pow_le_pow_left h v)
  have hcc := small_heights_complexity a d hdodd haper k N id (fun _ _ _ _ h => h) hsmall F hF
  calc p * k ≤ p * (r * (n + 1)) := Nat.mul_le_mul_left _ (Nat.le_of_lt (lt_next_div_multiple k r hr))
    _ = r * N := by dsimp [N]; ac_rfl
    _ ≤ r * F.length := Nat.mul_le_mul_left _ (by omega)

/-- Choose a power-of-two cut close enough to make the endpoint height subexponential. -/
private theorem critical_small_endpoints (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a)) (hcritical : HasCriticalPrefixes d a)
    (V : Nat) :
    ∃ v ≥ V, 0 < v ∧ ∀ M : Nat, ∃ L : Nat, M ≤ L / v ∧ height d a L < 2 ^ (L / v) := by
  let u := V + 1
  let v := (3 ^ u : Nat).log2
  obtain ⟨huv, hlo, hhi⟩ := log_cut u (by simp [u])
  have hp : 0 < v := Nat.lt_of_lt_of_le (by simp [u]) huv
  have hV : V ≤ v := Nat.le_trans (Nat.le_succ V) huv
  refine ⟨v, hV, hp, ?_⟩
  intro M
  let E := 2 * d
  let B := 3 ^ u
  let F := (d + 1) * a.natAbs * v ^ E * B
  obtain ⟨Q, hQ⟩ := poly_exp_dominates (B := B) (Nat.pow_pos (by decide)) hhi F E
  obtain ⟨L, hL, hcap⟩ := hcritical u v hp hlo ((Q + M) * v)
  let n := L / v
  have hn : Q + M ≤ n := (Nat.le_div_iff_mul_le hp).mpr hL
  refine ⟨L, by omega, ?_⟩
  have hnext : L < v * (n + 1) := lt_next_div_multiple L v hp
  have hL' : v * n ≤ L := Nat.mul_div_le L v
  have hs : prefixOnes d a L ≤ u * (n + 1) := by
    apply Nat.le_of_mul_le_mul_left _ hp
    refine Nat.le_trans hcap (Nat.le_trans (Nat.mul_le_mul_left u (Nat.le_of_lt hnext)) ?_)
    exact Nat.le_of_eq (by ac_rfl)
  have hpoly : (L + 1) ^ E ≤ (v * (n + 1)) ^ E :=
    Nat.pow_le_pow_left (by omega) _
  have hbase : 3 ^ prefixOnes d a L ≤ B * B ^ n := by
    dsimp [B]
    rw [← Nat.pow_succ', ← Nat.pow_mul]
    exact Nat.pow_le_pow_right (by decide) hs
  have hplus : height d a L ≤ (d + 1) * (scaledOrbit d a L).natAbs := by
    have hne := orbit_nonzero a d haper L
    have hm : 1 ≤ (scaledOrbit d a L).natAbs := by omega
    have hdm := Nat.mul_le_mul_left d hm
    unfold height
    rw [Nat.add_mul, Nat.one_mul]
    omega
  have htemp := Nat.mul_le_mul_left (d + 1) (telescoping_orbit_product_bound a d hdodd haper L)
  have hpow : (2 ^ (v + 1)) ^ n ≤ 2 ^ L * 2 ^ n := by
    simp only [← Nat.pow_mul, ← Nat.pow_add, Nat.add_mul, Nat.one_mul]
    exact Nat.pow_le_pow_right (by decide) (by omega)
  apply Nat.lt_of_mul_lt_mul_left (a := 2 ^ L)
  calc 2 ^ L * height d a L ≤ 2 ^ L * ((d + 1) * (scaledOrbit d a L).natAbs) :=
        Nat.mul_le_mul_left _ hplus
    _ = (d + 1) * (2 ^ L * (scaledOrbit d a L).natAbs) := by ac_rfl
    _ ≤ (d + 1) * (3 ^ prefixOnes d a L * a.natAbs * (L + 1) ^ E) := htemp
    _ ≤ (d + 1) * ((B * B ^ n) * a.natAbs * (v * (n + 1)) ^ E) :=
        Nat.mul_le_mul_left _ (Nat.mul_le_mul (Nat.mul_le_mul_right _ hbase) hpoly)
    _ = F * (n + 1) ^ E * B ^ n := by dsimp [F]; rw [Nat.mul_pow]; ac_rfl
    _ < (2 ^ (v + 1)) ^ n := hQ n (by omega)
    _ ≤ _ := hpow

private theorem forward_shifted_height (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (i j m : Nat) (hj : j ≤ m) :
    2 ^ m * height d a (i + j) ≤ 3 ^ m * height d a i := by
  have h := scaled_growth_bound d hdodd (scaledOrbit d a i) j
  rw [← scaledOrbit_add] at h
  have hm : j + (m - j) = m := by omega
  rw [← hm, Nat.pow_add, Nat.pow_add]
  simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
    Nat.mul_le_mul h (Nat.pow_le_pow_left (by decide : 2 ≤ 3) (m - j))

private theorem reverse_shifted_height (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (i t : Nat) : height d a i ≤ 2 ^ t * height d a (i + t) := by
  induction t with
  | zero => simp
  | succ t ih =>
    have h := two_mul_scaledT d hdodd (scaledOrbit d a (i + t))
    have hs : height d a (i + t) ≤ 2 * height d a (i + t + 1) := by
      change (scaledOrbit d a (i + t)).natAbs + d ≤
        2 * ((scaledT d (scaledOrbit d a (i + t))).natAbs + d)
      split at h <;> omega
    calc height d a i ≤ 2 ^ t * height d a (i + t) := ih
      _ ≤ 2 ^ t * (2 * height d a (i + t + 1)) := Nat.mul_le_mul_left _ hs
      _ = _ := by rw [Nat.pow_succ, Nat.mul_assoc, Nat.add_assoc]

private theorem window_sizes (p r : Nat) (hr : 0 < r)
    (hcut : 3 ^ p < 2 ^ (p + r) * 3 ^ r) :
    ∃ x b k : Nat, b + 2 = k ∧ p * k ≤ r * (2 * x + b) ∧ 3 ^ x ≤ 2 ^ (x + b) := by
  let s := p - r
  have hs : p ≤ s + r := by dsimp [s]; omega
  have hgap : 3 ^ s < 2 ^ (s + 2 * r) := by
    by_cases h : r ≤ p
    · have he : s + r = p := by dsimp [s]; omega
      have hf : s + r + r = s + 2 * r := by omega
      rw [← he, Nat.pow_add, hf] at hcut
      exact Nat.lt_of_mul_lt_mul_right hcut
    · have he : s = 0 := by dsimp [s]; omega
      rw [he, Nat.pow_zero, Nat.zero_add]
      exact Nat.pow_lt_pow_right (by decide) (by omega : 0 < 2 * r)
  obtain ⟨Q, hQ⟩ := exp_dominates_const (Nat.pow_pos (by decide : 0 < 3)) hgap 6
  let t := Q + 1
  let k := 2 * r * t
  let b := k - 2
  let x := s * t + 1
  have hk : 2 ≤ k := by
    have := Nat.mul_pos hr (show 0 < t by simp [t])
    have h : k = 2 * (r * t) := by dsimp [k]; ac_rfl
    omega
  have hb : b + 2 = k := by dsimp [b]; omega
  have hcount : 2 * x + b = (s + r) * (2 * t) := by
    have hh : (s + r) * (2 * t) = 2 * (s * t) + k := by
      rw [Nat.add_mul]
      dsimp [k]
      ac_rfl
    dsimp [x]
    omega
  have hk' : k = r * (2 * t) := by dsimp [k]; ac_rfl
  refine ⟨x, b, k, hb, ?_, ?_⟩
  · rw [hcount, hk', ← Nat.mul_assoc, Nat.mul_comm p r, Nat.mul_assoc]
    exact Nat.mul_le_mul_left _ (Nat.mul_le_mul_right _ hs)
  · have h := hQ t (by simp [t])
    have he : (s + 2 * r) * t = x + b + 1 := by
      rw [Nat.add_mul]
      change s * t + k = x + b + 1
      dsimp [x]
      omega
    rw [← Nat.pow_mul, ← Nat.pow_mul, he, Nat.pow_succ] at h
    have hleft : 6 * 3 ^ (s * t) = 3 ^ x * 2 := by
      dsimp [x]
      rw [Nat.pow_succ]
      omega
    rw [hleft] at h
    exact Nat.le_of_lt (Nat.lt_of_mul_lt_mul_right h)

/-- Every strict rational cut below `1 + 2/log₂(3/2)` is attained arbitrarily late. -/
theorem limsup_complexity_one_plus_two_kappa
    (a : Int) (d : Nat) (hdodd : d % 2 = 1)
    (haper : ¬ EventuallyPeriodic (scaledParity d a))
    (hcritical : HasCriticalPrefixes d a) (p r : Nat) (hr : 0 < r)
    (hcut : 3 ^ p < 2 ^ (p + r) * 3 ^ r) :
    ∀ K₀ : Nat, ∃ k ≥ K₀, ∀ F : List (List Bool),
      (∀ i, blockOf (scaledParity d a) i k ∈ F) → p * k ≤ r * F.length := by
  intro K₀
  obtain ⟨x, b, k₁, hb, hc, hx⟩ := window_sizes p r hr hcut
  obtain ⟨v, hv, _, hend⟩ := critical_small_endpoints a d hdodd haper hcritical (x + b)
  obtain ⟨L, hL, hheight⟩ := hend (2 + K₀ + height d a 0)
  let m := L / v
  let k := k₁ * m
  let X := x * m
  let Y := b * m
  let N := X + Y + X
  let time := fun i : Nat => if i < X then i else L - Y + (i - X)
  have hdisjoint : X + Y ≤ L := by
    have h := Nat.mul_le_mul_right m hv
    rw [Nat.add_mul] at h
    exact Nat.le_trans h (Nat.mul_div_le L v)
  have hinitial : height d a 0 ≤ 2 ^ m :=
    Nat.le_trans (by omega : height d a 0 ≤ m) (Nat.le_of_lt (lt_two_pow m))
  have hpow : 2 * 2 ^ ((b + 1) * m) < 2 ^ k := by
    rw [show 2 * 2 ^ ((b + 1) * m) = 2 ^ ((b + 1) * m + 1) by
      rw [Nat.pow_succ, Nat.mul_comm]]
    apply Nat.pow_lt_pow_right (by decide)
    dsimp [k]
    rw [← hb, Nat.add_mul, Nat.add_mul, Nat.one_mul]
    omega
  have hforward (i t : Nat) (ht : t ≤ X) (hi : height d a i ≤ 2 ^ m) :
      height d a (i + t) ≤ 2 ^ ((b + 1) * m) := by
    apply Nat.le_of_mul_le_mul_left _ (Nat.pow_pos (a := 2) (n := X) (by decide))
    calc 2 ^ X * height d a (i + t) ≤ 3 ^ X * height d a i :=
          forward_shifted_height a d hdodd i t X ht
      _ ≤ (2 ^ (x + b)) ^ m * 2 ^ m := by
          dsimp [X]
          rw [Nat.pow_mul 3]
          exact Nat.mul_le_mul (Nat.pow_le_pow_left hx _) hi
      _ = _ := by
          dsimp [X]
          simp only [← Nat.pow_mul, ← Nat.pow_add, Nat.add_mul, Nat.one_mul]
          ac_rfl
  have hback (i : Nat) (hi₁ : L - Y ≤ i) (hi₂ : i ≤ L) :
      height d a i ≤ 2 ^ ((b + 1) * m) := by
    have h := reverse_shifted_height a d hdodd i (L - i)
    rw [show i + (L - i) = L by omega] at h
    refine Nat.le_trans h (Nat.le_trans (Nat.mul_le_mul
        (Nat.pow_le_pow_right (by decide : 0 < 2) (show L - i ≤ Y by omega))
        (Nat.le_of_lt (show height d a L < 2 ^ m from hheight))) ?_)
    dsimp [Y]
    rw [← Nat.pow_add, Nat.add_mul, Nat.one_mul]
    exact Nat.le_refl _
  have htime (i : Nat) (hi : i ≤ N) : height d a (time i) ≤ 2 ^ ((b + 1) * m) := by
    dsimp [time]
    split
    · simpa only [Nat.zero_add] using hforward 0 i (by omega) hinitial
    · rename_i hiX
      by_cases h : L - Y + (i - X) ≤ L
      · exact hback _ (by omega) h
      · have he : L - Y + (i - X) = L + (i - (X + Y)) := by omega
        rw [he]
        exact hforward L _ (by dsimp [N] at hi; omega) (Nat.le_of_lt hheight)
  have hsmall (i : Nat) (hi : i ≤ N) : 2 * (scaledOrbit d a (time i)).natAbs < 2 ^ k := by
    have h := htime i hi
    unfold height at h
    omega
  have hinj (i j : Nat) (_ : i ≤ N) (_ : j ≤ N) (he : time i = time j) : i = j := by
    dsimp [time] at he
    split at he <;> split at he <;> omega
  have hmk : m ≤ k := by
    have h := Nat.mul_le_mul_right m (show 1 ≤ k₁ by omega)
    simpa only [Nat.one_mul] using h
  refine ⟨k, by omega, ?_⟩
  intro F hF
  have hcomp := small_heights_complexity a d hdodd haper k N time hinj hsmall F hF
  calc p * k = (p * k₁) * m := by dsimp [k]; ac_rfl
    _ ≤ (r * (2 * x + b)) * m := Nat.mul_le_mul_right _ hc
    _ = r * N := by
      dsimp [N, X, Y]
      rw [Nat.mul_assoc r, Nat.add_mul, Nat.mul_assoc 2, Nat.two_mul]
      ac_rfl
    _ ≤ r * F.length := Nat.mul_le_mul_left _ (by omega)

#print axioms no_bounded_critical_discrepancy_rational
#print axioms odd_step_height_bound
#print axioms telescoping_orbit_product_bound
#print axioms limsup_complexity_one_plus_kappa
#print axioms liminf_complexity_of_prefix_upper_density
#print axioms limsup_complexity_one_plus_two_kappa

end CollatzAtlas.RationalComplexity

