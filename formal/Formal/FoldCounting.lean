import Formal.TerrasBijection

namespace CollatzAtlas.FoldCounting
open Terras

theorem slope_unique_factorization (a₁ L₁ a₂ L₂ : Nat)
    (he : 3 ^ a₁ * 2 ^ L₂ = 3 ^ a₂ * 2 ^ L₁) : a₁ = a₂ ∧ L₁ = L₂ := by
  induction L₁ generalizing L₂ with
  | zero =>
    cases L₂ with
    | zero =>
      simp at he
      exact ⟨(Nat.pow_right_inj (by decide : 1 < 3)).mp he, rfl⟩
    | succ l =>
      simp [Nat.pow_succ, ← Nat.mul_assoc] at he
      have := odd3pow a₂
      omega
  | succ l ih =>
    cases L₂ with
    | zero =>
      simp [Nat.pow_succ, ← Nat.mul_assoc] at he
      have := odd3pow a₁
      omega
    | succ l' =>
      simp [Nat.pow_succ, ← Nat.mul_assoc] at he
      obtain ⟨rfl, rfl⟩ := ih l' (by omega)
      exact ⟨rfl, rfl⟩

private def search (w s : List Bool) : Nat → Nat
  | 0 => 0
  | n+1 => if (w.take (n+1)).isSuffixOf s then n+1 else search w s n

def longestPrefixSuffix (w s : List Bool) := search w s w.length

def borderLen (w : List Bool) := search w w (w.length - 1)

def kmpStep (w : List Bool) (i : Nat) (b : Bool) :=
  longestPrefixSuffix w (w.take i ++ [b])

private theorem search_spec (w s : List Bool) (n : Nat) :
    search w s n ≤ n ∧ w.take (search w s n) <:+ s ∧
    ∀ j ≤ n, w.take j <:+ s → j ≤ search w s n := by
  induction n with
  | zero => simp [search]
  | succ n ih =>
    simp only [search]
    split <;> rename_i hh
    · exact ⟨Nat.le_refl _, List.isSuffixOf_iff_suffix.mp hh, fun _ hj _ => hj⟩
    · refine ⟨by omega, ih.2.1, fun j hj hs => ih.2.2 j ?_ hs⟩
      by_cases e : j = n+1
      · subst j
        exact False.elim (hh (List.isSuffixOf_iff_suffix.mpr hs))
      · omega

theorem longestPrefixSuffix_spec (w s : List Bool) :
    let i := longestPrefixSuffix w s
    i ≤ min w.length s.length ∧ w.take i = s.drop (s.length-i) ∧
    ∀ j ≤ min w.length s.length, w.take j = s.drop (s.length-j) → j ≤ i := by
  let i := longestPrefixSuffix w s
  have spec := search_spec w s w.length
  have hw : i ≤ w.length := spec.1
  have len : (w.take i).length = i := by simp [Nat.min_eq_left hw]
  have hs := spec.2.1.length_le
  change (w.take i).length ≤ s.length at hs
  rw [len] at hs
  refine ⟨Nat.le_min.mpr ⟨hw,hs⟩, ?_, ?_⟩
  · simpa only [len] using List.suffix_iff_eq_drop.mp (show w.take i <:+ s from spec.2.1)
  · intro j hj he
    have hjw := (Nat.le_min.mp hj).1
    exact spec.2.2 j hjw (List.suffix_iff_eq_drop.mpr (by simpa [Nat.min_eq_left hjw] using he))

theorem borderLen_spec (w : List Bool) (hw : 0 < w.length) :
    borderLen w < w.length ∧ w.take (borderLen w) = w.drop (w.length-borderLen w) ∧
    ∀ j < w.length, w.take j = w.drop (w.length-j) → j ≤ borderLen w := by
  have spec := search_spec w w (w.length-1)
  have small : borderLen w ≤ w.length-1 := spec.1
  have le : borderLen w ≤ w.length := by omega
  have hs : w.take (borderLen w) <:+ w := spec.2.1
  refine ⟨by omega, ?_, ?_⟩
  · simpa [Nat.min_eq_left le] using List.suffix_iff_eq_drop.mp hs
  · intro j hj he
    exact spec.2.2 j (by omega) (List.suffix_iff_eq_drop.mpr
      (by simpa [Nat.min_eq_left (Nat.le_of_lt hj)] using he))

