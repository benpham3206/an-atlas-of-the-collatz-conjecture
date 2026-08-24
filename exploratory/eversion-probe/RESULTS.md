# Results — López–Stoll CF probe, first pass (2026-08-24)

**Status:** exploratory support for `../BOOK_XI_COLLATZ_AS_EVERSION.md` §5.
Measurement/reproduction only; no Collatz claim. Everything below was
computed by `probe_cf_lsstoll.py` in exact modular arithmetic
(residues mod 2^K, inverses legal because every CF denominator is odd).

## Step zero: transcription recovery (the review warning fired)

The PDF-extraction text of Corollary 2 garbled two things:

1. `A_{k+1}`: extraction reads `2q_{k+1}−q_{k−1}` — ambiguous between
   `2^(q_{k+1}−q_{k−1})` (exponent) and `2(q_{k+1}−q_{k−1})` (linear).
   The linear reading fits Example 3's numerators (2F_k); **the rendered-
   page read confirms exponential**: `A_{k+1} = 2^{q_{k+1}−q_{k−1}}`, and
   Example 7's published A-list `(2, 2, 4, 8, 32, 256, 8192, …)` matches
   exponentially (`2^{q_{k+1}−q_{k−1}}`: 1,1,2,3,5,8 gaps).
2. `B_{k+1}`: extraction reads `3(−1)^{k+1} · 3p_{k−1} · c_k` (sign as a
   factor). Unrecoverable against either example. **Rendered-page read:
   `B_{k+1} = 3^{(−1)^{k+1}} · 3^{p_{k−1}} · c_k` — the sign lives in the
   EXPONENT of 3.** Verified against Example 7's published B-list
   `(3, −1, 3, 1, 9, 3, 81, 81, 19683, 531441, 31381059609,
   5559060566555523, 523347633027360537213511521)` — all thirteen values
   reproduced exactly by the corrected generator (levels j≥2: multiply by
   3^{(−1)^j}, i.e. ×3 at even j, ÷3 mod 2^K at odd j).

Also caught during bring-up: the author initially wrote log₃2 as ln3/ln2
— the exact log₂3-vs-log₃2 transposition the review pass warned about.
Fixed before any output was recorded.

## Validation chain (all green)

1. Coefficient generator vs Example 7's published A and B lists: **exact
   match, 13 B-values and 11 A-values** at 1/γ.
2. Word generator vs Example 7's displayed `¹c_α` digits (50 bits):
   **exact match.**
3. Literal Example-3 display evaluation: runs, value odd as expected.
4. Full pipeline at 1/γ: CF partial values converge to the independently
   computed −1/Φ(¹c_α) with v₂-error growth
   4, 7, 12, 20, 33, 54, 88, 143, 232 (ratio → φ, the q_k growth rate),
   hitting exact agreement mod 2²⁵⁶ at depth 11.

## Probe: α = log₃2

CF of the slope: `[0; 1, 1, 1, 2, 2, 3, 1, 5, 2, 23, 2, …]`
(reciprocal shift of BeattyKill-certified log₂3 prefix).

| depth d | v₂( CF_d − (−1/Φ) ) mod 2^1024 |
|---|---|
| 2 | 4 |
| 3 | 10 |
| 4 | 26 |
| 5 | 83 |
| 6 | 148 |
| 7 | 568 |
| 8–24 | **exact agreement (difference ≡ 0)** |

The depth-7 truncation already determines 568 bits; the `a₁₁ = 23` jump
carries it past full precision at depth 8. **End-to-end: Corollary 2,
evaluated at α = log₃2 for the first time (to our knowledge, unverified —
prior-art TODO), agrees completely with the direct defining-series
computation of −1/Φ(¹c_{log₃2}).**

## Reading

- `v₂(−1/Φ(¹c_{log₃2})) = 0`: the shadow is a 2-adic unit — odd, hence
  never even; consistent with `¹c` beginning in 1 and with the identity
  linking `Φ(0c)`, `Φ(¹c)`.
- The eversion question ("is the landing site torn — i.e., is Φ rational /
  positive-integral?") now reduces to the arithmetic of ONE explicitly
  computable coefficient stream `(A_k, B_k)` built from the convergents of
  log₃2. Rationality of a 2-adic number ⇔ eventually periodic digits;
  whether this CF's value can be eventually periodic given the
  non-periodic, unbounded partial quotients of log₃2 is the precise open
  question this probe hands forward. Note the coefficients themselves
  involve `3^{p_k a_{k+1}}` vs `2^{q_k a_{k+1}}` — the 2-vs-3 interference
  again, now inside the coefficient arithmetic.
- Convergence speed is governed by CF growth of log₃2; the `23` gives
  enormous per-depth leaps. Deeper precision (K = 4096+) is cheap.

## Honest scope

Reproduction + first-time-at-slope evaluation. Proves nothing about
Collatz; establishes that the TARGETS §2 follow-up object is real,
computable, and now has a verified engine.
