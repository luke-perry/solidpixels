PRECIP_ICON_MIN_CHANCE = 30

THUNDER_WORDS = ["thunder", "t-storm", "tstorm"]
ICE_WORDS = ["sleet", "freezing rain", "freezing drizzle", "ice pellets", "wintry mix"]
SNOW_WORDS = ["snow", "flurries", "blizzard"]
RAIN_WORDS = ["rain", "shower", "drizzle", "hurricane", "tropical storm"]
PARTLY_WORDS = ["partly", "decreasing cloud"]
CLOUD_WORDS = ["cloud", "overcast"]
SUN_WORDS = ["sun", "clear", "fair"]
FOG_WORDS = ["fog", "haze", "smoke", "dust", "sand", "ash"]
WIND_WORDS = ["wind", "breezy", "blustery", "gale"]

def mentions(text, words):
    return any([word in text for word in words])

def precip_type(forecast_text):
    """Return storm, ice, mix, snow, rain, or none for an NWS short forecast."""
    text = forecast_text.lower().replace("snow showers", "snow")
    has_snow = mentions(text, SNOW_WORDS)
    has_rain = mentions(text, RAIN_WORDS)
    if mentions(text, THUNDER_WORDS):
        return "storm"
    if mentions(text, ICE_WORDS):
        return "ice"
    if has_snow and has_rain:
        return "mix"
    if has_snow:
        return "snow"
    return "rain" if has_rain else "none"

def segment_sky(segment):
    if mentions(segment, PARTLY_WORDS):
        return "partly"
    if mentions(segment, CLOUD_WORDS):
        return "cloud"
    return "sun" if mentions(segment, SUN_WORDS) else None

def sky_condition(forecast_text):
    """Return the first sky condition in text such as "Sunny then Mostly Cloudy"."""
    for segment in forecast_text.lower().split(" then "):
        sky = segment_sky(segment)
        if sky:
            return sky
    return None

def air_condition(forecast_text):
    text = forecast_text.lower()
    if mentions(text, FOG_WORDS):
        return "fog"
    return "wind" if mentions(text, WIND_WORDS) else None

def should_show_precip(precip, chance, sky):
    is_likely_enough = chance >= PRECIP_ICON_MIN_CHANCE
    return precip != "none" and (is_likely_enough or sky == None)

def daytime_icon(forecast_text, chance):
    """Choose the main icon. Unknown text falls back to a cloud."""
    precip = precip_type(forecast_text)
    sky = sky_condition(forecast_text)
    if should_show_precip(precip, chance, sky):
        return precip
    return sky or air_condition(forecast_text) or "cloud"
