load("//apps/sunrise_sunset/view.star", "CHANGE_Y", "HORIZON_Y", "LEFT", "LENGTH_Y", "POLAR_LABELS", "RIGHT", "SUN_ART", "arc_point", "change_color")
load("//lib/pixel_font.star", "text_rows", "text_width")
load("//lib/screen.star", "SCREEN_WIDTH", "center_in")
load("//tests/assert.star", "assert_equal")

MIN_GAP = 2
SUN_RADIUS = len(SUN_ART) // 2
TEXT_HEIGHT = 5

def touches_sun(progress, text, text_y):
    """Check the sun's square, plus one pixel around it, against a centered label."""
    x, y = arc_point(progress)
    reach = SUN_RADIUS + 1
    width = text_width(text)
    left = center_in(SCREEN_WIDTH, width)
    is_beside = x + reach >= left and x - reach < left + width
    is_level = y + reach >= text_y and y - reach < text_y + TEXT_HEIGHT
    return is_beside and is_level

def test_sun_follows_the_arc_on_screen(config):
    result = [arc_point(progress) for progress in [0, 0.5, 1]]

    assert_equal(result, [(2, HORIZON_Y), (31, 3), (61, HORIZON_Y)])
    assert_equal(result[1][1] - SUN_RADIUS >= 0, True)

def test_widest_times_fit_side_by_side(config):
    width = text_width("12:58A")

    assert_equal((RIGHT - width) - (LEFT + width) >= MIN_GAP, True)

def test_labels_never_touch_the_sun(config):
    labels = [("23H 58M", LENGTH_Y), ("+88M", CHANGE_Y)]

    result = [
        (text, step)
        for text, y in labels
        for step in range(401)
        if touches_sun(step / 400, text, y)
    ]

    assert_equal(result, [])

def test_polar_labels_fit(config):
    result = [text_width(label) <= RIGHT - LEFT for label in POLAR_LABELS.values()]

    assert_equal(result, [True, True])

def test_change_colors_differ(config):
    result = [change_color(change) for change in [1, 0, -1]]

    assert_equal(len({color: True for color in result}), 3)

def test_draws_plus_and_narrow_colon(config):
    result = text_rows("+:")

    assert_equal(result, [".....", ".#..#", "###..", ".#..#", "....."])
