load("render.star", "render")
load("//lib/pixel_art.star", "place")
load("//lib/pixel_font.star", "draw_text", "text_width")
load("//lib/rainfall.star", "MILLIMETERS", "format_rain")
load("//lib/screen.star", "SCREEN_HEIGHT", "SCREEN_WIDTH")

MAX_AGE_SECONDS = 6 * 60 * 60

MONTH_NAMES = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]

LEFT = 2
AMOUNT_RIGHT = 43
RIGHT = 61
MONTH_Y = 1
YEAR_Y = 7

BAR_WIDTH = 4
BAR_STEP = BAR_WIDTH + 1
MAX_BAR_HEIGHT = 18

LABEL_COLOR = "#ffffff"
AMOUNT_COLOR = "#4aa3ff"
UNIT_COLOR = "#8794a6"
PERCENT_COLOR = "#7fe9f2"
CURRENT_MONTH_COLOR = "#4aa3ff"
PAST_MONTH_COLOR = "#2468c8"
NORMAL_COLOR = "#ff9f2e"

MAX_PERCENT = 999

def draw_text_right(right, y, text, color):
    return draw_text(right - text_width(text), y, text, color)

def draw_month_row(summary, unit):
    return (
        draw_text(LEFT, MONTH_Y, MONTH_NAMES[summary.month - 1], LABEL_COLOR) +
        draw_text_right(AMOUNT_RIGHT, MONTH_Y, format_rain(summary.month_total, unit), AMOUNT_COLOR) +
        draw_text_right(RIGHT, MONTH_Y, "MM" if unit == MILLIMETERS else "IN", UNIT_COLOR)
    )

def draw_percent(percent):
    if percent == None:
        return []
    return draw_text_right(RIGHT, YEAR_Y, "%d%%" % min(percent, MAX_PERCENT), PERCENT_COLOR)

def draw_year_row(summary, percent, unit):
    return (
        draw_text(LEFT, YEAR_Y, str(summary.year), LABEL_COLOR) +
        draw_text_right(AMOUNT_RIGHT, YEAR_Y, format_rain(summary.year_total, unit), AMOUNT_COLOR) +
        draw_percent(percent)
    )

def bar_height(inches, tallest):
    """Scale to the wettest month. Any rain at all gets at least one pixel."""
    return max(1, int(inches / tallest * MAX_BAR_HEIGHT + 0.5)) if inches > 0 else 0

def draw_bar(month_index, height, thickness, color):
    """Draw a month's bar, or only its top line when thickness is 1."""
    if height == 0:
        return []
    x = LEFT + month_index * BAR_STEP
    return [place(x, SCREEN_HEIGHT - height, render.Box(width = BAR_WIDTH, height = thickness, color = color))]

def draw_months(monthly, normals):
    tallest = max(monthly + normals)
    children = []
    for i, inches in enumerate(monthly):
        height = bar_height(inches, tallest)
        color = CURRENT_MONTH_COLOR if i == len(monthly) - 1 else PAST_MONTH_COLOR
        children += draw_bar(i, height, height, color)
    for i, inches in enumerate(normals):
        children += draw_bar(i, bar_height(inches, tallest), 1, NORMAL_COLOR)
    return children

def render_rainfall(summary, normals, percent, unit):
    """Render totals above monthly bars. Without normals, leave out the comparison."""
    children = [render.Box(width = SCREEN_WIDTH, height = SCREEN_HEIGHT)]
    children += draw_month_row(summary, unit)
    children += draw_year_row(summary, percent, unit)
    children += draw_months(summary.monthly, normals or [])
    return render.Root(max_age = MAX_AGE_SECONDS, child = render.Stack(children = children))
