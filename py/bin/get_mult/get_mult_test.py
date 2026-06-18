import unittest

from py.bin.get_mult.get_mult import get_mult


class TestGetMult(unittest.TestCase):
    def test_get_mult(self) -> None:
        self.assertEqual(get_mult(0, 0), 0)
        self.assertEqual(get_mult(1, 2), 2)
        self.assertEqual(get_mult(-7, 11), -77)
        self.assertEqual(get_mult(-5, -1), 5)
        self.assertEqual(get_mult(234, 434), 101556)


if __name__ == "__main__":
    unittest.main()
