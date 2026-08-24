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

---

## Isomorphism audit (2026-08-24, `probe_isomorphism_audit.py`) — VERDICT: BREAK, located

Ben's step-one question: is the Collatz-side object isomorphic to the object
the LS machine was engineered for (Sturmian words)? Rendered as arithmetic.

**Construction.** Same slope α = log₃2, same limiting density; take the
characteristic word `c` and flip bits at positions ≡ 0 mod 251 from 502
(here: 502, 753, 1004 land in the 2^1024 window). `w′` is provably NOT
Sturmian (a Sturmian word cannot contain the resulting long-range periodic
defect pattern while staying balanced) yet shares every frequency-side
invariant with `c`. Feed BOTH the SAME Corollary-2 coefficient stream
(built from the convergents of α alone) and compare against each word's own
exact −1/Φ.

**Result (exact, K=1024, depth 16):**

| depth | v₂ gap, Sturmian c | v₂ gap, perturbed w′ |
|---|---|---|
| 2 | 4 | 4 |
| 3 | 10 | 10 |
| 4 | 26 | 26 |
| 5 | 83 | 83 |
| 6 | 148 | 148 |
| 7 | 568 | **502 — FROZEN** |
| 8–16 | exact mod 2^1024 | **502, unchanged** |

v₂(Φ(c) − Φ(w′)) = 502 exactly = first flipped position (forced: the
lowest-position changed bit dominates; higher flips at 753, 1004 sit
strictly above). Both shadows remain 2-adic units under the flip.

**Reading.**

1. The Corollary-2 coefficient stream `(A_k, B_k)` is a function of the
   SLOPE α alone (`cf_coeffs` consumes only the CF of α; verified in code).
   Word-level information enters the machine nowhere. The bridge transports
   rotation algebra, not words.
2. Consequently the machine resolves `c` to full precision but can never
   resolve `w′`: its output IS −1/Φ(c); the gap to −1/Φ(w′) is pinned at
   the perturbation scale v₂ = 502 forever (identity:
   v₂(1/Φ(c) − 1/Φ(w′)) = v₂(Φ(w′) − Φ(c)) since both Φ are odd units).
   Depth 7 is exactly where the Sturmian error (568) first exceeds the
   perturbation scale (502) — the freeze point is the resolution limit,
   hit on the nose.
3. **The isomorphism breaks at a nameable joint:** density-equality does
   NOT transport cargo across the bridge. "Critical-density Collatz parity
   word" ≠ "characteristic Sturmian word at the critical slope" as inputs;
   the machine accepts only the latter. Any use of the CF against a real
   divergent-orbit word requires an independent argument forcing that word
   to BE c_{log₃2} (i.e. forcing balance/extremality).
4. Consistency with the atlas: landmark-pointwise Cor 5 already proves
   q Sturmian ⇒ Φ(q) ∉ ℚ_odd. So IF such a forcing argument existed, the
   conclusion would be closure of the surviving stratum (no counterexample
   with liminf density = α exactly), not an opening — the bridge and the
   wall point the same way. The open link is precisely the extremality
   step; the July 2026 Christoffel paper (arXiv:2607.24844, Christoffel
   words as unique C_min-maximizers at fixed density) is the closest known
   relative of that missing link and is flagged for meta/READING.md.
5. What survives untouched: the engine as an EXACT ORACLE for
   −1/Φ(c_{log₃2}) — validated end-to-end last session — stands. The
   sturmian-shadow packet's genericity measurements now have a second
   independent handle (CF side), and the forward question sharpens to:
   does anything force a critical-divergent transcript toward balance?

**Honest scope.** Exploratory measurement + one exact identity. The
non-Sturmianity of `w′` is asserted from the standard characterization
(finite balance violated); no Collatz orbit claim made or implied. The
prediction (freeze at the perturbation scale) was written into the script
docstring before execution.
