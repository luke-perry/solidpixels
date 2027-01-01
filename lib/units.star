MILLIMETERS_PER_INCH = 25.4

def round_half_away(value):
    """Round to the nearest whole number, with halves moving away from zero."""
    return int(value + 0.5) if value >= 0 else int(value - 0.5)

def format_fixed(value, decimals):
    """Format a number with a fixed count of decimals, at least one."""
    scale = int("1" + "0" * decimals)
    scaled = round_half_away(value * scale)
    sign = "-" if scaled < 0 else ""
    fraction = str(abs(scaled) % scale)
    return "%s%d.%s%s" % (sign, abs(scaled) // scale, "0" * (decimals - len(fraction)), fraction)

def to_celsius(fahrenheit):
    return round_half_away((fahrenheit - 32) * 5 / 9)

def to_millimeters(inches):
    return round_half_away(inches * MILLIMETERS_PER_INCH)
