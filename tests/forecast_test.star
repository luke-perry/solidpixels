load("encoding/json.star", "json")
load("time.star", "time")
load("//lib/forecast.star", "build_days")
load("//tests/assert.star", "assert_equal")

def days_at(config, moment, count = 5):
    return build_days(json.decode(config["charlotte"]), time.parse_time(moment).unix, count)

def weekdays(days):
    return [day.weekday for day in days]

def test_builds_five_days(config):
    result = days_at(config, "2026-12-31T16:58:00-05:00")

    assert_equal(weekdays(result), ["THU", "FRI", "SAT", "SUN", "MON"])
    assert_equal([(day.high, day.low) for day in result], [(48, 26), (53, 33), (60, 33), (50, 29), (50, 35)])

def test_uses_higher_chance_with_its_type(config):
    result = days_at(config, "2026-12-31T16:58:00-05:00")

    assert_equal([(day.icon, day.chance, day.precip) for day in result[3:]], [("sun", 0, "none"), ("sun", 38, "rain")])

def test_evening_starts_with_tomorrow(config):
    result = days_at(config, "2026-12-31T18:00:00-05:00")

    assert_equal(weekdays(result), ["FRI", "SAT", "SUN", "MON", "TUE"])

def test_after_midnight_starts_with_the_coming_day(config):
    result = days_at(config, "2027-01-02T02:00:00-05:00")

    assert_equal(weekdays(result)[0], "SAT")

def test_stale_data_has_too_few_days(config):
    result = days_at(config, "2027-01-04T12:00:00-05:00")

    assert_equal(weekdays(result), ["MON", "TUE", "WED"])

def test_missing_chance_counts_as_zero(config):
    periods = [
        dict(period, probabilityOfPrecipitation = {"value": None})
        for period in json.decode(config["charlotte"])
    ]

    result = build_days(periods, 0, 1)

    assert_equal(result[0].chance, 0)
