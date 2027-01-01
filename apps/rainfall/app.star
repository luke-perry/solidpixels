load("schema.star", "schema")
load("time.star", "time")
load("//apps/rainfall/view.star", "MAX_AGE_SECONDS", "render_rainfall")
load("//lib/acis.star", "fetch_daily_rain", "fetch_monthly_normals")
load("//lib/location.star", "parse_location")
load("//lib/rainfall.star", "INCHES", "MILLIMETERS", "percent_of_normal", "summarize_rain")
load("//lib/screen.star", "render_message")

MESSAGES = {
    "outside": ["NO DATA", "FOR THIS AREA"],
    "unavailable": ["RAINFALL", "UNAVAILABLE"],
}

def main(config):
    location = parse_location(config.get("location"))
    result = fetch_daily_rain(location, time.now().unix)
    if result.status != "ok":
        return render_message(MESSAGES[result.status], MAX_AGE_SECONDS)

    summary = summarize_rain(result.rows)
    normals = fetch_monthly_normals(location)
    return render_rainfall(summary, normals, percent_of_normal(normals, summary), config.get("unit", INCHES))

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Location(
                id = "location",
                name = "Location",
                desc = "Place to track. Lower 48 US states and Hawaii only.",
                icon = "locationDot",
                required = True,
            ),
            schema.Dropdown(
                id = "unit",
                name = "Rainfall unit",
                desc = "Unit for month and year totals.",
                icon = "ruler",
                default = INCHES,
                options = [
                    schema.Option(value = INCHES, display = "Inches"),
                    schema.Option(value = MILLIMETERS, display = "Millimeters"),
                ],
            ),
        ],
    )
