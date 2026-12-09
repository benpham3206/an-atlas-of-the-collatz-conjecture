"""Verify the odd-run packet with exact arithmetic. Run --replay to check saved evidence."""

import argparse
import hashlib
import json
import re
from dataclasses import dataclass
from fractions import Fraction
from itertools import product
from pathlib import Path


CERTIFICATE = Path(__file__).with_name("odd_run_limit_law_certificate.json")
DEFAULT_INPUTS = {"starts": 2048, "steps": 96, "stages": 14, "prefixes": ["", "1100101"]}


def require(condition, message):
    if not condition:
        raise ValueError(message)


@dataclass(frozen=True)
class OrbitRow:
    value: int
    odd_count: int
    y: Fraction


def terras_rows(start, steps, sign):
    x, odd_count, denominator, y = start, 0, 1, Fraction(1)
    rows = []
    for t in range(steps + 1):
        rows.append(OrbitRow(x, odd_count, y))
        if x % 2:
            x = (3 * x + sign) // 2
            odd_count += 1
            denominator *= 3
        else:
            x //= 2
            y += Fraction(1 << t, denominator)
    return rows


def cleared_rows(start, bits, sign):
    numerator, denominator = 1, 1
    for t in range(len(bits) + 1):
        affine = denominator * start + sign * numerator
        quotient, remainder = divmod(affine, 1 << t)
        require(remainder == 0, f"nonintegral affine value at {t}")
        yield quotient - sign, denominator, numerator
        if t < len(bits):
            if bits[t] == "1":
                numerator *= 3
                denominator *= 3
            else:
                numerator += 1 << t


def exact_quotient(value, bits, length, sign):
    quotient, remainder = divmod(value + sign, 1 << length)
    require(remainder == 0, "shifted state lacks the prescribed divisibility")
    require(quotient > 0 and quotient % 2 == 1, "quotient must be positive and odd")
    require(length > 0 and bits.startswith("1" * length + "0"), "missing exact terminal zero")
    return quotient


def verify_ratio_direction(before, after, sign):
    require(sign * (after - before) > 0, "wrong ratio direction for the map sign")


def verify_orbit(start, steps, sign):
    rows = terras_rows(start, steps, sign)
    bits = "".join(str(row.value % 2) for row in rows)
    for t, (row, cleared) in enumerate(zip(rows, cleared_rows(start, bits[:-1], sign), strict=True)):
        value, denominator, numerator = cleared
        require(value > 0 and value == row.value, f"orbit identity at {(sign, start, t)}")
        require(denominator == 3**row.odd_count, f"odd count at {(sign, start, t)}")
        require(Fraction(numerator, denominator) == row.y, f"Y recurrence at {(sign, start, t)}")

    run_count = scaling_count = sign_count = 0
    previous = None
    for match in re.finditer(r"1+0", bits):
        t, length = match.start(), len(match[0]) - 1
        row = rows[t]
        quotient = exact_quotient(row.value, match[0], length, sign)
        ratio = Fraction(1 << (t + length), 3**row.odd_count)
        require(ratio * quotient == start + sign * row.y, "cleared run identity")
        for offset in range(1, length + 1):
            shifted = rows[t + offset].value + sign
            require(shifted == (1 << (length - offset)) * 3**offset * quotient,
                    "quotient scaling within a run")
            scaling_count += 1
        if previous is not None:
            old_y, old_quotient, old_ratio = previous
            require(old_y < row.y, "normalized sum must increase across separated runs")
            if old_quotient == quotient:
                verify_ratio_direction(old_ratio, ratio, sign)
                sign_count += 1
        previous = row.y, quotient, ratio
        run_count += 1
    return run_count, scaling_count, sign_count


@dataclass(frozen=True)
class Stage:
    factor_at: int
    padding_at: int
    padding_end: int
    run_at: int
    end: int


def family_prefix(prefix, stages):
    """Construct the prefix through the last selected terminal zero."""
    parts = [prefix]
    t, power_two, power_three = len(prefix), 1 << len(prefix), 3**prefix.count("1")
    checkpoints = []

    def append(bits):
        nonlocal t, power_two, power_three
        parts.append(bits)
        t += len(bits)
        power_two <<= len(bits)
        power_three *= 3**bits.count("1")

    for j in range(1, stages + 1):
        factor_at = t + 1
        factor = bin(j + 1)[3:]
        append("0" + factor + "0")
        r = 2 * j
        m = r + 16 * (j + 1)**2
        while power_two << m < power_three:
            append("0")
        while power_two << m >= 3 * power_three:
            append("1")
        padding_at = t
        lower = Fraction(9 * (j + 2), 8 * (j + 1))
        upper = Fraction(9 * (j + 1), 8 * j)
        while True:
            scaled_two = power_two << m
            if (t >= j**4 and lower.numerator * power_three < scaled_two * lower.denominator
                    and scaled_two * upper.denominator < upper.numerator * power_three):
                break
            append("1" if 2 * scaled_two >= 3 * power_three else "0")
        padding_end = t
        append("11" + "0" * (m - r + 1))
        run_at = t
        append("1" * r + "0")
        checkpoints.append(Stage(factor_at, padding_at, padding_end, run_at, t))
    return "".join(parts), checkpoints


