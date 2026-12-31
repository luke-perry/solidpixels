load("cache.star", "cache")
load("encoding/json.star", "json")
load("http.star", "http")

NWS_URL = "https://api.weather.gov"
NWS_HEADERS = {"User-Agent": "solidpixels-five-day-forecast", "Accept": "application/geo+json"}

# Tetra caches failed responses too, so keep this short and store only
# successful results in the app cache.
HTTP_TTL_SECONDS = 60
FORECAST_URL_TTL_SECONDS = 24 * 60 * 60
FRESH_SECONDS = 30 * 60
LAST_GOOD_TTL_SECONDS = 12 * 60 * 60

def location_key(prefix, location):
    return "%s:%s,%s" % (prefix, location["lat"], location["lng"])

def nws_result(status, periods = []):
    return struct(status = status, periods = periods)

def nws_get(url):
    return http.get(url, headers = NWS_HEADERS, ttl_seconds = HTTP_TTL_SECONDS)

def find_forecast_url(location, base_url):
    """Return (url, status) where status is ok, outside, or unavailable."""
    key = location_key("url", location)
    stored = cache.get(key)
    if stored:
        return stored, "ok"

    response = nws_get("%s/points/%s,%s" % (base_url, location["lat"], location["lng"]))
    if response.status_code == 404:
        return None, "outside"
    if response.status_code != 200:
        return None, "unavailable"

    url = response.json()["properties"]["forecast"]
    if not url:
        return None, "outside"
    cache.set(key, url, ttl_seconds = FORECAST_URL_TTL_SECONDS)
    return url, "ok"

def read_last_good(location):
    stored = cache.get(location_key("forecast", location))
    return json.decode(stored) if stored else None

def save_last_good(location, periods, now_unix):
    snapshot = json.encode({"fetched_at": now_unix, "periods": periods})
    cache.set(location_key("forecast", location), snapshot, ttl_seconds = LAST_GOOD_TTL_SECONDS)

def is_fresh(snapshot, now_unix):
    return snapshot != None and now_unix - snapshot["fetched_at"] < FRESH_SECONDS

def fall_back(snapshot, status):
    return nws_result("ok", snapshot["periods"]) if snapshot else nws_result(status)

def fetch_forecast(location, now_unix, base_url = NWS_URL):
    """Return a struct with a status (ok, outside, unavailable) and NWS periods."""
    snapshot = read_last_good(location)
    if is_fresh(snapshot, now_unix):
        return nws_result("ok", snapshot["periods"])

    url, status = find_forecast_url(location, base_url)
    if status != "ok":
        return fall_back(snapshot, status)

    response = nws_get(url)
    if response.status_code != 200:
        return fall_back(snapshot, "unavailable")

    periods = response.json()["properties"]["periods"]
    save_last_good(location, periods, now_unix)
    return nws_result("ok", periods)
