/-!
# One-sided exact odd-run limit law

The numerator recurrences and the Cauchy argument use natural numbers.
Garcia–Tal's quantitative orbit sparsity is used only in the companion memo
to supply the bounded-sum hypothesis for injective positive orbits.
-/

namespace OddRunLimitLaw

def step (minus : Bool) (x : Nat) : Nat :=
  if x % 2 = 0 then x / 2
  else if minus then (3 * x - 1) / 2 else (3 * x + 1) / 2

def orbit (minus : Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | t + 1 => step minus (orbit minus n t)

def oddCount (minus : Bool) (n : Nat) : Nat → Nat
  | 0 => 0
  | t + 1 => oddCount minus n t + orbit minus n t % 2

def yNum (minus : Bool) (n : Nat) : Nat → Nat
  | 0 => 1
  | t + 1 => if orbit minus n t % 2 = 0 then yNum minus n t + 2 ^ t
             else 3 * yNum minus n t

abbrev iterT (t n : Nat) := orbit false n t
abbrev iterTMinus (t n : Nat) := orbit true n t
abbrev YNum (n t : Nat) := yNum false n t
abbrev YNumMinus (n t : Nat) := yNum true n t

private theorem step_pos {m : Bool} {x : Nat} (hx : 0 < x) : 0 < step m x := by
  unfold step
  split
  · omega
  · split <;> omega

private theorem orbit_pos {m : Bool} {n : Nat} (hn : 0 < n) (t : Nat) :
    0 < orbit m n t := by
  induction t with
  | zero => exact hn
  | succ _ ih => exact step_pos ih

private theorem step_even {m : Bool} {x : Nat} (h : x % 2 = 0) :
    2 * step m x = x := by
  simp [step, h]
  omega

private theorem step_odd_plus {x : Nat} (h : x % 2 = 1) :
    2 * (step false x + 1) = 3 * (x + 1) := by
  simp [step, h]
  omega

private theorem step_odd_minus {x : Nat} (h : x % 2 = 1) :
    2 * (step true x - 1) = 3 * (x - 1) := by
  simp [step, h]
  omega

theorem oddRun_identity_plus (n t : Nat) :
    2 ^ t * (iterT t n + 1) = 3 ^ oddCount false n t * n + YNum n t := by
  induction t with
  | zero => simp [orbit, oddCount, yNum]
  | succ t ih =>
    change 2 ^ t * (orbit false n t + 1) =
      3 ^ oddCount false n t * n + yNum false n t at ih
    change 2 ^ (t + 1) * (step false (orbit false n t) + 1) =
      3 ^ (oddCount false n t + orbit false n t % 2) * n +
        (if orbit false n t % 2 = 0 then yNum false n t + 2 ^ t
         else 3 * yNum false n t)
    rw [Nat.pow_succ, Nat.mul_assoc]
    by_cases h : orbit false n t % 2 = 0
    · have hstep := step_even (m := false) h
      simp only [h, if_pos, Nat.add_zero]
      rw [Nat.mul_add, hstep, Nat.mul_add, Nat.mul_one]
      rw [Nat.mul_add, Nat.mul_one] at ih
      omega
    · have hodd : orbit false n t % 2 = 1 := by omega
      rw [if_neg h, hodd, step_odd_plus hodd, Nat.pow_succ]
      rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ t) 3, Nat.mul_assoc, ih, Nat.mul_add]
      congr 1
      ac_rfl

theorem oddRun_identity_minus (n t : Nat) (hn : 0 < n) :
    2 ^ t * (iterTMinus t n - 1) + YNumMinus n t = 3 ^ oddCount true n t * n := by
  induction t with
  | zero => simp [orbit, oddCount, yNum]; omega
  | succ t ih =>
    change 2 ^ t * (orbit true n t - 1) + yNum true n t =
      3 ^ oddCount true n t * n at ih
    change 2 ^ (t + 1) * (step true (orbit true n t) - 1) +
        (if orbit true n t % 2 = 0 then yNum true n t + 2 ^ t
         else 3 * yNum true n t) =
      3 ^ (oddCount true n t + orbit true n t % 2) * n
    rw [Nat.pow_succ, Nat.mul_assoc]
    by_cases h : orbit true n t % 2 = 0
    · have hx := orbit_pos (m := true) hn t
      have hstep := step_even (m := true) h
      have he : 2 * (step true (orbit true n t) - 1) + 1 = orbit true n t - 1 := by omega
      rw [h, if_pos rfl, Nat.add_zero]
      have he' := congrArg (fun z => 2 ^ t * z) he
      simp only [Nat.mul_add, Nat.mul_one] at he'
      omega
    · have hodd : orbit true n t % 2 = 1 := by omega
      rw [if_neg h, hodd, step_odd_minus hodd, Nat.pow_succ]
      rw [← Nat.mul_assoc, Nat.mul_comm (2 ^ t) 3, Nat.mul_assoc, ← Nat.mul_add, ih]
      ac_rfl

