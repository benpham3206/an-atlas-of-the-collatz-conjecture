# One-sided exact odd-run limit law

## Approach card, 2026-12-08

**Claim 1 (Outcome 3).** For every finite binary prefix \(v\), the construction below gives a word \(q(v)\) extending \(v\) that has critical one-density and all \(2^k\) length-\(k\) factors for every \(k\ge1\), but is absent from the parity transcripts of all positive integers under the shortcut \(3n+1\) map. The obstruction uses the ratio at a sequence of maximal exact odd runs. Its direction reverses for the shortcut \(3n-1\) map.

**Domain and quantifiers.** The word family ranges over all finite binary prefixes. The exclusion ranges over every positive starting integer. The limit law quantifies over every strictly increasing sequence of exact odd-run positions on a single orbit, subject to a bounded normalized sum and a positive Cauchy ratio for \(3n+1\). The \(3n-1\) direction is conditional on a stabilized positive quotient.

**Sources.** Garcia and Tal (1999), Proposition 1, equation (6), and Corollary 1 for the shortcut map. The repository's finite-cylinder theorem and critical-density frontier set the scope. [Garcia and Tal (1999)](https://matwbn.icm.edu.pl/ksiazki/aa/aa90/aa9033.pdf#page=1), [finite-cylinder theorem](../../proofs/PARTIAL_THEOREMS.md), [critical-density frontier](../../../TARGETS.md).

**Status at drafting.** Proposed Outcome 3. Collatz remains open. Priority beyond the checked sources is unverified.

**Kill criteria registered before implementation.**

1. Kill the arithmetic route if either affine identity fails, or the terminal zero does not force an odd quotient for positive states.
2. Kill unqualified strictness if two sampled starts can belong to one run. Require a separating even step and verify its position.
3. Kill the analytic transfer if the source only provides density zero without a quantitative bound for reciprocal summability, or if the orbit can repeat.
4. Kill the construction if stage termination, the density of every prefix, factor injection, or strict approach from above is unproved.
5. Withhold the formal claim if the positivity or Cauchy assumptions are hidden, an axiom audit fails, or the finite checks cannot replay from supplied inputs.


## Memo

**Claim 1.** For every \(v\in\{0,1\}^{<\mathbb N}\), the word \(q(v)\) defined below has \(s_t/t\to\log_3 2\), has \(p_{q(v)}(k)=2^k\) for every \(k\ge1\), and is excluded from all positive-integer shortcut \(3n+1\) parity transcripts by the one-sided exact odd-run limit law.

### Exact arithmetic on positive orbits

Take \(\varepsilon\in\{1,-1\}\) and use
\[
T_\varepsilon(x)=
\begin{cases}
x/2 & x\equiv0\pmod2,\\
(3x+\varepsilon)/2 & x\equiv1\pmod2.
\end{cases}
\]
Both maps preserve positive integers. For a fixed \(n\ge1\), put \(x_t=T_\varepsilon^t(n)\), \(q_t=x_t\bmod2\), \(s_t=\sum_{i<t}q_i\), \(M_t=3^{s_t}/2^t\) and
\[
Y_t=1+\sum_{\substack{i<t\\q_i=0}}\frac{1}{M_i}.
\]
These data are computed along the chosen sign's orbit. On an odd step,
\(x_{t+1}+\varepsilon=\frac32(x_t+\varepsilon)\) and \(M_{t+1}=\frac32 M_t\). On an even step,
\(x_{t+1}+\varepsilon=\frac12(x_t+\varepsilon)+\frac{\varepsilon}{2}\) and \(M_{t+1}=\frac12 M_t\).
Dividing by \(M_{t+1}\) and telescoping gives
\[
x_t+\varepsilon=M_t(n+\varepsilon Y_t).
\]

