load("render.star", "render")
load("//lib/pixel_art.star", "art_width", "draw_art")
load("//lib/pixel_font.star", "draw_text", "text_width")
load("//lib/weather_icons.star", "WEATHER_ICONS", "WEATHER_PALETTE")

SCREEN_WIDTH = 64
SCREEN_HEIGHT = 32

MESSAGE_ICON_Y = 3
MESSAGE_TEXT_Y = 17
MESSAGE_LINE_HEIGHT = 7
MESSAGE_COLOR = "#ffffff"

def center_in(width, content_width):
    return (width - content_width) // 2

def render_message(lines, max_age):
    """Render a cloud above up to two centered lines of text."""
    icon = WEATHER_ICONS["cloud"]
    children = [render.Box(width = SCREEN_WIDTH, height = SCREEN_HEIGHT)]
    children += draw_art(center_in(SCREEN_WIDTH, art_width(icon)), MESSAGE_ICON_Y, icon, WEATHER_PALETTE)
    for i, line in enumerate(lines):
        x = center_in(SCREEN_WIDTH, text_width(line))
        children += draw_text(x, MESSAGE_TEXT_Y + i * MESSAGE_LINE_HEIGHT, line, MESSAGE_COLOR)
    return render.Root(max_age = max_age, child = render.Stack(children = children))
