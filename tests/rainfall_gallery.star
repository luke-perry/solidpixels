load("//apps/rainfall/view.star", "MAX_AGE_SECONDS", "render_rainfall")
load("//lib/rainfall.star", "INCHES", "MILLIMETERS", "add_up", "percent_of_normal")
load("//lib/screen.star", "render_message")

# Sample screens for checking the design by eye: npm run gallery

CITY = [2.45, 2.45, 3.49, 2.53, 3.08, 2.38, 5.52, 8.18, 4.80, 2.04, 4.62, 7.87]
CITY_NORMALS = [3.73, 3.07, 4.39, 4.02, 4.04, 4.57, 4.61, 4.44, 4.18, 4.19, 3.35, 4.47]
WET = [9.1, 8.4, 14.2, 13.6, 8.3, 7.2, 10.9, 11.8, 9.7, 10.3, 15.1, 12.4]
WET_NORMALS = [9.0, 9.4, 13.5, 11.6, 8.1, 7.4, 10.7, 9.8, 9.9, 9.7, 15.5, 11.5]
DESERT = [0.31, 0.62, 0.12, 0, 0, 0, 0.44, 0.21, 0, 0.18, 0.05, 0.36]
DESERT_NORMALS = [0.55, 0.8, 0.42, 0.2, 0.08, 0.04, 0.4, 0.33, 0.25, 0.28, 0.3, 0.5]

def sample(monthly, normals, day = 31, unit = INCHES, year = 2026):
    summary = struct(
        year = year,
        month = len(monthly),
        day = day,
        monthly = monthly,
        month_total = monthly[-1],
        year_total = add_up(monthly),
    )
    return struct(summary = summary, normals = normals, unit = unit)

SCENES = {
    "full_year": sample(CITY, CITY_NORMALS),
    "mid_year": sample(CITY[:6] + [2.6], CITY_NORMALS, day = 15),
    "early_january": sample([0.42], CITY_NORMALS, day = 9, year = 2027),
    "wet": sample(WET, WET_NORMALS),
    "wet_mm": sample(WET, WET_NORMALS, unit = MILLIMETERS),
    "desert": sample(DESERT, DESERT_NORMALS),
    "dry_no_normals": sample([0, 0], None, day = 3),
    "no_normals": sample(CITY, None),
}

MESSAGES = {
    "outside": ["NO DATA", "FOR THIS AREA"],
    "unavailable": ["RAINFALL", "UNAVAILABLE"],
}

def main(config):
    scene = config["scene"]
    if scene in MESSAGES:
        return render_message(MESSAGES[scene], MAX_AGE_SECONDS)
    chosen = SCENES[scene]
    percent = percent_of_normal(chosen.normals, chosen.summary)
    return render_rainfall(chosen.summary, chosen.normals, percent, chosen.unit)
