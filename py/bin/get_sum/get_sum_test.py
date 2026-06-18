import unittest

from py.bin.get_sum.get_sum import get_sum


class TestGetSum(unittest.TestCase):
    def test_get_sum(self) -> None:
        self.assertEqual(get_sum(0, 0), 0)
        self.assertEqual(get_sum(1, 2), 3)
        self.assertEqual(get_sum(-7, 11), 4)
        self.assertEqual(get_sum(-5, -1), -6)
        self.assertEqual(get_sum(234, 434), 668)


if __name__ == "__main__":
    unittest.main()
