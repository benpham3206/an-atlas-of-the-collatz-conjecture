# How accepted mathematics got done by AI systems — a strategy file

**What this is.** A record of the major mathematical contributions produced with
AI assistance up to 2026-08, and — more usefully — **how each was actually
done**: what the load-bearing process decisions were, and whether anything
transfers to this program. Strategy research, explicitly not evidence; it may
never be cited by a `contribution/` packet.

**Standing rule (unchanged).** Analogy is not transfer. A method transfers when
it produces a theorem about a deterministic arithmetic system that retains
positive-integer realizability. Most verdicts below are negative, and are kept
for that reason.

Last checked: 2026-08-23. Sources read directly are marked [P]; claims
recovered through search/tool mediation are marked [S] with their pointer.

---

## 1. The corpus

### 1a. OpenAI, "Ten Advances in Mathematics and Theoretical Computer Science" [P]

Ten results from an internal OpenAI model ([ten-proofs-oai.pdf](https://cdn.openai.com/pdf/ten-proofs-oai.pdf),
updated 2026-08-06). All ten are **disproofs-or-sharp-bound advances on named,
old, checkable targets**, obtained in one system:

| # | Result | Shape |
|---|---|---|
| 1 | Cohn–Elkies sphere-packing LP strength determined exactly (`√(e/2π)` rate; first exponent improvement since 1978) | asymptotic identity |
| 2 | Binary/spherical code bounds improved exponentially, all parameters | bound improvement |
| 3 | Non-sofic groups exist (explicit; Leavitz algebra + Thompson's V + expanders) | disproof by construction |
| 4 | Connes rigidity false (infinitely many groups, property (T), same von Neumann algebra) | disproof by construction |
| 5 | Permanent circuit/formula lower bounds (`Ω(n² log log n)` / `Ω(n⁴/log n)`) | lower bound |
| 6 | Quantum parallel repetition, exponential, all entangled games | strengthening |
| 7 | GapCVP `n^Ω(1)` hardness via direct 3SAT reduction | lower bound |
| 8 | Ehrhart volume conjecture sharp in every dimension | sharp bound |
| 9 | Multicolor Ramsey `R_k(3) ≥ k^{Θ(k)}` | lower bound |
| 10 | Erdős–Simonovits compactness + degeneracy conjectures false | disproofs by construction |

Companion document: "How the Ideas Came Together" ([reasoning-walkthroughs.pdf](https://cdn.openai.com/pdf/reasoning-walkthroughs.pdf))
[P] — per-problem narratives reconstructed from the model's own chains of
thought: which approaches hit genuine obstacles, what perspective change moved
them. See §2 below; several chapters are process gold for this repository.

### 1b. OpenAI, the Cycle Double Cover prompt [P]

The full prompt behind OpenAI's announced CDC proof ([cdc_prompt.pdf](https://cdn.openai.com/pdf/04d1d1e4-bc75-476a-97cf-49055cd98d31/cdc_prompt.pdf)):
portfolio diversity, approach-family registry, blocked-route marking,
adversarial agents, rejection of status reports, refusal to stop after the
first wave, ≥8h budget. Four devices were deliberately inverted when this
repository adapted it (`HAIL_MARY_PROMPT.md` §1 records which and why); the
adaptation is confirmed sound by reading the original.

### 1c. Anthropic/Claude — zeta zeros: ≥2/3 simple AND on the critical line [P]

[arXiv:2608.13637](https://arxiv.org/html/2608.13637v2) (announced 2026-08-10):
unconditionally, at least `3/2 − (1/√2)cot(1/√2) ≈ 67.25%` of nontrivial zeros
are simple and on the critical line, and ≥ 0.83625 distinct — up from the
~41.6% record (PRZZ20). Human collaborators named (Sumner, Alpöge, Furman,
Easley); Conrey and Goldston examined the paper on short notice;
**formally verified in Lean 4**.

The decisive move, from the abstract: Montgomery's 1973 deduction of the
proportion from pair correlation needed RH to read the zero side as a positive
sum over real ordinates. That hypothesis is **replaced by a rank–trace
inequality applied to a finite compression of Weil's Hermitian form**, with
Sylvester's law of inertia handling off-line pairs — i.e. a celebrated
*conditional* argument made *unconditional* by substituting a finite,
checkable linear-algebra positivity statement for the conjecture-dependent
reading. No mollifier, no zero-density estimate, no zero-free region.
Announcement thread: Alpöge status 2086868936495423561 [S]; Anthropic posted
verification notes alongside (PDF linked from that thread). A later post in
the same thread (status 2087504785952182273 [S]) is a weekend matrix-related
experiment with Claude, not a separate result.

### 1d. L. Alpoge (@__alpoge__) — five announcements, May–August 2026

Alpoge is a named collaborator on 1c and describes himself as at Anthropic.
Details below are [S] unless noted: recovered through X-search mediation of
his own posts (status IDs cited), not raw reads — treat wording as paraphrase
until papers appear.

0. **The Jacobian conjecture is FALSE for n ≥ 3.** 2026-07-20, status
   2079028340955197566 [S]. An explicit polynomial endomorphism `ℂ³ → ℂ³`
   (degree 7, written out in the post) whose Jacobian determinant is the
   nonzero constant −2 but which is **not injective**: three distinct points
   are exhibited mapping to one common image. Constant-determinant and
   collision checks are finite and were replayed independently within hours
   (CAS links in-thread); credited to Akhil Mathew (question) and **Claude
   Fable 5** (execution — the same model this repository's CONTRIBUTORS.md
   names for formalization and computation). Keller 1939 is dead in every
   dimension except possibly n = 2. Epistemic mechanics: §2.1 and §2.3 in
   their purest form — a certificate short enough to fit in one post,
   acceptance decided by replay, author identity irrelevant. Recorded also
   for a structural rhyme with this repository's wall: *everywhere-local
   invertibility does not force global injectivity* — the same local/global
   gap as "Φ(q) always exists as a 2-adic state; Φ(q) ∈ ℤ_{>0} is the wall".
   Analogy only; it computes nothing here.
   **Replayed on this machine, 2026-08-23.** Verbatim post text recovered
   (status 2079028340955197566) and the map re-implemented from scratch in
   exact rational arithmetic, no CAS: the Jacobian determinant computes to
   the constant −2 and all three quoted points compute to the common image
   `(−1/4, 0, 0)`. Both claims confirmed. Worth recording how the first
   replay attempt went: it FAILED, because the transcriber (this file's
   author) coded `4+3xy` as `4·(1+xy)+3xy = 4+7xy`, an error invisible to
   re-reading and caught only by exact evaluation against the claimed
   images — one point agreed (where the corrupted factor is annihilated)
   and two did not, localizing the bug immediately. Replay is not a formality;
   it is the acceptance mechanism, and it works precisely when it refuses.

1. **S⁶ admits a complex structure — YES.** 2026-08-23, hours before this
   file's date. [P] The paper itself ([alpo.ge/s6.pdf](https://alpo.ge/s6.pdf),
   written with help from Claude/Opus — that attribution is [S], from the
   announcement post, not from the paper) was read directly. A compact complex
   threefold `X`, fibred by complex 2-tori over P¹ via an explicit period
   family attached to the (3,4,∞) triangle group, filled at the three special
   points (toric dP₆ quotient at the cusp; logarithmic transforms of
   multiplicities 3 and 4 at the elliptic points), with
   `π₁(X) ≅ ℤ/|12ℓ₀ − 4ℓ₁ − 3ℓ₂|` — simply connected by the twist choice
   `(0,1,−1)` — hence diffeomorphic to S⁶. Every matrix, chart and
   identification explicit. Open in essentially a century of complex
   geometry. Notably, §10 pinpoints the exact published lemma ([CDP20]
   Cor. 2.3 via Prop. 2.4) whose hypothesis fails, and proves the failure
   (`R²f∗(TX⊗L) ≠ 0` for every L, from the non-normality of the normal-
   crossings fibre).
2. **C∞ Carathéodory and Loewner conjectures are FALSE.** August 2026.
   An explicit smooth strictly convex body with exactly one umbilic point:
   support function `g₂` built from `g_k(z) = |z|² e^{−|z|^{−1/4} e^{−|z|²}} ·
   f((100/z̄)^{k/2})/(1+|z|²) + 10¹⁰` with an explicit trig polynomial `f`;
   isolated umbilic of index `1+k/2` at the origin, flat cutoff arranging
   global smoothness and no further umbilics. Checkable by direct Hessian
   computation. Both conjectures die in the C∞ category (~100 years old);
   analytic category remains open.
3. **Sum-product is false over ℝ.** 2026-05-28. Construction analogous to
   Balog–Wooley, powered by non-asymptotic-but-sufficient point counting from
   the geometry of numbers, effective over **class field towers** (discriminants
   and regulators exponential in degree). With collaborators (named in-post).
4. **Erdős unit-distances strong form (#90) down** — attributed to a model
   ("mythos") shortly before #3; least-documented of the four here.

---

## 2. How they were done — the patterns that recur

Across otherwise unrelated work, five practices carry the weight:

1. **A machine-checkable terminal artifact anchors trust when a machine is the
   author.** The zeta result is Lean-formalized; the S⁶ post leads with a short
   "certificate" before the 105-page paper; the Carathéodory kill is an exact
   formula anyone can differentiate. Author identity stops mattering when the
   artifact is replayable.
2. **Named external validators, separated from generation.** Conrey/Goldston
   on the zeta paper; J-P Smith checking the umbilic computation; named
   collaborators on sum-product. Acceptance is someone else's job.
3. **Explicit witness over existence argument.** Three of the four Alpoge
   results are constructions with every constant written down; Ten Advances
   #3, #4, #10 are explicit constructions too. When the claim is "false", the
   counterexample is the whole paper.
4. **Replace a hypothesis-dependent reading with a finite positivity
   statement.** The zeta move: RH entered only as a way to see signs; a
   rank–trace inequality on a finite compression supplies them instead. The
   generalization is a *question shape*: "which celebrated argument uses its
   conjecture only to certify a sign/order, where an exact finite check could
   certify it directly?"
5. **Documented failure routes as part of the result.** The walkthroughs [P]
   spend chapters on why the natural attacks provably could not work (norm
   inequalities cannot see where negative mass sits; averaging an unbounded
   size instead of a bounded monotone of it; trivial monodromy assumed where
   monodromy is the content). This is this repository's LEDGER/FENCE
   discipline, practiced at industrial scale.

Also worth recording: press coverage puts Ten Advances total compute near
$2,000 [S] — long-horizon agentic search, not brute scale, is the reported
regime. And the S⁶ result lands as **outcome class 5 in this repository's
own ranking**: it locates the exact failing lemma of a published proof and
proves the failure — the same shape as "name the exact implication that is
missing".

## 3. Transfer verdicts for this program

| Item | Verdict | Reason |
|---|---|---|
| Rank–trace / Weil-form machinery (1c) | **does not transfer** | needs an L-function: explicit formula, spectral side, Hermitian form. Parity words carry none of this structure. |
| …but the *move* "conditionalize → finite exact positivity" (§2.4) | **probe-level, kept as a question** | Is there a Collatz statement currently resting on a heuristic that uses the heuristic only to certify an order/sign a finite exact comparison could supply? Candidate family: none found yet; Tao-strength inputs have no finite compression visible. Do not build on this without naming the specific conditional argument first. |
| Torus-family/gluing machinery (1d.1) | **does not transfer** | complex-analytic throughout; no arithmetic realizability content. |
| …but note the rhyme: `π₁ ≅ ℤ/|12ℓ₀−4ℓ₁−3ℓ₂|` selects the admissible object by an exact integer invariant — structurally sibling to `Φ(q) ∈ ℤ_{>0}` | analogy only | recorded because the resemblance is striking, not because it computes anything. |
| Explicit-witness practice (1d.2, §2.3) | **already house style; reinforced** | certificate-first packets, JSON replay, RED mutants. Nothing to change. |
| Validator separation (§2.2) | **already structural; reinforced** | CONTRIBUTORS.md direction/acceptance vs generation split predates this file. |
| Formalization-as-trust (1c) | **raises TARGETS §7 priority** | the `formal-conjectures` port is this repository's version of the mechanism that made the zeta result publicly acceptable. Externally rejectable artifact > internally consistent corpus. |
| Sum-product-false-over-ℝ as *warning* | **kept** | a universality heuristic believed for ~50 years died in the exact setting its heuristics live in. The Collatz random-walk-with-drift heuristic argues the conjecture true precisely off the supercritical stratum; a counterexample would live exactly where that model has nothing to say. Sharpens `COUNTEREXAMPLE_SHAPE.md` discipline; suggests nothing buildable. |

**Net effect on the frontier:** no route opens. Two priorities reweight
(formal port ↑, explicit-certificate habit ↑), one question shape is added to
the probe list (§2.4), and the win–win architecture of the hail-mary outcomes
is vindicated by example — the newest century-old open problem to fall did so
by exactly the "locate the exact missing/failing implication" move this
repository ranks as outcome 5.

## 4. Provenance and confidence

- [P] Primary, read in full or in relevant part on 2026-08-23: ten-proofs-oai.pdf,
  reasoning-walkthroughs.pdf, cdc_prompt.pdf, arXiv:2608.13637v2 (HTML),
  alpo.ge/s6.pdf.
- [S] Tool-mediated (xAI X-search over @__alpoge__, status IDs
  2059840280694833587, 2089971359921156203, 2091639630504604060): wording of
  the Carathéodory formula, sum-product details, Erdős #90 attribution, and
  all dates except the S⁶ paper itself. Paraphrase risk acknowledged; the S⁶
  and zeta entries do not depend on it.
- Secondary press (bound figures like 41.6% → 67.25%, "$2,000 compute",
  validator names) used only where consistent with [P] sources above.
- The Jacobian formula was cross-checked against the author's own Wolfram
  Alpha verification links (det and evaluation queries) before the from-scratch
  replay recorded above.
