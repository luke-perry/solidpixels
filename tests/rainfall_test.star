load("//lib/rainfall.star", "INCHES", "MILLIMETERS", "average_by_month", "days_in_month", "format_rain", "percent_of_normal", "summarize_rain")
load("//tests/assert.star", "assert_equal")

EVEN_NORMALS = [3.0] * 12

def summary_at(month, day, year_total, year = 2026):
    return struct(year = year, month = month, day = day, year_total = year_total)

def test_totals_rain_by_month(config):
    rows = [["2026-01-01", 0.5], ["2026-01-02", 0.25], ["2026-03-09", 2]]

    result = summarize_rain(rows)

    assert_equal((result.year, result.month, result.day), (2026, 3, 9))
    assert_equal(result.monthly, [0.75, 0.0, 2.0])
    assert_equal((result.month_total, result.year_total), (2.0, 2.75))

def test_keeps_last_year_until_new_data_arrives(config):
    result = summarize_rain([["2026-01-01", 1], ["2026-12-31", 2]])

    assert_equal((result.year, result.month, result.year_total), (2026, 12, 3.0))

def test_starts_over_in_the_new_year(config):
    result = summarize_rain([["2026-01-01", 1], ["2026-12-31", 2], ["2027-01-01", 0.5]])

    assert_equal((result.year, result.monthly, result.year_total), (2027, [0.5], 0.5))

def test_averages_each_month(config):
    rows = [["%d-%s%d" % (year, "0" if month < 10 else "", month), month + year - 1991] for year in [1991, 1993] for month in range(1, 13)]

    result = average_by_month(rows)

    assert_equal(result, [month + 1.0 for month in range(1, 13)])

def test_needs_every_month_for_normals(config):
    result = [average_by_month([]), average_by_month([["1991-01", 2.5]])]

    assert_equal(result, [None, None])

def test_counts_days_in_february(config):
    result = [days_in_month(year, 2) for year in [2000, 2026, 2028, 2100]]

    assert_equal(result, [29, 28, 29, 28])

def test_compares_with_normal_to_date(config):
    cases = [summary_at(12, 31, 36.0), summary_at(4, 15, 10.5), summary_at(4, 15, 21.0), summary_at(2, 29, 3.0, year = 2028)]

    result = [percent_of_normal(EVEN_NORMALS, case) for case in cases]

    assert_equal(result, [100, 100, 200, 50])

def test_skips_comparison_without_a_usable_normal(config):
    summary = summary_at(1, 9, 0.2)

    result = [percent_of_normal(None, summary), percent_of_normal([0.0] * 12, summary)]

    assert_equal(result, [None, None])

def test_formats_inches_to_fit(config):
    result = [format_rain(inches, INCHES) for inches in [0, 0.05, 7.868, 99.994, 99.996, 131.04]]

    assert_equal(result, ["0.00", "0.05", "7.87", "99.99", "100.0", "131.0"])

def test_formats_whole_millimeters(config):
    result = [format_rain(inches, MILLIMETERS) for inches in [0, 1, 49.41]]

    assert_equal(result, ["0", "25", "1255"])
