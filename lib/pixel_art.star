load("render.star", "render")

def place(x, y, child):
    """Position a widget inside a Stack."""
    return render.Padding(pad = (x, y, 0, 0), child = child)

def art_width(rows):
    return max([len(row) for row in rows])

def row_runs(row):
    """Split a row into (start, length, symbol) runs, skipping "." pixels."""
    runs = []
    start = 0
    for i in range(1, len(row) + 1):
        if i == len(row) or row[i] != row[start]:
            if row[start] != ".":
                runs.append((start, i - start, row[start]))
            start = i
    return runs

def draw_art(x, y, rows, palette):
    """Draw text rows as pixels. Each symbol is a key in palette."""
    return [
        place(x + start, y + j, render.Box(width = length, height = 1, color = palette[symbol]))
        for j, row in enumerate(rows)
        if row
        for start, length, symbol in row_runs(row)
    ]
