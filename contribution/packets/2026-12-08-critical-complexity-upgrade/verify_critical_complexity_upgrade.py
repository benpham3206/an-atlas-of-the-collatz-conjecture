"""Recompute finite checks with integer arithmetic and compare the certificate."""

import argparse
from itertools import product
import json
from math import prod
from pathlib import Path


CERTIFICATE = Path(__file__).with_name("critical_complexity_upgrade_certificate.json")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def closure_witness(cap, denominator, forbidden_length, chunks, remainder):
    """Check a finite contradiction between the two conditional complexity bounds."""
    require(cap > 0 and denominator > 0 and denominator % 2 == 1, "invalid cap or denominator")
    require(forbidden_length > 0 and chunks > 0, "empty chunk witness")
    require(0 <= remainder < forbidden_length, "invalid remainder")
    m = forbidden_length
    k = m * chunks + remainder
    require(3**m > cap * 2**m, "ones block is not excluded")
    cover = (2**m - 1)**chunks * 2**remainder
    entropy_multiple = 2 * cap * denominator * cover
    require(entropy_multiple < 2**k, "chunk cover does not contradict the entropy bound")
    return {
        "cap": cap, "denominator": denominator, "forbidden_length": m,
        "chunks": chunks, "remainder": remainder, "factor_length": k,
        "ones_weight": 3**m, "cap_weight": cap * 2**m, "cover_bound": cover,
        "entropy_multiple": entropy_multiple, "full_word_count": 2**k,
    }


def count_avoiding_ones(m, chunks, remainder):
    """Enumerate small words using a sliding forbidden block across chunk boundaries."""
    k = m * chunks + remainder
    forbidden = "1" * m
    legal = sum(forbidden not in "".join(bits) for bits in product("01", repeat=k))
    cover = (2**m - 1)**chunks * 2**remainder
    require(legal <= cover, "aligned chunks fail to cover all avoiding words")
    return {"m": m, "chunks": chunks, "remainder": remainder, "legal": legal, "cover": cover}


