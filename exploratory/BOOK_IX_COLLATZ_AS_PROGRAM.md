# Book IX — Collatz as Program: the computability ladder climbed DOWN

> Lens: computation, not fluid and not crystal. GEB Ch. XIII material
> (Π₁/Π₂, BlooP/FlooP, r.e. asymmetry) treated as a working instrument per
> `meta/READING.md`; the strange-loop material stays decorative and is not
> used. Extends, and defers to, the standing verdict in
> [`../meta/TRANSFER_AUDITS.md`](../meta/TRANSFER_AUDITS.md).
>
> Status: EXPLORATORY. Nothing here is evidence for a mathematical claim;
> nothing may be cited by a `contribution/` packet. Several items are
> folklore-adjacent observations stated without priority claims; sources
> marked [S] are recovered from memory of secondary sources and must be
> re-verified before external use.

---

## 0. The method of this book

Most lenses climb: start from the map `T`, find richer structure above it.
This one works backwards, per the question that commissioned it: *suppose
Collatz is, at bottom, the same kind of object as the great uncomputable /
undecidable anchors — busy beaver values, halting, Gödel-independence,
Principia-style derivation questions. What would have to be TRUE for that
identification to be an isomorphism rather than a vibe?* Each section names
one requirement precisely, states what it would buy, what it costs, and what
measurable proxy in this repository touches it. The punchline (§6): the
ladder mostly refuses the climb *upward onto our specific map* — and the
precise ways it refuses turn out to re-derive, from computability theory
alone, several load-bearing judgments this repository reached empirically.

## 1. The ladder, with this repo's address on it

| Rung | Object type | Anchors | Where this repo stands |
|---|---|---|---|
| 0 | dynamical | trajectories, cycles, stopping times | packets: contraction onset, cycle exclusion |
| 1 | symbolic | parity words, Φ, shifts, Sturmian | rigidity branch; `Φ(q) ∈ ℤ_{>0}` wall |
| 2 | computability | halting problem, r.e./co-r.e., Π₁/Π₂ | entered only as labels (`TRANSFER_AUDITS`: "Collatz is Π₂") |
| 3 | uncomputability | busy beaver Σ(n), Chaitin Ω | never entered |
| 4 | logicist | derivations in a formal system, independence, PM-style proof-as-typography | named once (GEB Ch. XIII), not mined |

The conjecture itself lives at rung 2 as a sentence: `∀n ∃k T^k(n)=1` — Π₂.
Everything below asks what it would take for the *instance* to inherit the
famous pathologies of rungs 3–4.

## 2. Requirement U — universality (the busy-beaver direction)

**The target isomorphism.** A computable total map `e` from machine-plus-
input descriptions to integers such that

```
M(w) halts   ⟺   T^k(e(M,w)) = 1 for some k.
```

If `e` existed, Collatz would *contain* the halting problem: settling the
conjecture would settle halting, and individual orbits would be as
unanalyzable as busy-beaver champions.

**What has to be true, and the easy theorem it dies on.**

> **Observation 1 (elementary; folklore-adjacent, no priority claim,
> prior-art TODO).** If Collatz is TRUE, no such `e` exists — in *either*
> polarity (`halts ⟺ reaches 1`, or the negated pairing
> `halts ⟺ never reaches 1`).
>
> *Proof.* Under the conjecture, "reaches 1" is true of every integer.
> Polarity 1's ⟸ direction then asserts every machine halts — false
> (exhibit any non-halting machine). Polarity 2's ⟹ direction asserts no
> machine halts — false. ∎

So along this route, **universality of THE map and truth of the conjecture
are exclusive**: whoever exhibits a faithful halting-encoding has silently
proven Collatz false. That is a genuine structural fact, and it explains why
twenty years of hunting Turing-completeness in `3n+1` proper come back
empty-handed while expecting the conjecture true.

**The false case is not automatic rescue.** If Collatz is false, an
embedding exists only if the halting set many-one separates against the
exceptional set — and a *finite* exception set (any collection of cycles)
cannot manage it: infinitely many halting machines would have to land in
finitely many cycle members, two of them colliding on one value while
differing in halting status. So even falsity buys rung 3 only if the
failure set is infinite and effectively rich. Universality is not the
default outcome of a false conjecture; it is a stronger condition than
falsity.

