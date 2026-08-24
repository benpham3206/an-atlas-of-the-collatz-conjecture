# AGENTS.md — front door

You are likely a model with a large context window, pointed at this repository
to do mathematical work. This file routes you. Total orientation cost is
~35k tokens; the full repository text is ~900k tokens (1M-context agents:
it all fits, but see the budget note below before eating it).

## What this repo is

An atlas of the 3n+1 problem: literature landmarks with links, plus original
structural results (fold non-conjugacy, realizability criterion Φ(q), exact
cycle exclusion m ≤ 20, Lean-checked certificates). The Collatz conjecture
remains open. Nothing here proves or disproves it, and no reduction from
these results to a resolution is established.

## Read order (do not skip the conduct file)

1. [`README.md`](README.md) (~7.7k tok) — status table, claim boundaries,
   verification commands, full layout map. The rest of this file assumes it.
2. [`meta/AGENT_CONDUCT.md`](meta/AGENT_CONDUCT.md) (~2.5k tok) — **read
   before working**, start with §"Hidden insights: the failure classes
   verification cannot catch". Every error ever found here was caught by
   changing audience or direction, never by a green test suite.
3. [`COLLATZ_ONE_PAGE.md`](COLLATZ_ONE_PAGE.md) (~5.3k tok) — the attack
   brief, including **the single most important fact**: both strict
   inequalities around `liminf s_L/L` vs `α = log₃2` are closed; `= α`
   exactly is the entire remaining symbolic gap.
4. [`STATE.md`](STATE.md) (~7.1k tok) — frontier: established / blocked /
   next, and the two-branch proof architecture (rigidity entered;
   amplification not entered).
5. [`TARGETS.md`](TARGETS.md) (~5.9k tok) — ranked targets with odds,
   fallbacks, kill criteria.
6. If your task touches the critical stratum (the `= α` gap):
   [`FORCING_QUESTION.md`](FORCING_QUESTION.md) (~2.7k tok) — preregistered
   formulations T-A..T-D of the forcing question, with witnesses and kill
   criteria. Do not restate them informally mid-swing; amend by dated
   appendix only.
7. If your task is a full attack: [`HAIL_MARY_PROMPT.md`](HAIL_MARY_PROMPT.md)
   §2 onward is the self-contained brief. Its four inversions of the CDC
   prompt are deliberate — do not restore them.
8. As needed: [`COUNTEREXAMPLE_SHAPE.md`](COUNTEREXAMPLE_SHAPE.md),
   [`PRIORITY.md`](PRIORITY.md), [`PROVENANCE.md`](PROVENANCE.md).

## Non-negotiable rules

- **Tier discipline.** `contribution/` = evidence. `exploratory/` = drafts,
  never cited as results. `quarantine/` = untrusted. `meta/` = strategy,
  may never be cited by a contribution packet.
- **Exact arithmetic on acceptance paths**; float64 is measurement, labelled.
- **Kill criteria before any build; approach card before any build.**
- **Read the literature before computing.** The dominated-work minefield is
  real (Hercher 2023, Bařina 2025, López–Stoll 2021). Assigning yourself an
  already-dominated route is how sessions fail.
- A result about a generalized map, a 2-adic state, or an odd-denominator
  rational is not about Collatz unless a proved reduction preserves positive
  integers (README §"Agent resolution contract").

## Context budget note

Do NOT load the JSON certificates (`contribution/packets/**/​*.json`, up to
~480 KB each) or the PNG/SVG figures into context — they are verifier
outputs and rendered plots. Text you need: the read-order files above, the
packet memo named by whichever target you pick, and the specific proof files
the memo cites. Everything else is reachable by link when needed.

## Fastest first actions (pick by role)

- "Verify the repo's claims": README §Verification commands; every packet has
  a `verify_*.py`; Lean: `cd formal && lake build`.
- "Attack the problem": HAIL_MARY §2 onward, after the read order above.
- "Extend formalization": `formal/README.md` scopes, then
  `formal/Formal.lean`.
- "Understand why previous attacks failed": STATE.md blocked-routes section,
  then `meta/LEDGER.md`.

## Attribution

Direction: Ben Pham. Formalization/computation: Claude Fable 5 (+ session
agents). Independent verification: GPT-5.6 Sol. See
[`CONTRIBUTORS.md`](CONTRIBUTORS.md) and [`PROVENANCE.md`](PROVENANCE.md).