Write \(YNum(t)=3^{s_t}Y_t\). Its initial value is \(1\), its odd update is \(YNum(t+1)=3YNum(t)\), and its even update is \(YNum(t+1)=YNum(t)+2^t\). This proves integrality of \(YNum\) and \(M_tY_t=YNum(t)/2^t\). With the separate \(s_t\) for each sign, the natural-number identities are
\[
\begin{aligned}
2^t(x_t+1)&=3^{s_t}n+YNum(t) &&(\varepsilon=1),\\
2^t(x_t-1)+YNum(t)&=3^{s_t}n &&(\varepsilon=-1).
\end{aligned}
\]
In the second formula \(x_t\ge1\), so subtraction is exact in \(\mathbb N\).
The sum \(Y_t\) is nondecreasing, and \(Y_a<Y_b\) if some \(q_e=0\) with \(a\le e<b\).
In cleared form this strict inequality is \(3^{s_b-s_a}YNum(a)<YNum(b)\).

Let \(q_t\cdots q_{t+r}=1^r0\) with \(r\ge1\). The odd steps give
\[
x_{t+r}+\varepsilon=3^r(x_t+\varepsilon)/2^r.
\]
The left side is positive and odd because \(x_{t+r}\) is positive and even.
Since \(3^r\) is odd, \(2^r\) is exactly the power of two dividing \(x_t+\varepsilon\).
Thus \(u=(x_t+\varepsilon)/2^r\) is a positive odd integer. At the next position
of the same run, with remaining length \(r-1\), the quotient is \(3u\).
In particular, distinct sampled positions in one run have unequal quotients.
Multiplying the run equation by \(2^t\) in the cleared identities gives
\[
L(t,r)u=n+\varepsilon Y_t,\qquad L(t,r)=\frac{2^{t+r}}{3^{s_t}}.
\]

### Boundedness and the direction of approach

