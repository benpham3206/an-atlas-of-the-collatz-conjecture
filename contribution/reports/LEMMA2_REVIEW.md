# Review of LEMMA2_PROOF.md: second-model pass, 2026-08-24

**Reviewer.** Session agent (ox-alpha), at Ben's direction ("read Lemma 2").
**Status of this review.** Second-model verification under
[`CONTRIBUTORS.md`](../../CONTRIBUTORS.md): a strong second pass, NOT the
independent human review that NOTE.md's status banner requires. That gate
remains Ben's.
**Verdict.** **Concur: the written proof of Lemma 2 is correct as stated**
(symbolic-first-return-cylinder semantics, all `k ≥ 1`, `t ≥ 1`), and this
review additionally supplies the small lemma that closes the one joint the
proof's own audit bullet 4 leaves open (§3 below), verified numerically
before it was proved. This review does not decide the Collatz conjecture.

## 1. Line-by-line assessment

| Step | Claim | Verdict |
|---|---|---|
| 1 | Length-`(k+t)` Terras bijection identifies index cylinders `u mod 2^t` with extensions `wx` of the fixed class word `w`; uniqueness via injectivity | correct |
| 2 | First positive return at `t` ⟺ first completion in the extension; KMP resume-at-border handles overlapping returns (`00 -> 00` example checked) | correct |
| 3 | Accepted extensions ↔ resolved branches, one-to-one, refinement depth `s = t` | correct for the symbolic partition |
| 4 | Transfer count `B_w(t) = e_b Q^{t−1} h` by induction on prefix counts | correct |

No circularity (uses only Terras bijection + affine composite), no finite-bound
inference, quantifiers intact. The boxed formula was re-derived here
independently (own DFA construction, own matrix walk) and compared against
brute-force first-return enumeration:

- **1500/1500 exact agreements**: every class `r mod 2^k` for `k ≤ 6`,
  all `t ≤ 12`;
- **60/60 spot agreements** at random `(k, r, t)` with `k ∈ {7,…,10}`.

Script: [`exploratory/eversion-probe/lemma2_review_check.py`](../../exploratory/eversion-probe/lemma2_review_check.py)
(stdlib-only, exact integers). One harness bug was caught during bring-up
(completion transitions conflated with stay-at-state-0 in a first-draft
matrix encoding); fixed before any recorded result.

## 2. What the proof deliberately leaves open

Audit bullet 4: the lemma counts *symbolic first-return cylinders*; Theorem 3
needs the conjugacy invariant to count *maximal affine pieces*. If two
distinct symbolic cylinders could carry the **identical affine map**, the
counts would diverge and the chain to Theorem 3 would break. The proof text
correctly refuses to assume this and flags it.

## 3. Closing the joint: the no-merge observation (new, three lines)

**Claim (no-merge).** Let two accepted extensions of (possibly different)
classes at common depths `(k, t)` yield composite maps
`T^t(n) = (3^{a} n + c)/2^{t}`. If `(a, c)` coincide then the extensions
coincide. Consequently the symbolic-cylinder partition and the
maximal-affine-piece partition of a fold coincide, and Lemma 2's counts apply
to affine pieces verbatim.

*Proof.* The binary digits of `c` determine the parity word `wx` greedily:
`c = Σ_{i: (wx)_i = 1} 3^{σ_i} 2^{i}` with `σ_i` the number of ones preceding
position `i`. Modulo 2 only the `i = 0` term survives and its coefficient
`3^{σ_0}` is odd, so `(wx)_0 = c mod 2`; subtracting and halving recurses
(the odd part never affects the next parity test). Hence `c` determines
`wx`, hence the extension `x` (given `w`). ∎

So distinct extensions always carry distinct `(a, c)`; no two symbolic
branches merge into one affine piece; and each symbolic cylinder is exactly
one affine piece (Step 3 of the proof shows the single formula holds on the
whole cylinder). **Numerical confirmation before the proof was found:**
158,844 accepted branches across all classes at depths 1–6, keyed on exact
`(a, c/2^t)` rationals: **zero collisions**
(`lemma2_review_check.py`, check 2).

## 4. Consequences for the status labels

- Lemma 2: proof verified by this pass; **PROVEN** label supported.
- Theorem 3 (fold non-conjugacy, `k ≤ 10`): with §3, the last acknowledged
  joint is closed; the remaining gate is unchanged: **independent human
  review of both the Lemma-2 proof and the three-line §3 argument above**,
  per the NOTE.md banner and CONTRIBUTORS.md limits statement.
- This file is itself second-model work and inherits the same gate.

Last checked: 2026-08-24. Committed locally; push held for Ben's okay.
