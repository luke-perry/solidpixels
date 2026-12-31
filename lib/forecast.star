load("time.star", "time")
load("//lib/conditions.star", "daytime_icon", "precip_type")

def precip_chance(period):
    return int((period.get("probabilityOfPrecipitation") or {}).get("value") or 0)

def has_ended(period, now_unix):
    return time.parse_time(period["endTime"]).unix <= now_unix

def is_day_and_night(first, second):
    return first["isDaytime"] and not second["isDaytime"]

def wetter_period(day, night):
    return night if precip_chance(night) > precip_chance(day) else day

def build_day(day, night):
    wetter = wetter_period(day, night)
    return struct(
        weekday = time.parse_time(day["startTime"]).format("Mon").upper(),
        icon = daytime_icon(day["shortForecast"], precip_chance(day)),
        high = int(day["temperature"]),
        low = int(night["temperature"]),
        chance = precip_chance(wetter),
        precip = precip_type(wetter["shortForecast"]),
    )

def build_days(periods, now_unix, count):
    """Pair each upcoming daytime period with the night that follows it."""
    upcoming = [period for period in periods if not has_ended(period, now_unix)]
    pairs = [
        (upcoming[i], upcoming[i + 1])
        for i in range(len(upcoming) - 1)
        if is_day_and_night(upcoming[i], upcoming[i + 1])
    ]
    return [build_day(day, night) for day, night in pairs[:count]]
