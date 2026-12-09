# Critical discrepancy closure and critical-density complexity bounds

For the rational Terras map, a uniform critical-slope cap on every parity factor forces eventual periodicity. A critical subsequence of prefix densities forces a factor-complexity limsup of at least \(1+2\kappa\), approximately \(4.41902\). An upper bound on prefix density also gives an eventual complexity bound at every sufficiently large factor length.

The module [CriticalComplexity.lean](../../../formal/Formal/CriticalComplexity.lean) proves these results in Lean 4 core and imports the repository's [RationalComplexity.lean](../../../formal/Formal/RationalComplexity.lean). The finite verifier checks exact integer witnesses for the proof ingredients. The quantified results come from the proofs.

## Domain and collision bound

Let \(x=a/d\), with \(a\in\mathbb Z\) and \(d>0\) odd. In the integer-scaled orbit \(y_j=dT^j(x)\), the next numerator is \(y_j/2\) when \(y_j\) is even and \((3y_j+d)/2\) when it is odd. Let \(q_j=y_j\bmod 2\), let \(s_j=\sum_{i<j}q_i\), and let \(p_q(k)\) count distinct contiguous length-\(k\) factors of \(q\). Write

\[
\alpha=\log_3 2,\qquad c=\log_2(3/2),\qquad \kappa=1/c,\qquad H_j=|y_j|+d.
\]

Assume \(q\) is aperiodic in the sense that it is never eventually periodic. A repeated numerator forces eventual periodicity, and reaching zero does the same because zero is fixed. The numerators are therefore distinct and nonzero.

If two length-\(k\) factors at indices \(i\) and \(j\) are equal, the affine block formula implies \(y_i\equiv y_j\bmod 2^k\). The two blocks have the same odd count and additive offset, so subtracting their formulas gives the congruence after cancelling the odd coefficient. If \(2|y_i|,2|y_j|<2^k\), their difference has magnitude less than \(2^k\). The congruence then gives \(y_i=y_j\). Thus any collection of indices with \(2|y_j|<2^k\) yields that many different length-\(k\) factors. The indices may be in separate intervals.

## A uniform critical factor cap forces eventual periodicity

Suppose that some \(M>0\) satisfies \(3^{|w|_1}\le M2^{|w|}\) for every factor \(w\). We can round \(M\) up to a positive integer. Under aperiodicity, [Corollary 6](../../../formal/Formal/RationalComplexity.lean) gives

\[
2^k\le 2Md\,p_q(k)
\]

for all sufficiently large \(k\). Choose \(m\ge1\) with \(3^m>M2^m\). The factor \(1^m\) is forbidden. Split a length-\(k\) factor into \(\lfloor k/m\rfloor\) aligned blocks and a remainder. Every aligned block has at most \(2^m-1\) choices. Consequently

\[
p_q(k)\le (2^m-1)^{\lfloor k/m\rfloor}2^{k\bmod m},
\qquad
\frac{p_q(k)}{2^k}\le (1-2^{-m})^{\lfloor k/m\rfloor}.
\]

The last quantity tends to zero, contradicting the lower bound \(1/(2Md)\). Lean uses only multiples of \(m\) for the contradiction.

This resolves the uniform critical factor cap left by the boundary discussion in the [Corollary 7 proof, §6](../2026-08-01-corollary-7-proof/COROLLARY_7_PROOF.md). A critical lower prefix density by itself gives no uniform cap over factors.

## The odd count alone controls shifted prefix height

An even step gives \(H_{j+1}\le H_j\). For an odd step, the triangle inequality gives \(2H_{j+1}\le3H_j\). Iterating gives \(H_j\le (3/2)^{s_j}H_0\). Since \(s_j\le s_L\) for \(j\le L\),

\[
2^{s_L}H_j\le 3^{s_L}H_0\quad (0\le j\le L).
\]

If \(\liminf s_L/L\le\alpha\), choose arbitrarily late \(L\) with \(s_L\le(\alpha+\varepsilon)L\), for any \(\varepsilon>0\). The bound above gives \(2|y_j|<2^k\) for every \(j\le L\) once \(k\) exceeds \(c(\alpha+\varepsilon)L+\log_2(2H_0)\). Counting that prefix and letting \(\varepsilon\) tend to zero yields

