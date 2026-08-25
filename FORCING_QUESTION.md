# The forcing question: preregistered formulations

**Date.** 2026-08-24. **Status.** Targets file, TARGETS-grade: statements,
witnesses, composition maps, kill criteria. Strategy and problem-setting:
no result herein is evidence for any claim about Collatz. Frozen before any
model swing (see §5).

## 0. The gap, restated once

Let `q` be the parity word of a divergent **positive-integer** orbit (so
`Φ(q) ∈ ℤ_{>0}`, non-eventually-periodic), `s_L` the ones-count of its
length-`L` prefix, `α = log₃2`. López–Stoll 2021 close `liminf s_L/L > α`;
Monks–Yazinski / the drift wall close `< α`. What survives is `= α` exactly,
and every frequency-side instrument is vacuous there by construction.

The remaining question: does critical-density divergence force `q` toward
balance? Balance (bounded discrepancy of ones-counts across
equal-length factors) is the property the entire Sturmian/Christoffel
machinery consumes. Three independent threads converge here: this repo's
eversion audit (`exploratory/eversion-probe/RESULTS.md`), the
Christoffel-extremality paper (arXiv:2607.24844, whose optimizer needs
finite words at hard density), and López–Stoll's own proof technique
(§1 below). Formulations T-A..T-D are the distinct precise versions, ranked
by distance to existing proved machinery.

## T-A. Reference-deviation (López–Stoll-native)

**Statement.** Let `h_ℓ(q)` be the height (ones-count) of the length-`ℓ`
prefix of `q`, and let `h̄_ℓ(α)` be the height function of the lower
characteristic Sturmian word `c_α` at slope `α` (computable in closed form
via Christoffel factor means; LS 2021 §§11–12, Lemmas 41–51). Define the
reference deviation `D_L(q) = sup_{ℓ ≤ L} |h_ℓ(q) − h̄_ℓ(α)|`.

Conjecture T-A: for the parity word of every divergent positive orbit,
`D_L(q) = o(L)`.

