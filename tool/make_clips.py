"""Cuts the recordings into small animated pictures for the README."""
import glob, os
from PIL import Image

FPS = 30
OUT = 'out'
os.makedirs(OUT, exist_ok=True)

# name: (frames folder, crop box in phone pixels, seconds to skip at the start, seconds to drop at the end)
#
# The boxes keep to the inside of a photograph or a stage, so each clip is
# filled edge to edge. Clips that share a row at the top of the README share
# a shape: the first four are 2.06 wide to 1 tall, the last two 3.99 to 1.
CLIPS = {
    'tab_bar': ('tab_bar_frames', (0, 2290, 1440, 2990), 1.7, 0.3),
    'scroll': ('scroll_frames', (0, 2290, 1440, 2990), 1.7, 0.3),
    'glass': ('glass_frames', (90, 766, 1350, 1378), 1.7, 0.3),
    'button': ('button_frames', (172, 1609, 1268, 2142), 1.7, 0.3),
    'segmented_control': ('segmented_control_frames', (90, 1574, 1350, 1890), 1.7, 0.3),
    'slider_switch': ('slider_switch_frames', (90, 2122, 1350, 2438), 1.7, 0.3),
}
WIDTH = 720

for name, (folder, box, lead, tail) in CLIPS.items():
    files = sorted(glob.glob(f'{folder}/*.png'))
    files = files[int(lead * FPS): len(files) - int(tail * FPS)]
    height = round(WIDTH * (box[3] - box[1]) / (box[2] - box[0]))
    frames = [Image.open(f).convert('RGB').crop(box).resize((WIDTH, height), Image.LANCZOS) for f in files]
    path = f'{OUT}/{name}.webp'
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=round(1000 / FPS), loop=0,
                   quality=72, method=4)
    print(f'{name}: {len(frames)} frames, {len(frames) / FPS:.1f} s, {WIDTH}x{height}, {os.path.getsize(path) / 1e6:.2f} MB')