*Empirical postscript — the wall met in code.* The author's first attempt
to witness finite-horizon simulations concretely (forcing a prescribed
control word onto integer states) failed with parity inconsistencies in 163
of 200 random trials before the error was understood: Terras congruences
prescribe any word for a *finite* horizon (mod `2^L` starts), but no single
integer carries an aperiodic prescription forever — that is precisely the
realizability wall, `Φ(q) ∈ ℤ_{>0}`, encountered operationally. Finite
prefixes are free; the infinite simulation is exactly what nobody has.

**What survives one rung up (class vs instance, the recurring theme).**
For *generalized* Collatz maps — finitely many affine branches with other
constants — the pathology is real: Conway's FRACTRAN shows piecewise-affine
integer iteration is universal [P: common knowledge], and Kurtz–Simon prove
the generalized reachability problem Π⁰₂-complete [S: verify citation before
reuse]. The ladder is climbable at the class level and blocked at the
instance (conditionally on the conjecture, by Observation 1; unconditionally
up to the separation caveat above). The instance is special *by absence* —
which is, refracted through this lens, another proof-shaped reason the
problem is hard: the tools that work one rung up (undecidability,
reductions) are exactly the ones the instance denies us.

## 3. Requirement G — the Goodstein door (the Principia direction)

PM-style, the conjecture is a derivation question about a tiny formal
system: for each numeral `n`, does the derivation of `1` exist? The
proof-theoretic shape of a *positive* answer is a **termination
certificate**: a well-founded measure that strictly decreases (mod a
congruence) with every accelerated step. All obvious measures die against
the `3^h/2^K` growth — and the repository's own `BeattyKill` is exactly the
recorded death of the most natural rotation-order candidate.

**What has to be true for the Gödel outcome** (true but unprovable in PA,
the Goodstein/Kirby–Paris phenomenon): the maximal stopping-time function

```
k*(B) = max{ k : some n's orbit takes ≥ B steps to reach 1 }
```

must **dominate every PA-provably-total recursive function**. That is the
exact mechanism in Goodstein and in Kirby–Paris: termination holds, but any
proof of it would bound the termination time by a provably-total function,
and the function outruns all of them.

*Measurable proxy.* This is not vibes — it is a finite discipline:
tabulate stopping-time records against the growing catalogue of
provably-total lower bounds (Ackermann-staged, Goodstein-staged). Every
published verification range shows `k*(B)` growing mildly (polynomial-ish),
astronomically far from Ackermann behavior. Totality places no upper bound
on growth, so the door is formally open; every measured inch of it looks
closed. **Proxy verdict: independence-from-PA is not currently livable
without growth data that no range supports.** (Same judgment, sharper
statement, as `STATE.md`'s "no float64 fit over n ≤ 21 constrains
asymptotics" — here because the missing quantity has a name: domination of
provably-total functions.)

## 4. Requirement BB — the three branches have different computability prices

The hail-mary task statement (§2) lists three resolutions and adds: *"A
cycle is a **finite** certificate … Divergence is **not**; it needs a proved
invariant. Budget accordingly."* Climbed down from rung 3, that budget note
stops being advice and becomes a theorem-shaped fact:

> **Observation 2 (taxonomy; elementary, no priority claim).**
> - **Branch B** (nontrivial cycle) is Σ₁: a machine can enumerate
>   valuation words, apply the exact gate `2^K > 3^m`, `(2^K−3^m) |
>   C_m`, quotient odd, closure — and halt iff it finds a hit.
>   Consequently **Branch B is decided outright by the single number
>   BB(e₀)**, where `e₀` is the (explicit, enormous) index of that search
>   machine: the cycle branch is exactly as settled as one busy-beaver
>   value. Finite certificate = one Σ₁ fact = one BB entry.
> - **Branch C** (explicit divergent integer with proof) is Σ₂ — "∃n
>   (the orbit of n never reaches 1)" puts a Π₁ kernel under one
>   existential. No single BB value reaches it; you would need a BB
>   relative to an oracle for Π₁ facts. **Divergence escapes BB by one
>   quantifier alternation.**
> - **Branch A** (affirmative proof) is the Π₂ residue and has no
>   finite-decision price tag at all.

That is the computability-theoretic reason the two counterexample branches
were never symmetric — GEB Ch. III's r.e./co-r.e. asymmetry theme, landed
on this repository's own win–win architecture. (Careful, honest scope: the
asymmetry *proved* here is quantifier-shape, Σ₁ vs Σ₂; the stronger
non-r.e.-ness claims are NOT established and are not asserted.)

