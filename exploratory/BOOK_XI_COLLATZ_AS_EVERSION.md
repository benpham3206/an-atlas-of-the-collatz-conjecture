# Book XI — Collatz as Eversion

> Lens: transformation geometry as method template. Source watched 2026-08-24:
> "Turning a Sphere Outside In" [P] — the viral profane redub of *Outside In*
> (1994, the Geometry Center's film on Smale's sphere eversion, Thurston's
> corrugation construction; original narration is genteel, the dub is not —
> content identical). Commissioned mid-riff alongside Books IX–X.
>
> Status: EXPLORATORY. The standing rule bites hardest here: **analogy is not
> transfer** (`meta/TRANSFER_AUDITS.md`). This book extracts a *method
> template* from the eversion story and maps it onto the repository's state;
> where the mapping is load-bearing it is flagged, and nowhere may it be
> cited as evidence. Dates/assertions from the film are marked [film];
> independently unverified history is [S].

---

## 1. The template, extracted in five beats

| Beat | Eversion | Status here |
|---|---|---|
| **(a) Child-statement, total resistance** | "Turn a sphere inside out without creasing or tearing." Intuition: impossible — you'd have to pinch. | "Every n reaches 1." Intuition split; Erdős: mathematics not ready. |
| **(b) Legality discovered** | Half the fight is learning which moves are legal: self-intersection allowed; crease/pinch forbidden. | `HAIL_MARY_PROMPT.md` §1 is exactly this: four inverted CDC devices = a legality ruling (both resolutions live; located gaps are acceptable endings; literature first). |
| **(c) The invariant explains the naive deaths** | Turning number (Whitney–Graustein 1937): the circle *cannot* be everted — ±1 flips. Frowns/smiles; bowls/domes/saddles cancel in pairs. | The walls: drift wall, complexity floors, cylinder-nogo, BeattyKill. Every naive route's death is now a named mechanism — the repository's specialty. |
| **(d) The Smale moment: possibility before any picture** | Same invariant computed on the *target*: dome+bowl−saddle = 1 both ways. No obstruction. Existence proved 1957 [film] while intuition screamed; nobody could draw it. | **MISSING.** Nothing in the corpus establishes that a resolution *exists*. See §3 — and the eerie near-miss below. |
| **(e) Construction via representation change** | Seven-year gap [film]; Shapiro's practical method, Morin's models, Thurston's corrugations (1974 [film]): add controlled high-frequency wiggles to buy clearance; pass through a space with more room. | Partial: Tao = almost-all orbits converge ("most of the sphere everts"). Full construction open. The formalization stack (`formal/`) plays the film's own role — making a construction publicly checkable. |

## 2. The central mapping: the symbolic program IS an attempted eversion

This is the load-bearing paragraph, so its terms are pinned:

- **Material**: the positive integers. **Rules of the game**: you may leave
  the material — pass through 2-adic space ℤ₂ freely, where every parity
  word has an immersed state (realizability is *temporarily* suspended,
  exactly as self-intersection is allowed mid-eversion) — but you may never
  tear: the final state must land back in ℤ_{>0}, uncreased.
- **Φ** (`PARTIAL_THEOREMS` Thm 2) is the immersion machinery: every word q
  gets its unique ℤ₂-state. Finite prefixes are free (Terras: every word
  occurs on a residue class — any finite segment of the motion can be
  animated). The wall `Φ(q) ∈ ℤ_{>0}` is precisely the global-closure
  condition: does the local animation complete to a legitimate return?
- **Cycles** = closed immersions that never finish the turn (stuck mid-
  eversion, periodic forever). **Divergence** = the fold escaping to
  infinity instead of landing.
- **Pinch points** = the 2–3 resonance lattice. The contraction-onset and
  BeattyKill packets record exactly where naive attempts crease: at the
  convergents of log₂3, where the multiplier 3^h/2^K comes closest to 1 —
  the analogues of "pinching the equator infinitely tight."

Under this reading, the conjecture is the statement that *every local
eversion through 2-adic space closes globally* — and the repository's
architecture (rigidity ∧ amplification past cycle exclusion) is a
decomposition of "no tear occurs" into two half-conditions. The reading is
structural, not computational: it buys orientation, not lemmas.

## 3. The eerie part: our turning number reads the same on both sides

Beat (d) deserves its own section because of a near-miss worth staring at.

