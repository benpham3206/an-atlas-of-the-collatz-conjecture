# Repository state

**Correction note, 2026-09-04.** Consolidated the root status around the
critical-density remainder, removed obsolete automatic/DFAO targets and
session estimates, and recorded the all-\(k\) complexity consequence.

**Audit note, 2026-12-08.** (1) Independent audit of López–Stoll (2021) §6
(`arXiv:2101.12747`, pp. 7–8, 28–29) identified an unbridged real-to-2-adic
transfer step (with an explicit counterexample to the intermediate claim on the
Collatz series); accordingly, items 5–7 below (strict upper density closure and
blanket automatic/morphic closure via López–Stoll) are **conditional** on a
repaired supercritical exclusion, while the drift wall (`liminf ≥ α`), Dubickas
(2009) Thm 5 / Corollary 4–7 complexity bounds, and all-slope Sturmian exclusion
remain unconditional. (2) Added two verified, López–Stoll-independent Lean 4
packets: [2026-12-08-odd-run-limit-law](contribution/packets/2026-12-08-odd-run-limit-law/)
(sign-sensitive one-sided exact odd-run limit law excluding a full-complexity
`p_q(k) = 2^k` critical family) and
[2026-12-08-critical-complexity-upgrade](contribution/packets/2026-12-08-critical-complexity-upgrade/)
(unconditional bounded-critical-discrepancy closure + `1 + 2κ` upgrade under
explicit critical lower density). (3) Kill criterion K-B3 fired on
[FORCING_QUESTION.md](FORCING_QUESTION.md) T-B (recorded in its 2026-12-08
appendix).

## Scope and verdict

This repository studies the fixed Terras map on ordinary positive integers and
its 2-adic conjugacy:

\[
T(n)=
\begin{cases}
n/2,&n\equiv0\pmod 2,\\
(3n+1)/2,&n\equiv1\pmod 2.
\end{cases}
\]

The Collatz conjecture is still open:

\[
\forall n\in\mathbb Z_{>0}\;\exists t\ge0:\;T^t(n)=1.
\]

No file in this repository contains a complete proof or a counterexample.

The only accepted disproofs are:

- a finite nontrivial positive cycle, verified by exact iteration; or
- one positive start and a proved infinite invariant showing that its orbit
  never enters a bounded set.

A finite search, a 2-adic state, a rational shadow, or a long trajectory is not
either certificate.

## Definitions

For \(q=(q_j)_{j\ge0}\in\{0,1\}^{\mathbb N}\), let
\(s_L=\sum_{j<L}q_j\), and let \(d_0<d_1<\cdots\) be the positions of its ones.
The Terras conjugacy is

\[
\Phi(q)=-\sum_{j\ge0}\frac{2^{d_j}}{3^{j+1}}\in\mathbb Z_2.
\]

Write \(\mathbb Q_{\rm odd}=\mathbb Q\cap\mathbb Z_2\), the rationals with odd
denominator, and \(\alpha=\log_3 2\). A word is realized by a positive integer
exactly when \(\Phi(q)\in\mathbb Z_{>0}\).

The factor complexity is
\[
p_q(k)=\#\{q_iq_{i+1}\cdots q_{i+k-1}:i\ge0\}.
\]

## Established mathematics

### Arithmetic and symbolic results

1. **Finite parity data.** Every binary word of length \(L\) is the parity
   transcript of one residue class modulo \(2^L\). Therefore no finite word is
   absent from all positive-integer transcripts. A conditional restriction on
   a least counterexample would need a separate proof.
   [PARTIAL_THEOREMS.md](contribution/proofs/PARTIAL_THEOREMS.md)

2. **Realizability.** The displayed \(\Phi\) criterion is necessary and
   sufficient. Eventually periodic words have decidable rational lifts and
   yield eventually periodic orbits.
   [PARTIAL_THEOREMS.md](contribution/proofs/PARTIAL_THEOREMS.md)

3. **Rational-state complexity.** If \(q\) is not eventually periodic and
   \(\Phi(q)\in\mathbb Q_{\rm odd}\), then
   \[
   \liminf_{k\to\infty}\frac{p_q(k)}k\ge
   \kappa:=\frac1{\log_2(3/2)}=1.7095112913\ldots .
   \]
   The proof is the equal-factor congruence, the height bound
   \(H_N<( |a|+d)(3/2)^N\) for \(\Phi(q)=a/d\), and monotonicity of \(p_q\).
   The self-contained statement and proof are in [REFEREE_NOTE.md](REFEREE_NOTE.md).

