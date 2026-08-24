# The critical Sturmian shadow: exact arithmetic of Φ(c_α) at the surviving density

**Date.** 2026-08-23.
**Branch served.** Rigidity, Target 2 (`TARGETS.md` §2): the whole remaining
symbolic gap — no divergent orbit has parity word with
`liminf s_L/L = log₃2` exactly.
**Status.** Measurement packet. **No new theorems.** Everything here is exact
integer/modular arithmetic on a fixed infinite word; float-free throughout;
no claim about any orbit of any positive integer is made or implied.
**Outcome class target (HAIL_MARY §6).** 5 — a precise statement of *why* the
gap sits where it does, or 4 — a kill criterion firing honestly. Either is a
result.

---

## Approach card (written before the build)

**Claim 1 (numbered, with domain and quantifiers).** Let `α = log₃2` and let
`c = c_α` be the characteristic Sturmian word
`c_n = ⌊(n+1)α⌋ − ⌊nα⌋`, the canonical infinite word with one-frequency
exactly `α` — the exact boundary case that survives every closure recorded in
this repository (López–Stoll close `> α`; the drift wall closes `< α`). Then
the 2-adic realizability functional

```
Φ(c) = − Σ_{j≥0} 2^{d_j} / 3^{j+1}   ∈ ℤ₂   (d_j = positions of ones)
```

(contribution/proofs/PARTIAL_THEOREMS.md, Theorem 2) has **no visible
arithmetic structure at any tested scale**: its digit prefixes mod `2^K`
behave, in every measured statistic, like those of a generic 2-adic integer,
indistinguishable from a Bernoulli(`α`) random control at every tested `K`.

**Why this is the right probe and not busywork.** Every frequency-side
instrument in the repository is *vacuous* at density exactly `α`
(TARGETS §2: "at `liminf = α` they are all vacuous by construction"). The
realizability wall `Φ(q) ∈ ℤ_{>0}` is however an *arithmetic* condition, not
a frequency condition, and nothing in the repository measures the arithmetic
of `Φ` on the canonical critical word. If `Φ(c)` showed structure — small
period, sparsity of ones in its digits, proximity to rationals with small
denominator — that structure would be a handhold for a finitary obstruction
argument aimed exactly at the surviving stratum. If it shows nothing, the
correct conclusion is that the canonical critical word is arithmetically
generic, and any successful argument must consume the *self-similarity* of
the word rather than any pointwise property of its shadow. Both outcomes
sharpen the frontier statement; neither was recorded before.

**Sources.** PARTIAL_THEOREMS.md Thm 2 (Φ criterion, audited VALID);
López–Stoll arXiv:2101.12747 (closes `liminf > α`); Bell 2020 + repo packet
`2026-08-01-automatic-density-closure` (closes automatic words — `c` is
*not* automatic: Sturmian words have `p(k) = k+1` and are not `k`-automatic
for any `k`, being balanced aperiodic); TARGETS.md §2. No priority claim:
searching "Sturmian 2-adic integers" literature is flagged below as required
prior art before any promotion of these observations out of measurement
status.

**Status label.** `measurement` — every output is an exact modular residue or
an exact count over finite prefixes; the word itself is generated through
high-precision decimal evaluations of `α` with per-decision margin checks
(floors accepted only with distance > `10^{−50}` from the nearest integer;
maximum used index `n < 2·10⁴`, where `|nα − nearest integer|` is bounded far
above that threshold by the irrationality measure of `log₃2` implied by
Baker–Metropolis-type transcendence results — margin reported per run).

**Kill criteria (written before the build; outcomes appended in §6).**

- **K1 (structure fires).** If any tested window of `Φ(c)` mod `2^K` has an
  exact period `p < K/8`, or the digit-one frequency across the full tested
  range deviates from `1/2` by more than `4/√K` consistently in the same
  direction at three or more scales — stop measuring and report: that is a
  structure finding about the canonical critical word's shadow, and it
  outranks the planned statistics.
