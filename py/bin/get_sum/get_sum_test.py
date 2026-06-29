from py.bin.get_sum.get_sum import get_sum


def test_get_sum() -> None:
    assert get_sum(0, 0) == 0
    assert get_sum(1, 2) == 3
    assert get_sum(-7, 11) == 4
    assert get_sum(-5, -1) == -6
    assert get_sum(234, 434) == 668
