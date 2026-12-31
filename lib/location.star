load("encoding/json.star", "json")
load("//lib/units.star", "round_half_away")

DEFAULT_LOCATION = {"lat": "40.71", "lng": "-74.01"}

def has_coordinates(location):
    return bool(location.get("lat")) and bool(location.get("lng"))

def reduce_precision(coordinate):
    """Format a coordinate with two decimals, about 1 km, to protect exact addresses."""
    hundredths = round_half_away(float(coordinate) * 100)
    sign = "-" if hundredths < 0 else ""
    whole = abs(hundredths) // 100
    decimals = abs(hundredths) % 100
    return "%s%d.%s%d" % (sign, whole, "0" if decimals < 10 else "", decimals)

def parse_location(raw):
    """Return {lat, lng} from a config value, which is a dict or a JSON string."""
    location = json.decode(raw) if type(raw) == "string" and raw else raw
    if not location or not has_coordinates(location):
        location = DEFAULT_LOCATION
    return {
        "lat": reduce_precision(location["lat"]),
        "lng": reduce_precision(location["lng"]),
    }
