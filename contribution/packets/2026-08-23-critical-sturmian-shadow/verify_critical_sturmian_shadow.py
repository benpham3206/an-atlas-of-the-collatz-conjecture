#!/usr/bin/env python3
"""Critical Sturmian shadow: exact modular arithmetic of Phi(c_alpha).

Measurement only -- see CRITICAL_STURMIAN_SHADOW.md. Exact integer/modular
arithmetic throughout; alpha enters as a high-precision decimal whose floor
decisions are margin-certified inside the certificate. Two independent
computation paths for Phi mod 2^K:
  (i)  direct defining series restricted to d_j < K,
  (ii) the leading-bit recurrence fold of PARTIAL_THEOREMS.md Theorem 2,
and both must agree at every tested K (kill criterion K2).
"""

import json
import sys
from decimal import Decimal, getcontext, ROUND_FLOOR

ALPHA_PREC = 130
N = 16384
MARGIN_MIN = Decimal(10) ** -50
KS = [512, 1024, 2048, 4096]
CONTROL_SEED = 20260823


def alpha_high_precision():
    getcontext().prec = ALPHA_PREC
    return Decimal(2).ln() / Decimal(3).ln()


def characteristic_word(a, n_max):
    """c_p = floor((p+1)a) - floor(p*a), with per-floor margin certification."""
    word = []
    min_margin = None
    fa_prev = (a * 0).to_integral_value(rounding=ROUND_FLOOR)
    frac_prev = a * 0
    for p in range(n_max):
        t = a * (p + 1)
        fl = t.to_integral_value(rounding=ROUND_FLOOR)
        frac = t - fl
        margin = min(frac, 1 - frac)
        if min_margin is None or margin < min_margin:
            min_margin = margin
        word.append(int(fl - fa_prev))
        fa_prev = fl
        frac_prev = frac
    assert min_margin > MARGIN_MIN, min_margin
    return word, min_margin


def phi_direct(word, K):
    """Path (i): Phi mod 2^K straight from the defining series."""
    mod = 1 << K
    u = pow(3, -1, mod)
    total = 0
    j = 0
    for p, b in enumerate(word[:K]):
        if b:
            j += 1
            total += pow(u, j, mod) * (1 << p)
    return (-total) % mod


def phi_fold(word, K):
    """Path (ii): leading-bit recurrence fold, prefix extended until the
    slope factor provably dies (zeros in prefix >= K + 32), then verified
    by doubling the prefix twice (both doublings must agree mod 2^K)."""
    mod = 1 << K
    u = pow(3, -1, mod)

    def fold(m2):
        x = 0
        for b in reversed(word[:m2]):
            if b:
                x = ((2 * x - 1) * u) % mod
            else:
                x = (2 * x) % mod
        return x

    ones_prefix = [0]
    cnt = 0
    for b in word:
        cnt += b
        ones_prefix.append(cnt)
    m2 = 2 * K
    while True:
        eff = min(m2, len(word))
        zeros = eff - ones_prefix[eff]
        if zeros >= K + 32:
            break
        if eff == len(word):
            raise RuntimeError(
                f"word too short for fold extension at K={K} "
                f"(only {zeros} zeros available)"
            )
        m2 *= 2
    val = fold(m2)
    check1 = fold(min(2 * m2, len(word)))
    check2 = fold(len(word)) if len(word) <= 4 * m2 else fold(4 * m2)
    assert val == check1 == check2, "fold doubling disagreement"
    return val, m2


def stats(r, K):
    """Digit statistics of the residue r in [0, 2^K) as a K-bit string."""
    bits = [(r >> (K - 1 - t)) & 1 for t in range(K)]
    ones = sum(bits)
    best_zero = best_one = run = 0
    cur = None
    for b in bits:
        if b == cur:
            run += 1
        else:
            cur, run = b, 1
        if cur == 0:
            best_zero = max(best_zero, run)
        else:
            best_one = max(best_one, run)
    # minimum window period, brute force below the K1 threshold K/8
    min_period = None
    half = K // 4
    base = K // 4
    for p in range(1, K // 8):
        found = False
        for s in range(base, base + half - p + 1):
            if bits[s:s + half] == bits[s + p:s + p + half]:
                found = True
                break
        if found:
            min_period = p
            break
    v2 = K if r == 0 else (r & -r).bit_length() - 1
    return {
        "v2": v2,
        "ones_freq_num": ones,
        "ones_freq_den": K,
        "longest_zero_run": best_zero,
        "longest_one_run": best_one,
        "min_window_period_lt_K_over_8": min_period,
    }


def bernoulli_control(alpha_float, n):
    import random
    rng = random.Random(CONTROL_SEED)
    return [1 if rng.random() < alpha_float else 0 for _ in range(n)]


def main():
    a = alpha_high_precision()
    word, margin = characteristic_word(a, N)
    ones_total = sum(word)
    alpha_float = float(a)
    controls = {
        "bernoulli_a_seeded": bernoulli_control(alpha_float, N),
        "block_mirrored_sturmian": list(reversed(word)),
    }

    cert = {
        "packet": "2026-08-23-critical-sturmian-shadow",
        "status": "ok",
        "alpha_precision_digits": ALPHA_PREC,
        "n_words": N,
        "ones_count": ones_total,
        "ones_freq": ones_total / N,
        "min_floor_margin_str": str(margin),
        "margin_threshold": "1e-50",
        "control_seed": CONTROL_SEED,
        "rows": [],
    }
    k1_hits = []
    for K in KS:
        row = {"K": K}
        subjects = {"sturmian": word}
        subjects.update(controls)
        for name, w in subjects.items():
            p1 = phi_direct(w, K)
            p2, m2 = phi_fold(w, K)
            assert p1 == p2, ("K2 PATH DISAGREEMENT", name, K)
            st = stats(p1, K)
            st["path_agreement"] = True
            st["fold_prefix_len"] = m2 if name == "sturmian" else None
            row[name] = st
            # K1 structure screen on the subject of interest
            if name == "sturmian":
                if st["min_window_period_lt_K_over_8"] is not None:
                    k1_hits.append(("period", K, st["min_window_period_lt_K_over_8"]))
                dev = abs(st["ones_freq_num"] / st["ones_freq_den"] - 0.5)
                if dev > 4.0 / (K ** 0.5):
                    k1_hits.append(("freq", K, dev))
        cert["rows"].append(row)

    cert["k1_screen"] = {
        "hits": k1_hits,
        "outcome": "FIRED" if k1_hits else "NOT FIRED",
    }
    cert["k2_cross_check"] = "PASS (all subjects, all K)"
    cert["k3_note"] = (
        "controls recorded alongside; separation read off the tables, not "
        "asserted by a test"
    )

    out = json.dumps(cert, indent=1, sort_keys=True)
    with open("critical_sturmian_shadow_certificate.json", "w") as f:
        f.write(out + "\n")
    with open("critical_sturmian_shadow_certificate.json") as f:
        assert json.load(f) == cert, "certificate readback mismatch"

    summary = {
        "status": "ok",
        "k1_outcome": cert["k1_screen"]["outcome"],
        "k1_hits": k1_hits,
        "sturmian_rows": [
            {k: v for k, v in r["sturmian"].items()} for r in cert["rows"]
        ],
    }
    print(json.dumps(summary, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
