load("//lib/acis.star", "fetch_daily_rain", "fetch_monthly_normals", "save_daily_rain")
load("//tests/assert.star", "assert_equal")

# 2026-12-31 and 2027-01-09, UTC
NOW = 1798754280
JANUARY_9 = NOW + 9 * 24 * 60 * 60
HOUR = 60 * 60
SAVED_RAIN = [["2026-12-30", 1.5]]
NO_NETWORK = "http://127.0.0.1:1"

def at(lat):
    """The stub server chooses its response from the latitude."""
    return {"lat": lat, "lng": "-80.84"}

def test_returns_daily_rain_without_missing_days(config):
    result = fetch_daily_rain(at("35.23"), NOW, config["base"])

    assert_equal((result.status, len(result.rows)), ("ok", 364))
    assert_equal((result.rows[0][0], result.rows[-1][0]), ("2026-01-01", "2026-12-30"))

def test_asks_for_one_year_after_early_january(config):
    result = fetch_daily_rain(at("35.23"), JANUARY_9, config["base"])

    assert_equal(result.rows[0][0], "2027-01-01")

def test_asks_for_last_year_in_early_january(config):
    result = fetch_daily_rain(at("35.25"), NOW + 24 * HOUR, config["base"])

    assert_equal((result.rows[0][0], result.rows[-1][0]), ("2026-01-01", "2026-12-31"))

def test_reports_rain_outside_coverage(config):
    empty_body = fetch_daily_rain(at("51.50"), NOW, config["base"])
    all_missing = fetch_daily_rain(at("50.02"), NOW, config["base"])

    assert_equal([empty_body.status, all_missing.status], ["outside", "outside"])

def test_reports_rain_unavailable(config):
    server_error = fetch_daily_rain(at("50.00"), NOW, config["base"])
    unexpected_body = fetch_daily_rain(at("50.03"), NOW, config["base"])

    assert_equal([server_error.status, unexpected_body.status], ["unavailable", "unavailable"])

def test_falls_back_to_last_good_rain(config):
    location = at("50.00")
    save_daily_rain(location, SAVED_RAIN, NOW - 24 * HOUR)

    result = fetch_daily_rain(location, NOW, config["base"])

    assert_equal((result.status, result.rows), ("ok", SAVED_RAIN))

def test_fresh_rain_skips_the_network(config):
    location = at("50.04")
    save_daily_rain(location, SAVED_RAIN, NOW - HOUR)

    result = fetch_daily_rain(location, NOW, NO_NETWORK)

    assert_equal(result.rows, SAVED_RAIN)

def test_old_rain_is_refreshed(config):
    location = at("35.24")
    save_daily_rain(location, SAVED_RAIN, NOW - 4 * HOUR)

    result = fetch_daily_rain(location, NOW, config["base"])

    assert_equal(len(result.rows), 364)

def test_returns_and_stores_normals(config):
    location = at("35.23")

    first = fetch_monthly_normals(location, config["base"])
    second = fetch_monthly_normals(location, NO_NETWORK)

    assert_equal(first, [2.0] * 12)
    assert_equal(second, first)

def test_normals_can_fail_alone(config):
    location = at("50.01")

    daily = fetch_daily_rain(location, NOW, config["base"])
    normals = fetch_monthly_normals(location, config["base"])

    assert_equal((daily.status, normals), ("ok", None))
