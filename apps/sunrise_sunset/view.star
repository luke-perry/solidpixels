load("math.star", "math")
load("render.star", "render")
load("//lib/clock.star", "format_change", "format_clock", "format_duration")
load("//lib/pixel_art.star", "art_width", "draw_art", "place")
load("//lib/pixel_font.star", "draw_text", "draw_text_right", "text_width")
load("//lib/screen.star", "SCREEN_HEIGHT", "SCREEN_WIDTH", "center_in")
load("//lib/sun.star", "ALWAYS_DOWN", "ALWAYS_UP", "DAY")
load("//lib/units.star", "round_half_away")

# The sun moves about one pixel every 10 to 16 minutes.
MAX_AGE_SECONDS = 60 * 60

LEFT = 2
RIGHT = 62
LENGTH_Y = 10
CHANGE_Y = 16
HORIZON_Y = 22
TIMES_Y = 26

ARC_CENTER_X = 31.5
ARC_RADIUS_X = 29.5
ARC_RADIUS_Y = 19
ARC_STEPS = 400
PEAK = 0.5

BACKGROUND_COLOR = "#000000"
TEXT_COLOR = "#ffffff"
RISE_COLOR = "#ffe066"
SET_COLOR = "#ff9f2e"
TRAVELED_COLOR = "#ff9f2e"
AHEAD_COLOR = "#434955"
HORIZON_COLOR = "#596170"
LONGER_COLOR = "#ffe066"
SHORTER_COLOR = "#4aa3ff"
SAME_COLOR = "#8794a6"

SUN_ART = [".OOO.", "OYYYO", "OYYYO", "OYYYO", ".OOO."]
MOON_ART = [".WW..", "WW...", "WW...", "WWW.W", ".WWW."]
SKY_PALETTE = {"O": "#ff9f2e", "Y": "#ffe066", "W": "#e6edf5"}
MOON_X = 30
MOON_Y = 1

POLAR_LABELS = {ALWAYS_UP: "UP ALL DAY", ALWAYS_DOWN: "NO SUN TODAY"}

def arc_point(progress):
    """Return the pixel on the arc for progress from 0 (sunrise) to 1 (sunset)."""
    angle = math.pi * progress
    return (
        round_half_away(ARC_CENTER_X - ARC_RADIUS_X * math.cos(angle)),
        round_half_away(HORIZON_Y - ARC_RADIUS_Y * math.sin(angle)),
    )

def draw_arc(traveled):
    """Draw the arc, bright up to the traveled share, or all dim when it is None."""
    points = {arc_point(step / ARC_STEPS): step / ARC_STEPS for step in range(ARC_STEPS + 1)}
    return [
        place(x, y, render.Box(
            width = 1,
            height = 1,
            color = TRAVELED_COLOR if traveled != None and progress <= traveled else AHEAD_COLOR,
        ))
        for (x, y), progress in points.items()
    ]

def draw_sun(progress):
    x, y = arc_point(progress)
    return draw_art(x - art_width(SUN_ART) // 2, y - len(SUN_ART) // 2, SUN_ART, SKY_PALETTE)

def draw_moon():
    """Draw the moon over a gap in the arc."""
    gap = render.Box(width = art_width(MOON_ART) + 3, height = len(MOON_ART) + 2, color = BACKGROUND_COLOR)
    return [place(MOON_X - 2, MOON_Y - 1, gap)] + draw_art(MOON_X, MOON_Y, MOON_ART, SKY_PALETTE)

def draw_horizon():
    """Draw the horizon and hide any part of the sun below it."""
    ground = render.Box(width = SCREEN_WIDTH, height = SCREEN_HEIGHT - HORIZON_Y, color = BACKGROUND_COLOR)
    line = render.Box(width = SCREEN_WIDTH, height = 1, color = HORIZON_COLOR)
    return [place(0, HORIZON_Y, ground), place(0, HORIZON_Y, line)]

def draw_sky(sun):
    if sun.state == ALWAYS_UP:
        return draw_arc(1) + draw_sun(PEAK) + draw_horizon()
    if sun.state == DAY:
        return draw_arc(sun.progress) + draw_sun(sun.progress) + draw_horizon()
    return draw_arc(None) + draw_moon() + draw_horizon()

def draw_centered(y, text, color):
    return draw_text(center_in(SCREEN_WIDTH, text_width(text)), y, text, color)

def change_color(change):
    if change == 0:
        return SAME_COLOR
    return LONGER_COLOR if change > 0 else SHORTER_COLOR

def draw_change(change):
    if change == None:
        return []
    return draw_centered(CHANGE_Y, format_change(change), change_color(change))

def draw_labels(sun, timezone, style):
    if sun.state in POLAR_LABELS:
        return draw_centered(TIMES_Y, POLAR_LABELS[sun.state], TEXT_COLOR)
    return (
        draw_centered(LENGTH_Y, format_duration(sun.length), TEXT_COLOR) +
        draw_change(sun.change) +
        draw_text(LEFT, TIMES_Y, format_clock(sun.rise, timezone, style), RISE_COLOR) +
        draw_text_right(RIGHT, TIMES_Y, format_clock(sun.set, timezone, style), SET_COLOR)
    )

def render_sun(sun, timezone, style):
    children = [render.Box(width = SCREEN_WIDTH, height = SCREEN_HEIGHT)]
    children += draw_sky(sun)
    children += draw_labels(sun, timezone, style)
    return render.Root(max_age = MAX_AGE_SECONDS, child = render.Stack(children = children))
