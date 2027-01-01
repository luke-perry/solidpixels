load("time.star", "time")

TWELVE_HOUR = "12"
TWENTY_FOUR_HOUR = "24"

def drop_leading_zero(clock):
    return clock[1:] if clock.startswith("0") else clock

def format_clock(unix, timezone, style):
    """Format a time as 4:39P or 16:39."""
    local = time.from_timestamp(int(unix)).in_location(timezone)
    if style == TWENTY_FOUR_HOUR:
        return drop_leading_zero(local.format("15:04"))
    return local.format("3:04PM")[:-1]

def format_duration(minutes):
    return "%dH %dM" % (minutes // 60, minutes % 60)

def format_change(minutes):
    """Format a difference in minutes, with a plus sign for an increase."""
    return "%s%dM" % ("+" if minutes > 0 else "", minutes)