For the circle, the invariant *separates* the targets: +1 vs −1 —
impossible, cleanly. For the sphere it *fails to separate*: 1 vs 1 —
possible, invisibly. Now audit the Collatz invariants:

- liminf s_L/L < α: closed (drift wall). > α: closed (López–Stoll).
  At α: open. The quantity that would have to distinguish "convergent"
  from "divergent" transcripts **reports the same value at the boundary
  from both sides** — sphere-situation, not circle-situation, for every
  frequency instrument simultaneously.
- Statistics generally: structurally blind to finite support (Book IX
  Obs 3) — they cannot separate the two faces even in principle.

Two readings compete, and honesty requires holding both:

1. **Genuine Smale-neutrality**: the boundary case is eversion-like —
   obstructed by nothing frequency-shaped, waiting for its corrugations.
   Under this reading the missing beat-(d) theorem might take the form:
   *no invariant of the currently known families separates the two faces,
   hence the obstruction (if any) lives elsewhere* — a possibility-result
   for the *method space* rather than the conjecture itself.
2. **Instrument blindness**: the invariants read 1-vs-1 because they are
   not measuring the thing that differs. This is the sober default; it is
   also exactly what a Smale-stage problem looks like from inside —
   Shapiro's contemporaries also lacked an instrument for the difference.

The probe in §5 is designed to nick the edge between the readings.

## 4. The corrugation lesson

Thurston's construction adds many small wiggles — controlled oscillation —
to create clearance where a monotone attempt pinches. The repository
already contains a shadow of this move: rational shadows mimic any finite
prefix (RATIONAL_IRRATIONAL_SHADOW), and the critical-density level set
has Hausdorff dimension ≥ 0.94995 — enormous room at exactly the boundary
where monotone arguments die. The eversion reading says: stop looking for
the monotone path; look for the wiggle family that keeps the multiplier
near 1 while rotating the state — the oscillation around α, not the drift
through it.

## 5. One concrete probe (small, exact, flagged)

**RAN 2026-08-24 — see `eversion-probe/RESULTS.md`. Short version: the
Corollary-2 formula was recovered from the rendered PDF after the
extraction text proved garbled in two places (the A exponent, and a B sign
that lives in an exponent of 3); the corrected engine reproduces the
paper's own published A/B lists for Example 7 exactly (13 B-values, 11
A-values), reproduces the displayed `¹c_α` digits exactly, and then
evaluates at α = log₃2: CF partial values converge to −1/Φ(¹c_{log₃2})
with error v₂ 4→10→26→83→148→568 and exact agreement mod 2¹⁰²⁴ from depth
8. The shadow is a 2-adic unit (odd). First-time-at-slope evaluation;
proves nothing; hands forward a verified engine for the one object TARGETS
§2 needs.**

The probe idea, as originally specified: López–Stoll 2009's continued
fraction for `−1/Φ(¹c_α)` carries an explicit alternating sign structure
— corrugation-flavored by construction. Evaluate the coefficient sequence
at α = log₃2 (the reciprocal shift `[0;1,1,1,2,2,3,1,5,2,23,…]` of the
BeattyKill-certified log₂3 prefix) and inspect where the 2-adic
convergents of `−1/Φ` sit relative to ℚ_odd∩positive. Outcome either way
feeds TARGETS §2: separation visible → new finitary handle; no separation
at tested depth → beat-(d) neutrality evidence accumulates.

## 6. Scoreboard and kill criteria

Deleted: "search for the monotone construction" (§4, as method guidance);
the assumption that instrument-neutrality at α is failure rather than
possible Smale-stage signal (§3 splits it into two testable readings).
Produced: one five-beat status table locating the repository at beat (c)
complete, beat (d) empty; one structural reading of the wall as
global-closure-of-eversion; one exact probe (§5). Passes the framework
rule conditionally — revisit if the probe never runs.

## 7. Prior-art TODOs

- History: Smale's announcement/disbelief anecdote, Shapiro's date and
  priority, Morin–Petit models — verify against primary sources [S] before
  any external reuse; the film's narration is the only current source.
- The eversion/2-adics mapping is surely not new as *imagery* (immersion
  language pervades the 2-adic dynamics literature); check whether anyone
  has pressed the regular-homotopy parallel technically (regular
  homotopy groups of ℤ₂?) — if someone has, this book demotes to citation.
