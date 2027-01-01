load("sunrise.star", "sunrise")
load("time.star", "time")
load("//lib/units.star", "round_half_away")

DAY = "day"
NIGHT = "night"
ALWAYS_UP = "always_up"
ALWAYS_DOWN = "always_down"

SECONDS_PER_MINUTE = 60
SECONDS_PER_DAY = 24 * 60 * 60

# The sun moves one degree of longitude every four minutes.
SECONDS_PER_DEGREE = 240

# The sun's center is this far below the horizon at sunrise, in degrees.
SUNRISE_ELEVATION = -0.833

def sun_result(state, rise = None, set = None, progress = None, length = None, change = None):
    return struct(state = state, rise = rise, set = set, progress = progress, length = length, change = change)

def solar_noon(lng, now_unix):
    """Return noon by the sun for today. Clock dates can be a day off from it, as in Samoa."""
    offset = int(lng * SECONDS_PER_DEGREE)
    solar_day = (int(now_unix) + offset) // SECONDS_PER_DAY
    return solar_day * SECONDS_PER_DAY + SECONDS_PER_DAY // 2 - offset

def sun_times(lat, lng, noon_unix):
    """Return exact (rise, set) times around a solar noon, or None if the sun does not do both."""
    # sunrise.star reads only the date, so pass noon UTC on the solar date.
    date = time.from_timestamp(noon_unix + int(lng * SECONDS_PER_DEGREE)).in_location("UTC")
    rise = sunrise.sunrise(lat, lng, date)
    set_time = sunrise.sunset(lat, lng, date)
    return (rise.unix, set_time.unix) if rise and set_time else None

def polar_state(lat, lng, noon_unix):
    is_up_at_noon = sunrise.elevation(lat, lng, time.from_timestamp(noon_unix)) > SUNRISE_ELEVATION
    return ALWAYS_UP if is_up_at_noon else ALWAYS_DOWN

def to_nearest_minute(seconds):
    return round_half_away(seconds / SECONDS_PER_MINUTE)

def length_change(today, yesterday):
    """Return minutes of daylight gained since yesterday, or None without a day to compare."""
    if yesterday == None:
        return None
    return to_nearest_minute((today[1] - today[0]) - (yesterday[1] - yesterday[0]))

def sun_day(location, now_unix):
    """Describe today's sun. Times are rounded to the minute, and progress is None at night."""
    lat = float(location["lat"])
    lng = float(location["lng"])
    noon = solar_noon(lng, now_unix)
    today = sun_times(lat, lng, noon)
    if today == None:
        return sun_result(polar_state(lat, lng, noon))

    rise, set_time = [to_nearest_minute(unix) * SECONDS_PER_MINUTE for unix in today]
    is_up = rise <= now_unix and now_unix < set_time
    return sun_result(
        DAY if is_up else NIGHT,
        rise = rise,
        set = set_time,
        progress = (now_unix - rise) / (set_time - rise) if is_up else None,
        length = (set_time - rise) // SECONDS_PER_MINUTE,
        change = length_change(today, sun_times(lat, lng, noon - SECONDS_PER_DAY)),
    )
