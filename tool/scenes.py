"""The finger paths for the clips in the README. Coordinates are for a 1440 x 3120 screen."""
from touch import tap

# ---- The Shelf page at its top ----------------------------------------------
Y = 2760                                   # the middle of the bar
SHELF, PATTERNS, GLASS_TAB, CONTROLS_TAB = 210, 457, 703, 950

# The clip in the README was recorded by hand (record.py tab_bar --by-hand).
# This path is the same kind of thing for a scripted finger: press and drag
# the lens to the last tab, then on past the end of the bar, over the button
# beside it, where it follows less and less. Throw it back: the finger flicks
# left and lets go, and the lens flies home and is squeezed against the end
# of the bar as it lands. Then two far taps.
PAST_THE_END = 1400
tab_bar = [('wait', 0.7),
           ('down', SHELF, Y), ('hold', 0.55),
           ('to', CONTROLS_TAB, Y, 1.2), ('hold', 0.2),
           ('to', PAST_THE_END, Y, 0.7), ('hold', 0.6),
           ('to', 300, Y, 0.16), ('up',), ('wait', 1.7),
           *tap(GLASS_TAB, Y), ('wait', 1.5),
           *tap(SHELF, Y), ('wait', 1.4)]

# The page is pushed up and pulled back down under the bar.
scroll = [('wait', 0.7),
          ('down', 720, 1900), ('to', 720, 700, 1.6), ('hold', 0.5),
          ('to', 720, 1900, 1.6), ('hold', 0.3), ('up',), ('wait', 1.0)]

# ---- The Glass page ---------------------------------------------------------
GLASS = (720, 1072)                        # the middle of the glass that says Wednesday
# Pulled to the right and let go, pulled down and let go, then led round in
# one hold: left, up, right.
glass = [('wait', 0.6),
         ('down', *GLASS), ('hold', 0.35), ('to', 1020, 1072, 0.5), ('hold', 0.25), ('up',), ('wait', 0.9),
         ('down', *GLASS), ('hold', 0.3), ('to', 720, 1330, 0.5), ('hold', 0.25), ('up',), ('wait', 0.9),
         ('down', *GLASS), ('hold', 0.3), ('to', 420, 1072, 0.45), ('hold', 0.2),
         ('to', 720, 830, 0.5), ('hold', 0.2), ('to', 1020, 1072, 0.5), ('hold', 0.2), ('up',), ('wait', 1.2)]

BUTTON = (720, 1876)
# Pressed and let go, pressed and leant on, then tapped.
button = [('wait', 0.6),
          ('down', *BUTTON), ('hold', 0.7), ('up',), ('wait', 0.9),
          ('down', *BUTTON), ('hold', 0.3), ('to', 860, 1876, 0.4), ('hold', 0.25), ('up',), ('wait', 0.9),
          *([('down', *BUTTON), ('hold', 0.07), ('up',)]), ('wait', 1.1)]

# ---- The Controls page ------------------------------------------------------
SEGMENTS = 922                             # the middle of the segmented control
DAY, WEEK, MONTH = 412, 720, 1024
segmented_control = [('wait', 0.6),
                     ('down', WEEK, SEGMENTS), ('hold', 0.5), ('to', MONTH, SEGMENTS, 0.6), ('hold', 0.25),
                     ('to', DAY, SEGMENTS, 1.0), ('hold', 0.35), ('up',), ('wait', 1.0),
                     *tap(MONTH, SEGMENTS), ('wait', 1.3), *tap(WEEK, SEGMENTS), ('wait', 1.2)]

CONTROLS = 1466                            # the middle of the slider and the switch
slider_switch = [('wait', 0.6),
                 ('down', 492, CONTROLS), ('hold', 0.45), ('to', 900, CONTROLS, 0.9), ('hold', 0.3),
                 ('to', 300, CONTROLS, 1.0), ('hold', 0.25), ('to', 640, CONTROLS, 0.6), ('hold', 0.2), ('up',),
                 ('wait', 0.9),
                 ('down', 1200, CONTROLS), ('hold', 0.4), ('to', 1090, CONTROLS, 0.5), ('hold', 0.15), ('up',),
                 ('wait', 0.9),
                 *tap(1160, CONTROLS), ('wait', 1.2)]
