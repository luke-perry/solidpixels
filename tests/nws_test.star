load("//lib/nws.star", "fetch_forecast", "save_last_good")
load("//tests/assert.star", "assert_equal")

NOW = 1798754280
HOUR = 60 * 60
SAVED = [{"name": "saved"}]

def at(lat):
    """The stub server chooses its response from the latitude."""
    return {"lat": lat, "lng": "-80.84"}

def test_returns_live_periods(config):
    result = fetch_forecast(at("35.23"), NOW, config["base"])

    assert_equal((result.status, len(result.periods)), ("ok", 14))

def test_reports_outside_coverage(config):
    result = fetch_forecast(at("51.50"), NOW, config["base"])

    assert_equal((result.status, result.periods), ("outside", []))

def test_reports_unavailable(config):
    result = [fetch_forecast(at(lat), NOW, config["base"]).status for lat in ["50.00", "50.01"]]

    assert_equal(result, ["unavailable", "unavailable"])

def test_falls_back_to_last_good_forecast(config):
    location = at("50.01")
    save_last_good(location, SAVED, NOW - 2 * HOUR)

    result = fetch_forecast(location, NOW, config["base"])

    assert_equal((result.status, result.periods), ("ok", SAVED))

def test_fresh_forecast_skips_the_network(config):
    location = at("50.02")
    save_last_good(location, SAVED, NOW - 60)

    result = fetch_forecast(location, NOW, "http://127.0.0.1:1")

    assert_equal(result.periods, SAVED)

def test_old_forecast_is_refreshed(config):
    location = at("35.24")
    save_last_good(location, SAVED, NOW - HOUR)

    result = fetch_forecast(location, NOW, config["base"])

    assert_equal(len(result.periods), 14)
