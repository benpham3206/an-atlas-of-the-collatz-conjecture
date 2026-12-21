/-
Collatz atlas — formal certificates (library root).

Plain Lean 4 core only; no mathlib.  Modules:

* `Formal.Pigeonhole` — bespoke pigeonhole principle for `Nat` sequences.
* `Formal.TwoBranchFamily` — the `a = 1` two-branch family `S_b` is
  non-universal (PARTIAL_THEOREMS.md, Theorem 4), fully proved.
* `Formal.TerrasBijection` — parity words of length `k` biject with
  residues mod `2^k` (PARTIAL_THEOREMS.md, Theorem 1), fully proved.
* `Formal.CollisionPrinciple` — a repeated length-`k` parity block in an
  orbit that is not eventually periodic forces a state `≥ 2^k`
  (landmark packet, Lemmas 1–2 / Theorem 4.1), fully proved.
* `Formal.ChainClosure` — chain closure identity for the Syracuse Fourier
  recursion (packet `2026-07-22-syracuse-fourier`, Theorem 1): `2^k · u_a ≡
  2^{k-a} (mod 3^{n+1})`, the exponent homomorphism `ℤ → units`, the Euler
  period bound `2^{2·3^n} ≡ 1 (mod 3^{n+1})`, and support closure of the
  chain subsystem, all fully proved.
* `Formal.ContractionOnset` — Syracuse cocycle identity, descent-requires-
  contraction, correction-term bound, and the `M(h)` onset theorem
  (packet `2026-07-24-contraction-onset`), fully proved.
* `Formal.BeattyKill` — the Beatty kill triple for the chain-exponent law
  (packet `2026-08-01-chain-exponent-law`, §2–§4): rational-slope Beatty
  infeasibility with any phase (kill criterion (a)), Sturmian balance failure
  of the jump word `Δk` (kill criterion (b), specific finite check plus a
  general double-factor lemma), and the CF prefix `[1;1,1,2,2,3,1,5,2,23]` of
  `log₂ 3` certified by exact `Nat` exponent comparisons, all fully proved.
* `Formal.CycleExclusion` — the cycle equation `n·2^K = 3^m·n + C_m` for
  odd-only cycles proved from the definition of `U`, a sound Boolean
  per-word exclusion checker matching the external verifier's gate, and
  kernel-checked exclusion layers for word lengths m ≤ 4 (fence doc +
  packet `2026-07-23-cycle-exclusion-extension`), all fully proved.
* `Formal.TrackingTime` — Theorem A and Corollary A1 of the amplification
  cylinder no-go packet (`tracking_identity`, `shared_prefix`,
  `handoff_differs`, `supercritical_floor`), all fully proved.
* `Formal.RationalComplexity` — integer-scaled rational Terras dynamics over
  `Int` for all `a / d ∈ ℚ_odd`: exact Green segment unrolling, Lemma 1,
  Lemma 2, universal linear-complexity lower bound (Corollary 4, full `liminf`
  rational-cut form), Sturmian rationality obstruction including critical slope
  `log_3 2` (Corollary 5), bounded-discrepancy full entropy (Theorem 3 &
  Corollary 6), ones-cap refinement (Corollary 7, full `liminf` rational-cut
  form), `2^b ≠ 3^a`, and rational periodic shadows / height-cost bounds
  (Propositions 1 & 3), all fully proved.
* `Formal.FoldCounting` — Fold Operator Lemma 2 (`B_w(t) = e_b Q^{t-1} h`)
  proved for all `k ≥ 1`, `r < 2^k`, `t ≥ 1` via the Terras-to-extension
  bijection and computable KMP automaton, together with branch-slope unique
  factorization (`3^a / 2^L`), the sibling no-merge remark (`h_i ≤ 1`), and
  kernel-checked `decide` depth-2 Fibonacci/linear laws and `k ≤ 3` cross-depth
  separation, all fully proved.
* `Formal.OddRunLimitLaw` — One-sided exact odd-run limit law
  (`contribution/packets/2026-12-08-odd-run-limit-law/`): exact cleared
  identities for both `3n + 1` and `3n - 1`, odd quotient stabilization under
  bounded `Y_t`, strict increase from below for `3n + 1` and strict decrease
  from above for `3n - 1`, all fully proved.
* `Formal.CriticalComplexity` — Bounded-critical-discrepancy closure
  (`no_bounded_critical_discrepancy_rational`: no aperiodic `a / d ∈ ℚ_odd`
  satisfies `3^{s(w)} ≤ M · 2^{|w|}` across all factors), sharp odd-step prefix
  height bound, telescoping orbit product bound, prefix-upper-density `1/g`
  floor, and `1 + κ` / `1 + 2κ` critical-subsequence `limsup` upgrades
  (`contribution/packets/2026-12-08-critical-complexity-upgrade/`), all fully
  proved.
-/
import Formal.Pigeonhole
import Formal.TwoBranchFamily
import Formal.TerrasBijection
import Formal.CollisionPrinciple
import Formal.ChainClosure
import Formal.ContractionOnset
import Formal.BeattyKill
import Formal.CycleExclusion
import Formal.TrackingTime
import Formal.RationalComplexity
import Formal.DriftSensitive
import Formal.FoldCounting
import Formal.OddRunLimitLaw
import Formal.CriticalComplexity
