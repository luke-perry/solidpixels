load("cache.star", "cache")
load("encoding/json.star", "json")
load("http.star", "http")
load("time.star", "time")
load("//lib/location.star", "location_key")
load("//lib/rainfall.star", "average_by_month")

# Gridded PRISM data: the lower 48 states and Hawaii, about one day behind.
ACIS_URL = "https://data.rcc-acis.org"
PRISM_GRID = "21"
MISSING_VALUE = -999

DAILY_RAIN = {"name": "pcpn", "interval": "dly"}

# PRISM's own monthly totals. Having ACIS add up 30 years of daily values takes
# over five seconds for a new place, and a request that times out stops the app.
MONTHLY_RAIN = {"name": "mly_pcpn", "interval": "mly"}
NORMALS_START = "1991-01"
NORMALS_END = "2020-12"

ONE_DAY_SECONDS = 24 * 60 * 60

# Tetra caches failed responses too, so keep this short and store only
# successful results in the app cache.
ACIS_HTTP_TTL_SECONDS = 60
DAILY_FRESH_SECONDS = 3 * 60 * 60
DAILY_LAST_GOOD_TTL_SECONDS = 3 * ONE_DAY_SECONDS
NORMALS_TTL_SECONDS = 30 * ONE_DAY_SECONDS

# Early in January the newest data is still from December, so ask for last year too.
MAX_DATA_DELAY_SECONDS = 7 * ONE_DAY_SECONDS

def acis_result(status, rows = []):
    return struct(status = status, rows = rows)

def utc_date(unix):
    return time.from_timestamp(int(unix)).in_location("UTC").format("2006-01-02")

def year_start(unix):
    return utc_date(unix)[:4] + "-01-01"

def parse_rows(body):
    """Return [date, inches] rows without missing values, or None for an unexpected body."""
    decoded = json.decode(body, None)
    rows = decoded.get("data") if type(decoded) == "dict" else None
    if type(rows) != "list":
        return None
    return [row for row in rows if row[1] != MISSING_VALUE]

def request_rain(location, start, end, element, base_url):
    """Return a struct with a status (ok, outside, unavailable) and [date, inches] rows."""
    query = {
        "loc": "%s,%s" % (location["lng"], location["lat"]),
        "grid": PRISM_GRID,
        "sdate": start,
        "edate": end,
        "elems": [element],
    }
    response = http.get(
        base_url + "/GridData",
        params = {"params": json.encode(query)},
        ttl_seconds = ACIS_HTTP_TTL_SECONDS,
    )
    if response.status_code != 200:
        return acis_result("unavailable")

    # Outside the grid ACIS sends an empty body. Over water every value is missing.
    body = response.body()
    if not body.strip():
        return acis_result("outside")
    rows = parse_rows(body)
    if rows == None:
        return acis_result("unavailable")
    return acis_result("ok", rows) if rows else acis_result("outside")

def read_daily_rain(location):
    stored = cache.get(location_key("daily_rain", location))
    return json.decode(stored) if stored else None

def save_daily_rain(location, rows, now_unix):
    snapshot = json.encode({"fetched_at": now_unix, "rows": rows})
    cache.set(location_key("daily_rain", location), snapshot, ttl_seconds = DAILY_LAST_GOOD_TTL_SECONDS)

def is_daily_rain_fresh(snapshot, now_unix):
    return snapshot != None and now_unix - snapshot["fetched_at"] < DAILY_FRESH_SECONDS

def fetch_daily_rain(location, now_unix, base_url = ACIS_URL):
    """Return daily rain for the year so far, or the last good result if the request fails."""
    snapshot = read_daily_rain(location)
    if is_daily_rain_fresh(snapshot, now_unix):
        return acis_result("ok", snapshot["rows"])

    start = year_start(now_unix - MAX_DATA_DELAY_SECONDS)
    result = request_rain(location, start, utc_date(now_unix), DAILY_RAIN, base_url)
    if result.status == "ok":
        save_daily_rain(location, result.rows, now_unix)
        return result
    return acis_result("ok", snapshot["rows"]) if snapshot else result

def fetch_monthly_normals(location, base_url = ACIS_URL):
    """Return twelve 1991-2020 averages in inches, January first, or None if unavailable."""
    key = location_key("rain_normals", location)
    stored = cache.get(key)
    if stored:
        return json.decode(stored)

    result = request_rain(location, NORMALS_START, NORMALS_END, MONTHLY_RAIN, base_url)
    normals = average_by_month(result.rows)
    if normals:
        cache.set(key, json.encode(normals), ttl_seconds = NORMALS_TTL_SECONDS)
    return normals
