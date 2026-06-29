from py.bin.get_mult.get_mult import get_mult


def test_get_mult() -> None:
    assert get_mult(0, 0) == 0
    assert get_mult(1, 2) == 2
    assert get_mult(-7, 11) == -77
    assert get_mult(-5, -1) == 5
    assert get_mult(234, 434) == 101556