/-- Exactly r odd inputs followed by an even input, from the current state. -/
def ExactRun (m : Bool) (x : Nat) : Nat → Prop
  | 0 => x % 2 = 0
  | r + 1 => x % 2 = 1 ∧ ExactRun m (step m x) r

instance (m : Bool) (x r : Nat) : Decidable (ExactRun m x r) := by
  induction r generalizing x with
  | zero => exact inferInstanceAs (Decidable (x % 2 = 0))
  | succ r ih =>
    letI := ih (step m x)
    exact inferInstanceAs (Decidable (x % 2 = 1 ∧ ExactRun m (step m x) r))

def shifted (m : Bool) (x : Nat) : Nat := if m then x - 1 else x + 1

private theorem strip_three {k x u : Nat} (h : 3 * x = 2 ^ k * u) :
    ∃ v, x = 2 ^ k * v ∧ u = 3 * v := by
  induction k generalizing x with
  | zero =>
    exact ⟨x, by simp, by simpa using h.symm⟩
  | succ k ih =>
    rw [Nat.pow_succ, Nat.mul_comm (2 ^ k) 2, Nat.mul_assoc] at h
    have hx : x = 2 * (x / 2) := by omega
    have h' : 3 * (x / 2) = 2 ^ k * u := by omega
    obtain ⟨v, hv, hu⟩ := ih h'
    refine ⟨v, ?_, hu⟩
    calc
      x = 2 * (x / 2) := hx
      _ = 2 ^ (k + 1) * v := by rw [hv, Nat.pow_succ]; ac_rfl

/-- The terminal even step gives the exact valuation for either sign. -/
theorem oddRun_exact_quotient {m : Bool} {x r : Nat} (hx : 0 < x) (h : ExactRun m x r) :
    shifted m x = 2 ^ r * (shifted m x / 2 ^ r) ∧
      (shifted m x / 2 ^ r) % 2 = 1 ∧ 0 < shifted m x / 2 ^ r := by
  suffices ∃ u, shifted m x = 2 ^ r * u ∧ u % 2 = 1 by
    obtain ⟨u, hu, hodd⟩ := this
    have hd : shifted m x / 2 ^ r = u := by
      rw [hu, Nat.mul_comm, Nat.mul_div_cancel _ (Nat.pow_pos (by decide))]
    exact ⟨by rw [hd]; exact hu, by rw [hd]; exact hodd, by omega⟩
  induction r generalizing x with
  | zero =>
    change x % 2 = 0 at h
    refine ⟨shifted m x, by simp, ?_⟩
    cases m <;> simp [shifted] <;> omega
  | succ r ih =>
    change x % 2 = 1 ∧ ExactRun m (step m x) r at h
    obtain ⟨u, hu, ho⟩ := ih (step_pos hx) h.2
    have hs : 2 * shifted m (step m x) = 3 * shifted m x := by
      cases m
      · exact step_odd_plus h.1
      · exact step_odd_minus h.1
    have ha : 3 * shifted m x = 2 ^ (r + 1) * u := by
      rw [← hs, hu, Nat.pow_succ]
      ac_rfl
    obtain ⟨v, hv, huv⟩ := strip_three ha
    exact ⟨v, hv, by omega⟩

