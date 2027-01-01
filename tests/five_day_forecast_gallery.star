load("//apps/five_day_forecast/view.star", "MAX_AGE_SECONDS", "render_page")
load("//lib/screen.star", "render_message")
load("render.star", "render")

# Sample screens for checking the design by eye: npm run gallery

def sample(weekday, icon, high, low, chance, precip):
    return struct(weekday = weekday, icon = icon, high = high, low = low, chance = chance, precip = precip)

SCENES = {
    "mixed_1": [sample("MON", "partly", 52, 38, 10, "none"), sample("TUE", "rain", 47, 36, 80, "rain"), sample("WED", "mix", 38, 29, 60, "mix")],
    "mixed_2": [sample("THU", "snow", 31, 19, 90, "snow"), sample("FRI", "cloud", 35, 22, 20, "snow")],
    "extreme_1": [sample("MON", "storm", 100, 78, 100, "storm"), sample("TUE", "sun", 125, 100, 0, "none"), sample("WED", "wind", 9, -14, 5, "none")],
    "extreme_2": [sample("THU", "fog", -12, -27, 100, "snow"), sample("FRI", "ice", 28, -3, 70, "ice")],
}

MESSAGES = {
    "outside": ["US LOCATIONS", "ONLY"],
    "unavailable": ["WEATHER", "UNAVAILABLE"],
}

def main(config):
    scene = config["scene"]
    if scene in MESSAGES:
        return render_message(MESSAGES[scene], MAX_AGE_SECONDS)
    return render.Root(child = render_page(SCENES[scene]))