Side note for the curious [S: verify before any reuse]: the bbchallenge
community's BB(5) = 47,176,870 determination (2024) and the ongoing BB(6)
siege reportedly include a leading holdout machine ("Antihydra") whose
halting hinges on a 3x±1-*flavored* recurrence. If verified, that is a
runnable museum exhibit of this book's thesis: one rung up, Collatz's
cousins *are* busy-beaver questions.

## 5. Requirement K — the wall, restated in Kolmogorov terms

The sharpest payoff of climbing down. Recall the wall: a parity word `q`
belongs to a positive integer iff `Φ(q) ∈ ℤ_{>0}`. Now look at digit
strings instead of values: in ℤ₂'s binary representation,

> **the non-negative integers are exactly the eventually-all-zero digit
> sequences** (finite support). Positive = finite support, top bit placed.

And recall two facts this repository now owns:

1. `Φ` applied to any *computable* word is computable, uniformly — so
   `Φ(c_{log₃2})` (the canonical critical-density shadow of packet
   `2026-08-23-critical-sturmian-shadow`) has prefixes of Kolmogorov
   complexity `O(log K)`.
2. The same object passed every statistical test thrown at it (generic
   digit frequencies, no periods, control-separated) — consistent with
   López–Stoll 2009's full-complexity *suggestion*.

Together:

> **Observation 3 (restatement, not new mathematics).** The realizability
> wall for the canonical critical word is the question *"is this computable,
> statistically-generic-looking stream secretly finite-supported?"* — i.e.,
> a halting-flavored question about a low-Kolmogorov-complexity object that
> no statistical test can touch, because computable streams *can* pass every
> effective randomness test while remaining maximally far from random in the
> K-complexity sense.

This is the lens earning its keep: it explains, after the fact and with a
reason instead of a caution, why the plateau/drift line of packets kept
finding that their float64 statistics could not constrain the asymptotic
question — **statistics on a computable low-K stream are structurally blind
to the only property that matters (finite support)**. The instrument that
can see finite-support is arithmetic: algebraic identities, CF expansions —
which is precisely why the López–Stoll 2009 continued fraction (packet §4)
is the right kind of tool and the spectral tables were not.

## 6. Scoreboard: what each requirement buys, costs, and touches here

| Req | Would have to be true | Buys | Costs / kills | Repo contact point |
|---|---|---|---|---|
| U (universality) | computable halting-embedding into THE map | rung-3 unanalyzability | **incompatible with the conjecture being true** (Obs. 1); false-case needs an infinite effective exception set | realizability wall; class-vs-instance everywhere |
| G (Goodstein) | stopping times dominate all PA-provably-total fns | PA-independence of the true statement | contradicted by every measured range | contraction-onset data; future record tabulation |
| BB (taxonomy) | — (already true) | explains branch asymmetry; B = one BB value | nothing; it is free | HAIL_MARY §2 budget note; COUNTEREXAMPLE_SHAPE |
| K (Kolmogorov wall) | — (already true) | why statistics can't decide realizability | nothing; it is free | sturmian-shadow packet; plateau-line history |
| P (rewrite order) | a well-founded order compatible with T exists | the shape of any affirmative proof | simple orders dead (`BeattyKill`) | proof-theory of branch A |

## 7. Kill criteria for the lens itself (house rule)

A framework earns its directory by deleting a route or producing a number.
Score: deleted — "find Turing-completeness in 3n+1 proper while expecting
Collatz true" (Obs. 1); "decide Branch C with more compute" (Obs. 2);
"decide realizability by richer statistics of computable streams" (Obs. 3).
Produced — two elementary observations and one measurable proxy (G's
domination tabulation). By house standards that is a passing grade for an
exploratory book, with the explicit caveat that Observations 1–3 are
folklore-adjacent and the prior-art TODOs below stand before anyone cites
them anywhere.

## 8. Prior-art TODOs

- Obs. 1 is almost certainly folklore; likely nearest: Kurtz–Simon [S],
  Conway [P], and standard remarks in Lagarias's surveys. Locate and cite,
  or mark explicitly as re-derivation, before any promotion out of
  `exploratory/`.
- Obs. 2: the Σ₁/Σ₂ split of the branches is implicit in every survey's
  certificate discussion; a citation will exist. Find it.
- Obs. 3 is a restatement of known facts (computable ⊂ generic-looking;
  ℤ≥0 = finite support in ℤ₂) arranged for this wall; no novelty intended.
- Verify the Antihydra/BB(6) story against bbchallenge primary pages before
  repeating it anywhere.
