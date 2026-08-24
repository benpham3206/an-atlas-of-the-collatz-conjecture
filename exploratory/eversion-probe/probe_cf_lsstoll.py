#!/usr/bin/env python3
"""Book XI section-5 probe: Lopez-Stoll 2009 Corollary 2 evaluated exactly.

Step zero (per the review-pass warning): transcribe Corollary 2 from the
rendered PDF page (vision-read), verify against the paper's own Example 3
(golden ratio), THEN evaluate at alpha = log_3 2.

Verified reading (matches Example 3 term-by-term):
    -1/Phi(1c_alpha) = B0 + A1/(B1 + A2/(B2 + A3/(B3 + ...)))
    B0 = 3,  B1 = -1,  A1 = 2^q1
    B_{k+1} = 3^{(-1)^{k+1}} * 3^{p_{k-1}} * c_k          (sign in EXPONENT)
    A_{k+1} = 2^{q_{k+1} - q_{k-1}}
    c_k     = (3^{p_k a_{k+1}} - 2^{q_k a_{k+1}}) / (3^{p_k} - 2^{q_k})

All arithmetic exact: residues mod 2^K, inverses via pow(x, -1, mod).
Every denominator in the CF is odd (3-units times odd c_k), divisions legal.
"""

import sys
from decimal import Decimal, getcontext, ROUND_CEILING, ROUND_FLOOR

getcontext().prec = 150


def cf_of(alpha, n_terms):
    """Simple CF [0; a1, a2, ...] of a positive Decimal < 1."""
    quots = []
    x = alpha
    for _ in range(n_terms):
        a = int(x)                      # floor
        quots.append(a)
        frac = x - a
        if frac == 0:
            break
        x = 1 / frac
    return quots                        # quots[0] = 0


def convergents(a_list):
    """Their convention: p_-2=0,q_-2=1; p_-1=1,q_-1=0;
    p_k = a_k p_{k-1} + p_{k-2}; returns list [(p_k, q_k)] for k>=0."""
    pm2, qm2, pm1, qm1 = 0, 1, 1, 0
    out = []
    for k, a in enumerate(a_list):
        pk = a * pm1 + pm2
        qk = a * qm1 + qm2
        out.append((pk, qk))
        pm2, qm2 = pm1, qm1
        pm1, qm1 = pk, qk
    return out


def word_1c(alpha, n):
    """1c_alpha[j] = ceil((j+1)alpha) - ceil(j*alpha), j = 0..n-1."""
    w = []
    prev = Decimal(0).__ceil__() if hasattr(Decimal(0), "__ceil__") else 0
    # use explicit ceiling via ROUND_CEILING
    prev = int((alpha * 0).to_integral_value(rounding=ROUND_CEILING))
    for j in range(n):
        t = alpha * (j + 1)
        c = int(t.to_integral_value(rounding=ROUND_CEILING))
        w.append(c - prev)
        prev = c
    return w


def phi_mod2K(word, K):
    """Phi = -sum_j 2^{d_j}/3^{j+1} mod 2^K (terms d_j >= K vanish)."""
    mod = 1 << K
    u = pow(3, -1, mod)
    total = 0
    j = 0
    for pos, b in enumerate(word[:K]):
        if b:
            j += 1
            total += pow(u, j, mod) * (1 << pos)
    return (-total) % mod


def cf_coeffs(a_list, depth, M):
    """Coefficients as residues mod 2^K=M, everything modular (den of c_k
    is odd: 3^p - 2^q, invertible mod M). Sign convention VERIFIED against
    the paper's Example 7 A/B lists: for level j=k+1, multiply by
    3^{(-1)^{j}} -- i.e. x3 when j even, /3 (inv3 mod M) when j odd."""
    conv = convergents(a_list)
    def pk(k): return conv[k][0]
    def qk(k): return conv[k][1]
    def ak(k): return a_list[k]
    B = [None] * (depth + 1)
    A = [None] * (depth + 1)
    B[0] = 3 % M
    B[1] = (-1) % M
    A[1] = pow(2, qk(1), M)
    inv3 = pow(3, -1, M)
    for k in range(1, depth):
        e_num = pk(k) * ak(k + 1)
        num = (pow(3, e_num, M) - pow(2, qk(k) * ak(k + 1), M)) % M
        den = (pow(3, pk(k), M) - pow(2, qk(k), M)) % M
        ck = (num * pow(den, -1, M)) % M
        j = k + 1
        val = (pow(3, pk(k - 1), M) * ck) % M
        val = (val * 3) % M if j % 2 == 0 else (val * inv3) % M
        B[j] = val
        A[j] = pow(2, qk(j) - qk(k - 1), M)
    return B, A


