import copy
import sys
import unittest
from fractions import Fraction

sys.dont_write_bytecode = True

from verify_odd_run_limit_law import (
    build_certificate,
    exact_quotient,
    replay_certificate,
    terras_rows,
    verify_family,
    verify_ratio_direction,
)


class OddRunLimitLawTests(unittest.TestCase):
    def test_terminal_zero_negative_control(self):
        self.assertEqual(exact_quotient(3, "110", 2, 1), 1)
        with self.assertRaisesRegex(ValueError, "positive and odd"):
            exact_quotient(3, "1", 1, 1)
        with self.assertRaisesRegex(ValueError, "terminal zero"):
            exact_quotient(3, "11", 2, 1)

    def test_sign_swap_negative_control(self):
        rows = terras_rows(5, 5, -1)
        self.assertEqual(exact_quotient(rows[0].value, "110", 2, -1), 1)
        self.assertEqual(exact_quotient(rows[3].value, "110", 2, -1), 1)
        before, after = Fraction(4), Fraction(32, 9)
        verify_ratio_direction(before, after, -1)
        with self.assertRaisesRegex(ValueError, "wrong ratio direction"):
            verify_ratio_direction(before, after, 1)

    def test_family_injects_factors_and_honors_prefix(self):
        family = verify_family("1110100", 6)
        self.assertEqual(family["complete_factor_widths"], [1, 2])
        self.assertEqual([run["r"] for run in family["runs"]], [2, 4, 6, 8, 10, 12])

    def test_certificate_replays_inputs_and_rejects_tampering(self):
        saved = build_certificate({"starts": 20, "steps": 12, "stages": 3, "prefixes": [""]})
        self.assertEqual(replay_certificate(saved), saved)
        tampered = copy.deepcopy(saved)
        tampered["families"][0]["runs"][0]["t"] += 1
        with self.assertRaisesRegex(ValueError, "differs from exact replay"):
            replay_certificate(tampered)


if __name__ == "__main__":
    unittest.main(verbosity=2)
