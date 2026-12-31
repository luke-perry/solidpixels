load("//lib/conditions.star", "daytime_icon", "precip_type")
load("//tests/assert.star", "assert_equal")

# Text seen in live NWS forecasts, plus less common conditions.
PRECIP_CASES = {
    "Sunny": "none",
    "Areas Of Fog then Areas Of Freezing Fog": "none",
    "Chance Light Rain": "rain",
    "Chance Rain Showers": "rain",
    "Patchy Drizzle": "rain",
    "Light Snow Likely": "snow",
    "Chance Snow Showers": "snow",
    "Rain And Snow Showers Likely": "mix",
    "Chance Light Rain then Slight Chance Rain And Snow": "mix",
    "Freezing Rain": "ice",
    "Chance Rain And Sleet": "ice",
    "Showers And Thunderstorms": "storm",
}

# (text, chance, expected icon)
ICON_CASES = [
    ("Sunny", 0, "sun"),
    ("Mostly Sunny", 10, "sun"),
    ("Partly Sunny", 7, "partly"),
    ("Mostly Cloudy", 13, "cloud"),
    ("Partly Sunny then Slight Chance Light Snow", 20, "partly"),
    ("Partly Sunny then Chance Light Snow", 30, "snow"),
    ("Cloudy then Chance Rain And Snow Showers", 47, "mix"),
    ("Mostly Sunny then Mostly Cloudy", 0, "sun"),
    ("Slight Chance Light Rain", 20, "rain"),
    ("Patchy Fog then Sunny", 0, "sun"),
    ("Areas Of Fog", 0, "fog"),
    ("Breezy", 0, "wind"),
    ("Something New", 0, "cloud"),
    ("", 0, "cloud"),
]

def test_classifies_precipitation(config):
    result = {text: precip_type(text) for text in PRECIP_CASES}

    assert_equal(result, PRECIP_CASES)

def test_chooses_daytime_icon(config):
    result = [(text, chance, daytime_icon(text, chance)) for text, chance, _ in ICON_CASES]

    assert_equal(result, ICON_CASES)
