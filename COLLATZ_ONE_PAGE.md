# Collatz: current mathematical handoff

**Correction note, 2026-09-04.** Replaced the former session brief with a
short statement of the map, proved constraints, exact remaining gap, and live
implications. Automatic and DFAO targets are closed.

## Map and resolution contract

\[
T(n)=
\begin{cases}
n/2,&n\text{ even},\\
(3n+1)/2,&n\text{ odd}.
\end{cases}
\qquad n\in\mathbb Z_{>0}.
\]

The conjecture is
\[
\forall n\ge1\;\exists t\ge0:\;T^t(n)=1.
\]

A disproof has one of two forms:

1. a finite nontrivial positive cycle, closed by exact iteration; or
2. one positive start with a proved infinite invariant showing that its orbit
   never enters a bounded set.

The 2-adic conjugacy and a finite computation are tools. Neither is a
counterexample certificate.

## Notation

For \(q\in\{0,1\}^{\mathbb N}\), let \(d_0<d_1<\cdots\) be the one positions,
\(s_L=\sum_{j<L}q_j\), and
\[
\Phi(q)=-\sum_{j\ge0}\frac{2^{d_j}}{3^{j+1}}\in\mathbb Z_2.
\]

Write
\[
\mathbb Q_{\rm odd}=\mathbb Q\cap\mathbb Z_2,\qquad
\alpha=\log_3 2,\qquad
p_q(k)=\#\{\text{distinct length-}k\text{ factors of }q\}.
\]

The exact realizability criterion is
\[
q\text{ is the transcript of }n\in\mathbb Z_{>0}
\iff \Phi(q)\in\mathbb Z_{>0}.
\]
It is proved in [PARTIAL_THEOREMS.md](contribution/proofs/PARTIAL_THEOREMS.md).

## Proved constraints

Every finite binary parity word occurs in one residue class modulo \(2^L\).
Eventually periodic words have decidable rational lifts and eventually periodic
orbits. These facts rule out finite-pattern and eventually-periodic routes.

If \(q\) is aperiodic and \(\Phi(q)\in\mathbb Q_{\rm odd}\), then
\[
\liminf_{k\to\infty}\frac{p_q(k)}k
\ge
\kappa:=\frac1{\log_2(3/2)}
=1.7095112913\ldots .
\tag{1}
\]
For \(\Phi(q)=a/d\), the proof uses the integer recursion
\[
y_{j+1}=\frac{3^{q_j}y_j+dq_j}{2},\qquad y_0=a,
\]
the implication
\[
\text{equal length-}k\text{ factors}\implies y_i\equiv y_j\pmod{2^k},
\]
and the growth bound
\[
H_N:=\max_{j\le N}|y_j|<( |a|+d)(3/2)^N.
\]
The all-\(k\) passage uses monotonicity of \(p_q\). Full proof:
[REFEREE_NOTE.md](REFEREE_NOTE.md).

If every length-\(\ell\) factor has at most \(\beta\ell+C\) ones, with
\(\beta>\alpha\), then
\[
\liminf_{k\to\infty}\frac{p_q(k)}k
\ge\frac{1}{\beta\log_2 3-1}
=\frac{\alpha}{\beta-\alpha}.
\tag{2}
\]
This is the same collision argument applied to the exact unrolling estimate in
the [Corollary 7 packet](contribution/packets/2026-08-01-corollary-7-proof/).

For a divergent positive orbit, prior work and the pointwise drift wall give
\[
\liminf_{L\to\infty}\frac{s_L}{L}=\alpha.
\tag{3}
\]
The strict lower side is closed by the drift wall in
[pointwise-drift-wall](contribution/packets/2026-07-22-pointwise-drift-wall/).
The strict upper side is López–Stoll 2021,
[arXiv:2101.12747](https://arxiv.org/abs/2101.12747).

Bell's rational lower-density theorem for automatic sets, combined with
López–Stoll, gives:

\[
\text{no rational non-cyclic trajectory has an automatic parity word in any base}.
\tag{4}
\]

Thus all DFAO and uniform-morphism fixed-point targets are closed. A morphic
word with an existing natural one-frequency is also closed; the
non-uniform/no-natural-frequency remainder is open.

Since a Sturmian word has \(p_q(k)=k+1\), (1) excludes every Sturmian transcript,
including the characteristic word of slope \(\alpha\).

## Exact finite results

- No nontrivial cycle with at most 20 odd members was found by the complete
  exact scan. This is an oracle and is dominated by Hercher's cycle bound
  together with Bařina's \(2^{71}\) verification.
- A least counterexample has no contracting Syracuse prefix through \(10^6\)
  steps. The bound is a finite refresh of Terras 1976 and Garner 1981.
- The Lean tree under [formal/](formal/) checks finite statements plus the
  integer-scaled rational-cut `liminf` complexity obstructions
  (`Formal/RationalComplexity.lean`) and Fold Operator Lemma 2
  (`Formal/FoldCounting.lean`). Its scope is [formal/README.md](formal/README.md).

## Remaining gap

A divergent positive orbit would have an aperiodic, non-automatic \(q\) with
\[
\Phi(q)\in\mathbb Z_{>0},\qquad
\liminf s_L/L=\alpha,\qquad
\liminf p_q(k)/k\ge\kappa.
\]

The open symbolic implication is:

\[
\Phi(q)\in\mathbb Z_{>0}
\ \land\
\liminf s_L/L=\alpha
\ \Longrightarrow\ \text{contradiction}
\]
for all aperiodic non-automatic \(q\), or an explicit divergent certificate.

The other live implication is amplification: one divergent positive orbit must
produce a positive-logarithmic-density exceptional family that contradicts
Tao's almost-all theorem. The inverse/cylinder constructions fail at the
permanence-after-handoff step. See [TARGETS.md](TARGETS.md).

The cycle and divergence branches are separate. Closing one does not close the
other.

## Read next

[STATE.md](STATE.md) · [TARGETS.md](TARGETS.md) ·
[COUNTEREXAMPLE_SHAPE.md](COUNTEREXAMPLE_SHAPE.md) ·
[REFEREE_NOTE.md](REFEREE_NOTE.md).
