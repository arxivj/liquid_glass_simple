"""Records the phone's screen while a finger path plays, or while you work the phone yourself.

  record.py <name>                     plays the path of that name in scenes.py
  record.py <name> --by-hand <seconds> records for that long and leaves the phone to you
"""
import subprocess, sys, time, importlib
sys.path.insert(0, __import__('os').path.dirname(__file__))
import touch, scenes

OUT = __import__('os').path.dirname(__file__)


def sh(cmd):
    return subprocess.run([*touch.ADB, 'shell', cmd], capture_output=True).stdout.decode().strip()


def focus():
    return sh("dumpsys window | grep mCurrentFocus")


def record(name, play):
    """Films the screen for as long as [play] takes, and saves it as <name>.mp4."""
    assert '_example' in focus(), 'the example app is not in front: ' + focus()
    sh('rm -f /sdcard/film.mp4')
    proc = subprocess.Popen([*touch.ADB, 'shell', 'screenrecord', '--bit-rate', '24000000', '/sdcard/film.mp4'],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    while not (sh('stat -c %s /sdcard/film.mp4 2>/dev/null') or '0').strip('0'):
        time.sleep(0.05)
    result = play()
    time.sleep(0.8)
    sh('pkill -INT screenrecord'); proc.wait(timeout=10); time.sleep(1.0)
    subprocess.run([*touch.ADB, 'pull', '/sdcard/film.mp4', f'{OUT}/{name}.mp4'], capture_output=True)
    sh('rm -f /sdcard/film.mp4')
    print(name, result, 'focus after:', focus()[-70:])


def play_scene(name):
    code, err = touch.run(getattr(scenes, name))
    return f'uinput {code} {err}'


def leave_to_hand(seconds):
    print(f'Recording for {seconds:g} seconds. The phone is yours.', flush=True)
    time.sleep(seconds)
    return 'by hand'


if __name__ == '__main__':
    name, *options = sys.argv[1:]
    if options[:1] == ['--by-hand']:
        record(name, lambda: leave_to_hand(float(options[1])))
    else:
        record(name, lambda: play_scene(name))
