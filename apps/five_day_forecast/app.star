load("schema.star", "schema")
load("time.star", "time")
load("//apps/five_day_forecast/view.star", "MAX_AGE_SECONDS", "render_forecast")
load("//lib/forecast.star", "build_days")
load("//lib/location.star", "parse_location")
load("//lib/nws.star", "fetch_forecast")
load("//lib/screen.star", "render_message")
load("//lib/units.star", "to_celsius")

DAY_COUNT = 5
FAHRENHEIT = "fahrenheit"
CELSIUS = "celsius"

def convert_day(day):
    return struct(
        weekday = day.weekday,
        icon = day.icon,
        high = to_celsius(day.high),
        low = to_celsius(day.low),
        chance = day.chance,
        precip = day.precip,
    )

def in_unit(days, unit):
    return [convert_day(day) for day in days] if unit == CELSIUS else days

def main(config):
    now_unix = time.now().unix
    result = fetch_forecast(parse_location(config.get("location")), now_unix)
    if result.status == "outside":
        return render_message(["US LOCATIONS", "ONLY"], MAX_AGE_SECONDS)

    days = build_days(result.periods, now_unix, DAY_COUNT)
    if len(days) < DAY_COUNT:
        return render_message(["WEATHER", "UNAVAILABLE"], MAX_AGE_SECONDS)
    return render_forecast(in_unit(days, config.get("unit", FAHRENHEIT)))

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Location(
                id = "location",
                name = "Location",
                desc = "Place to forecast. US states and territories only.",
                icon = "locationDot",
                required = True,
            ),
            schema.Dropdown(
                id = "unit",
                name = "Temperature unit",
                desc = "Unit for highs and lows.",
                icon = "temperature",
                default = FAHRENHEIT,
                options = [
                    schema.Option(value = FAHRENHEIT, display = "Fahrenheit"),
                    schema.Option(value = CELSIUS, display = "Celsius"),
                ],
            ),
        ],
    )
