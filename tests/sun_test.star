load("time.star", "time")
load("//lib/clock.star", "TWENTY_FOUR_HOUR", "format_clock")
load("//lib/sun.star", "ALWAYS_DOWN", "ALWAYS_UP", "DAY", "NIGHT", "sun_day")
load("//tests/assert.star", "assert_equal")

NEW_YORK = {"lat": "40.71", "lng": "-74.01"}
TROMSO = {"lat": "69.65", "lng": "18.96"}
APIA = {"lat": "-13.83", "lng": "-171.77"}
AUCKLAND = {"lat": "-36.85", "lng": "174.76"}

def sun_at(location, moment):
    return sun_day(location, time.parse_time(moment).unix)

def test_matches_published_times(config):
    sun = sun_at(NEW_YORK, "2027-01-01T12:00:00-05:00")

    result = [format_clock(unix, "America/New_York", TWENTY_FOUR_HOUR) for unix in [sun.rise, sun.set]]

    assert_equal(result, ["7:20", "16:39"])
    assert_equal(sun.length, 9 * 60 + 19)

def test_follows_the_sun_through_the_day(config):
    moments = ["2027-01-01T%s:00-05:00" % clock for clock in ["00:30", "07:19", "07:20", "16:38", "16:39", "23:00"]]

    result = [sun_at(NEW_YORK, moment).state for moment in moments]

    assert_equal(result, [NIGHT, NIGHT, DAY, DAY, NIGHT, NIGHT])

def test_measures_progress_only_while_up(config):
    halfway = sun_at(NEW_YORK, "2027-01-01T11:59:30-05:00")
    night = sun_at(NEW_YORK, "2027-01-01T20:00:00-05:00")

    assert_equal((halfway.progress, night.progress), (0.5, None))

def test_compares_with_yesterday(config):
    dates = ["2027-01-01", "2026-10-01", "2026-06-21"]

    result = [sun_at(NEW_YORK, date + "T12:00:00-05:00").change for date in dates]

    assert_equal(result, [1, -3, 0])

def test_recognizes_polar_days(config):
    result = [sun_at(TROMSO, moment) for moment in ["2026-06-21T00:30:00Z", "2026-12-21T11:00:00Z"]]

    assert_equal([sun.state for sun in result], [ALWAYS_UP, ALWAYS_DOWN])
    assert_equal([sun.length for sun in result], [None, None])

def test_first_day_back_has_no_change(config):
    first = sun_at(TROMSO, "2027-01-16T11:00:00Z")
    second = sun_at(TROMSO, "2027-01-17T11:00:00Z")

    assert_equal((first.state, first.change), (DAY, None))
    assert_equal(second.change > 0, True)

def test_noon_is_day_near_the_date_line(config):
    result = [
        sun_at(APIA, "2027-01-02T12:00:00+13:00").state,
        sun_at(AUCKLAND, "2027-01-02T12:00:00+13:00").state,
    ]

    assert_equal(result, [DAY, DAY])