/-- When a run starts one step later, its remaining length decreases by one. -/
theorem oddRun_quotient_step {m : Bool} {x r : Nat} (hx : 0 < x) (h : ExactRun m x (r + 1)) :
    shifted m (step m x) / 2 ^ r = 3 * (shifted m x / 2 ^ (r + 1)) := by
  have hwhole := (oddRun_exact_quotient hx h).1
  change x % 2 = 1 ∧ ExactRun m (step m x) r at h
  have htail := (oddRun_exact_quotient (step_pos hx) h.2).1
  have hs : 2 * shifted m (step m x) = 3 * shifted m x := by
    cases m
    · exact step_odd_plus h.1
    · exact step_odd_minus h.1
  rw [htail, hwhole, Nat.pow_succ] at hs
  have he : (2 * 2 ^ r) * (shifted m (step m x) / 2 ^ r) =
      (2 * 2 ^ r) * (3 * (shifted m x / (2 ^ r * 2))) := by
    simpa only [Nat.mul_assoc, Nat.mul_left_comm, Nat.mul_comm] using hs
  rw [Nat.pow_succ]
  exact Nat.eq_of_mul_eq_mul_left (Nat.mul_pos (by decide) (Nat.pow_pos (by decide))) he

private theorem orbit_add (m : Bool) (n t r : Nat) :
    orbit m n (t + r) = orbit m (orbit m n t) r := by
  induction r with
  | zero => rfl
  | succ r ih =>
    change step m (orbit m n (t + r)) = step m (orbit m (orbit m n t) r)
    rw [ih]

private theorem orbit_succ_front (m : Bool) (x d : Nat) :
    orbit m x (d + 1) = orbit m (step m x) d := by
  rw [Nat.add_comm d 1, orbit_add]
  rfl

private theorem run_unique {m : Bool} {x r s : Nat}
    (hr : ExactRun m x r) (hs : ExactRun m x s) : r = s := by
  induction r generalizing x s with
  | zero =>
    cases s with
    | zero => rfl
    | succ s =>
      change x % 2 = 0 at hr
      change x % 2 = 1 ∧ ExactRun m (step m x) s at hs
      omega
  | succ r ih =>
    change x % 2 = 1 ∧ ExactRun m (step m x) r at hr
    cases s with
    | zero =>
      change x % 2 = 0 at hs
      omega
    | succ s =>
      change x % 2 = 1 ∧ ExactRun m (step m x) s at hs
      rw [ih hr.2 hs.2]

private theorem run_suffix {m : Bool} {x : Nat} (d k : Nat) (hx : 0 < x)
    (hr : ExactRun m x (d + k)) :
    ExactRun m (orbit m x d) k ∧
      shifted m (orbit m x d) / 2 ^ k = 3 ^ d * (shifted m x / 2 ^ (d + k)) := by
  induction d generalizing x with
  | zero =>
    rw [Nat.zero_add] at hr ⊢
    rw [Nat.pow_zero, Nat.one_mul]
    exact ⟨hr, rfl⟩
  | succ d ih =>
    have hsum : d + 1 + k = d + k + 1 := by omega
    rw [hsum] at hr ⊢
    have hscale := oddRun_quotient_step hx hr
    change x % 2 = 1 ∧ ExactRun m (step m x) (d + k) at hr
    obtain ⟨htail, hq⟩ := ih (step_pos hx) hr.2
    rw [orbit_succ_front]
    refine ⟨htail, ?_⟩
    rw [hq, hscale, Nat.pow_succ 3 d, Nat.mul_assoc]

