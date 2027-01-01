load("//lib/units.star", "format_fixed", "round_half_away", "to_millimeters")

INCHES = "inches"
MILLIMETERS = "millimeters"

MONTHS_PER_YEAR = 12
DAYS_IN_MONTH = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

def year_of(date):
    return int(date[:4], 10)

def month_of(date):
    return int(date[5:7], 10)

def day_of(date):
    return int(date[8:10], 10)

def add_up(values):
    total = 0.0
    for value in values:
        total += value
    return total

def rain_in_month(rows, month):
    return [inches for date, inches in rows if month_of(date) == month]

def summarize_rain(rows):
    """Total daily [date, inches] rows by month, for the year of the last row."""
    latest = rows[-1][0]
    year = year_of(latest)
    month = month_of(latest)
    this_year = [row for row in rows if year_of(row[0]) == year]
    monthly = [add_up(rain_in_month(this_year, number)) for number in range(1, month + 1)]
    return struct(
        year = year,
        month = month,
        day = day_of(latest),
        monthly = monthly,
        month_total = monthly[-1],
        year_total = add_up(monthly),
    )

def average_by_month(rows):
    """Average monthly [year-month, inches] rows, or return None if a month has no data."""
    months = [rain_in_month(rows, number) for number in range(1, MONTHS_PER_YEAR + 1)]
    if not all(months):
        return None
    return [add_up(values) / len(values) for values in months]

def is_leap_year(year):
    return year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)

def days_in_month(year, month):
    return 29 if month == 2 and is_leap_year(year) else DAYS_IN_MONTH[month - 1]

def normal_to_date(normals, summary):
    """Add the normals for finished months and a day-based share of the current one."""
    elapsed_share = summary.day / days_in_month(summary.year, summary.month)
    return add_up(normals[:summary.month - 1]) + normals[summary.month - 1] * elapsed_share

def percent_of_normal(normals, summary):
    """Compare the year so far with normal, or return None when there is nothing to compare."""
    expected = normal_to_date(normals, summary) if normals else 0
    return round_half_away(summary.year_total / expected * 100) if expected > 0 else None

def format_rain(inches, unit):
    """Format inches for display. Totals from 100 inches use one decimal, to fit."""
    if unit == MILLIMETERS:
        return str(to_millimeters(inches))
    two_decimals = format_fixed(inches, 2)
    return two_decimals if len(two_decimals) <= len("99.99") else format_fixed(inches, 1)
