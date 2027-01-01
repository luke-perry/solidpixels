load("encoding/json.star", "json")
load("//lib/units.star", "format_fixed")

DEFAULT_LOCATION = {"lat": "40.71", "lng": "-74.01"}
DEFAULT_TIMEZONE = "America/New_York"

def has_coordinates(location):
    return bool(location.get("lat")) and bool(location.get("lng"))

def reduce_precision(coordinate):
    """Format a coordinate with two decimals, about 1 km, to protect exact addresses."""
    return format_fixed(float(coordinate), 2)

def location_key(prefix, location):
    return "%s:%s,%s" % (prefix, location["lat"], location["lng"])

def read_location(raw):
    """Return the chosen location from a dict or a JSON string, or the default one."""
    location = json.decode(raw) if type(raw) == "string" and raw else raw
    return location if location and has_coordinates(location) else DEFAULT_LOCATION

def parse_location(raw):
    """Return {lat, lng} from a config value, which is a dict or a JSON string."""
    location = read_location(raw)
    return {
        "lat": reduce_precision(location["lat"]),
        "lng": reduce_precision(location["lng"]),
    }

def parse_timezone(raw):
    """Return the timezone name that comes with a location config value."""
    return read_location(raw).get("timezone") or DEFAULT_TIMEZONE
