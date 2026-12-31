load("render.star", "render")
load("//lib/pixel_art.star", "art_width", "draw_art", "place")
load("//lib/pixel_font.star", "draw_text", "text_width")
load("//lib/weather_icons.star", "PRECIP_COLORS", "PRECIP_GLYPHS", "WEATHER_ICONS", "WEATHER_PALETTE")

SCREEN_WIDTH = 64
COLUMN_WIDTH = 20
COLUMN_STEP = COLUMN_WIDTH + 1
DAYS_ON_FIRST_PAGE = 3
MILLISECONDS_PER_PAGE = 10 * 1000
MAX_AGE_SECONDS = 3 * 60 * 60

ICON_Y = 0
WEEKDAY_Y = 13
TEMPERATURE_Y = 19
PRECIP_Y = 26

TEXT_COLOR = "#ffffff"
HIGH_COLOR = "#ff7b6b"
LOW_COLOR = "#5aa9ff"
DRY_COLOR = "#6b7583"
SEPARATOR_COLOR = "#4a4f57"

MAX_TEMPERATURE_GAP = 3

def center_in(width, content_width):
    return (width - content_width) // 2

def draw_icon(x, icon):
    rows = WEATHER_ICONS[icon]
    return draw_art(x + center_in(COLUMN_WIDTH, art_width(rows)), ICON_Y, rows, WEATHER_PALETTE)

def draw_weekday(x, weekday):
    return draw_text(x + center_in(COLUMN_WIDTH, text_width(weekday)), WEEKDAY_Y, weekday, TEXT_COLOR)

def draw_temperatures(x, high, low):
    high_width = text_width(str(high))
    low_width = text_width(str(low))
    gap = max(0, min(MAX_TEMPERATURE_GAP, COLUMN_WIDTH - high_width - low_width))
    start = x + center_in(COLUMN_WIDTH, high_width + gap + low_width)
    return (
        draw_text(start, TEMPERATURE_Y, str(high), HIGH_COLOR) +
        draw_text(start + high_width + gap, TEMPERATURE_Y, str(low), LOW_COLOR)
    )

def draw_precip(x, precip, chance):
    label = "%d%%" % chance
    glyph = PRECIP_GLYPHS[precip]
    label_offset = art_width(glyph) + 1
    start = x + center_in(COLUMN_WIDTH, label_offset + text_width(label))
    color = PRECIP_COLORS[precip] if chance > 0 else DRY_COLOR
    palette = {symbol: color for symbol in WEATHER_PALETTE}
    return (
        draw_art(start, PRECIP_Y, glyph, palette) +
        draw_text(start + label_offset, PRECIP_Y, label, color)
    )

def draw_day(x, day):
    return (
        draw_icon(x, day.icon) +
        draw_weekday(x, day.weekday) +
        draw_temperatures(x, day.high, day.low) +
        draw_precip(x, day.precip, day.chance)
    )

def draw_separator(x):
    return [
        place(x, y, render.Box(width = 1, height = 1, color = SEPARATOR_COLOR))
        for y in range(0, 32, 2)
    ]

def render_page(days):
    """Render up to three equal columns, centered on the display."""
    left = center_in(SCREEN_WIDTH, len(days) * COLUMN_STEP - 1)
    children = [render.Box(width = SCREEN_WIDTH, height = 32)]
    for i, day in enumerate(days):
        x = left + i * COLUMN_STEP
        children += draw_day(x, day)
        if i > 0:
            children += draw_separator(x - 1)
    return render.Stack(children = children)

def render_forecast(days):
    pages = [days[:DAYS_ON_FIRST_PAGE], days[DAYS_ON_FIRST_PAGE:]]
    return render.Root(
        delay = MILLISECONDS_PER_PAGE,
        max_age = MAX_AGE_SECONDS,
        show_full_animation = True,
        child = render.Animation(children = [render_page(page) for page in pages]),
    )

def render_message(lines):
    icon = WEATHER_ICONS["cloud"]
    children = [render.Box(width = SCREEN_WIDTH, height = 32)]
    children += draw_art(center_in(SCREEN_WIDTH, art_width(icon)), 3, icon, WEATHER_PALETTE)
    for i, line in enumerate(lines):
        children += draw_text(center_in(SCREEN_WIDTH, text_width(line)), 17 + i * 7, line, TEXT_COLOR)
    return render.Root(max_age = MAX_AGE_SECONDS, child = render.Stack(children = children))