def orbit(a, d, steps):
    require(d > 0 and d % 2 == 1, "denominator must be positive and odd")
    require(steps >= 0, "negative step count")
    values = [a]
    for _ in range(steps):
        y = values[-1]
        values.append((3 * y + d) // 2 if y % 2 else y // 2)
    return values


def check_distinct(values):
    require(all(values), "zero numerator")
    require(len(set(values)) == len(values), "repeated numerator")


def check_product(values, d):
    """Check the signed-code bound and the exact all-step and odd-step products."""
    check_distinct(values)
    magnitudes = [abs(y) for y in values]
    codes = [2 * abs(y) - (y > 0) for y in values]
    require(len(set(codes)) == len(codes) and all(codes), "invalid signed magnitude codes")
    size = len(values)
    allowance = (size + 1)**(2 * d)
    code_product = prod(codes)
    require(prod(c + 2 * d for c in codes) <= allowance * code_product, "shifted code product")
    magnitude_product = prod(magnitudes)
    require(prod(m + d for m in magnitudes) <= allowance * magnitude_product,
            "shifted magnitude product")
    odd_magnitudes = [abs(y) for y in values if y % 2]
    require(prod(3 * m + d for m in odd_magnitudes)
            <= allowance * prod(3 * m for m in odd_magnitudes), "odd-step product")
    return magnitude_product


def check_orbit_prefix(a, d, length):
    values = orbit(a, d, length)
    check_distinct(values)
    coefficient, offset, scale = 1, 0, 1
    ones, largest = 0, abs(a) + d
    for j, value in enumerate(values):
        require(scale * value == coefficient * a + d * offset, "affine recurrence mismatch")
        largest = max(largest, abs(value) + d)
        require(2**ones * largest <= 3**ones * (abs(a) + d), "odd-step prefix height")
        envelope = (j + 1)**(2 * d)
        require(scale * abs(value) <= coefficient * abs(a) * envelope, "forward telescope")
        require(coefficient * abs(a) <= scale * abs(value) * envelope, "reverse telescope")
        if value % 2:
            ones += 1
            coefficient *= 3
            offset = 3 * offset + scale
        scale *= 2
    return {
        "a": a, "d": d, "length": length, "endpoint": values[-1],
        "ones": sum(y % 2 for y in values[:-1]), "max_shifted_height": largest,
        "magnitude_product": check_product(values[:-1], d),
        "reverse_magnitude_product": check_product(values[1:], d),
    }


def compare_cut(kind, p, r, u=None, v=None):
    require(p >= 0 and r > 0, "invalid rational cut")
    if kind == "odd_step":
        left, right = 3**p, 2**p * 3**r
    elif kind == "two_sided":
        left, right = 3**p, 2**(p + r) * 3**r
    elif kind == "upper_density":
        require(u is not None and v is not None and u >= 0 and v > 0, "invalid density cut")
        left, right = 3**(p * u), 2**((p + r) * v)
    else:
        raise ValueError("unknown cut")
    return {"left": left, "right": right, "holds": left < right}


def window_budget(p, r):
    require(compare_cut("two_sided", p, r)["holds"], "two-sided cut is out of range")
    s = max(0, p - r)
    t = 1
    while 6 * 3**(s * t) >= 2**((s + 2 * r) * t):
        t += 1
    width = 2 * r * t
    forward = s * t + 1
    backward = width - 2
    require(p * width <= r * (2 * forward + backward), "window count budget")
    require(3**forward < 2**(forward + backward), "window height budget")
    return {"p": p, "r": r, "scale": t, "width": width,
            "forward": forward, "backward": backward}


def check_windows(a, d, endpoint, forward, backward, width):
    require(endpoint >= forward + backward, "windows overlap")
    require(min(forward, backward) >= 0 and width > 0, "invalid window")
    indices = list(range(forward)) + list(range(endpoint - backward, endpoint + forward + 1))
    y = orbit(a, d, indices[-1] + width - 1)
    selected = [y[i] for i in indices]
    check_distinct(selected)
    require(all(2 * abs(value) < 2**width for value in selected), "window height too large")
    residues = {value % 2**width for value in selected}
    factors = {tuple(value % 2 for value in y[i:i + width]) for i in indices}
    require(len(residues) == len(indices), "small heights have a residue collision")
    require(len(factors) == len(indices), "small heights have a factor collision")
    return {"a": a, "d": d, "endpoint": endpoint, "forward": forward, "backward": backward,
            "width": width, "max_abs_height": max(map(abs, selected)), "distinct_factors": len(factors)}


def build_certificate():
    cuts = [
        ("odd_step", 27, 10, None, None, True),
        ("odd_step", 28, 10, None, None, False),
        ("two_sided", 44, 10, None, None, True),
        ("two_sided", 45, 10, None, None, False),
        ("upper_density", 17, 1, 2, 3, True),
        ("upper_density", 18, 1, 2, 3, False),
    ]
    cut_checks = []
    for kind, p, r, u, v, expected in cuts:
        result = compare_cut(kind, p, r, u, v)
        require(result["holds"] == expected, f"unexpected result for {kind} cut {p}/{r}")
        cut_checks.append({"kind": kind, "p": p, "r": r, "u": u, "v": v, **result})
    return {
        "schema_version": 1,
        "closure": [
            closure_witness(1, 1, 1, 2, 0),
            closure_witness(2, 5, 2, 12, 1),
            closure_witness(5, 3, 4, 53, 3),
        ],
        "small_word_counts": [
            count_avoiding_ones(1, 5, 0),
            count_avoiding_ones(2, 4, 1),
            count_avoiding_ones(3, 3, 2),
        ],
        "prefixes": [
            check_orbit_prefix(27, 1, 70),
            check_orbit_prefix(27, 5, 20),
            check_orbit_prefix(-97, 7, 30),
            check_orbit_prefix(871, 1, 100),
        ],
        "signed_product_control": check_product([1, -1, 2, -2, 10**6], 9),
        "cuts": cut_checks,
        "window_budgets": [window_budget(44, 10), window_budget(1, 2)],
        "windows": [
            check_windows(27, 1, 60, 8, 10, 14),
            check_windows(871, 1, 100, 10, 14, 18),
        ],
    }


def verify_certificate(saved):
    expected = build_certificate()
    for key, value in expected.items():
        require(json.dumps(saved.get(key), sort_keys=True) == json.dumps(value, sort_keys=True),
                f"certificate mismatch in {key}")
    require(set(saved) == set(expected), "unexpected certificate fields")
    return expected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="regenerate the packet certificate")
    args = parser.parse_args()
    try:
        if args.write:
            expected = build_certificate()
            CERTIFICATE.write_text(json.dumps(expected, indent=2) + "\n", encoding="utf-8")
        saved = json.loads(CERTIFICATE.read_text(encoding="utf-8"))
        require(isinstance(saved, dict), "certificate must be a JSON object")
        evidence = verify_certificate(saved)
    except (OSError, ValueError) as error:
        parser.exit(1, f"verdict FAIL: {error}\n")
    print(f"closure inequalities: {len(evidence['closure'])}")
    print(f"exhaustive binary word counts: {len(evidence['small_word_counts'])}")
    print(f"distinct-orbit prefix checks: {len(evidence['prefixes'])}")
    print(f"strict rational cuts: {len(evidence['cuts'])}")
    print(f"integer window budgets: {len(evidence['window_budgets'])}")
    print(f"finite collision-free windows: {len(evidence['windows'])}")
    print("verdict PASS")


if __name__ == "__main__":
    main()
