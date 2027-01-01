load("time.star", "time")
load("//apps/sunrise_sunset/view.star", "render_sun")
load("//lib/clock.star", "TWELVE_HOUR", "TWENTY_FOUR_HOUR")
load("//lib/sun.star", "sun_day")

# Sample screens for checking the design by eye: npm run gallery

NEW_YORK = struct(lat = "40.71", lng = "-74.01", timezone = "America/New_York")
TROMSO = struct(lat = "69.65", lng = "18.96", timezone = "Europe/Oslo")
REYKJAVIK = struct(lat = "64.15", lng = "-21.94", timezone = "Atlantic/Reykjavik")

def sample(place_name, moment, style = TWELVE_HOUR):
    return struct(place_name = place_name, moment = moment, style = style)

SCENES = {
    "morning": sample(NEW_YORK, "2027-01-01T07:45:00-05:00"),
    "midday": sample(NEW_YORK, "2027-01-01T12:00:00-05:00"),
    "evening": sample(NEW_YORK, "2027-01-01T16:30:00-05:00"),
    "night": sample(NEW_YORK, "2027-01-01T21:00:00-05:00"),
    "long_day": sample(REYKJAVIK, "2027-06-10T09:00:00Z"),
    "short_day": sample(REYKJAVIK, "2027-01-10T12:30:00Z"),
    "shrinking_day": sample(NEW_YORK, "2026-10-01T09:00:00-04:00"),
    "no_change": sample(NEW_YORK, "2026-06-21T15:00:00-04:00"),
    "first_day_back": sample(TROMSO, "2027-01-16T12:00:00+01:00"),
    "24_hour": sample(NEW_YORK, "2027-01-01T15:00:00-05:00", TWENTY_FOUR_HOUR),
    "always_up": sample(TROMSO, "2026-06-21T12:00:00+02:00"),
    "always_down": sample(TROMSO, "2026-12-21T12:00:00+01:00"),
}

def main(config):
    scene = SCENES[config["scene"]]
    chosen = scene.place_name
    sun = sun_day({"lat": chosen.lat, "lng": chosen.lng}, time.parse_time(scene.moment).unix)
    return render_sun(sun, chosen.timezone, scene.style)