private theorem run_separated {m : Bool} {n a b r s : Nat} (hn : 0 < n) (hab : a < b)
    (hr : ExactRun m (orbit m n a) r) (hs : ExactRun m (orbit m n b) s)
    (hu : shifted m (orbit m n a) / 2 ^ r = shifted m (orbit m n b) / 2 ^ s) :
    a + r < b := by
  by_cases h : a + r < b
  · exact h
  let d := b - a
  let k := r - d
  have hab' : a + d = b := by omega
  have hr' : d + k = r := by omega
  have hin : ExactRun m (orbit m n a) (d + k) := by rw [hr']; exact hr
  have hOrb : orbit m n b = orbit m (orbit m n a) d := by rw [← orbit_add, hab']
  rw [hOrb] at hs hu
  obtain ⟨htail, hq⟩ := run_suffix d k (orbit_pos hn a) hin
  rw [hr', run_unique htail hs, ← hu] at hq
  have hd : 0 < d := by omega
  have hpow : 1 < 3 ^ d := by
    obtain ⟨p, hp⟩ := Nat.exists_eq_add_of_le hd
    rw [hp, Nat.add_comm 1 p, Nat.pow_succ]
    have hpos : 0 < 3 ^ p := Nat.pow_pos (by decide)
    omega
  have hpos := (oddRun_exact_quotient (orbit_pos hn a) hr).2.2
  have hlt := Nat.mul_lt_mul_of_pos_right hpow hpos
  rw [Nat.one_mul, ← hq] at hlt
  omega

private theorem run_end_even {m : Bool} {x r : Nat} (h : ExactRun m x r) :
    orbit m x r % 2 = 0 := by
  induction r generalizing x with
  | zero => exact h
  | succ r ih =>
    change x % 2 = 1 ∧ ExactRun m (step m x) r at h
    rw [orbit_succ_front]
    exact ih h.2

def denom (m : Bool) (n t : Nat) : Nat := 3 ^ oddCount m n t

private theorem denom_pos (m : Bool) (n t : Nat) : 0 < denom m n t :=
  Nat.pow_pos (by decide)

/-- The normalized numerator comparison uses the exact difference in odd counts. -/
private theorem y_scaled {m : Bool} (n : Nat) {a b : Nat} (hab : a ≤ b) :
    oddCount m n a ≤ oddCount m n b ∧
    3 ^ (oddCount m n b - oddCount m n a) * yNum m n a ≤ yNum m n b ∧
    ((∃ e, a ≤ e ∧ e < b ∧ orbit m n e % 2 = 0) →
      3 ^ (oddCount m n b - oddCount m n a) * yNum m n a < yNum m n b) := by
  induction b with
  | zero =>
    have ha : a = 0 := by omega
    subst a
    simp [oddCount]
  | succ b ih =>
    by_cases ha : a = b + 1
    · subst a
      simp
      omega
    obtain ⟨hc, hy, hs⟩ := ih (by omega)
    by_cases h : orbit m n b % 2 = 0
    · have hpow : 0 < 2 ^ b := Nat.pow_pos (by decide)
      simp only [oddCount, yNum, h, if_pos, Nat.add_zero]
      exact ⟨hc, by omega, fun _ => by omega⟩
    · have ho : orbit m n b % 2 = 1 := by omega
      have hd : oddCount m n b + 1 - oddCount m n a =
          (oddCount m n b - oddCount m n a) + 1 := by omega
      simp only [oddCount, yNum, ho, hd, Nat.pow_succ, Nat.one_ne_zero, if_false]
      rw [Nat.mul_comm (3 ^ (oddCount m n b - oddCount m n a)) 3, Nat.mul_assoc]
      refine ⟨by omega, by omega, ?_⟩
      rintro ⟨e, hae, heb, he⟩
      have hne : e ≠ b := by
        intro eq
        exact h (eq ▸ he)
      have hlt := hs ⟨e, hae, by omega, he⟩
      omega

theorem oddRun_y_strict {m : Bool} (n : Nat) {a b : Nat}
    (he : ∃ e, a ≤ e ∧ e < b ∧ orbit m n e % 2 = 0) :
    3 ^ (oddCount m n b - oddCount m n a) * yNum m n a < yNum m n b :=
  (y_scaled n (by obtain ⟨_, _, _, _⟩ := he; omega)).2.2 he

private theorem denom_factor {m : Bool} (n : Nat) {a b : Nat}
    (h : oddCount m n a ≤ oddCount m n b) :
    denom m n b = denom m n a * 3 ^ (oddCount m n b - oddCount m n a) := by
  unfold denom
  rw [← Nat.pow_add, Nat.add_sub_of_le h]

private theorem y_cross_le {m : Bool} (n : Nat) {a b : Nat} (hab : a ≤ b) :
    yNum m n a * denom m n b ≤ yNum m n b * denom m n a := by
  obtain ⟨hc, hy, _⟩ := y_scaled (m := m) n hab
  rw [denom_factor n hc]
  simpa only [Nat.mul_assoc, Nat.mul_left_comm, Nat.mul_comm] using
    Nat.mul_le_mul_right (denom m n a) hy

private theorem y_cross_lt {m : Bool} (n : Nat) {a b : Nat}
    (he : ∃ e, a ≤ e ∧ e < b ∧ orbit m n e % 2 = 0) :
    yNum m n a * denom m n b < yNum m n b * denom m n a := by
  have hab : a ≤ b := by obtain ⟨_, _, _, _⟩ := he; omega
  have hc := (y_scaled (m := m) n hab).1
  rw [denom_factor n hc]
  simpa only [Nat.mul_assoc, Nat.mul_left_comm, Nat.mul_comm] using
    Nat.mul_lt_mul_of_pos_right (oddRun_y_strict n he) (denom_pos m n a)

def runNumerator (t r : Nat) : Nat := 2 ^ (t + r)

def runQuotient (m : Bool) (n t r : Nat) : Nat := shifted m (orbit m n t) / 2 ^ r

theorem oddRun_cleared_plus {n t r : Nat} (hn : 0 < n) (hr : ExactRun false (iterT t n) r) :
    runNumerator t r * runQuotient false n t r = denom false n t * n + YNum n t := by
  have h := oddRun_identity_plus n t
  change 2 ^ t * shifted false (iterT t n) = denom false n t * n + YNum n t at h
  rw [(oddRun_exact_quotient (orbit_pos hn t) hr).1, ← Nat.mul_assoc, ← Nat.pow_add] at h
  exact h

theorem oddRun_cleared_minus {n t r : Nat} (hn : 0 < n)
    (hr : ExactRun true (iterTMinus t n) r) :
    runNumerator t r * runQuotient true n t r + YNumMinus n t = denom true n t * n := by
  have h := oddRun_identity_minus n t hn
  change 2 ^ t * shifted true (iterTMinus t n) + YNumMinus n t = denom true n t * n at h
  rw [(oddRun_exact_quotient (orbit_pos hn t) hr).1, ← Nat.mul_assoc, ← Nat.pow_add] at h
  exact h


/-- For every reciprocal tolerance 1/K, all pairs in a tail differ by less
than 1/K. Quantifying over ordered pairs supplies both inequalities. -/
def NatCauchy (a b : Nat → Nat) : Prop :=
  ∀ K : Nat, 0 < K → ∃ J : Nat, ∀ i j : Nat, J ≤ i → J ≤ j →
    K * (a i * b j) < K * (a j * b i) + b i * b j

private theorem bounded_max (f : Nat → Nat) (B : Nat) (h : ∀ i, f i ≤ B) :
    ∃ J, ∀ i, f i ≤ f J := by
  classical
  induction B with
  | zero => exact ⟨0, fun i => by have hi := h i; omega⟩
  | succ B ih =>
    by_cases htop : ∃ j, f j = B + 1
    · obtain ⟨j, hj⟩ := htop
      exact ⟨j, fun i => hj ▸ h i⟩
    · apply ih
      intro i
      have hi := h i
      have hi' : f i ≠ B + 1 := fun e => htop ⟨i, e⟩
      omega

/-- A bounded monotone sequence of nonnegative rational cuts is Cauchy. -/
theorem bounded_mono_nat_cauchy (a b : Nat → Nat) (B : Nat)
    (hb : ∀ i, 0 < b i) (hB : ∀ i, a i ≤ B * b i)
    (hmono : ∀ i j, i ≤ j → a i * b j ≤ a j * b i) : NatCauchy a b := by
  intro K _
  let f := fun i => (K * a i) / b i
  have hfloor_lower (i : Nat) : f i * b i ≤ K * a i :=
    (Nat.le_div_iff_mul_le (hb i)).1 (Nat.le_refl _)
  have hfloor_upper (i : Nat) : K * a i < (f i + 1) * b i :=
    (Nat.div_lt_iff_lt_mul (hb i)).1 (Nat.lt_succ_self _)
  have hfloor_bound (i : Nat) : f i ≤ K * B :=
    Nat.le_of_mul_le_mul_right
      (Nat.le_trans (hfloor_lower i) (by rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left K (hB i))) (hb i)
  obtain ⟨J, hJ⟩ := bounded_max f _ hfloor_bound
  have hfloor_eq (i : Nat) (hJi : J ≤ i) : f i = f J := by
    apply Nat.le_antisymm (hJ i)
    apply (Nat.le_div_iff_mul_le (hb i)).2
    apply Nat.le_of_mul_le_mul_right _ (hb J)
    have hlo := Nat.mul_le_mul_right (b i) (hfloor_lower J)
    have hmono' := Nat.mul_le_mul_left K (hmono J i hJi)
    simpa only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
      Nat.le_trans hlo (show K * a J * b i ≤ K * a i * b J by simpa only [Nat.mul_assoc] using hmono')
  refine ⟨J, ?_⟩
  intro i j hJi hJj
  have hi := Nat.mul_lt_mul_of_pos_right (hfloor_upper i) (hb j)
  have hj := Nat.mul_le_mul_right (b i) (hfloor_lower j)
  rw [hfloor_eq i hJi] at hi
  rw [hfloor_eq j hJj] at hj
  have hi' : K * (a i * b j) < f J * (b i * b j) + b i * b j := by
    simpa only [Nat.add_mul, Nat.one_mul, Nat.mul_assoc] using hi
  have hj' : f J * (b i * b j) ≤ K * (a j * b i) := by
    have he : f J * (b i * b j) = f J * b j * b i := by ac_rfl
    rw [he, ← Nat.mul_assoc]
    exact hj
  omega

private theorem quotient_le_of_close {x y v w d H U u z : Nat}
    (hz : z ≤ U) (hD : d ≤ H * x)
    (hid : x * u + w = y * z + v)
    (hL : (H * (U + 1)) * y < (H * (U + 1)) * x + d)
    (hY : (H * (U + 1)) * v < (H * (U + 1)) * w + d) : u ≤ z := by
  apply Nat.le_of_not_gt
  intro h
  have hsu : z + 1 ≤ u := h
  let K := H * (U + 1)
  change K * y < K * x + d at hL
  change K * v < K * w + d at hY
  have hlo : K * x * z + K * x + K * w ≤ K * (x * u + w) := by
    have hh := Nat.mul_le_mul_left (K * x) hsu
    rw [Nat.mul_add, Nat.mul_one] at hh
    rw [Nat.mul_add, ← Nat.mul_assoc K x u]
    exact Nat.add_le_add_right hh _
  have hhi : K * (y * z + v) < K * x * z + d * z + (K * w + d) := by
    have hh := Nat.mul_le_mul_right z (Nat.le_of_lt hL)
    rw [Nat.add_mul] at hh
    rw [Nat.mul_add, ← Nat.mul_assoc K y z]
    exact Nat.add_lt_add_of_le_of_lt hh hY
  have hdelta : d * z + d ≤ K * x := calc
    d * z + d = d * (z + 1) := by rw [Nat.mul_add, Nat.mul_one]
    _ ≤ (H * x) * (U + 1) := Nat.mul_le_mul hD (Nat.succ_le_succ hz)
    _ = K * x := by dsimp [K]; ac_rfl
  rw [hid] at hlo
  omega

private theorem time_mono {t : Nat → Nat} (hs : ∀ j, t j ≤ t (j + 1))
    {i j : Nat} (h : i ≤ j) : t i ≤ t j := by
  induction j with
  | zero =>
    have hi : i = 0 := by omega
    rw [hi]
    exact Nat.le_refl _
  | succ j ih =>
    by_cases he : i = j + 1
    · rw [he]; exact Nat.le_refl _
    · exact Nat.le_trans (ih (by omega)) (hs j)

/-- Cauchy ratios bounded away from zero force the plus quotients to stabilize.
The separating terminal even steps then make the ratios strictly increasing. -/
theorem odd_run_one_sided_approach (n : Nat) (t r : Nat → Nat) (B D H : Nat)
    (hn : 0 < n) (hD : 0 < D) (hH : 0 < H)
    (hexact : ∀ j, 0 < r j ∧ ExactRun false (iterT (t j) n) (r j))
    (hstep : ∀ j, t j < t (j + 1))
    (hY : ∀ j, D * YNum n (t j) ≤ B * denom false n (t j))
    (haway : ∃ J, ∀ j, J ≤ j → denom false n (t j) ≤ H * runNumerator (t j) (r j))
    (hL : NatCauchy (fun j => runNumerator (t j) (r j)) (fun j => denom false n (t j))) :
    ∃ J u : Nat, u % 2 = 1 ∧ 0 < u ∧ ∀ j, J ≤ j →
      runQuotient false n (t j) (r j) = u ∧
      runNumerator (t j) (r j) * denom false n (t (j + 1)) <
        runNumerator (t (j + 1)) (r (j + 1)) * denom false n (t j) := by
  let a := fun j => YNum n (t j)
  let b := fun j => denom false n (t j)
  let c := fun j => runNumerator (t j) (r j)
  let u := fun j => runQuotient false n (t j) (r j)
  let U := H * (n + B)
  change NatCauchy c b at hL
  have hb (j : Nat) : 0 < b j := denom_pos false n (t j)
  have hBd (j : Nat) : a j ≤ B * b j := calc
    a j = 1 * a j := (Nat.one_mul _).symm
    _ ≤ D * a j := Nat.mul_le_mul_right _ hD
    _ ≤ B * b j := hY j
  have hYc : NatCauchy a b := bounded_mono_nat_cauchy a b B hb hBd (by
    intro i j hij
    exact y_cross_le n (time_mono (fun j => Nat.le_of_lt (hstep j)) hij))
  have hId (j : Nat) : c j * u j = b j * n + a j :=
    oddRun_cleared_plus hn (hexact j).2
  obtain ⟨J₀, hJ₀⟩ := haway
  have hU (j : Nat) (hj : J₀ ≤ j) : u j ≤ U := by
    apply Nat.le_of_mul_le_mul_left _ (show 0 < c j from Nat.pow_pos (by decide))
    calc
      c j * u j = b j * n + a j := hId j
      _ ≤ b j * (n + B) := by
        rw [Nat.mul_add, Nat.mul_comm (b j) B]
        exact Nat.add_le_add_left (hBd j) _
      _ ≤ c j * U := by
        simpa only [U, Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm] using
          Nat.mul_le_mul_right (n + B) (hJ₀ j hj)
  have hK : 0 < H * (U + 1) := Nat.mul_pos hH (Nat.succ_pos _)
  obtain ⟨J₁, hJ₁⟩ := hL _ hK
  obtain ⟨J₂, hJ₂⟩ := hYc _ hK
  let J := max J₀ (max J₁ J₂)
  have hcId (i j : Nat) :
      (c i * b j) * u i + a j * b i = (c j * b i) * u j + a i * b j := by
    have side (i j : Nat) : (c i * b j) * u i = (b i * n) * b j + a i * b j := calc
      (c i * b j) * u i = (c i * u i) * b j := by ac_rfl
      _ = (b i * n) * b j + a i * b j := by rw [hId i, Nat.add_mul]
    have he : (b i * n) * b j = (b j * n) * b i := by ac_rfl
    have hi := side i j
    have hj := side j i
    omega
  have hcomp (i j : Nat) (hi : J ≤ i) (hj : J ≤ j) : u i ≤ u j := by
    have hi₀ : J₀ ≤ i := by omega
    have hj₀ : J₀ ≤ j := by omega
    have hbound := Nat.mul_le_mul_right (b j) (hJ₀ i hi₀)
    have hL' := hJ₁ j i (by omega) (by omega)
    rw [Nat.mul_comm (b j) (b i)] at hL'
    exact quotient_le_of_close (hU j hj₀)
      (by simpa only [Nat.mul_assoc] using hbound) (hcId i j) hL'
      (hJ₂ i j (by omega) (by omega))
  have hstable (j : Nat) (hj : J ≤ j) : u j = u J :=
    Nat.le_antisymm (hcomp j J hj (Nat.le_refl _)) (hcomp J j (Nat.le_refl _) hj)
  have hOdd := (oddRun_exact_quotient (orbit_pos hn (t J)) (hexact J).2).2
  refine ⟨J, u J, hOdd.1, hOdd.2, ?_⟩
  intro j hj
  refine ⟨hstable j hj, ?_⟩
  have hj' : J ≤ j + 1 := by omega
  have hsep' : t j + r j < t (j + 1) :=
    run_separated hn (hstep j) (hexact j).2 (hexact (j + 1)).2
      ((hstable j hj).trans (hstable (j + 1) hj').symm)
  have he : orbit false n (t j + r j) % 2 = 0 := by
    rw [orbit_add]
    exact run_end_even (hexact j).2
  have hYlt : a j * b (j + 1) < a (j + 1) * b j :=
    y_cross_lt n ⟨t j + r j, Nat.le_add_right _ _, hsep', he⟩
  have heq := hcId j (j + 1)
  rw [hstable j hj, hstable (j + 1) (by omega)] at heq
  change c j * b (j + 1) < c (j + 1) * b j
  apply Nat.lt_of_mul_lt_mul_right (a := u J)
  omega

/-- For the opposite sign, a stabilized positive quotient forces decreasing ratios. -/
theorem odd_run_minus_strictly_decreasing (n : Nat) (t r : Nat → Nat)
    (hn : 0 < n) (hexact : ∀ j, 0 < r j ∧ ExactRun true (iterTMinus (t j) n) (r j))
    (hstep : ∀ j, t j < t (j + 1))
    (hstable : ∃ J u : Nat, 0 < u ∧ ∀ j, J ≤ j → runQuotient true n (t j) (r j) = u) :
    ∃ J : Nat, ∀ j, J ≤ j →
      runNumerator (t (j + 1)) (r (j + 1)) * denom true n (t j) <
        runNumerator (t j) (r j) * denom true n (t (j + 1)) := by
  obtain ⟨J, u, _, hu⟩ := hstable
  refine ⟨J, ?_⟩
  intro j hj
  have he : orbit true n (t j + r j) % 2 = 0 := by
    rw [orbit_add]
    exact run_end_even (hexact j).2
  have hj' : J ≤ j + 1 := by omega
  have hsep : t j + r j < t (j + 1) :=
    run_separated hn (hstep j) (hexact j).2 (hexact (j + 1)).2
      ((hu j hj).trans (hu (j + 1) hj').symm)
  have hYlt := y_cross_lt n ⟨t j + r j, Nat.le_add_right _ _, hsep, he⟩
  let a := fun i => yNum true n (t i)
  let b := fun i => denom true n (t i)
  let c := fun i => runNumerator (t i) (r i)
  have side (i k : Nat) (hi : J ≤ i) :
      (c i * b k) * u + a i * b k = (b i * n) * b k := by
    have hid : c i * u + a i = b i * n := by
      rw [← hu i hi]
      exact oddRun_cleared_minus hn (hexact i).2
    calc
      (c i * b k) * u + a i * b k = (c i * u) * b k + a i * b k := by ac_rfl
      _ = (b i * n) * b k := by rw [← Nat.add_mul, hid]
  have hi := side j (j + 1) hj
  have hk := side (j + 1) j (by omega)
  have hsame : (b j * n) * b (j + 1) = (b (j + 1) * n) * b j := by ac_rfl
  change a j * b (j + 1) < a (j + 1) * b j at hYlt
  change c (j + 1) * b j < c j * b (j + 1)
  apply Nat.lt_of_mul_lt_mul_right (a := u)
  omega

example : iterT 2 3 = 8 ∧ 2 ^ 2 * (iterT 2 3 + 1) = 3 ^ 2 * 3 + YNum 3 2 := by decide
example : iterTMinus 3 7 = 7 ∧ 2 ^ 3 * (iterTMinus 3 7 - 1) + YNumMinus 7 3 = 3 ^ 2 * 7 := by decide
example : ExactRun false 3 2 ∧ runQuotient false 3 0 2 = 1 ∧ runQuotient false 3 1 1 = 3 := by decide
example : ¬ ExactRun false 3 1 ∧ runQuotient false 3 0 1 % 2 = 0 := by decide
example : ExactRun true 3 1 ∧ runQuotient true 3 0 1 = 1 := by decide
example : 3 ^ (oddCount false 3 3 - oddCount false 3 0) * YNum 3 0 < YNum 3 3 := by decide

example : runQuotient false 1 0 1 = 1 ∧ runQuotient false 1 2 1 = 1 ∧
    runNumerator 0 1 * denom false 1 2 < runNumerator 2 1 * denom false 1 0 := by decide
example : ExactRun true 5 2 ∧ ExactRun true (iterTMinus 3 5) 2 ∧
    runQuotient true 5 0 2 = 1 ∧ runQuotient true 5 3 2 = 1 ∧
    runNumerator 3 2 * denom true 5 0 < runNumerator 0 2 * denom true 5 3 := by decide

end OddRunLimitLaw

#print axioms OddRunLimitLaw.oddRun_identity_plus
#print axioms OddRunLimitLaw.oddRun_identity_minus
#print axioms OddRunLimitLaw.oddRun_exact_quotient
#print axioms OddRunLimitLaw.oddRun_quotient_step
#print axioms OddRunLimitLaw.oddRun_y_strict
#print axioms OddRunLimitLaw.oddRun_cleared_plus
#print axioms OddRunLimitLaw.oddRun_cleared_minus
#print axioms OddRunLimitLaw.bounded_mono_nat_cauchy
#print axioms OddRunLimitLaw.odd_run_one_sided_approach
#print axioms OddRunLimitLaw.odd_run_minus_strictly_decreasing