For an injective positive \(T_+\)-orbit, Garcia–Tal's quantitative estimate gives
\(\sum_{t\ge0}1/x_t<\infty\). Here is the transfer to the time-indexed sum.
Use their Hasse parameters \(d=2,\ m=3,\ R_d=\{0,-1\}\).
Corollary 1 embeds the value set \(\mathcal O\) of the infinite orbit into a
representative set \(P\) for their synchronous equivalence. Equivalently,
distinct orbit values never collide at equal future times by injectivity.
Equation (6) and Proposition 1 give, for integers \(a,k\ge1\),
\[
\#(\mathcal O\cap[a,a+k))\ \ll\ (1+\log k)k^\beta,
\qquad
\beta=\max(1-\delta_1,\delta_2)<1.
\]
The contribution of \([2^m,2^{m+1})\) to the reciprocal sum is at most a constant
times \((m+1)2^{-m(1-\beta)}\), which is summable. Each value is counted once
in the time sum because the orbit is injective. [Garcia and Tal, *A note on the generalized 3n+1 problem*, Acta Arith. 90(3), 245–250 (1999), Proposition 1, equation (6), and Corollary 1](https://matwbn.icm.edu.pl/ksiazki/aa/aa90/aa9033.pdf#page=1).

For the plus sign the exact identity gives \(1/M_i=(n+Y_i)/(x_i+1)\).
Using the even updates and \(1+z\le e^z\),
\[
n+Y_t=(n+1)\prod_{\substack{i<t\\q_i=0}}\left(1+\frac1{x_i+1}\right)
\le (n+1)\exp\!\left(\sum_{i\ge0}\frac1{x_i}\right).
\]
Thus \(Y_t\) has a finite upper bound and a finite real limit for every injective
positive plus orbit. The argument for the next paragraph only needs a rational
upper bound on the sampled \(Y\)'s. For the minus sign the exact identity
already gives \(Y_t\le n\).

Now take any strictly increasing sequence of times \(t_j\) at which exact
positive-length runs begin, allowing positions within maximal runs, and let
\(r_j\) be the remaining run length. Set \(Y_j^*=Y_{t_j}\),
\(L_j=L(t_j,r_j)\), and \(u_j=(x_{t_j}+\varepsilon)/2^{r_j}\).
Assume \(Y_j^*\) is bounded above and \(L_j\) is Cauchy and eventually
\(L_j\ge 1/H\) for a positive integer \(H\). For example, this holds for
\(L_j\) with a positive finite real limit. For any positive integer \(K\)
the sequence \(\lfloor K Y_j^*\rfloor\) is nondecreasing and takes values in
a finite set of natural numbers, so it attains its maximum. From that
index on the \(Y_j^*\)'s lie in a single bin of width \(1/K\). Thus the
sampled \(Y\)'s are Cauchy using rational cuts alone.

The equation \(L_ju_j=n+\varepsilon Y_j^*\) and the lower bound on \(L_j\)
give an integer bound \(U\) on late \(u_j\). For late \(i,j\), subtraction in
that equation gives
\[
|u_i-u_j|\le H\bigl(|Y_i^*-Y_j^*|+U|L_i-L_j|\bigr).
\]
Take both Cauchy tolerances to be \(1/[H(U+1)]\). Then all sufficiently late
integer quotients differ by less than \(1\), so they equal one positive odd
integer \(u\). In the \(3n-1\) direction below, this stabilization can also
be taken directly as a hypothesis, without any Cauchy assumption.

Once \(u_j\) stabilizes, consecutive sampled positions must be in different
maximal runs by the factor-of-three scaling. The terminal zero of each earlier run
lies strictly before the next sampled odd position. Hence \(Y_j^*<Y_{j+1}^*\).
For \(3n+1\) this gives \(L_j<L_{j+1}\) since \(uL_j=n+Y_j^*\).
If \(L_j\to\lambda>0\), every term in the increasing tail lies strictly
below \(\lambda\). Indeed, a term at or above it would force a subsequent
term strictly above it and all later terms at least that large.
For \(3n-1\), \(uL_j=n-Y_j^*\) gives \(L_j>L_{j+1}\) after stabilization
and a finite limit is approached strictly from above. This reversal
does not assert that the constructed family is realized under \(3n-1\).

### The dyadically padded odd-run family \(q(v)\)

Let \(w_j\) enumerate the nonempty binary words in increasing length and
then lexicographic order, starting at \(j=1\). Start with the chosen
prefix \(v\). For a current prefix of length \(t\), write
\(g_t=2^t/3^{s_t}\). Appending \(0\) multiplies \(g_t\) by \(2\), and
appending \(1\) multiplies it by \(2/3\). Stage \(j\) proceeds as follows.

1. Append \(0w_j0\). Set \(r=2j\), \(N=4(j+1)^2\) and \(m=r+4N\).
2. Normalize \(z=2^m g_t\) into \([1,3)\). Append zeros while \(z<1\),
   or ones while \(z\ge3\). Both loops terminate and neither can overshoot
   past the opposite boundary.
3. At each step with \(z\in[1,3)\), stop at the first time \(t\ge j^4\)
   with
   \[
   \frac98\left(1+\frac1{j+1}\right)<z<
   \frac98\left(1+\frac1j\right).
   \]
   Otherwise append \(0\) if \(z<3/2\) and \(1\) otherwise.
4. Append \(11\,0^{m-r+1}\), record the new length \(t_j\), and append
   \(1^r0\). There is a zero on each side of the selected positive-length
   run. Its ratio is
   \[
   L_j=2^r g_{t_j}
   =2^r\, 2^{-m}z\,(2/3)^2\,2^{m-r+1}
   =\frac89 z.
   \]

**Termination.** In step 3 the coordinate \(\log_3 z\) on \([0,1)\)
rotates by \(\alpha=\log_3 2\) modulo \(1\). The rotation is irrational
by unique factorization. For a quantitative bound, the target interval
in this coordinate has length
\[
\log_3\frac{(j+1)^2}{j(j+2)}
>\frac1{2(j+1)^2}>\frac1N.
\]
The first inequality uses \(\log(1+x)\ge x/(1+x)\) and \(\log 3<2\),
with natural logs in those two inequalities.
Among the first \(N+1\) rotation points, two fall in one of the \(N\)
equal subintervals. Their index difference \(h\) satisfies \(1\le h\le N\)
and \(0<\delta=\lvert h\alpha-k\rvert<1/N\) for an integer \(0\le k\le N\).
Since \(2^h\) and \(3^k\) are distinct integers at most \(3^N\),
\[
\delta=\frac{|\log(2^h/3^k)|}{\log 3}
\ge \frac1{3^N\log 3}>\frac1{2\cdot 3^N}.
\]
The points obtained by successive \(h\)-step moves from any rotation
phase advance by \(\delta\) or \(-\delta\) on a circle of length \(1\).
Taking moves up to the first full turn gives gaps at most \(\delta\)
and therefore hits the open target. The number of ordinary rotation
steps after the length threshold is at most \(N(2\cdot3^N+2)\).

**Density of all prefixes.** At the end of stage \(j-1\), for \(j\ge2\),
\[
g=\frac{2L_{j-1}}{3^{2(j-1)}},
\]
so \(\log g=O(j)\) in absolute value. The inserted word with separators
has length \(O(\log j)\). The normalization moves monotonically from
that scale to a scale in \([2^{-m},3\cdot2^{-m})\), and arbitrary waiting
stays in the same band. The forced suffix has length \(m+4=O(j^2)\).
Consequently every prefix in stage \(j\) has
\(\lvert\log g_t\rvert=O(j^2)\). Its time is at least \((j-1)^4\)
by the previous stage's threshold. Therefore
\[
\frac{s_t}{t}=\log_3 2-\frac{\log g_t}{t\log 3}\ \longrightarrow\ \log_3 2.
\]

**Normalized sum.** The construction even satisfies \(\sum_t g_t<\infty\).
At stage \(j\ge 2\), the insertion contributes at most
\(O(j\log j\cdot 9^{-(j-1)})\) since \(|w_j|=\lfloor\log_2(j+1)\rfloor\)
and the growth per symbol is at most \(2\). The normalization contributes
at most a constant times the larger of the entry scale and \(2^{-m}\),
by geometric summation. The waiting band contributes at most
\(3\cdot 2^{-m}(j^4+N(2\cdot3^N+2)+1)\), which is summable in \(j\).
In the forced suffix the leading ones decrease the scale, then the zeros
increase it geometrically up to \(g_{t_j}=2^{-r} L_j\), and the run's
ones decrease it geometrically again. The terminal zero multiplies
that last scale by \(2\). The suffix contribution is \(O(4^{-j})\).
The initial prefix and first stage contribute finitely many terms.
In particular the symbolic \(Y_t\) is bounded and \(g_t\to0\).

**Full complexity and exclusion.** Each binary word of length \(k\)
occurs as an injected \(w_j\), so \(p_q(k)=2^k\). In particular \(q\)
cannot be eventually periodic. For an eventually
periodic sequence with preperiod \(a\) and period \(b\), every length
has at most \(a+b\) factors. If a positive integer realized \(q(v)\),
any repeat of an orbit value would make its transcript eventually
periodic. The orbit would thus be injective, and the Garcia–Tal bound
would apply. Alternatively, the bounded symbolic sum proved above
supplies the same hypothesis for this family. At the selected exact runs,
\[
1+\frac1{j+1}<L_j<1+\frac1j.
\]
The ratios decrease strictly and converge to \(1\) from above, contradicting
the plus direction of the limit law. This proves Claim 1 for every finite
seed prefix. The proof uses no result of López–Stoll (2021).

## Failed routes and adversarial audit

| Route tested | Result | Missing condition or repair |
|---|---|---|
| Use \(2^r\mid x_t+1\) as the exact run condition. | At \(x_t=3\), \(r=1\) gives quotient \(2\) and the next input remains odd. | Require the terminal zero. The unit test also rejects the truncated literal word `11` at the correct exponent. |
| Infer strict growth of \(Y_t\) from strictly increasing sample times. | Two positions within `110` share the same \(Y_t\). | Once the quotients stabilize they cannot come from the same run. Use the intervening even input. |
| Use Banach density zero on its own for reciprocal summability. | Dyadic shells would yield only \(o(1)\) reciprocal mass per shell, with no summable rate guaranteed. Finite cycles also repeat values in the time sum. | Use equation (6)'s power saving and the injective time-to-value correspondence. |
| Normalize the padding to a fixed scale \([1,3)\) for \(g_t\). | The resulting word has infinitely many \(g_t\ge1\), already inconsistent with an injective positive plus orbit and bounded \(Y_t\). | Normalize the scaled variable \(z=2^m g_t\). The resulting word has a summable \(g_t\) and still has the prescribed run ratios. |
| Carry the plus direction over to \(3n-1\). | The minus orbit from \(5\) has quotient \(1\) at both \((t,r)=(0,2)\) and \((3,2)\), with ratios \(4\) and \(32/9\). | The sign of \(Y_t\) in the run identity reverses the direction. |

The decisive quantifier is over every sufficiently late pair of sampled
positions of one hypothetical positive-integer orbit. The Cauchy hypotheses
provide uniform cutoffs for those pairs, and integer discreteness gives
a single quotient on the whole tail. The family construction supplies those
hypotheses for any hypothetical realization. The argument uses neither an
average over starts nor a finite-prefix extrapolation. Every finite binary
prefix remains attainable by some positive integer by the finite-cylinder
theorem. The result excludes the named infinite family and imposes a
conditional direction on other positive orbits with positive limiting run
ratios. It provides no general exclusion for critical-density words without
such a subsequence and no Collatz resolution. The arithmetic argument also
uses positivity, so this packet leaves general \(2\)-adic and rational states
open. [Finite-cylinder theorem](../../proofs/PARTIAL_THEOREMS.md).

**Status after verification.** Outcome 3 proved as stated. The core arithmetic and stabilization compiled in Lean. The analytic transfer and construction are established in the memo.

**Kill criteria outcomes.** The affine and valuation checks passed for both
signs. The unqualified strict-\(Y\) route was killed and replaced by the
run-separation argument. The analytic transfer uses the quantitative
primary-source estimate, and the proof establishes termination, all-prefix
density, factor injection, and strict approach from above. The exact
verifier and the standalone Lean axiom audit passed. Priority is unverified.

## Exact verification

From the repository root in PowerShell, generate the JSON certificate,
recompute it from its inputs, and run the tests.

```powershell
$env:PYTHONIOENCODING = 'utf-8'
python contribution/packets/2026-12-08-odd-run-limit-law/verify_odd_run_limit_law.py
python contribution/packets/2026-12-08-odd-run-limit-law/verify_odd_run_limit_law.py --replay
python contribution/packets/2026-12-08-odd-run-limit-law/test_verify_odd_run_limit_law.py
```

[Verifier](verify_odd_run_limit_law.py), [tests](test_verify_odd_run_limit_law.py),
[JSON certificate](odd_run_limit_law_certificate.json).

Each identity row compares direct Terras iteration with affine reconstruction
from the observed parity bits and the cleared \(YNum\) recurrence. The family
generator uses integer powers, and its checker independently replays the
normalization and rotation with rational arithmetic, computes ratios from
literal prefix counts, and scans factors from the actual words. The JSON
stores input parameters, exact run coordinates and exponents, and prefix
hashes. Replay recomputes every field. It checks 2,048 starts through time
96 for each sign and 14 stages for each of two seed prefixes. It covers
all binary factors through width 3 at those checkpoints. These finite
checks do not certify the infinite limits.

From `formal/`, check [the standalone core module](../../../formal/Formal/OddRunLimitLaw.lean).

```powershell
lake env lean Formal/OddRunLimitLaw.lean
lake build
```

Lean formalizes the natural-number identities, exact odd quotients and their
scaling, strict normalized-sum growth across even inputs, the bounded monotone
Cauchy lemma, the plus stabilization and strict direction, and the conditional
minus direction. The bounded sum and separation from zero are explicit
hypotheses. Garcia–Tal's application, the real-limit interpretation, and the
infinite symbolic construction are proved in the memo.

```text
'OddRunLimitLaw.oddRun_identity_plus' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.oddRun_identity_minus' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.oddRun_exact_quotient' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.oddRun_quotient_step' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.oddRun_y_strict' depends on axioms: [propext, Classical.choice, Quot.sound]
'OddRunLimitLaw.oddRun_cleared_plus' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.oddRun_cleared_minus' depends on axioms: [propext, Quot.sound]
'OddRunLimitLaw.bounded_mono_nat_cauchy' depends on axioms: [propext, Classical.choice, Quot.sound]
'OddRunLimitLaw.odd_run_one_sided_approach' depends on axioms: [propext, Classical.choice, Quot.sound]
'OddRunLimitLaw.odd_run_minus_strictly_decreasing' depends on axioms: [propext, Classical.choice, Quot.sound]
```