\[
\limsup_k \frac{p_q(k)}{k} \ge \frac{1}{c\alpha}
= \frac{1}{1-\alpha}=1+\kappa.
\]

Lean uses the strict power cut \(3^p<2^p3^r\) for \(p/r<1+\kappa\), with \(r>0\).

## Distinct numerators give a polynomial telescope

For distinct nonzero integers \(z_1,\ldots,z_j\), set \(m_i=|z_i|\). Each magnitude occurs at most twice. For a bound using natural numbers, encode \(z_i>0\) by \(2m_i-1\) and \(z_i<0\) by \(2m_i\). These codes are distinct, positive, and at most \(2m_i\). If \(c_i\) is the code of \(z_i\), then

\[
(m_i+d)c_i\le (c_i+2d)m_i.
\]

For sorted distinct positive codes \(c_1<\cdots<c_j\), the shift by one satisfies

\[
\prod_{i=1}^j\frac{c_i+1}{c_i}
\le\prod_{i=1}^j\frac{i+1}{i}=j+1.
\]

The result applies again after any common nonnegative shift of the codes. Multiplying \(2d\) successive inequalities gives

\[
\prod_{i=1}^j(m_i+d)\le (j+1)^{2d}\prod_{i=1}^j m_i.
\]

Lean proves the one-shift inequality with products and cross multiplication. For the odd steps alone, \((3m_i+d)/(3m_i)\le(m_i+d)/m_i\), so the same bound works for the product in which only odd steps contribute a factor.

At each step, \(2|y_{i+1}|\le3^{q_i}(|y_i|+d)\). Multiply these inequalities and cancel the positive intermediate magnitudes. The product bound gives the formalized estimate

\[
2^j|y_j|\le3^{s_j}|a|(j+1)^{2d}.
\]

The reverse triangle inequality gives \(3^{q_i}|y_i|\le 2(|y_{i+1}|+d)\). Applying the same product estimate to the distinct list \(y_1,\ldots,y_j\) gives \(3^{s_j}|a|\le2^j|y_j|(j+1)^{2d}\). These two inequalities also prove

\[
\log_2|y_j|=\log_2|a|+s_j\log_2 3-j+O_d(\log(j+1)).
\]

