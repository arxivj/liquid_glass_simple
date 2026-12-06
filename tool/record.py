"""Records the phone's screen while a finger path plays.  record.py <name>  (paths live in scenes.py)"""
import subprocess, sys, time, importlib
sys.path.insert(0, __import__('os').path.dirname(__file__))
import touch, scenes

OUT = __import__('os').path.dirname(__file__)


def sh(cmd):
    return subprocess.run([*touch.ADB, 'shell', cmd], capture_output=True).stdout.decode().strip()


def focus():
    return sh("dumpsys window | grep mCurrentFocus")


def record(name):
    assert '_example' in focus(), 'the example app is not in front: ' + focus()
    sh('rm -f /sdcard/film.mp4')
    proc = subprocess.Popen([*touch.ADB, 'shell', 'screenrecord', '--bit-rate', '24000000', '/sdcard/film.mp4'],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    while not (sh('stat -c %s /sdcard/film.mp4 2>/dev/null') or '0').strip('0'):
        time.sleep(0.05)
    code, err = touch.run(getattr(scenes, name))
    time.sleep(0.8)
    sh('pkill -INT screenrecord'); proc.wait(timeout=10); time.sleep(1.0)
    subprocess.run([*touch.ADB, 'pull', '/sdcard/film.mp4', f'{OUT}/{name}.mp4'], capture_output=True)
    sh('rm -f /sdcard/film.mp4')
    print(name, 'uinput', code, err, 'focus after:', focus()[-70:])


if __name__ == '__main__':
    record(sys.argv[1])