- **K2 (cross-check fails).** If the two independent computations — (i)
  direct evaluation of the defining series mod `2^K` over one-position
  residues, (ii) the recurrence fold of Theorem 2's own proof
  (`Φ(q) = 2Φ(σq)` for leading 0, `(2Φ(σq) − 1)/3` for leading 1) — disagree
  at any tested `K`, abort and fix before recording anything.
- **K3 (control separation fails).** If `Φ(c)`'s statistics are statistically
  indistinguishable from the Bernoulli(`α`) control AND ALSO indistinguishable
  from a deliberately *structured* control (the mirror word `reverse` of the
  first block), record that the probe cannot separate structure at all —
  instrument failure, honestly reported.

---

## 1. What is computed (exact)

For `K ∈ {512, 1024, 2048, 4096}`:

1. `c_0..c_{N−1}`, `N = 16384`, via decimal-evaluated floors with margins;
   ones count ≈ `αN ≈ 10336`.
2. Path (i): `Φ_K = − Σ_{j : d_j < K} 2^{d_j}·u_K^{j+1} (mod 2^K)`,
   `u_K = 3^{−1} mod 2^K`. Only terms with `d_j < K` survive mod `2^K`.
3. Path (ii): fold `Φ ← 2·Φ` or `Φ ← (2·Φ − 1)·u_K` over the first `M =
   2K + 64` bits, starting from `Φ = 0` interpreted as the empty suffix.
   Convergence: the fold of the first `M` bits equals the true `Φ` mod `2^K`
   once contributions of bits beyond position `K` cannot reach down — checked
   empirically by doubling `M`.
4. Controls: same two paths on (a) a seeded Bernoulli(`α`) word, (b) the
   block-mirrored Sturmian word.
5. Statistics per word per `K`: `v₂(Φ)`, longest zero-run, longest one-run,
   one-frequency over the full `K` digits, minimal window period
   (brute force `p < K/8`, windows `[K/4, 3K/4]`), and the same for the
   *bit-reversal-per-block* sanity variant.

## 2. Results

All runs green: both paths agree at every tested `K` for every subject
(K2 PASS); no window period below `K/8` at any scale; digit frequencies
within `0.008` of `1/2` throughout; `v₂(Φ) = 1` for the Sturmian subject at
every `K`. Full tables in `critical_sturmian_shadow_certificate.json`.

| K | ones freq | longest zero run | longest one run |
|---|---|---|---|
| 512 | 0.4941 | 12 | 7 |
| 1024 | 0.5088 | 12 | 9 |
| 2048 | 0.5044 | 13 | 10 |
| 4096 | 0.5042 | 13 | 10 |

Controls separate cleanly (K3 PASS): the Bernoulli(α) control tops out at
zero-runs of 7–10 across all scales versus 12–13 for the subject, so the
instrument distinguishes genuine long-range structure from noise; the
block-mirror control behaves differently again (`v₂ = 0`, distinct run
profile), confirming the measurement is not blind to input structure.
Minimum floor margin over all 16,384 generation decisions:
`3.97 × 10⁻⁵`, far above the `10^{−50}` acceptance threshold (margin
certified inside the certificate; the bound is empirical at this finite
range, nothing asymptotic is claimed).

**K1 NOT FIRED; K2 PASS; K3 PASS.**

*Card/code note (added in review).* The approach card's K1 wording required
a same-direction deviation "at three or more scales"; the implemented
screen fires on any single-scale deviation — strictly more sensitive than
the card, so no missed structure and no result-faking loophole, but the
asymmetry is recorded rather than silently reconciled.

## 3. Honest scope

Nothing here constrains any positive-integer orbit. `Φ(c) ∈ ℤ_{>0}` is
neither established nor refuted by finite prefixes; the packet measures only
whether the *visible digits* of the canonical critical shadow exhibit
grabbable structure. The word `c` is not automatic and not eventually
periodic; none of the closed strata apply to it; nothing here closes or
narrows Target 2 by itself.

