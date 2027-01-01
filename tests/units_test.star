load("//lib/units.star", "format_fixed", "round_half_away", "to_celsius", "to_millimeters")
load("//tests/assert.star", "assert_equal")

def test_converts_to_celsius(config):
    temperatures = [32, 212, -40, 48, 26, 0]

    result = [to_celsius(value) for value in temperatures]

    assert_equal(result, [0, 100, -40, 9, -3, -18])

def test_rounds_halves_away_from_zero(config):
    values = [2.5, -2.5, 2.4, -2.4]

    result = [round_half_away(value) for value in values]

    assert_equal(result, [3, -3, 2, -2])

def test_converts_to_millimeters(config):
    result = [to_millimeters(inches) for inches in [0, 1, 7.87]]

    assert_equal(result, [0, 25, 200])

def test_formats_fixed_decimals(config):
    result = [format_fixed(0.05, 2), format_fixed(-0.5, 2), format_fixed(9.96, 1), format_fixed(3, 2)]

    assert_equal(result, ["0.05", "-0.50", "10.0", "3.00"])
