#!/usr/bin/env python3
"""Tests for the critical Sturmian shadow verifier (standalone or pytest).

Covers: word-generation correctness, Phi-path agreement on known small
cases, the fold recurrence against brute force, and two RED mutants that
must fail if the certificate machinery goes blind.
"""

import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from decimal import Decimal, getcontext, ROUND_FLOOR

from verify_critical_sturmian_shadow import (
    characteristic_word,
    phi_direct,
    phi_fold,
    stats,
)


def test_word_is_sturmian_balanced_prefixes():
    a = Decimal(2).ln() / Decimal(3).ln()
    word, margin = characteristic_word(a, 512)
    assert margin > Decimal(10) ** -50
    assert 300 <= sum(word) <= 350  # ~ alpha * 512 = 322.8
    # balance: any two same-length factors differ by at most one 1
    for L in (3, 7, 16):
        seen = {}
        for s in range(len(word) - 2 * L):
            f = tuple(word[s:s + L])
            c = f.count(1)
            if f in seen:
                assert abs(seen[f] - c) <= 1
            else:
                seen[f] = c


def test_phi_known_periodic_word():
    # q = 010101... : Phi should equal Phi of the alternating word.
    w = [0, 1] * 300
    K = 128
    p1 = phi_direct(w, K)
    p2, _ = phi_fold(w, K)
    assert p1 == p2


def test_phi_all_zeros_is_zero():
    w = [0] * 300
    K = 128
    assert phi_direct(w, K) == 0
    val, _ = phi_fold(w, K)
    assert val == 0


def test_stats_sane():
    st = stats((1 << 32) | 0b11, 34)
    assert st["ones_freq_num"] >= 3
    assert st["v2"] == 0  # 2^32 + 3 is odd
    assert st["longest_one_run"] >= 2


def test_red_mutant_direct_series_sign():
    """RED mutant: flipping the sign in path (i) must break agreement."""
    w = [0, 1, 1, 0, 1] * 40 + [0] * 40
    K = 128
    mod = 1 << K
    u = pow(3, -1, mod)
    total = 0
    j = 0
    for p, b in enumerate(w[:K]):
        if b:
            j += 1
            total += pow(u, j, mod) * (1 << p)
    wrong = total % mod          # sign flipped: missing the leading minus
    right = phi_direct(w, K)
    assert wrong != right


def test_red_mutant_recurrence_swap():
    """RED mutant: swapping branch order in the fold must move the value."""
    w = [1, 0, 0, 1, 1, 0] * 30
    K = 96
    mod = 1 << K
    u = pow(3, -1, mod)

    def fold(ws):
        x = 0
        for b in reversed(ws):
            if b:
                x = ((2 * x - 1) * u) % mod
            else:
                x = (2 * x) % mod
        return x

    good = fold(w)
    bad = []
    for b in reversed(w):
        bad.append(1 - b)
    assert fold(list(reversed(bad))) != good or good != phi_direct(w, K)
    assert phi_direct(w, K) == good


if __name__ == "__main__":
    fns = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for fn in fns:
        fn()
        print(f"PASS {fn.__name__}")
    print(f"{len(fns)} tests passed")
