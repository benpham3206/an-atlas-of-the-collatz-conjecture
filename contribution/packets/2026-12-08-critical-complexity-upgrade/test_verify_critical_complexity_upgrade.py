"""Exercise the finite witnesses, including inputs that must fail."""

import json
import unittest

from verify_critical_complexity_upgrade import (
    CERTIFICATE,
    check_orbit_prefix,
    check_product,
    check_windows,
    closure_witness,
    compare_cut,
    verify_certificate,
    window_budget,
)


class CriticalComplexityTests(unittest.TestCase):
    def test_saved_certificate_matches_exact_witnesses(self):
        saved = json.loads(CERTIFICATE.read_text(encoding="utf-8"))
        self.assertEqual(verify_certificate(saved), saved)

    def test_signed_orbit_and_opposite_magnitudes(self):
        self.assertEqual(check_orbit_prefix(-97, 7, 30)["endpoint"], 11)
        self.assertEqual(check_product([1, -1, 2, -2], 9), 4)

    def test_cut_thresholds(self):
        for kind, below, above in (("odd_step", 27, 28), ("two_sided", 44, 45)):
            with self.subTest(kind=kind):
                self.assertTrue(compare_cut(kind, below, 10)["holds"])
                self.assertFalse(compare_cut(kind, above, 10)["holds"])
        self.assertFalse(compare_cut("upper_density", 1, 1, 2, 1)["holds"])

    def test_red_block_weight_is_insufficient_to_exclude_word(self):
        with self.assertRaisesRegex(ValueError, "ones block is not excluded"):
            closure_witness(2, 1, 1, 5, 0)

    def test_red_forbidden_word_without_enough_chunks(self):
        with self.assertRaisesRegex(ValueError, "does not contradict"):
            closure_witness(2, 5, 2, 1, 0)

    def test_red_periodic_orbits_cannot_supply_distinct_states(self):
        with self.assertRaisesRegex(ValueError, "repeated numerator"):
            check_orbit_prefix(1, 1, 3)
        with self.assertRaisesRegex(ValueError, "zero numerator"):
            check_orbit_prefix(0, 1, 1)

    def test_red_invalid_denominator(self):
        with self.assertRaisesRegex(ValueError, "positive and odd"):
            check_orbit_prefix(5, 2, 1)

    def test_red_excessive_cut_cannot_supply_window_budget(self):
        with self.assertRaisesRegex(ValueError, "cut is out of range"):
            window_budget(45, 10)

    def test_red_overlap_and_height_fail_before_counting_factors(self):
        with self.assertRaisesRegex(ValueError, "windows overlap"):
            check_windows(27, 1, 12, 9, 6, 14)
        with self.assertRaisesRegex(ValueError, "window height too large"):
            check_windows(27, 1, 60, 8, 10, 5)

    def test_red_certificate_tampering_is_detected(self):
        saved = json.loads(CERTIFICATE.read_text(encoding="utf-8"))
        saved["closure"][0]["cover_bound"] += 1
        with self.assertRaisesRegex(ValueError, "certificate mismatch in closure"):
            verify_certificate(saved)


if __name__ == "__main__":
    unittest.main(verbosity=2)