def verify_family(prefix, stages):
    word, checkpoints = family_prefix(prefix, stages)
    require(word.startswith(prefix), "family must keep the input prefix")
    word_order = (''.join(bits) for width in range(1, stages + 1)
                  for bits in product("01", repeat=width))
    records, previous_ratio, start = [], None, len(prefix)
    for j, stage in enumerate(checkpoints, 1):
        factor = next(word_order)
        r, t = 2 * j, stage.run_at
        require(stage.factor_at == start + 1 and
                word[start:stage.factor_at + len(factor) + 1] == "0" + factor + "0",
                "injected factor or separator is missing")
        require(word[t - 1:stage.end] == "0" + "1" * r + "0",
                "selected run must be maximal and exact")
        require(stage.end == t + r + 1, "recorded terminal time")
        s = word[:t].count("1")
        ratio = Fraction(2**(t + r), 3**s)
        require(Fraction(j + 2, j + 1) < ratio < Fraction(j + 1, j),
                "selected ratio is outside its strict decreasing bracket")
        require(previous_ratio is None or 1 < ratio < previous_ratio, "selected ratios must decrease")
        previous_ratio = ratio

        m = r + 16 * (j + 1)**2
        require(word[stage.padding_end:t] == "11" + "0" * (m - r + 1),
                "run lead-in does not have the prescribed ratio multiplier")
        time = stage.factor_at + len(factor) + 1
        normalized = Fraction(2**(time + m), 3**word[:time].count("1"))
        while not 1 <= normalized < 3:
            expected = "0" if normalized < 1 else "1"
            require(time < stage.padding_at and word[time] == expected, "normalization step")
            normalized *= 2 if expected == "0" else Fraction(2, 3)
            time += 1
        require(time == stage.padding_at, "normalization cutoff")
        while time <= stage.padding_end:
            hit = time >= j**4 and Fraction(j + 2, j + 1) < Fraction(8, 9) * normalized < Fraction(j + 1, j)
            require(hit == (time == stage.padding_end), "padding must stop at its first admissible hit")
            if hit:
                break
            expected = "1" if normalized >= Fraction(3, 2) else "0"
            require(1 <= normalized < 3 and word[time] == expected, "rotation padding step")
            normalized *= Fraction(2, 3) if expected == "1" else 2
            time += 1
        require(ratio == Fraction(8, 9) * normalized, "padding and literal prefix ratios differ")
        records.append({"t": t, "r": r, "s": s, "factor_at": stage.factor_at})
        start = stage.end

    widths = []
    for k in range(1, (stages + 2).bit_length()):
        if (1 << (k + 1)) - 2 > stages:
            break
        factors = {word[t:t + k] for t in range(len(word) - k + 1)}
        require(len(factors) == 2**k, f"missing binary factor of width {k}")
        widths.append(k)
    return {"length": len(word), "sha256": hashlib.sha256(word.encode("ascii")).hexdigest(),
            "complete_factor_widths": widths, "runs": records}


def build_certificate(inputs):
    for key in ("starts", "steps", "stages"):
        require(type(inputs[key]) is int and inputs[key] > 0, f"{key} must be a positive integer")
    prefixes = inputs["prefixes"]
    require(isinstance(prefixes, list) and prefixes and
            all(isinstance(prefix, str) and set(prefix) <= {"0", "1"} for prefix in prefixes),
            "prefixes must be a nonempty list of binary strings")
    starts, steps, stages = (inputs[key] for key in ("starts", "steps", "stages"))
    orbits = {}
    for sign in (1, -1):
        runs = scaling = same_quotient = 0
        for start in range(1, starts + 1):
            a, b, c = verify_orbit(start, steps, sign)
            runs += a
            scaling += b
            same_quotient += c
        orbits[str(sign)] = {"identity_rows": starts * (steps + 1), "exact_runs": runs,
                            "scaling_checks": scaling, "same_quotient_pairs": same_quotient}
    return {"schema": 1, "inputs": inputs, "orbits": orbits,
            "families": [verify_family(prefix, stages) for prefix in prefixes], "verdict": "PASS"}


def replay_certificate(saved):
    result = build_certificate(saved["inputs"])
    require(result == saved, "saved certificate differs from exact replay")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--replay", action="store_true", help="recompute and check the saved certificate")
    args = parser.parse_args()
    if args.replay:
        result = replay_certificate(json.loads(CERTIFICATE.read_text(encoding="utf-8")))
    else:
        result = build_certificate(DEFAULT_INPUTS)
        CERTIFICATE.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")

    for sign, orbit in result["orbits"].items():
        print(f"3n{int(sign):+d}: {orbit['identity_rows']} identities, {orbit['exact_runs']} exact runs, "
              f"{orbit['scaling_checks']} scaling checks, {orbit['same_quotient_pairs']} same-quotient pairs")
    for prefix, family in zip(result["inputs"]["prefixes"], result["families"], strict=True):
        print(f"prefix {prefix!r}: {len(family['runs'])} selected runs, {family['length']} bits, "
              f"complete factor widths {family['complete_factor_widths']}")
    action = "replayed" if args.replay else "wrote"
    print(f"PASS: {action} {CERTIFICATE.name}")


if __name__ == "__main__":
    main()