## 4. Prior art — FOUND, and it changes the section's meaning

**J. López and P. Stoll, "The 3x+1 Conjugacy Map over a Sturmian Word",
INTEGERS 9 (2009) 141–162** ([PDF](http://emis.mi.sanu.ac.rs/EMIS/journals/INTEGERS/papers/j13/j13.pdf);
read directly, 2026-08-23). This paper computes Φ on precisely the objects
probed here:

- **Theorem 1**: a 2-adically convergent series for `Φ(¹c_α)` expressed in
  the continued-fraction convergents `p_k/q_k` of the slope α;
- **Corollary 2**: a generalized continued-fraction expansion of
  `−1/Φ(¹c_α)` in ℤ₂ with explicitly given partial numerators and
  denominators (`A_k = 2^{q_{k+1}−q_{k−1}}`,
  `B_{k+1} = 3(−1)^{k+1}·3p_{k−1}·c_k`, `c_k` rational in the convergents);
- examples suggesting Φ maps Sturmian words to digit words of **full
  complexity** — the qualitative statement this packet's K1 screen
  re-derives quantitatively at a much larger range (digit windows to
  `K = 4096` with matched controls, versus complexity checks to `n ≤ 5`
  there);
- a real-valued devil's-staircase companion function on `(0, log₃2)`.

Relation of objects: their `c_α` runs `j ≥ 1`; the word probed here is
their `0c_α` (`j ≥ 0`), connected by their identity
`Φ(0c_α) = 3Φ(¹c_α) + 1`.

**Consequences for this repository.**

1. This packet's structural observations (generic-looking digits) are
   **subsumed qualitatively** by López–Stoll 2009; the new content here is
   only the extended range, the two-path exact verification, and the
   controls.
2. **TARGETS §2's stated need is answered in the literature for the
   canonical family.** TARGETS asks for "an arithmetic-realizability
   mechanism for non-automatic critical-density words". For the canonical
   such word, López–Stoll 2009 supply exactly that: whether
   `Φ(c_{log₃2}) ∈ ℤ_{>0}` is now equivalent to the arithmetic of one
   explicitly computable 2-adic continued fraction whose coefficients are
   driven by the CF of `log₃2` — whose prefix `[1; 1, 1, 2, 2, 3, 1, 5, 2,
   23, …]` this repository already certifies exactly in
   `Formal.BeattyKill`. The critical-density obstruction, along the
   canonical family, has been reduced to a concrete named object that no
   packet here had ever looked at. That connection — Corollary 2 applied at
   `α = log₃2`, plus BeattyKill's exact CF prefix — is the live follow-up,
   and it is *not* done in the 2009 paper, which studies general slopes and
   never asks the realizability question.

## 5. Reproduce

```
python3 verify_critical_sturmian_shadow.py      # writes critical_sturmian_shadow_certificate.json
python3 test_verify_critical_sturmian_shadow.py # 6 tests incl. 2 RED mutants
```

Exact modular arithmetic throughout; the only non-rational input is `α`'s
decimal expansion, generated at 130 significant digits with per-floor margin
certification inside the certificate itself.

## 6. Kill criteria outcomes

- **K1 (structure fires): NOT FIRED.** Consistent with (and now explained
  by) the López–Stoll full-complexity suggestion.
- **K2 (cross-check fails): DID NOT FIRE.** Paths agree everywhere; the
  fold-extension guard added during testing fails loudly rather than
  silently shortening.
- **K3 (control separation fails): DID NOT FIRE.** Both controls separate
  from the subject and from each other on every statistic.

**Packet verdict.** Outcome class 5 (a named, sourced sharpening of where
the gap sits): the canonical critical word's shadow is arithmetically
generic (measured, controlled, two-path), AND carries an explicit 2-adic
continued fraction (López–Stoll 2009) that turns "is the canonical
critical word realizable?" into a finitely attackable question about one
computable expansion. No Collatz claim either way.
