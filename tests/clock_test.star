load("time.star", "time")
load("//lib/clock.star", "TWELVE_HOUR", "TWENTY_FOUR_HOUR", "format_change", "format_clock", "format_duration")
load("//tests/assert.star", "assert_equal")

MOMENTS = [
    time.parse_time("2027-01-01T%s:00Z" % clock).unix
    for clock in ["00:05", "07:20", "12:00", "16:39"]
]

def test_formats_twelve_hour_times(config):
    result = [format_clock(unix, "UTC", TWELVE_HOUR) for unix in MOMENTS]

    assert_equal(result, ["12:05A", "7:20A", "12:00P", "4:39P"])

def test_formats_twenty_four_hour_times(config):
    result = [format_clock(unix, "UTC", TWENTY_FOUR_HOUR) for unix in MOMENTS]

    assert_equal(result, ["0:05", "7:20", "12:00", "16:39"])

def test_uses_the_timezone(config):
    result = format_clock(MOMENTS[2], "America/New_York", TWELVE_HOUR)

    assert_equal(result, "7:00A")

def test_formats_durations(config):
    result = [format_duration(minutes) for minutes in [559, 62, 5]]

    assert_equal(result, ["9H 19M", "1H 2M", "0H 5M"])

def test_formats_changes_with_a_sign(config):
    result = [format_change(minutes) for minutes in [1, -3, 0]]

    assert_equal(result, ["+1M", "-3M", "0M"])