**Why this one first.** LS's own squeeze proof works by comparing `h_ℓ`
against exactly this reference (their Lemma 52 uses "the relative height of
the prefix over the Sturmian word"); their Theorem 1 is what survives when
the deviation is allowed to be large. Any nontrivial bound on `D_L`
strengthens their squeeze toward the `= α` boundary using their own
machinery unchanged. Shortest distance to proved work; lowest risk.

**Accepted witness.** A proof (exact, positive-integer domain, realizability
condition retained) that `D_L(q)/L → 0`, OR an exact conditional theorem
stating precisely which additional property of `q` would give it, with the
property named and located.

**Kill criteria (pre-registered).**
- K-A1: If the only available proof route requires `q` to have bounded
  discrepancy outright (i.e., presupposes the conclusion at factor level),
  abandon: circular.
- K-A2: If `D_L = o(L)` provably contradicts LS Theorem 1's sharpness
  (i.e., would re-close `> α` cases they leave open), the formulation is
  misstated: fix before proceeding, record the fix here.
- K-A3: If after a completed attempt the best achievable statement is
  measurement-only (computed `D_L` for candidate words), demote to an
  exploratory probe and say so; do not dress it as progress.

**Cost.** Days, not weeks. Reuses LS §§11–12 verbatim.

## T-B. Long balanced windows (finitary; feeds the 2026 optimizer)

**Statement.** For every `ε > 0` and every divergent-positive-orbit parity
word `q`, there exist arbitrarily long contiguous factors `W` of `q` with
`|ones(W) − α·|W|| ≤ ε·|W|` AND additionally factors with discrepancy
`o(|W|)` at unbounded lengths: divergence forces arbitrarily long
windows that look like finite Sturmian pieces to any fixed tolerance.

**Why.** Fernández–Ibáñez (arXiv:2607.24844) optimize exactly over finite
words of fixed length and exact density; their maximizer is the Christoffel
word. Our eversion audit shows the bridge carries only such finite/balanced
cargo. T-B is the missing transfer lemma in its weakest useful form: it does
not force `q` to be balanced, only to *contain* balanced stretches (enough
to run finite-optimization arguments locally, with a suboptimality tax:
their Thm 8.1 shows the extremal pattern cannot realize; a real object must
pay).

**Composition map.** T-B + a slack-tolerant version of their uniqueness
theorem + the realizability criterion ⇒ constraints on which windows a
critical-divergent word may contain. Partial wins are real theorems even if
they close no stratum.

**Kill criteria.**
- K-B1: If the windows statement follows trivially from density convergence
  alone (prefix-level), it is vacuous: the formulation lives or dies at the
  FACTOR level (windows anywhere, not just prefixes). Restate if confused.
- K-B2: If a slack-tolerant transfer lemma cannot be stated without losing
  positive-integer realizability, record the loss (HAIL_MARY practice 1a.3)
  and stop.
- K-B3: Ergodic-model heuristic ("random α-dense words contain balanced
  windows anyway") killing the novelty: check FIRST against the Bernoulli(α)
  control before building. If typical critical-density words satisfy T-B,
  the theorem says nothing about Collatz: demote.

**Cost.** Weeks. The control check (K-B3) is a half-day and gates everything.

## T-C. Abelian rigidity (⚠ headwind inside this repo)

**Statement.** Classical: Coven–Hedlund 1973: an aperiodic binary word
with eventually-constant abelian complexity `= 2` is Sturmian; Morse–Hedlund
then gives factor complexity `k+1`. Naive target: "critical-divergent `q`
has bounded abelian complexity", which, composed with Cor 5, closes the
stratum.

**The headwind.** This repo's own Corollary 6 (landmark-pointwise packet)
proves: aperiodic `q` with `Φ(q) ∈ ℚ_odd` and bounded discrepancy `≤ D`
forces `limsup p_q(k)/k ≥ 1/g` where `g = β·log₂3 − 1 < 0.585`, i.e.
superlinear factor complexity. Bounded abelian complexity does NOT imply
Sturmian complexity unless the abelian complexity is eventually exactly 2
(Coven–Hedlund needs the minimal value). So T-C splits:

- T-C1 (strong, likely false-compatible): abelian complexity of `q` is
  eventually `2`. Composes cleanly with Cor 5 ⇒ closure. Odds: very low;
  this asks a divergent orbit to carry maximal regularity.
- T-C2 (weaker version): name the missing lemma ("binary aperiodic words
  with abelian complexity bounded by `C` have factor complexity
  `≤ c_C · k` with `c_C < 1/g` for small `C`") and determine the true
  constants (what is known: abelian complexity `C` bounds factor
  complexity only quadratically in general; linear-with-small-constant is
  **open**). If T-C2's lemma holds for some `C`, then Cor 6 turns bounded
  abelian complexity into a contradiction by itself, with no Cor 5 needed.

**Witness.** T-C2's missing lemma proved or refuted (a refutation is also a
result: exhibit aperiodic words with abelian complexity `≤ C` and
`limsup p(k)/k ≥ 1/g`: pure combinatorics, no Collatz content, publishable
on its own).

**Kill criteria.**
- K-C1: If the missing lemma's truth would contradict known examples of
  high-complexity low-abelian-complexity words in the literature, stop and
  record the counterexample source.
- K-C2: Never spend repo effort proving T-C1 directly; it is dominated by
  T-A (anything proving T-C1 proves more than T-A asks).

**Cost.** The combinatorics lemma alone: days-weeks, clean, model-friendly.

## T-D. Recurrence companion

**Statement.** Uniform recurrence + asymptotic balance together force linear
factor complexity (classical line of results; cf. factor-balanced literature
arXiv:2602.03746). Divergence does not imply recurrence. Conjecture T-D:
the parity word of a divergent positive orbit is uniformly recurrent, OR
prove that NON-recurrence is already exclusion-grade (a divergent orbit
whose parity word lacks recurrence: does that contradict amplification-side
results?).

**Why last.** Highest uncertainty about what is even true; listed so the
swing does not silently assume recurrence. If T-D's first half fails, the
forcing programme must live entirely on T-A/T-B/T-C.

**Kill criteria.** K-D1: if neither half is statable without an unproved
structural hypothesis beyond realizability, mark the whole formulation
blocked and revisit only after T-A lands.

**Cost.** Scoping only; no build scheduled.

## 1. What does NOT count (anti-goals)

- Any statement about generalized maps, 2-adic states, or odd-denominator
  rationals without a proved reduction preserving positive integers.
- Density-only conclusions (vacuous at `α` by construction).
- "Structure observed in computed candidates" without a theorem: the
  Bernoulli control (K-B3) exists precisely because generic critical-density
  words look structured to human eyes.
- Re-derivations of Cor 5's Sturmian kill under a new name.

## 2. Composition table (why each formulation matters)

| Prove | Composes with | Yields |
|---|---|---|
| T-A | LS Lemma 52 machinery | strengthened squeeze; likely `≠ α` oscillation forced |
| T-B | Fernández–Ibáñez optimizer + slack-transfer | local exclusion around Christoffel windows |
| T-C2 lemma | Cor 6 (this repo) | bounded abelian complexity contradicts Cor 6 ⇒ new stratum closed |
| T-C1 | Cor 5 | direct closure (dominated by T-A; do not chase directly) |
| T-D half 1 | classical balance-recurrence theory | linear complexity ⇒ Cor 7 pressure kill |

## 3. Order of attack

T-A (days, reuses proved machinery) → K-B3 control check for T-B (half-day
gate) → T-B proper or T-C2 lemma depending on outcome → T-D scoping only.
Any formulation failing its kill criteria is recorded as failed HERE, with
date and reason, before the next one starts.

## 4. Relation to TARGETS.md

This file decomposes the symbolic-gap endgame inside Target 2's surviving
stratum. TARGETS.md ranks by importance-if-it-lands; this file orders by
cost-and-reuse. They agree on the destination; they are not duplicates.

## 5. Preregistration clause

These formulations were frozen 2026-08-24, before any dedicated model swing
at them (meta/CAPABILITY_CURVE_STRATEGY.md move 2). Amendments append a
dated section; silent edits void the preregistration. The P1 prediction of
the capability memo (a frontier agent resolves or refutes ≥1 formulation
from this file alone by 2027-01) tests THIS FILE, not just the models.

## 6. Sources

López–Stoll arXiv:2101.12747 §§11–13 (Sturmian reference machinery, Lemma 52);
Morse–Hedlund 1938/1940; Coven–Hedlund 1973 (abelian characterization);
arXiv:2607.24844v1 (Christoffel optimality, read 2026-08-24);
arXiv:2602.03746 (factor-balancedness, bounded-partial-quotients scope);
arXiv:2509.05812 (k-balanced frequencies). Repo: landmark-pointwise packet
Cor 6 + Cor 7; pointwise-drift-wall packet §6; eversion-probe RESULTS.md.
Last checked: 2026-08-24.

---

## Appendix 2026-08-24: style pass

A repo-wide style pass (Grok, 2026-08-24) touched this file's prose:
em dashes to colons/parentheses, one heading reformatted. Formulations
T-A..T-D, kill criteria, witnesses, and the preregistration clause are
content-identical (verified by diff review before commit). Recorded here
per §5; the registration stands.
