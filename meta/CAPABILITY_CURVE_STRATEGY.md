# Strategy under a rising capability curve

**Date.** 2026-08-24. **Status.** meta/ — strategy research, explicitly not
evidence; may never be cited by a contribution/ packet. Author: session
agent (ox-alpha) at Ben's direction; decision on any swing stays with Ben.

## 1. Evidence base (all dates 2026 unless noted)

| When | Event | Read |
|---|---|---|
| 2026-01 | GPT-5.2 Pro solves Erdős #281, #728; Tao verifies (#281 "no errors"); Tao estimates **~1–2% of open Erdős problems** reachable "with minimal human help"; competition math 77% vs open research tasks **25%** | today's frontier ≈ competition-plus, research-nascent |
| 2026-03 | GPT-5.4 Pro team first to solve a FrontierMath open problem (Ramsey construction; Epoch est. 1–3 expert-months) | month-scale problems falling |
| 2026-05-28 | "First Proof" independent test: 4 harnesses, 10 novel research problems, **7/10 solved at publication-level quality**, $10–$1000/problem | harness matters as much as model |
| 2026-07-10 | GPT-5.6 Sol Ultra: Cycle Double Cover Conjecture proof, 64 subagents, <1 h, ~3 pp elementary; Bloom: core ideas trace to Bermond–Jackson–Jaeger 1983; community reading in public; Lean formalization still missing | "existing developed theory + patience" class falls |
| 2026-07 (earlier) | Unit-distance conjecture, OpenAI; Kerger convex-optimization lower bound (148 min, GPT-5.6 Sol Pro) then **human+model Lean formalization** | same class; formalization follows within weeks |
| 2026-07-19 | Alpöge (Anthropic) + Claude Fable 5: Jacobian conjecture false in dim ≥ 3, explicit counterexample; **replayed + confirmed independently on this machine** (meta/AI_ADVANCES.md, transcription bug caught in replay) | counterexample-construction class falling; our verify-loop already handles model claims |
| ongoing | Tao's structural summary: math uniquely checkable ⇒ AI lands there first; models weak at data-scarce analogical leaps; ~2–5× human effort cost today; "static, humans have growth" | capability is task-shaped, not uniform |

Cadence observation: Jan (Erdős problems) → Mar (FrontierMath) → May (novel
research problems 7/10) → Jul (50-year conjecture, explicit counterexample).
Roughly quarterly, each class crossing the prior quarter's frontier.

## 2. What every success shares

1. **The answer is a finite object**: a short proof, an explicit
   counterexample, a construction. Nothing that requires surveying an
   infinite family with a novel invariant.