def cf_eval(B, A, depth, K):
    """Backward evaluation of the generalized CF in Z_2^* (odd units)."""
    mod = 1 << K
    t = B[depth] % mod
    for k in range(depth - 1, 0, -1):
        t = (B[k] + A[k + 1] * pow(t, -1, mod)) % mod
    return (B[0] + A[1] * pow(t, -1, mod)) % mod


def v2(r):
    return (r & -r).bit_length() - 1 if r else 64


def run_case(name, alpha, n_word, K, depth):
    a_list = cf_of(alpha, depth + 2)
    assert a_list[0] == 0
    word = word_1c(alpha, min(n_word, (1 << 14)))
    assert word[0] == 1, "1c_alpha must start with 1"
    phi = phi_mod2K(word, K)
    neg_inv = pow((-phi) % (1 << K), -1, 1 << K)
    B, A = cf_coeffs(a_list, depth, 1 << K)
    rows = []
    for d in range(2, depth + 1):
        val = cf_eval(B, A, d, K)
        rows.append((d, v2((val - neg_inv) % (1 << K))))
    print(f"== {name}  K={K}")
    print(f"   CF prefix: {a_list[:12]}")
    print(f"   -1/Phi v2 = {v2(neg_inv)}")
    print("   depth : v2(CF_d - (-1/Phi))   (higher = converged harder)")
    line = []
    for d, vv in rows:
        line.append(f"{d}:{vv}")
    print("   " + "  ".join(line))
    return rows


def literal_example3(K=256, depth=10):
    """Evaluate the paper's OWN displayed fraction for alpha = 1/gamma:
       3 + 2F1/(-1 + 2F2/(3^(F0+1) + 2F3/(3^(F1-1) + 2F4/(3^(F2+1) + ...
       and compare against my engine at the same depth."""
    F = [0, 1]
    while len(F) < depth + 3:
        F.append(F[-1] + F[-2])
    mod = 1 << K
    # literal display: denominators D_i alternate 3^{F_{i-1}+1} (even idx) / 3^{F_{i-2}-1}-ish;
    # transcribe directly from the display:
    # level structure: 3 + 2F1/(-1 + 2F2/(3^{F0+1} + 2F3/(3^{F1-1} + 2F4/(3^{F2+1} + ...
    # numerators: 2F1, 2F2, 2F3, ... ; denominators after B1=-1: 3^{F0+1}, 3^{F1-1}, 3^{F2+1}, 3^{F3-1}, ...
    def denom(i):  # i>=2: 3^{F_{i-2}+1} if (i even) else 3^{F_{i-3}-1}? -- derive from display pairs
        # display pairs: (2F2 over 3^{F0+1}), (2F3 over 3^{F1-1}), (2F4 over 3^{F2+1}), (2F5 over 3^{F3-1})
        # so numerator 2F_i sits over 3^{F_{i-2}+1} for even i, 3^{F_{i-3}-1}... no:
        # 2F2 -> 3^{F0+1}; 2F3 -> 3^{F1-1}; 2F4 -> 3^{F2+1}; 2F5 -> 3^{F3-1}
        # pattern: exponent = F_{i-2} + 1 if i even else -(F_{i-3} - 1)... just: exp = F_{i-2}+1 (i even), F_{i-3}-1 (i odd)? check i=3: F1-1 ✓ (F_{i-3}=F0=0? no F1-1 uses F1)
        # i=3 -> 3^{F1-1}: exponent F_{i-2}=F1 minus 1 ✓; i=5 -> 3^{F3-1}: F_{i-2}−1 ✓; i=2 -> 3^{F0+1}: F_{i-2}+1 ✓; i=4 -> 3^{F2+1} ✓.
        e = F[i - 2] + (1 if i % 2 == 0 else -1)
        return pow(3, e, mod)
    t = denom(depth)  # deepest shown denominator
    for i in range(depth, 2, -1):
        t = (denom(i) + pow(2, F[i], mod) * pow(t, -1, mod)) % mod
    val = (3 + pow(2, F[1], mod) * pow((-1 + pow(2, F[2], mod) * pow(t, -1, mod)) % mod, -1, mod)) % mod
    print(f"literal Example-3 display eval (depth {depth}): v2={v2(val)}")
    return val


if __name__ == "__main__":
    gamma = (1 + Decimal(5).sqrt()) / 2
    lit = literal_example3()
    run_case("VALIDATION alpha=1/gamma", 1 / gamma, 4000, K=256, depth=14)
    print()
    l32 = Decimal(2).ln() / Decimal(3).ln()   # log_3 2 = 0.6309... (FIXED)
    run_case("PROBE alpha=log_3 2", l32, 16000, K=1024, depth=24)
