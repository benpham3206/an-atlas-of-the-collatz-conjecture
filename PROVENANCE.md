# Provenance

Per-packet record of who directed the work, which model executed it, what
independent check was run, and over which commits. Roles are defined in
[`CONTRIBUTORS.md`](CONTRIBUTORS.md).

**Why this file exists.** The repository is model-executed. An external reader
cannot weigh a claim without knowing which mechanical guarantee stands behind
it. "Verified" here always means a named check that was actually run, never a
reassurance.

## Verification vocabulary

Use these terms exactly. Anything else is not a verification claim.

| Term | Means |
|---|---|
| `exact` | every acceptance decision is integer or `Fraction` arithmetic; no float on the certificate path |
| `independent re-implementation` | a second computation of the same quantity sharing only input bits with the first: a different algorithm, not a re-run |
| `second model` | a different model family re-derived the formula or audited the packet |
| `machine-checked` | Lean 4 build with `#print axioms`; `sorryAx` absent from the build log |
| `measurement` | float64 output; never a premise for any later claim |
| `cited` | a classical result used as input, not proved here |

## Packet record

| Packet | Direction | Executed by | Independent check | Commits |
|---|---|---|---|---|
| `proofs/` (initial fold construction, Terras calculus, realizability note) | Ben Pham | Claude Fable 5 | later independent screen by GPT-5.6 Sol / Codex; see the next row | pre-`8861f9e` |
| `reports/VERIFICATION.md`, `reports/screen_k10_results.md`, `proofs/LEMMA2_PROOF.md` | Ben Pham | GPT-5.6 Sol (OpenAI / Codex) | independent re-implementation: 510/510 classes through k ≤ 8; extension to 2,046 classes through k ≤ 10; corrected first-return formula matched 196/196 direct terms | pre-`8861f9e` |
| `proofs/FORMALIZATION.md`, `proofs/PARTIAL_THEOREMS.md`, `proofs/FENCE.md`, `proofs/LIFT_COCYCLE.md` | Ben Pham | GPT-5.6 Sol (OpenAI / Codex) | exact: quotient recurrence and modular-series lift paths agree; exhaustive direct Terras check for all words through length 10 and positive integers 1–1,000 | pre-`8861f9e` |
| `proofs/PRIMITIVE_UNIFORM_OBSTRUCTION.md` | Ben Pham | GPT-5.6 Sol (OpenAI / Codex) | exact matrix and inequality certificates; primitivity checked by a separate predicate | `d413439` |
| `proofs/EXACT_COUNTEREXAMPLE_SEARCH.md` and its verifier | Ben Pham | Grok Build (initial implementation); GPT-5.6 Sol / Codex (proof, correction, integration, independent re-implementation) | exact: 44,558,430 ordered valuation words and 2,578,829 cyclic classes through m ≤ 18; separate combinations enumerator found zero nontrivial cycles | `d413439` |
| `proofs/RATIONAL_IRRATIONAL_SHADOW.md` and its verifier | Ben Pham | GPT-5.6 Sol (OpenAI / Codex) | exact affine identity, direct rational iteration, and modular-series agreement for every word through length 9 | `d413439` |
| `COLLATZ_ONE_PAGE.md` (initial research brief) | Ben Pham | GPT-5.6 Sol (OpenAI / Codex) | none (documentation only; source links and file references checked) | `d413439` |
| `2026-07-22-landmark-pointwise` | Ben Pham | Claude Fable 5 | DGG counterexample certificate independently verified | pre-`8861f9e` |
| `2026-07-22-automatic-transcript-rigidity` | Ben Pham | Claude Fable 5 | exact `Fraction` eigenvectors; Φ-engine cross-checked against true orbits mod 2⁶⁴ | pre-`8861f9e` |
| `2026-07-22` analytic packets (drift wall, Fourier, plateau, structure–randomness) | Ben Pham | Claude Fable 5 | exact controls per packet; all disclaim beating Tao | pre-`8861f9e` |
| `2026-07-23-cycle-exclusion-extension` | Ben Pham | Kimi (Moonshot AI) | independent re-implementation: dual enumerators (recursive fence enumerator vs separately coded iterative enumerator), per-pair counts match binom(K−1, m−1) in both phases; m ≤ 18 regression against fence results | `eb81928` |
| `2026-07-23-plateau-drift-test` | Ben Pham | Kimi (Moonshot AI) | 93 regression checks against predecessor certificates (bit-gated); C kernel vs dense numpy FFT cross-validated to 9.7 × 10⁻¹⁷ on all units, n ≤ 15 (independent re-implementation); exact BSGS chain certification | `6541c48` |
| `2026-07-24-streaming-depth-21` | Ben Pham | Claude Fable 5 | bit-identity against the n = 18 and n = 20 certificates | `be1b001` |
| `formal/` Lean certificates (initial: TerrasBijection, TwoBranchFamily, Pigeonhole) | Ben Pham | Kimi (Moonshot AI) | machine-checked: `lake build` + `#print axioms`, `sorryAx` absent | `eb81928` |
| `formal/` Lean certificates (later expansion to 16 declarations) | Ben Pham | Claude Fable 5 | `lake build` + `#print axioms` on all 16 public declarations | `a9aba08`, `c1aa86c` |
| `2026-07-24-supercritical-automatic-closure` | Ben Pham | Claude Opus 5 | exact factor sets cross-checked against brute-force prefix enumeration; two independent Φ engines (lift cocycle vs modular series) agreeing on 2 000 orbits | `c1aa86c` |
| `2026-07-24-contraction-onset` | Ben Pham | Claude Opus 5 | Lemma 1 checked on 9 998 observed first descents; cocycle identity on 600 000 instances; `M(h)` recomputed to 10⁶ in a separate run | `ae60d4a` |
| `TARGETS.md`, target-3 saturation probe | Ben Pham | Claude Opus 5 | probe reuses the packet's exact factor-language machinery; result contradicted the author's own prior estimate and is recorded as such | `f1e26e7`, `e29eb09` |
| `test_f2.py` cylinder-check rewrite | Ben Pham | Claude Opus 5 | new predicate compared against the old one on 4 000 random families, 3 255 containing a genuine overlap | `9353bdf` |
| Attribution layer, `COUNTEREXAMPLE_SHAPE.md`, `meta/` | Ben Pham | Claude Opus 5 | four independent subagents: literature transfer, Bayesian audit, GEB audit, code-quality skill | this commit |
| Docs/meta layer: `STATE.md` creation, README literature refs (Tao structure-and-randomness) + packet indexing, `exploratory/shadow-barrier/` integration (rerun byte-identical), `exploratory/compression-framework-notes.md`, formal-conjectures scouting | Ben Pham | Kimi (Moonshot AI) | none (documentation only; the shadow-barrier rerun is recorded in that packet's own PROVENANCE.md) | `c4cdc39`, `6541c48`, `eb81928`, `80cab83` |

## External inputs consumed, not proved

| Result | Source | Used by |
|---|---|---|
| every `n < 2^71` reaches 1 | Bařina 2025 | contraction-onset corollary |
| no nontrivial cycle with ≤ 91 local minima | Hercher 2023 | every cycle-branch bound |
| almost all orbits attain almost bounded values | Tao 2019/2022 | the amplification target |
| parity words ↔ residues mod 2^L | Terras 1976 | everything |
| 2-adic conjugacy to the shift | Bernstein–Lagarias 1996 | the realizability wall |
| uniform frequencies of primitive substitutions | Queffélec; Allouche–Shallit §8.4 | the ρ-variant of the supercritical closure |
| rationality of automatic letter frequencies | Cobham 1972 | rigidity packet Lemma B |

## Known provenance defects

Recorded rather than quietly fixed, because a claim-sensitive project should
show its corrections.

1. **The "2-automatic" label is too broad.** The rigidity packet enumerates
   uniform morphisms of length ℓ ≤ 4 on two letters and calls the whole sweep
   2-automatic. For ℓ = 3 those fixed points are 3-automatic, and by Cobham's
   1969 theorem not 2-automatic unless eventually periodic. The *exclusions*
   are unaffected (Corollaries 4 and 7 need aperiodicity, `Φ(q) ∈ ℚ_odd` and a
   complexity bound, never automaticity), but the class label needs repair in
   that packet and in the headline phrase "99 of 109 supercritical 2-automatic
   survivors".
2. **ΔAIC was reported as model-selection evidence.** `ΔAIC = N·ln(SSR ratio)`
   identically, so the number was the residual ratio written as a likelihood,
   over 16 highly correlated points from a deterministic computation with no
   sampling noise. `STATE.md` now reports the SSR ratio and the caveat.
   Corrected this commit.
3. **`STATE.md` dates drifted**: it was headed 2026-07-23 while carrying
   2026-07-24 results.
4. **Priority search run 2026-07-25: two headline results retired.** See
   [`PRIORITY.md`](PRIORITY.md). The supercritical exclusion is subsumed by
   López–Stoll 2021; the contraction-onset bound is a refresh of Terras 1976 /
   Garner 1981. The factor-complexity lower bound (κ = 1.7095…) is the one
   result nothing was found against, and it is provisional. All other packets
   remain unsearched.
   *(Annotation 2026-12-21: that search missed Dubickas 2009, which has the bound for
   positive integer orbits that tend to infinity. See the notes at the top of `PRIORITY.md`.)*
5. **Executor misattribution, corrected 2026-08-01.** The
   `2026-07-23-plateau-drift-test` and `2026-07-23-cycle-exclusion-extension`
   packets, the initial `formal/` Lean certificates (`eb81928`), and the
   docs/meta layer of the same day were executed by Kimi (Moonshot AI), not
   by Claude Fable 5 / Codex as the table first recorded. Direction and
   acceptance were Ben Pham's in all cases; the independent checks named in
   the corrected rows were actually run and are unchanged.
6. **OpenAI executor under-attribution, corrected 2026-08-01.** The original
   `proofs/` row combined Claude Fable 5's initial fold construction with
   GPT-5.6 Sol / Codex's independent screen, corrected first-return formula,
   general Lemma 2 proof, lift oracle, and fence formalization. It also omitted
   the role split for the exact cycle search: Grok Build supplied the initial
   implementation; Codex supplied the proof, correction, integration, and
   independent combinations-based enumerator. The corrected rows separate
   these roles. The mathematical claims and named checks are unchanged.

## Rule for future packets

A packet is not complete until it appears in this table with a named
independent check. "Ran the verifier twice" is not a check. If no independent
check exists, write `none`. A named gap is auditable; an implied check is
not.


## 2026-07-25 (afternoon): dimension, referee note, instrument hunt

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `contribution/code/dimension_bracket.py` | Ben Pham | Claude Opus 5 | float64 control asserted inside the exact bracket; bounds certified by integer comparison |
| `REFEREE_NOTE.md` | Ben Pham | Claude Opus 5 (subagent) | found two errors in the source material; both corrected at source |
| `TARGETS.md` instrument-hunt section | Ben Pham | Claude Opus 5 (subagent) | Heinis probe tested and rejected against the certificate |
| shadow-barrier kill | Ben Pham | Claude Opus 5 (subagent) | Theorem 1 and (7) re-derived on all 8,190 words through L=12 |

Corrections made to previously committed work: the "strictly more information"
claim (false, in `PRIORITY.md` and `COLLATZ_ONE_PAGE.md`) and the unproved
status of Corollary 7 (flagged in the landmark memo on that day; **proved
2026-08-01**; see below).

## 2026-08-01: Corollary 7 proof

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `packets/2026-08-01-corollary-7-proof/` | Ben Pham | Grok Build | exact unrolling identity vs recursive orbit (200 trials); independent Green reimplementation (200 trials); ones-cap growth bound on real orbits (450 accepts); rate algebra + α-boundary by integer comparison `3^a ? 2^b` |

Closes the 2026-07-25 proof gap. Does **not** restore novelty of the
supercritical-automatic-closure kills (still subsumed by López–Stoll 2021).
Does **not** prove or disprove Collatz.

## 2026-08-01: chain exponent law

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `packets/2026-08-01-chain-exponent-law/` | Ben Pham | Kimi (Moonshot AI) | exact `Fraction` LP for Beatty infeasibility; exact Sturmian-balance enumeration; CF of log₂3 by exact integer arithmetic; chain recursion cross-validated against three independent certificates (k(n) exact at 16 layers, M_n to 7.5 × 10⁻¹⁴) | `d1dc067` |

Kills the Beatty/rotation hypothesis for the chain peak exponent exactly
(all three pre-registered criteria fire) and replaces it with an exact
closed chain recursion (odometer with Δk ∈ {1,2}). Records chain closure
and a = 1 dominance as theorem candidates. Does **not** prove or disprove
Collatz.

## 2026-08-01: formal expansion + odometer dominance (measurement)

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `formal/Formal/{ChainClosure,BeattyKill,ContractionOnset,CycleExclusion}.lean` | Ben Pham | Kimi (Moonshot AI) subagents; salvage/close by Grok Build | `lake build` green (v4.31.0); `#print axioms` on public theorems: classical triple only, **no `sorryAx`**; scopes: cycle kernel m ≤ 4; contraction onset numeric h ≤ 10⁶ table remains Python; odometer open as documented `Prop` in ChainClosure |
| `packets/2026-08-01-odometer-dominance/` | Ben Pham | Kimi (Moonshot AI) | slim-v1 certificate: 1000 layers, kill criteria unfired; cert k(n) match n=6..21; structural tests `python3 test_odometer_dominance.py` (19/19, no mpmath required); live mpmath recompute optional |

Formal modules machine-check integer content of named packet theorems; they
do **not** re-prove external computational bounds (m ≤ 20 cycles, h ≤ 10⁶
M(h) max, Bařina 2^71). Odometer packet is **measurement only**: no new
theorem. Does **not** prove or disprove Collatz.


## 2026-08-23: Theorem A formalization + verifier hardening + meta/AI_ADVANCES

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `formal/Formal/TrackingTime.lean` (Theorem A + Corollary A1 of the nogo packet: tracking_identity, shared_prefix, handoff_differs, supercritical_floor) | Ben Pham | ox-alpha (Hermes agent session) | `lake build` green (v4.31.0); `#print axioms`: `[propext, Quot.sound]` only on all four public theorems, no `sorryAx`, no choice; separate exact-arithmetic replay of all four claims over 20,000 randomized triples + 460 supercritical cases + packet instance (y=27, L=20), zero mismatches |
| `contribution/packets/2026-07-22-plateau-escape-weight/verify_plateau_escape_weight.py` (+16 lines) | Ben Pham | ox-alpha | canonicalization changes no stored value (certificate byte-identical to HEAD after rerun); readback guard exercised by every run incl. packet test file; root cause of 2026-08-21 cert drift recorded in-session |
| `meta/AI_ADVANCES.md`, `meta/README.md` row | Ben Pham | ox-alpha | primary sources [P] read directly (ten-proofs, walkthroughs, cdc_prompt, arXiv:2608.13637, alpo.ge/s6.pdf); Jacobian counterexample re-implemented from scratch in exact rational arithmetic and confirmed (det ≡ −2, three-point collision) after one transcription bug caught by the replay itself |

Does **not** prove or disprove Collatz.

## 2026-08-23: critical-sturmian-shadow packet

| Artifact | Direction | Executed by | Independent check |
|---|---|---|---|
| `packets/2026-08-23-critical-sturmian-shadow/` | Ben Pham | ox-alpha | two independent exact paths agree at every tested K (defining series vs Thm-2 recurrence fold); margin-certified word generation; Bernoulli control + block-mirror control separate on every statistic; 6-test suite incl. 2 RED mutants green; prior-art pass found the qualitative claim subsumed by Lopez-Stoll INTEGERS 9 (2009), recorded as such |

Measurement only. Does **not** prove or disprove Collatz.
