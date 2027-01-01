load("//apps/rainfall/view.star", "AMOUNT_RIGHT", "LEFT", "MAX_BAR_HEIGHT", "RIGHT", "bar_height")
load("//lib/pixel_font.star", "text_rows", "text_width")
load("//lib/rainfall.star", "INCHES", "MILLIMETERS", "format_rain")
load("//tests/assert.star", "assert_equal")

WETTEST_YEAR_INCHES = 393.6
MIN_GAP = 2

def test_widest_year_row_fits(config):
    label_end = LEFT + text_width("2026")
    percent_start = RIGHT - text_width("999%")
    amounts = [format_rain(WETTEST_YEAR_INCHES, unit) for unit in [INCHES, MILLIMETERS]] + ["88.88"]

    amount_starts = [AMOUNT_RIGHT - text_width(amount) for amount in amounts]

    assert_equal([start - label_end >= MIN_GAP for start in amount_starts], [True, True, True])
    assert_equal(percent_start - AMOUNT_RIGHT >= MIN_GAP, True)

def test_bars_stay_in_their_space(config):
    result = [bar_height(inches, 10.0) for inches in [0, 0.01, 5, 10]]

    assert_equal(result, [0, 1, MAX_BAR_HEIGHT // 2, MAX_BAR_HEIGHT])

def test_dry_year_has_no_bars(config):
    assert_equal(bar_height(0.0, 0.0), 0)

def test_draws_a_narrow_decimal_point(config):
    result = text_rows("1.1")

    assert_equal(result, [".#.....#.", "##....##.", ".#.....#.", ".#.....#.", "###.#.###"])
