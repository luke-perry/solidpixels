load("encoding/json.star", "json")
load("//lib/units.star", "format_fixed")

DEFAULT_LOCATION = {"lat": "40.71", "lng": "-74.01"}

def has_coordinates(location):
    return bool(location.get("lat")) and bool(location.get("lng"))

def reduce_precision(coordinate):
    """Format a coordinate with two decimals, about 1 km, to protect exact addresses."""
    return format_fixed(float(coordinate), 2)

def location_key(prefix, location):
    return "%s:%s,%s" % (prefix, location["lat"], location["lng"])

def parse_location(raw):
    """Return {lat, lng} from a config value, which is a dict or a JSON string."""
    location = json.decode(raw) if type(raw) == "string" and raw else raw
    if not location or not has_coordinates(location):
        location = DEFAULT_LOCATION
    return {
        "lat": reduce_precision(location["lat"]),
        "lng": reduce_precision(location["lng"]),
    }
