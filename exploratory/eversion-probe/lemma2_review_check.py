#!/usr/bin/env python3
"""Independent second-model check of LEMMA2_PROOF.md (2026-08-24).

Check 1: B_w(t) = e_b Q^{t-1} h vs brute-force first-return enumeration.
Check 2: merge scan -- do two distinct accepted extensions of one class ever
         carry the identical affine map (same a, same reduced c/2^t)?
         This is the symbolic-cylinders vs maximal-affine-pieces bridge that
         the proof's audit bullet 4 leaves open.
All arithmetic exact integers / fractions. Stdlib only.
"""
from fractions import Fraction
import random

def terras_parity_bits(n, steps):
    bits = []
    for _ in range(steps):
        if n % 2 == 0:
            bits.append(0); n //= 2
        else:
            bits.append(1); n = (3 * n + 1) // 2
    return bits

def kmp_dfa(w):
    k = len(w)
    fail = [0] * k
    j = 0
    for i in range(1, k):
        while j and w[i] != w[j]:
            j = fail[j - 1]
        if w[i] == w[j]:
            j += 1
        fail[i] = j
    # Explicit transition table: trans[s][bit] = ns, ONLY for ns != k.
    # A completed pattern has NO entry -- never conflated with state 0.
    trans = [dict() for _ in range(k)]
    hcol = [0] * k
    for s in range(k):
        for bit in (0, 1):
            t = s
            while t and w[t] != bit:
                t = fail[t - 1]
            ns = t + 1 if w[t] == bit else (1 if (t == 0 and w[0] == bit) else 0)
            if ns == k:
                hcol[s] += 1
            else:
                trans[s][bit] = ns
    return fail, trans, hcol

def _step(trans, state, bit, k):
    return trans[state][bit]

def matrix_B(w, t):
    fail, trans, hcol = kmp_dfa(w)
    k = len(w)
    b = fail[k - 1]
    vec = [0] * k
    vec[b] = 1
    for _ in range(t - 1):
        nxt = [0] * k
        for s in range(k):
            v = vec[s]
            if v:
                for bit, ns in trans[s].items():
                    nxt[ns] += v
        vec = nxt
    return sum(vec[s] * hcol[s] for s in range(k))

def brute_B2(rstar, k, w, t):
    cnt = 0
    for u in range(1 << t):
        n = rstar + (1 << k) * u
        bits = terras_parity_bits(n, t + k)
        if bits[:k] != w:
            return None  # class/word mismatch -- caller bug
        ret = None
        for j in range(1, t + 1):
            if bits[j:j + k] == w:
                ret = j
                break
        if ret == t:
            cnt += 1
    return cnt

def affine_of_word(w, x):
    """Composite T^t(n) = (3^a n + c) / 2^t for parity word w+x. Exact."""
    word = list(w) + list(x)
    a = 0; c = 0
    for i, bit in enumerate(word):
        if bit == 1:
            c = 3 * c + (1 << i)
            a += 1
    t = len(x)
    return a, c, t

def accepted_words(w, t):
    """All x of length t: avoid completion for t-1 steps, then complete."""
    fail, Q, hcol = kmp_dfa(w)
    out = []
    def rec(state, pref):
        if len(pref) == t - 1:
            for bit in (0, 1):
                tt = state
                ww = w
                while tt and ww[tt] != bit:
                    tt = fail[tt - 1]
                ns = tt + 1 if ww[tt] == bit else (1 if (tt == 0 and ww[0] == bit) else 0)
                if ns == len(w):
                    out.append(list(pref) + [bit])
            return
        for bit in (0, 1):
            tt = state
            ww = w
            while tt and ww[tt] != bit:
                tt = fail[tt - 1]
            ns = tt + 1 if ww[tt] == bit else (1 if (tt == 0 and ww[0] == bit) else 0)
            if ns != len(w):
                rec(ns, pref + [bit])
    rec(fail[len(w) - 1], [])
    return out

def main():
    print("=== CHECK 1: formula vs brute force ===")
    bad = 0; tot = 0
    for k in range(1, 7):
        for r in (range(1 << k) if k > 1 else [0]):
            rstar = r if r > 0 else (1 << k)
            n0 = rstar
            w = terras_parity_bits(n0, k)
            if w[:k] != w:
                continue
            for t in range(1, 13):
                mb = matrix_B(w, t)
                bb = brute_B2(rstar, k, w, t)
                assert bb is not None, (k, r, t)
                tot += 1
                if mb != bb:
                    bad += 1
                    if bad <= 5:
                        print(f"MISMATCH k={k} r={r} t={t}: matrix={mb} brute={bb}")
    print(f"k<=6, all classes, t<=12: {tot} comparisons, {bad} mismatches")
    random.seed(7)
    bad2 = 0
    for _ in range(60):
        k = random.choice([7, 8, 9, 10])
        r = random.randrange(1 << k)
        rstar = r if r > 0 else (1 << k)
        w = terras_parity_bits(rstar, k)
        t = random.randint(1, 9)
        if matrix_B(w, t) != brute_B2(rstar, k, w, t):
            bad2 += 1
            print(f"MISMATCH spot k={k} r={r} t={t}")
    print(f"spot checks k in 7..10: 60 done, {bad2} mismatches")

    print()
    print("=== CHECK 2: merge scan (symbolic cylinder -> affine map injective?) ===")
    coll = 0; scanned = 0
    limits = {1: 20, 2: 20, 3: 18, 4: 16, 5: 14, 6: 12}
    for k, tmax in limits.items():
        for r in (range(1 << k) if k > 1 else [0]):
            rstar = r if r > 0 else (1 << k)
            w = terras_parity_bits(rstar, k)
            seen = {}
            for t in range(1, tmax + 1):
                for x in accepted_words(w, t):
                    a, c, tt = affine_of_word(w, x)
                    key = (a, Fraction(c, 1 << tt))
                    scanned += 1
                    if key in seen and seen[key][0] != x:
                        coll += 1
                        if coll <= 5:
                            print(f"COLLISION k={k} r={r}: {seen[key]} vs t={tt} x={x} key={key}")
                    elif key not in seen:
                        seen[key] = (tuple(x), t)
        print(f"  depth {k}: cumulative branches scanned={scanned}, collisions={coll}")
    print(f"MERGE SCAN RESULT: {coll} collisions over {scanned} branches")

if __name__ == "__main__":
    main()
