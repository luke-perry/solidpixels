load("//lib/pixel_art.star", "draw_art")

# A square 3x5 font. Tetra's built-in 3x5 fonts have a diamond-shaped 8, or
# M and N that look alike. Each digit is one row of three pixels, in binary.
PIXEL_GLYPHS = {
    "0": "75557", "1": "26227", "2": "71747", "3": "71717", "4": "55711",
    "5": "74717", "6": "74757", "7": "71111", "8": "75757", "9": "75717",
    "A": "25755", "B": "65656", "C": "74447", "D": "65556", "E": "74647",
    "F": "74644", "G": "74557", "H": "55755", "I": "72227", "J": "11157",
    "K": "55655", "L": "44447", "M": "57755", "N": "65555", "O": "75557",
    "P": "75744", "Q": "75573", "R": "75655", "S": "74717", "T": "72222",
    "U": "55557", "V": "55552", "W": "55775", "X": "55255", "Y": "55222",
    "Z": "71247", "%": "51245", "+": "02720", " ": "00000",
}

GLYPH_ROWS = ["...", "..#", ".#.", ".##", "#..", "#.#", "##.", "###"]

# A narrow minus sign, so two negative temperatures fit side by side.
MINUS_ROWS = ["..", "..", "##", "..", ".."]

# A one-pixel decimal point.
POINT_ROWS = [".", ".", ".", ".", "#"]

# A one-pixel colon, so two times fit side by side.
COLON_ROWS = [".", "#", ".", "#", "."]
UNKNOWN_ROWS = ["###"] * 5

def glyph_rows(character):
    if character == "-":
        return MINUS_ROWS
    if character == ".":
        return POINT_ROWS
    if character == ":":
        return COLON_ROWS
    glyph = PIXEL_GLYPHS.get(character)
    return [GLYPH_ROWS[int(row)] for row in glyph.elems()] if glyph else UNKNOWN_ROWS

def text_rows(text):
    """Return text as five rows of pixels, with one blank column between characters."""
    glyphs = [glyph_rows(character) for character in text.elems()]
    return [".".join([glyph[i] for glyph in glyphs]) for i in range(5)]

def text_width(text):
    return len(text_rows(text)[0])

def draw_text(x, y, text, color):
    return draw_art(x, y, text_rows(text), {"#": color})

def draw_text_right(right, y, text, color):
    """Draw text that ends just before the right column."""
    return draw_text(right - text_width(text), y, text, color)
