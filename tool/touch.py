"""Drives one finger on the phone along a path, through a virtual touch screen (adb shell uinput).

A path is a list of steps:
  ('down', x, y)            finger lands
  ('hold', seconds)         finger rests where it is
  ('to', x, y, seconds)     finger glides there, easing in and out
  ('up',)                   finger lifts
  ('wait', seconds)         nothing touches the screen
"""
import json, os, subprocess

# Which phone: set ANDROID_SERIAL when more than one is connected.
SERIAL = os.environ.get('ANDROID_SERIAL', '')
ADB = ['adb', '-s', SERIAL] if SERIAL else ['adb']
W, H = 1440, 3120                         # the phone's screen, in its own pixels
STEP_MS = 8


def ease(u):
    return u * u * (3 - 2 * u)


def script(path):
    out = [{'id': 1, 'command': 'register', 'name': 'Film touch', 'vid': 0x18d1, 'pid': 0xabc2, 'bus': 'usb',
            'configuration': [{'type': 100, 'data': [1, 3]}, {'type': 101, 'data': [330]},
                              {'type': 103, 'data': [47, 53, 54, 57]}, {'type': 110, 'data': [1]}],
            'abs_info': [{'code': c, 'info': {'value': 0, 'minimum': 0, 'maximum': m, 'fuzz': 0, 'flat': 0, 'resolution': 0}}
                         for c, m in ((47, 1), (53, W - 1), (54, H - 1), (57, 65535))]},
           {'id': 1, 'command': 'delay', 'duration': 1200}]
    ev = lambda e: out.append({'id': 1, 'command': 'inject', 'events': e})
    wait = lambda ms: out.append({'id': 1, 'command': 'delay', 'duration': max(1, round(ms))})
    x = y = 0
    finger = 0
    for step in path:
        kind = step[0]
        if kind == 'down':
            _, x, y = step
            finger += 1
            ev([3, 47, 0, 3, 57, finger, 3, 53, round(x), 3, 54, round(y), 1, 330, 1, 0, 0, 0]); wait(STEP_MS)
        elif kind == 'hold' or kind == 'wait':
            wait(step[1] * 1000)
        elif kind == 'to':
            _, tx, ty, secs = step
            n = max(1, int(secs * 1000 / STEP_MS))
            for i in range(1, n + 1):
                u = ease(i / n)
                ev([3, 53, round(x + (tx - x) * u), 3, 54, round(y + (ty - y) * u), 0, 0, 0]); wait(STEP_MS)
            x, y = tx, ty
        elif kind == 'up':
            ev([3, 57, -1, 1, 330, 0, 0, 0, 0]); wait(STEP_MS)
    wait(300)
    return '\n'.join(json.dumps(o) for o in out) + '\n'


def run(path):
    p = subprocess.run([*ADB, 'shell', 'uinput', '-'], input=script(path).encode(), capture_output=True)
    return p.returncode, p.stderr.decode()[:300]


def tap(x, y):
    return [('down', x, y), ('hold', 0.07), ('up',)]
