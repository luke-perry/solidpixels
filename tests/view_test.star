load("//apps/five_day_forecast/view.star", "COLUMN_WIDTH")
load("//lib/pixel_art.star", "art_width", "row_runs")
load("//lib/pixel_font.star", "text_rows", "text_width")
load("//lib/weather_icons.star", "PRECIP_COLORS", "PRECIP_GLYPHS", "WEATHER_ICONS")
load("//tests/assert.star", "assert_equal")

ICON_HEIGHT_LIMIT = 12

def test_splits_rows_into_runs(config):
    result = row_runs(".OO.YB")

    assert_equal(result, [(1, 2, "O"), (4, 1, "Y"), (5, 1, "B")])

def test_icons_fit_their_space(config):
    result = [
        name
        for name, rows in WEATHER_ICONS.items()
        if art_width(rows) > COLUMN_WIDTH or len(rows) > ICON_HEIGHT_LIMIT
    ]

    assert_equal(result, [])

def test_every_precip_type_has_glyph_and_color(config):
    assert_equal(sorted(PRECIP_GLYPHS), sorted(PRECIP_COLORS))

def test_extreme_values_fit_a_column(config):
    pairs = [(100, 78), (125, 100), (-10, -20), (9, -14)]

    result = [text_width(str(high)) + text_width(str(low)) <= COLUMN_WIDTH for high, low in pairs]

    assert_equal(result, [True, False, True, True])

def test_draws_text_with_a_narrow_minus(config):
    result = text_rows("-1")

    assert_equal(result, ["....#.", "...##.", "##..#.", "....#.", "...###"])
