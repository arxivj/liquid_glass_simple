from touch import tap

Y = 2760                                   # the middle of the dock
SHELF, PATTERNS, NIGHT, KIT, PLUS = 208, 460, 716, 968, 1256

# The dock: press, drag the lens to the far end and back, let go; then two far taps.
dock = [('wait', 0.7),
        ('down', SHELF, Y), ('hold', 0.6),
        ('to', KIT, Y, 1.5), ('hold', 0.4),
        ('to', SHELF, Y, 1.3), ('hold', 0.4), ('up',), ('wait', 1.3),
        *tap(NIGHT, Y), ('wait', 1.5),
        *tap(SHELF, Y), ('wait', 1.4)]

# The Kit page, scrolled to its end so that all four stages show.
buttons = [('wait', 0.6),
           ('down', 720, 450), ('hold', 0.4), ('to', 930, 468, 0.5), ('hold', 0.15),
           ('to', 540, 440, 0.6), ('hold', 0.15), ('up',), ('wait', 1.0),
           ('down', 300, 450), ('hold', 0.5), ('up',), ('wait', 0.7),
           ('down', 1140, 450), ('hold', 0.3), ('to', 1230, 440, 0.35), ('up',), ('wait', 1.1)]

capsules = [('wait', 0.6),
            ('down', 438, 1140), ('hold', 0.4), ('to', 700, 1150, 0.55), ('hold', 0.2), ('up',), ('wait', 1.1),
            *tap(1182, 1140), ('wait', 0.45), *tap(1182, 1140), ('wait', 0.6),
            ('down', 1041, 1160), ('hold', 0.3), ('to', 840, 1150, 0.5), ('hold', 0.15), ('up',), ('wait', 1.1)]

segments = [('wait', 0.6),
            ('down', 720, 1734), ('hold', 0.5), ('to', 1026, 1734, 0.6), ('hold', 0.25),
            ('to', 414, 1734, 1.0), ('hold', 0.35), ('up',), ('wait', 1.0),
            *tap(1026, 1734), ('wait', 1.3), *tap(720, 1734), ('wait', 1.2)]

sliders = [('wait', 0.6),
           ('down', 495, 2280), ('hold', 0.45), ('to', 900, 2280, 0.9), ('hold', 0.3),
           ('to', 300, 2280, 1.0), ('hold', 0.25), ('to', 640, 2280, 0.6), ('hold', 0.2), ('up',), ('wait', 0.9),
           ('down', 1200, 2280), ('hold', 0.4), ('to', 1090, 2280, 0.5), ('hold', 0.15), ('up',), ('wait', 0.9),
           *tap(1161, 2280), ('wait', 1.2)]

# The buttons again with the page at its top, where nothing else lies over their stage.
TOP = 1014
buttons_top = [('wait', 0.6),
               ('down', 720, TOP), ('hold', 0.4), ('to', 930, TOP + 18, 0.5), ('hold', 0.15),
               ('to', 540, TOP - 10, 0.6), ('hold', 0.15), ('up',), ('wait', 1.0),
               ('down', 300, TOP), ('hold', 0.5), ('up',), ('wait', 0.7),
               ('down', 1140, TOP), ('hold', 0.3), ('to', 1230, TOP - 10, 0.35), ('up',), ('wait', 1.1)]

# Level pulls only: a pull that drifts up or down inside a list also scrolls the list a little.
buttons_level = [('wait', 0.6),
                 ('down', 720, TOP), ('hold', 0.4), ('to', 930, TOP, 0.5), ('hold', 0.15),
                 ('to', 540, TOP, 0.6), ('hold', 0.15), ('up',), ('wait', 1.0),
                 ('down', 300, TOP), ('hold', 0.5), ('up',), ('wait', 0.7),
                 ('down', 1140, TOP), ('hold', 0.3), ('to', 1230, TOP, 0.35), ('up',), ('wait', 1.1)]
CAPS = 1704
capsules_level = [('wait', 0.6),
                  ('down', 438, CAPS), ('hold', 0.4), ('to', 700, CAPS, 0.55), ('hold', 0.2), ('up',), ('wait', 1.1),
                  *tap(1182, CAPS), ('wait', 0.45), *tap(1182, CAPS), ('wait', 0.6),
                  ('down', 1041, CAPS + 30), ('hold', 0.3), ('to', 840, CAPS + 30, 0.5), ('hold', 0.15), ('up',), ('wait', 1.1)]
