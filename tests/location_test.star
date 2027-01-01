load("//lib/location.star", "parse_location", "parse_timezone", "reduce_precision")
load("//tests/assert.star", "assert_equal")

NEW_YORK = {"lat": "40.71", "lng": "-74.01"}
CHARLOTTE = {"lat": "35.23", "lng": "-80.84"}

def test_missing_locations_use_new_york(config):
    missing = [None, "", {}, {"lat": "", "lng": ""}, "{}"]

    result = [parse_location(raw) for raw in missing]

    assert_equal(result, [NEW_YORK] * len(missing))

def test_accepts_objects_and_json_strings(config):
    raw = [
        {"lat": "35.2271", "lng": "-80.8431"},
        {"lat": 35.2271, "lng": -80.8431},
        '{"lat": "35.2271", "lng": "-80.8431", "timezone": "America/New_York"}',
    ]

    result = [parse_location(value) for value in raw]

    assert_equal(result, [CHARLOTTE] * len(raw))

def test_reduces_precision(config):
    coordinates = ["13.05", "-0.001", "144.7937", "-9.999", "7"]

    result = [reduce_precision(value) for value in coordinates]

    assert_equal(result, ["13.05", "0.00", "144.79", "-10.00", "7.00"])

def test_reads_the_timezone(config):
    raw = [
        '{"lat": "51.51", "lng": "-0.13", "timezone": "Europe/London"}',
        {"lat": "51.51", "lng": "-0.13"},
        {"timezone": "Europe/London"},
        None,
    ]

    result = [parse_timezone(value) for value in raw]

    assert_equal(result, ["Europe/London"] + ["America/New_York"] * 3)