The forward estimate suffices for both remaining Lean results. Since \(1\le |y_j|\), the forward estimate holds for \(H_j\) after multiplying its right-hand side by \(d+1\). It also shows that \(\liminf s_j/j\ge\alpha\). Therefore prefixes below every strict upper rational cut of \(\alpha\) are sufficient for the endpoint proof. Lean states that prefix hypothesis explicitly in `HasCriticalPrefixes`, without relying on the strict upper-density claim in López–Stoll (2021), §6. [López–Stoll, arXiv:2101.12747](https://arxiv.org/abs/2101.12747)

## Prefix upper density gives an eventual complexity bound

Fix a rational upper cut \(u/v\) with \(v>0\), and suppose \(v s_j\le uj+C\) for every \(j\), with a fixed \(C\). For \(g=(u/v)\log_2 3-1>0\), the telescope gives, uniformly for \(0\le j\le N\),

\[
2|y_j|\le 2|a|3^{C/v}(N+1)^{2d}2^{gN}.
\]

Fix \(0<\lambda<1/g\). For every sufficiently large \(k\), take \(N=\lfloor\lambda k\rfloor\). The polynomial factor is absorbed by the exponential margin \(1-g\lambda>0\). The collision bound then gives \(p_q(k)\ge N+1\). In Lean, the condition on \(p/r\) is \(3^{pu}<2^{(p+r)v}\). The hypothesis is a bound on prefix counts.

If \(\limsup s_j/j\le\rho\), each rational \(u/v>\rho\) supplies such a prefix bound, with \(C\) covering finitely many early exceptions. Letting \(u/v\) decrease to \(\rho\) gives \(\liminf_k p_q(k)/k\ge1/(\rho\log_2 3-1)\) when \(\rho>\alpha\). For \(\rho=\alpha\), the same argument gives arbitrarily large eventual linear floors. The polynomial bound excludes \(\rho<\alpha\) under aperiodicity.

## Three intervals give the critical-endpoint upgrade

Assume \(\liminf s_L/L=\alpha\). Along arbitrarily late \(L\) with \(s_L/L\to\alpha\), the telescope gives \(\log_2 H_L=o(L)\). For the reverse direction, the step identities and the triangle inequality give \(H_i\le2H_{i+1}\) for every \(i\). In the forward direction \(H_{i+1}\le(3/2)H_i\).

Choose \(A<\kappa\), \(B<1\), both positive, and a fixed \(\delta>0\) with \(\delta(A+B)<1\). For each critical endpoint \(L\) in the subsequence put \(k=\lceil\delta L\rceil\). The initial interval \([0,\lfloor Ak\rfloor)\) and the endpoint interval \([L-\lfloor Bk\rfloor,L+\lfloor Ak\rfloor]\) are disjoint for large \(L\). The forward growth bound gives \(\log_2 H_i\le cAk+O(1)\) in the initial interval and \(\log_2 H_i\le cAk+o(k)\) after \(L\). The reverse bound gives \(\log_2 H_i\le Bk+o(k)\) before \(L\). Both \(cA\) and \(B\) are strictly below one. All the indices therefore satisfy \(2|y_i|<2^k\). Their factors are jointly distinct, and their count is \(2\lfloor Ak\rfloor+\lfloor Bk\rfloor+1\). Let \(A\) and \(B\) increase to their endpoints to get

\[
\limsup_k \frac{p_q(k)}{k}\ge 1+2\kappa.
\]

Lean uses \(3^p<2^{p+r}3^r\) for the strict cut and builds integer windows with slack. To produce small endpoints, it takes \(v=\lfloor\log_2(3^u)\rfloor\) with \(u\) large. Then \(2^v<3^u<2^{v+1}\), and along the chosen prefixes the ratio \((2^{v+1}/3^u)^{\lfloor L/v\rfloor}\) absorbs the polynomial factor. This gives \(H_L<2^{\lfloor L/v\rfloor}\) at arbitrarily large endpoints with \(v\) large enough to separate the windows.

When a prefix upper density \(\rho>\alpha\) is also available, the preceding prefix estimate allows the initial interval to have any length below \(k/(\rho\log_2 3-1)\) by a fixed linear margin. Choose a smaller \(\delta\) if needed to keep the intervals disjoint. The same count gives \(1/(\rho\log_2 3-1)+1+\kappa\) in ordinary asymptotic notation. The Lean endpoint theorem records the universal \(1+2\kappa\) cut.

## Prior art and scope

Dubickas (2009), *On integer sequences generated by linear maps*, Theorem 5, proves \(P(\mathcal X,n)>1.70951129\,n\) for sufficiently large \(n\) for the parity sequence of a positive integer Terras orbit tending to infinity. Section 5 proves the exact \(\liminf P(\mathcal X,n)/n\ge\kappa\) via equal factors, divisibility by \(2^n\), and a height bound of order \((3/2)^j\). The collision and initial-height method has this prior-art precedent. The present conclusions concern the critical cap, use the actual odd count, and exploit small endpoints or an upper prefix density on signed rational orbits. They give constraints on hypothetical aperiodic orbits at the critical density. [Dubickas, Theorem 5 and §5](https://doi.org/10.1017/S0017089508004655)

## Reproduce

Run the Lean commands from the repository's `formal` directory and the Python commands from the repository root. The direct Lean command checks the module and prints its dependencies for all six public theorems.

~~~powershell
lake build
lake env lean Formal/CriticalComplexity.lean
~~~

~~~powershell
$env:PYTHONIOENCODING = 'utf-8'
python contribution/packets/2026-12-08-critical-complexity-upgrade/verify_critical_complexity_upgrade.py
python contribution/packets/2026-12-08-critical-complexity-upgrade/test_verify_critical_complexity_upgrade.py
~~~

The [certificate](critical_complexity_upgrade_certificate.json) stores finite exact power comparisons, small-word enumeration, signed orbit prefixes, and collision-free windows. The tests require rejection of weak forbidden-block and entropy witnesses, overlapping or excessive-height windows, invalid denominators, periodic orbits, out-of-range cuts, and modified certificate entries. The finite orbit checks use finite prefixes of actual orbits. They supply no aperiodic orbit example.
