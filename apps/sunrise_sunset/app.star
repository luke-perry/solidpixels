load("schema.star", "schema")
load("time.star", "time")
load("//apps/sunrise_sunset/view.star", "render_sun")
load("//lib/clock.star", "TWELVE_HOUR", "TWENTY_FOUR_HOUR")
load("//lib/location.star", "parse_location", "parse_timezone")
load("//lib/sun.star", "sun_day")

def main(config):
    raw_location = config.get("location")
    sun = sun_day(parse_location(raw_location), time.now().unix)
    return render_sun(sun, parse_timezone(raw_location), config.get("time_format", TWELVE_HOUR))

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Location(
                id = "location",
                name = "Location",
                desc = "Place to show sunrise and sunset for.",
                icon = "locationDot",
                required = True,
            ),
            schema.Dropdown(
                id = "time_format",
                name = "Time format",
                desc = "How to show sunrise and sunset times.",
                icon = "clock",
                default = TWELVE_HOUR,
                options = [
                    schema.Option(value = TWELVE_HOUR, display = "12-hour"),
                    schema.Option(value = TWENTY_FOUR_HOUR, display = "24-hour"),
                ],
            ),
        ],
    )
