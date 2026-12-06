"""The finger paths for the clips in the README. Coordinates are for a 1440 x 3120 screen."""
from touch import tap

# ---- The tab bar, on the Shelf page at its top ------------------------------
Y = 2760                                   # the middle of the bar
SHELF, PATTERNS, NIGHT, KIT = 207, 457, 706, 955

# Press, drag the lens to the far end and back, let go; then two far taps.
tab_bar = [('wait', 0.7),
           ('down', SHELF, Y), ('hold', 0.6),
           ('to', KIT, Y, 1.5), ('hold', 0.4),
           ('to', SHELF, Y, 1.3), ('hold', 0.4), ('up',), ('wait', 1.3),
           *tap(NIGHT, Y), ('wait', 1.5),
           *tap(SHELF, Y), ('wait', 1.4)]

# ---- The Kit page at its top ------------------------------------------------
# Pulls are level: a pull that drifts up or down inside a list also scrolls it.
BUTTONS = 1014
# Each button is pressed and let go where it is.
buttons = [('wait', 0.6),
           ('down', 300, BUTTONS), ('hold', 0.55), ('up',), ('wait', 0.8),
           ('down', 720, BUTTONS), ('hold', 0.65), ('up',), ('wait', 0.8),
           ('down', 1140, BUTTONS), ('hold', 0.55), ('up',), ('wait', 1.1)]

CAPSULES = 1704
# Each capsule is pulled away from the other, then the day is stepped twice.
capsules = [('wait', 0.6),
            ('down', 438, CAPSULES), ('hold', 0.4), ('to', 250, CAPSULES, 0.55), ('hold', 0.2), ('up',), ('wait', 1.1),
            *tap(1182, CAPSULES), ('wait', 0.45), *tap(1182, CAPSULES), ('wait', 0.6),
            ('down', 1041, CAPSULES + 30), ('hold', 0.35), ('to', 1230, CAPSULES + 30, 0.5), ('hold', 0.15), ('up',),
            ('wait', 1.1)]

# ---- The Kit page scrolled to its end ---------------------------------------
segmented_control = [('wait', 0.6),
                     ('down', 720, 1734), ('hold', 0.5), ('to', 1026, 1734, 0.6), ('hold', 0.25),
                     ('to', 414, 1734, 1.0), ('hold', 0.35), ('up',), ('wait', 1.0),
                     *tap(1026, 1734), ('wait', 1.3), *tap(720, 1734), ('wait', 1.2)]

slider_switch = [('wait', 0.6),
                 ('down', 495, 2280), ('hold', 0.45), ('to', 900, 2280, 0.9), ('hold', 0.3),
                 ('to', 300, 2280, 1.0), ('hold', 0.25), ('to', 640, 2280, 0.6), ('hold', 0.2), ('up',), ('wait', 0.9),
                 ('down', 1200, 2280), ('hold', 0.4), ('to', 1090, 2280, 0.5), ('hold', 0.15), ('up',), ('wait', 0.9),
                 *tap(1161, 2280), ('wait', 1.2)]