2. **Existing, well-developed theory suffices**: Birkhoff/Furstenberg
   (Erdős #281), BJF-1983 flow ideas (CDC), classical sieve tools. Bloom's
   verdict on CDC — "only existing, well-developed theory, plus a lot of
   patience and belief" — generalizes.
3. **Verification is cheaper than generation**, and getting relatively
   cheaper: 3-page proofs readable publicly in days; Lean formalizations
   following in weeks; Aristotle-style auto-repair closing gap-to-checked.
4. **The harness is load-bearing**: 64-subagent portfolios, 8-hour minimums,
   prompt scaffolds (our HAIL_MARY is itself adapted from the CDC one,
   with four deliberate inversions).

## 3. Where this repo's open problems sit on that map

- The **dominated-work minefield and the closed strata** (`> α` by López–Stoll
  2021; `< α` by Monks–Yazinski/drift wall; automatic, Sturmian, Fibonacci…
  by this repo) are exactly "well-developed theory + patience" territory —
  i.e., territory machines are *already* competent in and will colonize
  completely. Expect no glory there; keep it machine-maintained (tests,
  verifiers) rather than hand-polished.
- The **surviving critical stratum** (liminf density = α exactly) needs the
  forcing question answered: *what forces a critical-divergent transcript
  toward balance?* Audit of arXiv:2607.24844 (2026-07-24) explains why this
  is not yet in the falling class: their Christoffel-extremality proof
  requires a **finite word with hard exact density** (that is what makes
  fixed-length/fixed-ones a discrete optimization problem at all), and
  divergence supplies neither. No optimization ⇒ no maximizer ⇒ no forcing.
  Making it travel needs a finitary reduction — "long divergence forces long
  near-balanced windows" — which is the missing theorem wearing another
  coat. This is the **data-scarce analogy zone** where current models score
  ~25% and where Tao locates the remaining human edge.
- **Independence risk** (GEB Ch. XIII, Π₂): Collatz may not be settled by
  any consistency-preserving theory we can write down. If so, NO amount of
  capability resolves it, and the atlas's value concentrates further in the
  obstruction map itself.

## 4. Consequence: what appreciates as capability rises

Generation → cheap. **Verified assets and well-posed targets → the
bottleneck, hence the value.** The repo's two currencies are already right:

- `contribution/` + `formal/`: machine-checked statements. Each Lean module
  is a permanent floor; its production cost falls every quarter, so
  architecture now, bulk later.
- Exact gap statements with quantifiers, witnesses, kill criteria: these
  are **drop-in targets** — the interface at which any future model tier
  can be pointed at a piece of the problem standalone. The count and
  sharpness of these is what Ben actually controls.

## 5. Ordered moves

| # | Move | Cost | Why now |
|---|---|---|---|
| 1 | READING.md + TRANSFER_AUDITS entries: arXiv:2607.24844 (verdict above) and Knight 2026 (Discrete Math 349, rational high cycles = upper Christoffel, none integral — complementary, same direction) | ~1 h | closes the loop this session opened; prevents re-derivation |
| 2 | Write `TARGETS`-grade file for the forcing question: 3–4 candidate formulations of "divergence forces near-balance," each with domain, quantifiers, accepted witness, kill criteria — so the swing is preregistered before any model runs it | ~½ day | converts the riff into a standing asset; preregistration is what makes the later swing honest |
| 3 | Continue Lean expansion along the blueprint (Terras-affine algebra first — reused by every branch) | ongoing | rides the falling-cost curve; each module compounds |
| 4 | Capability-watch line in the Sunday briefing: did a CDC-class event land adjacent to symbolic dynamics / additive combinatorics? | free | sets the trigger below |
| 5 | **The swing itself: HOLD until preregistered (move 2 done) AND triggered** (either a capability event per move 4, or a fresh session with a ≥ CDC-class harness runs the bounded portfolio) | deferred | the naive swing dies at the same simplicity wall as everything else; unpreregistered swings are how sessions fail |

## 6. Falsifiable predictions and kill criteria

- **P1.** If the quarterly cadence holds, by 2027-01 a frontier agent given
  ONLY the move-2 target file resolves or refutes at least one formulation
  of the forcing question at contribution grade. *Test:* run it. If it
  cannot, the formulations are wrong, not (only) the model — revise them.
- **P2.** Lean formalization cost per page keeps dropping ≥2×/quarter;
  therefore do NOT front-load heroic formalization — build statement
  libraries and let cheap future labor fill proofs.
- **Kill criterion for the holding pattern:** a published CDC-class result
  whose method touches ℤ₂ dynamics, balanced words, or rotation codes ⇒
  promote move 5 to next-session priority immediately.
- **Kill criterion for the whole program:** none needed — the atlas
  produces ranked outcomes (HAIL_MARY §6) under every branch, including
  independence; that is the point of owning the obstruction map.

## 7. Sources

Search pass 2026-08-24 (keenable backend): officechai/dev.to/byteiota/
techsphere (CDC coverage + Bloom assessment); justghostit/winbuzzer/psr-inc
(Erdős #281/#728, Tao quotes, 77/25 split); teorth.github.io/tao-web
(living AI-views summary); theaiprism (First Proof, FrontierMath, Alpöge);
webpronews (Kerger). arXiv:2607.24844 read in full (HTML v1);
2101.12747 abstract + repo packet cross-read. All third-party claims here
inherit source reliability; nothing herein is evidence about Collatz.