4. **Ones-cap refinement.** If \(q\) is not eventually periodic,
   \(\Phi(q)\in\mathbb Q_{\rm odd}\), and every length-\(\ell\) factor has at
   most \(\beta\ell+C\) ones with \(\beta>\alpha\), put
   \(g=\beta\log_2 3-1>0\). Then
   \[
   \liminf_{k\to\infty}\frac{p_q(k)}k\ge\frac1g
   =\frac{\alpha}{\beta-\alpha}.
   \]
   This is the all-\(k\) consequence of the proved unrolling estimate in the
   [Corollary 7 packet](contribution/packets/2026-08-01-corollary-7-proof/):
   choose the largest \(N\) for which its collision length \(k_N\le k\).
   At \(\beta=1\) it gives item 3.

5. **Critical-density reduction.** A divergent positive orbit must satisfy
   \[
   \liminf_{L\to\infty}\frac{s_L}{L}=\alpha.
   \]
   The lower side is the drift wall in
   [pointwise-drift-wall](contribution/packets/2026-07-22-pointwise-drift-wall/);
   the strict upper side is López–Stoll 2021,
   [arXiv:2101.12747](https://arxiv.org/abs/2101.12747).
   Thus frequency arguments leave one exact value, not a supercritical band.

6. **Automatic words.** Bell 2020 proves that the lower density of every
   automatic set is rational. López–Stoll force the lower density of a
   rational non-cyclic trajectory to equal the irrational \(\alpha\). Therefore
   no rational non-cyclic trajectory has an automatic parity word in any base.
   This closes every DFAO size and every uniform-morphism fixed-point target.
   [automatic-density-closure](contribution/packets/2026-08-01-automatic-density-closure/)

7. **Morphic words with a natural frequency.** Existing frequency results for
   morphic words make that frequency algebraic, so such a word cannot be the
   parity word of a rational non-cyclic trajectory at the transcendental value
   \(\alpha\). Non-uniform morphic words without a natural one-frequency remain
   open.

8. **Sturmian words.** Since \(p_q(k)=k+1\), item 3 excludes every Sturmian
   word from \(\mathbb Q_{\rm odd}\), including the characteristic word of
   slope \(\alpha\). The subcritical slopes were already covered by the drift
   wall; the exact critical slope is the only slope not already excluded by
   those density results.

### Finite and computational results

- No nontrivial positive cycle with at most 20 odd members was found by the
  exact two-phase scan. The result is dominated by Hercher's bound on local
  minima together with Bařina's \(2^{71}\) verification. It remains an
  arithmetic test oracle.
  [cycle packet](contribution/packets/2026-07-23-cycle-exclusion-extension/)

- A least counterexample has no contracting Syracuse prefix through
  \(h=10^6\) steps, with the explicit bound \(M(h)\) in the
  [contraction-onset packet](contribution/packets/2026-07-24-contraction-onset/).
  This is a quantitative refresh of Terras 1976 and Garner 1981, not a new
  infinite theorem.

- Fourier, plateau, resonance, and odometer packets contain exact recurrences
  and finite measurements. They do not prove a stronger density theorem and
  do not close the exceptional set. The latest chain measurements are in
  [streaming-depth-21](contribution/packets/2026-07-24-streaming-depth-21/) and
  [odometer-dominance](contribution/packets/2026-08-01-odometer-dominance/).

- The zero-sorry Lean tree under [formal/](formal/) checks finite Terras,
  collision, chain, Beatty, contraction-onset, cycle-checker, and tracking-time
  statements, plus (added 2026-12-08) the full integer-scaled rational-cut
  `liminf` complexity obstructions (`Formal/RationalComplexity.lean`: Corollaries
  4–7, Sturmian exclusion, `2^b ≠ 3^a`, rational shadows), Fold Operator
  Lemma 2 (`Formal/FoldCounting.lean`: `B_w(t) = e_b Q^{t-1} h`, slope unique
  factorization, sibling no-merge), the sign-sensitive one-sided exact odd-run
  limit law (`Formal/OddRunLimitLaw.lean`), and the bounded-critical-discrepancy
  closure plus `1 + 2κ` critical-endpoint complexity upgrades
  (`Formal/CriticalComplexity.lean`). It does not formalize the full Collatz
  conjecture, the 2-adic realizability theorem, or the geometric affine-conjugacy
  bridge. Scope is recorded in [formal/README.md](formal/README.md).

### Fold result and review boundary

The exact counting-law computation covers all 2,046 residue classes through
depth 10 and gives 85 distinct count laws. The written counting lemma is
[LEMMA2_PROOF.md](contribution/proofs/LEMMA2_PROOF.md).

The stronger geometric statement, "distinct-depth folds are not affinely
conjugate," requires the bridge from affine conjugacy to the counted invariant.
That bridge is under independent review. Until that review is complete, treat
the counting law and its exact screen as verified, and the geometric
non-conjugacy statement as provisional.

## Necessary shape of a divergent counterexample

If \(n>0\) diverges, its parity word \(q\) must be aperiodic, satisfy
\(\Phi(q)=n\), and obey

\[
\liminf s_L/L=\alpha,\qquad
\liminf p_q(k)/k\ge\kappa.
\]

It cannot be automatic in any base. If a factorwise ones-cap with
\(\beta>\alpha\) applies, it also obeys
\(\liminf p_q(k)/k\ge\alpha/(\beta-\alpha)\). Bounded critical
discrepancy gives the stronger full-entropy conclusion in the landmark
packet, but no general critical discrepancy bound is known.

These are necessary conditions. They do not imply divergence or rule it out.

## Remaining implications

The universal proof still needs both parts:

1. **Cycle branch.** Exclude every nontrivial positive cycle, using a global
   theorem or a complete finite certificate for a counterexample.
2. **Divergence branch.** Exclude every positive integer orbit that never
   reaches a bounded set.

The live mathematical gaps are:

- **Critical non-automatic realizability.** Prove that no aperiodic
  \(q\notin\) the automatic classes with
  \(\Phi(q)\in\mathbb Z_{>0}\) can have
  \(\liminf s_L/L=\alpha\). The complexity lower bound is compatible with
  high complexity and therefore does not close this set.

- **Amplification.** Prove that one divergent positive orbit produces a
  positive-logarithmic-density family of divergent or exceptional starts,
  then combine that family with Tao's almost-all result. The inverse/cylinder
  implementations are blocked by the missing implication of permanence past
  the handoff state.
  [amplification no-go](contribution/packets/2026-08-01-amplification-cylinder-nogo/)

- **Non-uniform morphic remainder.** Exclude morphic parity words whose natural
  one-frequency does not exist, or state a sharper critical-specific theorem.

- **Fold bridge review.** Determine whether the counted first-return invariant
  really is preserved under the claimed affine conjugacies. No geometric
  theorem should be treated as final before this check.

Operational work, such as a formal-conjectures port, can preserve and expose
the proved finite statements but does not reduce these gaps by itself.

## Closed or retired routes

- all automatic and uniform-morphic transcript targets;
- all strict frequency regimes \(<\alpha\) and \(>\alpha\);
- every Sturmian transcript, including the critical slope;
- finite forbidden parity patterns;
- rational-shadow and 2-adic-state substitutions for positive integers;
- cycle searches beyond the literature-dominated window;
- extending contraction onset to an infinite statement;
- phase-blind plateau propagation;
- using finite floating-point fits as asymptotic evidence;
- treating generalized Collatz undecidability as a theorem about the fixed
  \(3n+1\) map.

## Reproduction

Docs-only consolidation requires no new test suite. The cheapest mathematical
checks for this status are:

~~~text
python3 contribution/packets/2026-07-22-landmark-pointwise/verify_rational_complexity_finite.py
python3 contribution/packets/2026-08-01-corollary-7-proof/verify_corollary_7.py
python3 -m pytest contribution/packets/2026-08-01-corollary-7-proof/test_verify_corollary_7.py -q
cd formal && lake build
~~~

These checks validate computations and formal statements; they do not validate
novelty or the missing global implications.

## Primary sources

- Terras 1976, [Acta Arithmetica 30](https://www.impan.pl/en/publishing-house/journals-and-series/acta-arithmetica/all/30/3/101028/a-stopping-time-problem-on-the-positive-integers)
- Bernstein–Lagarias 1996, [Canad. J. Math. 48](https://doi.org/10.4153/CJM-1996-060-x)
- López–Stoll 2021, [arXiv:2101.12747](https://arxiv.org/abs/2101.12747)
- Bell 2020, [doi:10.5802/jtnb.1135](https://doi.org/10.5802/jtnb.1135)
- Tao 2019, [arXiv:1909.03562](https://arxiv.org/abs/1909.03562)
- Hercher 2023, [arXiv:2201.00406](https://arxiv.org/abs/2201.00406)
- Bařina 2025, [doi:10.1007/s11227-025-07337-0](https://doi.org/10.1007/s11227-025-07337-0)
