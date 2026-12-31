load("//lib/units.star", "round_half_away", "to_celsius")
load("//tests/assert.star", "assert_equal")

def test_converts_to_celsius(config):
    temperatures = [32, 212, -40, 48, 26, 0]

    result = [to_celsius(value) for value in temperatures]

    assert_equal(result, [0, 100, -40, 9, -3, -18])

def test_rounds_halves_away_from_zero(config):
    values = [2.5, -2.5, 2.4, -2.4]

    result = [round_half_away(value) for value in values]

    assert_equal(result, [3, -3, 2, -2])
