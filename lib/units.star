def round_half_away(value):
    """Round to the nearest whole number, with halves moving away from zero."""
    return int(value + 0.5) if value >= 0 else int(value - 0.5)

def to_celsius(fahrenheit):
    return round_half_away((fahrenheit - 32) * 5 / 9)
