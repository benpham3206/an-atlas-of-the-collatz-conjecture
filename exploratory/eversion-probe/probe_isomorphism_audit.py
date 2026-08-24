#!/usr/bin/env python3
"""Book XI section-6 probe: ISOMORPHISM AUDIT of the Lopez-Stoll bridge.

Question (Ben, 2026-08-24): before riffing further on the CF-at-the-
critical-slope, check whether the Collatz-side object is isomorphic to the
object the machine was engineered for (Sturmian words). Rendered here as
arithmetic, not prose:

  PREDICTION (break verdict): the CF machine transports exactly the rotation
  algebra of the mechanical word -- nothing else. Feed it a same-slope,
  same-limiting-density word that leaves the Sturmian class at a sparse
  periodic set of positions; the CF-vs-truth gap should track the Sturmian
  gap until it hits v2(Phi(c) - Phi(w')), then FREEZE there forever: the
  machine cannot see the perturbation. The freeze level is the precise,
  measured location of the isomorphism break.

All arithmetic exact mod 2^K; no float anywhere near a decision.
"""
import sys
from decimal import Decimal, getcontext

getcontext().prec = 150
sys.path.insert(0, ".")
from probe_cf_lsstoll import (cf_of, word_1c, phi_mod2K, cf_coeffs, cf_eval, v2)

ALPHA = Decimal(2).ln() / Decimal(3).ln()   # log_3 2 (review-pass fix stands)
K = 1024
MOD = 1 << K
DEPTH = 16
FLIP_PERIOD = 251
FLIP_START = 502      # first flipped position: deep enough that shallow CF
                      # levels see a pure Sturmian prefix
NWORD = 1 << 14


def main():
    a_list = cf_of(ALPHA, DEPTH + 2)
    c = word_1c(ALPHA, NWORD)
    w = list(c)
    flips = list(range(FLIP_START, K, FLIP_PERIOD))  # positions inside window
    flipped_vals = [c[p] for p in flips]
    for p in flips:
        w[p] ^= 1

    Phi_c = phi_mod2K(c, K)
    Phi_w = phi_mod2K(w, K)
    diff = v2((Phi_c - Phi_w) % MOD)
    neginv_c = pow((-Phi_c) % MOD, -1, MOD)
    neginv_w = pow((-Phi_w) % MOD, -1, MOD)

    print(f"alpha = log_3 2, K = {K}, flips at positions ~= multiples of "
          f"{FLIP_PERIOD} from {FLIP_START}")
    print(f"flipped positions in window: {flips}")
    print(f"original bits there       : {flipped_vals}")
    print(f"v2(Phi(c) - Phi(w'))      = {diff}   <- predicted FREEZE level")
    print(f"v2(-1/Phi(c))             = {v2(neginv_c)} (unit check)")
    print(f"v2(-1/Phi(w'))            = {v2(neginv_w)}")
    print()
    print("depth :  v2(CF_d - (-1/Phi))  STURMIAN c  |  PERTURBED w'")
    B, A = cf_coeffs(a_list, DEPTH, MOD)
    for d in range(2, DEPTH + 1):
        val = cf_eval(B, A, d, K)
        g_c = v2((val - neginv_c) % MOD)
        g_w = v2((val - neginv_w) % MOD)
        mark = "   <-- FROZEN at the break" if g_w == diff else ""
        print(f"  {d:2d}   :  {g_c:6d}                 |  {g_w:6d}{mark}")


if __name__ == "__main__":
    main()
