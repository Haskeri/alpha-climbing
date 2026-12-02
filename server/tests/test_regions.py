import sys
import unittest
from pathlib import Path

# Keep the value object independently testable without initializing Flask.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "app"))
from regions import normalize_region


class RegionTests(unittest.TestCase):
    def test_strip(self):
        self.assertEqual(normalize_region("  Кавказ "), "Кавказ")

    def test_empty(self):
        for value in (None, "", "  "):
            self.assertIsNone(normalize_region(value))

    def test_limit(self):
        self.assertEqual(len(normalize_region("A" * 80)), 80)
        with self.assertRaises(ValueError):
            normalize_region("A" * 81)

    def test_type(self):
        with self.assertRaises(ValueError):
            normalize_region(123)