#print axioms longestPrefixSuffix_spec
#print axioms borderLen_spec

def Q (w : List Bool) (i j : Nat) :=
  if j < w.length then [false,true].countP (fun b => kmpStep w i b == j) else 0

def h (w : List Bool) (i : Nat) :=
  [false,true].countP (fun b => kmpStep w i b == w.length)

theorem h_le_one (w : List Bool) (i : Nat) (hi : i < w.length) : h w i ≤ 1 := by
  have last (b : Bool) (hb : kmpStep w i b = w.length) : w.getLast? = some b := by
    have hs := (search_spec w (w.take i ++ [b]) w.length).2.1
    change w.take (kmpStep w i b) <:+ _ at hs
    rw [hb, List.take_length] at hs
    obtain ⟨p, hp⟩ := hs
    have e := congrArg List.getLast? hp
    cases w with
    | nil => simp at hi
    | cons c cs => simpa using e
  by_cases hf : kmpStep w i false = w.length <;> by_cases ht : kmpStep w i true = w.length
  · have := (last false hf).symm.trans (last true ht)
    contradiction
  all_goals simp [h, hf, ht]

/-- Multiply the noncompletion matrix by a column of continuation counts. -/
def vecStep (w : List Bool) (v : List Nat) :=
  (List.range w.length).map fun j =>
    ((List.range w.length).map fun i => Q w j i * v[i]!).sum

private def column (w : List Bool) : Nat → List Nat
  | 0 => (List.range w.length).map (h w)
  | n+1 => vecStep w (column w n)

/-- Apply the matrix product from right to left, then select row b. -/
def transferCount (w : List Bool) : Nat → Nat
  | 0 => 0
  | t+1 => ((column w t)[borderLen w]?).getD 0

def rStar (k r : Nat) := if r = 0 then 2^k else r

def isFirstReturn (k r t u : Nat) : Bool :=
  let n := rStar k r + 2^k*u
  t != 0 && iterT t n % 2^k == r &&
    (List.range (t-1)).all (fun j => iterT (j+1) n % 2^k != r)

def foldBranchCount (k r t : Nat) := (List.range (2^t)).countP (isFirstReturn k r t)

private def signature (w : List Bool) :=
  (List.range 12).map fun i => transferCount w (i+1)

set_option maxRecDepth 100000 in
theorem depth_two_counts :
    [[false,false], [true,true]].all (fun w => signature w == [1,0,1,1,2,3,5,8,13,21,34,55]) ∧
    [[false,true], [true,false]].all (fun w => signature w == [0,1,2,3,4,5,6,7,8,9,10,11]) := by decide

set_option maxRecDepth 100000 in
theorem cross_depth_separation :
    [1,2,3].all fun k => [1,2,3].all fun l =>
      (List.range (2^k)).all fun r => (List.range (2^l)).all fun s =>
        decide (k ≥ l) || signature (parityWord k r) != signature (parityWord l s) := by decide

#print axioms slope_unique_factorization
#print axioms h_le_one
#print axioms depth_two_counts
#print axioms cross_depth_separation

private theorem word_add (a b n : Nat) :
    parityWord (a+b) n = parityWord a n ++ parityWord b (iterT a n) := by
  induction a generalizing n with
  | zero => simp [parityWord, iterT]
  | succ a ih =>
    rw [Nat.succ_add, iterT_succ']
    simp [parityWord, ih]

def seed (k r u : Nat) := rStar k r + 2^k*u
def extension (k r t u : Nat) := (parityWord (k+t) (seed k r u)).drop k

private theorem low (k r u : Nat) (hr : r < 2^k) : seed k r u % 2^k = r := by
  simp only [seed, Nat.add_mul_mod_self_left, rStar]
  split <;> simp_all [Nat.mod_eq_of_lt]

private theorem seed_word (k r u : Nat) (hr : r < 2^k) :
    parityWord k (seed k r u) = parityWord k r :=
  (parityWord_eq_iff ..).mpr ((low k r u hr).trans (Nat.mod_eq_of_lt hr).symm)

private theorem split_word (k r t u : Nat) (hr : r < 2^k) :
    parityWord k r ++ extension k r t u = parityWord (k+t) (seed k r u) := by
  simp [extension, word_add k t, ← seed_word k r u hr, parityWord_length]

private theorem extension_len (k r t u : Nat) : (extension k r t u).length = t := by
  simp [extension, parityWord_length]

theorem return_iff_window_eq (k r t u j : Nat) (hr : r < 2^k) (_hj : 1 ≤ j) (hjt : j ≤ t) :
    iterT j (seed k r u) % 2^k = r ↔
      ((parityWord k r ++ extension k r t u).drop j).take k = parityWord k r := by
  rw [split_word _ _ _ _ hr, show k+t = j+(k+(t-j)) by omega, word_add j]
  have dl (a : Nat) (n : Nat) (z : List Bool) :
      (parityWord a n ++ z).drop a = z := by
    simpa only [parityWord_length] using List.drop_left (l₁ := parityWord a n) (l₂ := z)
  have tl (a : Nat) (n : Nat) (z : List Bool) :
      (parityWord a n ++ z).take a = parityWord a n := by
    simpa only [parityWord_length] using List.take_left (l₁ := parityWord a n) (l₂ := z)
  rw [dl, word_add k, tl, parityWord_eq_iff, Nat.mod_eq_of_lt hr]

private theorem seed_form (k r u : Nat) :
    seed k r u = r + 2^k * (u + (if r = 0 then 1 else 0)) := by
  simp only [seed, rStar]
  split <;> simp_all [Nat.mul_add, Nat.add_comm]

private theorem residue_eq (d m r a b : Nat) (hd : 0 < d) (hr : r < d) :
    (r+d*a) % (d*m) = (r+d*b) % (d*m) ↔ a % m = b % m := by
  have form (x : Nat) : (r+d*x) % (d*m) = r + d*(x%m) := by
    rw [Nat.mod_mul, Nat.add_mul_mod_self_left, Nat.add_mul_div_left _ _ hd,
      Nat.div_eq_of_lt hr, Nat.mod_eq_of_lt hr, Nat.zero_add]
  rw [form, form, Nat.add_left_cancel_iff]
  exact Nat.mul_right_inj (by omega)


private theorem shift_inj {a b m c : Nat} (ha : a < m) (hb : b < m) (hc : c ≤ m)
    (he : (a+c)%m = (b+c)%m) : a = b := by
  have e := congrArg (fun n => (n+(m-c))%m) he
  simp only [Nat.mod_add_mod, Nat.add_assoc, Nat.add_sub_of_le hc, Nat.add_mod_right,
    Nat.mod_eq_of_lt ha, Nat.mod_eq_of_lt hb] at e
  exact e

private theorem extension_inj (k r t u v : Nat) (hr : r < 2^k)
    (hu : u < 2^t) (hv : v < 2^t) (he : extension k r t u = extension k r t v) : u = v := by
  have eqw := congrArg (parityWord k r ++ ·) he
  rw [split_word _ _ _ _ hr, split_word _ _ _ _ hr, parityWord_eq_iff,
    Nat.pow_add, seed_form, seed_form, residue_eq _ _ _ _ _ (Nat.two_pow_pos _) hr] at eqw
  apply shift_inj hu hv _ eqw
  split <;> have := Nat.two_pow_pos t <;> omega

private theorem cylinder_spec (k r t : Nat) (hr : r < 2^k) :
    (∀ u, (extension k r t u).length = t) ∧
    (∀ u < 2^t, ∀ v < 2^t, extension k r t u = extension k r t v → u = v) ∧
    (∀ x : List Bool, x.length = t → ∃ u < 2^t, extension k r t u = x) := by
  refine ⟨extension_len k r t, fun u hu v hv => extension_inj k r t u v hr hu hv, ?_⟩
  intro x hx
  let z := parityWord k r ++ x
  let n := rho z
  have hz : z.length = k+t := by simp [z, hx, parityWord_length]
  obtain ⟨a, ha, haWord⟩ := (terras_bijection z).1
  have canonical : a = n := by
    have eq := (rho_correct z a).mp ((haWord a).mpr (Nat.mod_eq_of_lt ha))
    simpa [Nat.mod_eq_of_lt ha] using eq
  have hw : parityWord (k+t) n = z := by
    rw [← hz, haWord, Nat.mod_eq_of_lt (rho_spec z).2, canonical]
  have hlow : n % 2^k = r := by
    have e := congrArg (List.take k) hw
    rw [word_add] at e
    simp [z, parityWord_length] at e
    exact ((parityWord_eq_iff ..).mp e).trans (Nat.mod_eq_of_lt hr)
  let c := if r = 0 then 1 else 0
  have hc : c ≤ 2^t := by dsimp [c]; split <;> have := Nat.two_pow_pos t <;> omega
  let u := (n / 2^k + (2^t-c)) % 2^t
  refine ⟨u, Nat.mod_lt _ (Nat.two_pow_pos _), ?_⟩
  have decomp := Nat.mod_add_div n (2^k)
  rw [hlow] at decomp
  have con : seed k r u % 2^(k+t) = n % 2^(k+t) := by
    apply Eq.trans _ (congrArg (· % 2^(k+t)) decomp)
    rw [Nat.pow_add, seed_form, residue_eq _ _ _ _ _ (Nat.two_pow_pos _) hr]
    change (u+c) % 2^t = _
    simp [u, Nat.mod_add_mod, Nat.add_assoc, Nat.sub_add_cancel hc]
  have e := (parityWord_eq_iff ..).mpr con
  rw [show parityWord (k+t) n = z from hw] at e
  simp [extension, e, z, parityWord_length]

theorem no_sibling_merge (k r t u : Nat) (hk : 1 ≤ k) (_hr : r < 2^k)
    (ht : 1 ≤ t) (_hu : u < 2^(t-1)) :
    ¬ (isFirstReturn k r t u ∧ isFirstReturn k r t (u+2^(t-1))) := by
  intro ⟨h₀,h₁⟩
  have ret (a : Nat) (ha : isFirstReturn k r t a) : iterT t (seed k r a) % 2^k = r := by
    simp only [isFirstReturn, Bool.and_eq_true, beq_iff_eq] at ha
    exact ha.1.2
  have hmod := (ret _ h₁).trans (ret _ h₀).symm
  have hp (a : Nat) (ha : 1 ≤ a) : 2^a = 2^(a-1)*2 := by
    cases a with
    | zero => omega
    | succ a => exact Nat.pow_succ ..
  have es : seed k r (u+2^(t-1)) = seed k r u + 2^t*2^(k-1) := by
    simp only [seed, Nat.mul_add, ← Nat.add_assoc]
    congr 1
    rw [hp k hk, hp t ht]
    ac_rfl
  rw [es, (terras_affine ..).2, hp k hk] at hmod
  have e := congrArg (fun n => n / 2^(k-1)) hmod
  simp only [Nat.mod_mul_right_div_self] at e
  rw [Nat.mul_comm (3^_) _, Nat.add_mul_div_left _ _ (Nat.two_pow_pos _),
    Nat.add_mod, odd3pow] at e
  omega

/-- First-return cylinders are in one-to-one correspondence with all t-bit extensions. -/
theorem fold_cylinder_bijection (k r t : Nat) (hr : r < 2^k) :
    let f : Fin (2^t) → {x : List Bool // x.length = t} :=
      fun u => ⟨extension k r t u, extension_len ..⟩
    (∀ u v, f u = f v → u = v) ∧ (∀ x, ∃ u, f u = x) := by
  have spec := cylinder_spec k r t hr
  constructor
  · intro u v he
    exact Fin.ext (spec.2.1 u u.isLt v v.isLt (congrArg Subtype.val he))
  · intro x
    obtain ⟨u, hu, he⟩ := spec.2.2 x.val x.property
    exact ⟨⟨u, hu⟩, Subtype.ext he⟩

#print axioms fold_cylinder_bijection
#print axioms return_iff_window_eq
#print axioms no_sibling_merge

private def proper (w s : List Bool) := search w s (w.length-1)

private theorem step_correct (w s : List Bool) (b : Bool) :
    kmpStep w (proper w s) b = longestPrefixSuffix w (s ++ [b]) := by
  let i := proper w s
  have si := search_spec w s (w.length-1)
  have sub (j : Nat) (hj : j ≤ w.length) :
      w.take j <:+ (w.take i ++ [b]) ↔ w.take j <:+ (s ++ [b]) := by
    cases j with
    | zero => simp
    | succ j =>
      rw [List.take_succ_eq_append_getElem (by omega),
        List.suffix_append_inj_of_length_eq (by simp),
        List.suffix_append_inj_of_length_eq (by simp)]
      refine and_congr_left fun _ => ⟨fun h => h.trans si.2.1, fun h => ?_⟩
      have hji : j ≤ i := si.2.2 j (by omega) h
      exact List.suffix_of_suffix_length_le h si.2.1 (by simp; omega)
  have a := search_spec w (w.take i ++ [b]) w.length
  have d := search_spec w (s ++ [b]) w.length
  exact Nat.le_antisymm (d.2.2 _ a.1 ((sub _ a.1).mp a.2.1))
    (a.2.2 _ d.1 ((sub _ d.1).mpr d.2.1))

private theorem full_iff (w s : List Bool) :
    longestPrefixSuffix w s = w.length ↔ w <:+ s := by
  have hs := search_spec w s w.length
  constructor
  · intro he
    have h := hs.2.1
    change w.take (longestPrefixSuffix w s) <:+ s at h
    simpa [he] using h
  · intro h
    exact Nat.le_antisymm hs.1 (hs.2.2 _ (Nat.le_refl _) (by simpa using h))

private theorem proper_eq (w s : List Bool) (hn : ¬ w <:+ s) :
    proper w s = longestPrefixSuffix w s := by
  have a := search_spec w s (w.length-1)
  have d := search_spec w s w.length
  have ne := fun e => hn ((full_iff w s).mp e)
  change search w s w.length ≠ w.length at ne
  unfold proper longestPrefixSuffix
  exact Nat.le_antisymm (d.2.2 _ (by omega) a.2.1) (a.2.2 _ (by omega) d.2.1)

def kmpRun (w : List Bool) (i : Nat) : List Bool → Bool
  | [] => false
  | b::xs => let j := kmpStep w i b
             if j = w.length then xs.isEmpty else kmpRun w j xs

private theorem run_cons (w s : List Bool) (b : Bool) (xs : List Bool) :
    kmpRun w (proper w s) (b::xs) =
      (if w.isSuffixOf (s++[b]) then xs.isEmpty else kmpRun w (proper w (s++[b])) xs) := by
  rw [kmpRun, step_correct]
  by_cases e : w <:+ s++[b]
  · simp [(full_iff ..).mpr e, List.isSuffixOf_iff_suffix.mpr e]
  · simp [full_iff, e, proper_eq _ _ e]

private theorem run_spec (w s x : List Bool) :
    kmpRun w (proper w s) x ↔
      x ≠ [] ∧ w <:+ (s++x) ∧
      ∀ j, 0 < j → j < x.length → ¬ w <:+ (s++x.take j) := by
  induction x generalizing s with
  | nil => simp [kmpRun]
  | cons b xs ih =>
    rw [run_cons]
    by_cases hit : w <:+ s++[b]
    · rw [if_pos (List.isSuffixOf_iff_suffix.mpr hit)]
      cases xs with
      | nil => simp [hit]; omega
      | cons c ys =>
        simp only [List.isEmpty_cons, Bool.false_eq_true, false_iff]
        intro ⟨_, _, h⟩
        exact h 1 (by decide) (by simp) (by simpa using hit)
    · rw [if_neg (fun e => hit (List.isSuffixOf_iff_suffix.mp e)), ih]
      simp only [List.append_assoc, List.singleton_append,
        List.length_cons]
      constructor
      · rintro ⟨_, he, hs⟩
        refine ⟨by simp, he, fun j hj hlt => ?_⟩
        cases j with
        | zero => omega
        | succ j =>
          cases j with
          | zero => simpa using hit
          | succ j => simpa using hs (j+1) (by omega) (by omega)
      · rintro ⟨_, he, hs⟩
        refine ⟨?_, he, fun j hj hlt => ?_⟩
        · intro e
          subst xs
          exact hit he
        · simpa using hs (j+1) (by omega) (by omega)

private theorem window (w x : List Bool) (j : Nat) (hj : j ≤ x.length) :
    w <:+ (w ++ x.take j) ↔ ((w ++ x).drop j).take w.length = w := by
  rw [List.suffix_iff_eq_drop, List.take_drop]
  simp [Nat.add_comm j w.length, List.take_append, Nat.min_eq_left hj, List.take_of_length_le (Nat.le_add_right w.length j), eq_comm]

theorem kmpRun_spec (w x : List Bool) :
    kmpRun w (borderLen w) x ↔ x ≠ [] ∧
    ((w++x).drop x.length).take w.length = w ∧
    ∀ j, 0 < j → j < x.length → ((w++x).drop j).take w.length ≠ w := by
  rw [show borderLen w = proper w w from rfl, run_spec]
  have last := window w x x.length (Nat.le_refl _)
  rw [List.take_length] at last
  exact and_congr_right fun _ => and_congr last
    ⟨fun h j hj hl he => h j hj hl ((window w x j (by omega)).mpr he),
     fun h j hj hl he => h j hj hl ((window w x j (by omega)).mp he)⟩

#print axioms kmpRun_spec

private def words : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => ((words n).map (false :: ·)) ++ ((words n).map (true :: ·))

private theorem words_mem (n : Nat) (x : List Bool) : x ∈ words n ↔ x.length = n := by
  induction n generalizing x with
  | zero => simp [words]
  | succ n ih => cases x with
    | nil => simp [words]
    | cons b xs => cases b <;> simp [words, ih]

private theorem nodup_map_on {α β : Type} (f : α → β) (l : List α) (hn : l.Nodup)
    (hi : ∀ a ∈ l, ∀ b ∈ l, f a = f b → a = b) : (l.map f).Nodup := by
  induction l with
  | nil => simp
  | cons a l ih =>
    simp only [List.nodup_cons] at hn
    simp only [List.map_cons, List.nodup_cons]
    refine ⟨?_, ih hn.2 (fun a ha b hb => hi a (by simp [ha]) b (by simp [hb]))⟩
    rintro he
    obtain ⟨b, hb, eq⟩ := List.mem_map.mp he
    exact hn.1 ((hi b (by simp [hb]) a (by simp) eq) ▸ hb)

private theorem words_nodup (n : Nat) : (words n).Nodup := by
  induction n with
  | zero => simp [words]
  | succ n ih =>
    rw [words, List.nodup_append]
    refine ⟨nodup_map_on _ _ ih (by simp), nodup_map_on _ _ ih (by simp), ?_⟩
    simp only [List.mem_map]
    rintro _ ⟨_, _, rfl⟩ _ ⟨_, _, rfl⟩
    simp

private theorem cylinder_perm (k r t : Nat) (hr : r < 2^k) :
    ((List.range (2^t)).map (extension k r t)).Perm (words t) := by
  have bij := cylinder_spec k r t hr
  have hn := nodup_map_on (extension k r t) (List.range (2^t)) List.nodup_range
    (fun a ha b hb => bij.2.1 a (List.mem_range.mp ha) b (List.mem_range.mp hb))
  apply List.perm_iff_count.mpr
  intro x
  rw [hn.count, (words_nodup t).count]
  have mem : x ∈ (List.range (2^t)).map (extension k r t) ↔ x ∈ words t := by
    simp only [List.mem_map, List.mem_range, words_mem]
    exact ⟨fun ⟨u, _, he⟩ => he ▸ bij.1 u, bij.2.2 x⟩
  simp [mem]

private theorem ret_run (k r t u : Nat) (hr : r < 2^k) (ht : 0 < t) :
    isFirstReturn k r t u = kmpRun (parityWord k r) (borderLen (parityWord k r)) (extension k r t u) := by
  apply Bool.eq_iff_iff.mpr
  rw [kmpRun_spec]
  simp only [isFirstReturn, Bool.and_eq_true, bne_iff_ne, beq_iff_eq,
    List.all_eq_true, List.mem_range, extension_len, parityWord_length]
  have hn : extension k r t u ≠ [] := by
    intro he
    have := extension_len k r t u
    simp [he] at this
    omega
  rw [← return_iff_window_eq _ _ _ _ _ hr ht (Nat.le_refl _)]
  change ((_ ∧ _) ∧ _) ↔ _
  constructor
  · rintro ⟨⟨_, he⟩, h⟩
    refine ⟨hn, he, fun j hj hlt eq => ?_⟩
    cases j with
    | zero => omega
    | succ j => exact h j (by omega) ((return_iff_window_eq k r t u (j+1) hr (by omega) (by omega)).mpr eq)
  · rintro ⟨_, he, h⟩
    refine ⟨⟨by omega, he⟩, fun j hj eq => h (j+1) (by omega) (by omega) ?_⟩
    exact (return_iff_window_eq k r t u (j+1) hr (by omega) (by omega)).mp eq

private theorem row_sum (w : List Bool) (i : Nat) (v : List Nat) (n : Nat) (hn : n ≤ w.length) :
    ((List.range n).map fun j => Q w i j * v[j]!).sum =
     (if kmpStep w i false < n then v[kmpStep w i false]! else 0) +
     (if kmpStep w i true < n then v[kmpStep w i true]! else 0) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [List.range_succ, List.map_append, List.sum_append, ih (by omega)]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.add_zero,
      Q, if_pos (show n < w.length by omega)]
    by_cases e : kmpStep w i false = n <;> by_cases d : kmpStep w i true = n <;>
      simp [e, d, Nat.lt_succ_iff, Nat.le_iff_lt_or_eq] <;> omega

private theorem column_count (w : List Bool) (n i : Nat) (hi : i < w.length) :
    ((column w n)[i]?).getD 0 = (words (n+1)).countP (kmpRun w i) := by
  induction n generalizing i with
  | zero =>
    simp [column, List.getElem?_range hi, words, kmpRun, h, List.countP_cons]
  | succ n ih =>
    simp only [column, vecStep, List.getElem?_map, List.getElem?_range hi,
      Option.map_some, Option.getD_some]
    rw [row_sum _ _ _ _ (Nat.le_refl _), words, List.countP_append,
      List.countP_map, List.countP_map]
    have bit (b : Bool) :
        (if kmpStep w i b < w.length then (column w n)[kmpStep w i b]! else 0) =
        (words (n+1)).countP (kmpRun w i ∘ (b :: ·)) := by
      have hs : kmpStep w i b ≤ w.length := (search_spec ..).1
      by_cases he : kmpStep w i b = w.length
      · simp only [he, Nat.lt_irrefl, ↓reduceIte]
        symm
        apply List.countP_eq_zero.mpr
        intro x hx
        have hx' := (words_mem _ _).mp hx
        cases x <;> simp_all [kmpRun]
      · rw [if_pos (by omega), List.getElem!_eq_getElem?_getD]
        change ((column w n)[kmpStep w i b]?).getD 0 = _
        rw [ih _ (by omega)]
        apply List.countP_congr
        intro x _
        simp [kmpRun, he]
    rw [bit, bit]

theorem fold_branch_count_eq_transfer_matrix (k r t : Nat) (hk : 1 ≤ k)
    (hr : r < 2^k) (ht : 1 ≤ t) :
    foldBranchCount k r t = transferCount (parityWord k r) t := by
  cases t with
  | zero => omega
  | succ n =>
    let w := parityWord k r
    have hb : borderLen w < w.length := by
      have := (search_spec w w (w.length-1)).1
      have hl : w.length = k := parityWord_length .. 
      unfold borderLen
      omega
    rw [transferCount, column_count _ _ _ hb, ← (cylinder_perm k r (n+1) hr).countP_eq,
      List.countP_map, foldBranchCount]
    apply List.countP_congr
    intro u _
    exact Bool.eq_iff_iff.mp (ret_run k r (n+1) u hr ht)

#print axioms fold_branch_count_eq_transfer_matrix

end CollatzAtlas.FoldCounting
