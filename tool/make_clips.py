"""Cuts the recordings into small animated pictures for the README."""
import glob, os
from PIL import Image, ImageChops, ImageStat

FPS = 30
OUT = 'out'
WIDTH = 720
os.makedirs(OUT, exist_ok=True)

# A clip begins this long before anything in it moves, and ends this long
# after the last of it has come to rest. A recording may begin and end
# whenever it likes: what is still at either end of it is cut away.
STILL_BEFORE, STILL_AFTER = 0.25, 0.5

# Two frames in a row differ by no more than this when nothing has moved:
# the grain of the video. It is the mean difference of their pixels, out of
# 255.
GRAIN = 0.15

# Movement lasts. Fewer frames than this that differ, with stillness on both
# sides of them, are a flicker of the grain.
FRAMES_THAT_MAKE_A_MOVEMENT = 3

# name: (frames folder, crop box in phone pixels)
#
# The boxes keep to the inside of a photograph or a stage, so each clip is
# filled edge to edge. Clips that share a row at the top of the README share
# a shape: the first four are 2.06 wide to 1 tall, the last two 3.99 to 1.
CLIPS = {
    'tab_bar': ('tab_bar_frames', (0, 2290, 1440, 2990)),
    'scroll': ('scroll_frames', (0, 2290, 1440, 2990)),
    'glass': ('glass_frames', (90, 766, 1350, 1378)),
    'button': ('button_frames', (172, 1609, 1268, 2142)),
    'segmented_control': ('segmented_control_frames', (90, 764, 1350, 1080)),
    'slider_switch': ('slider_switch_frames', (90, 1308, 1350, 1624)),
}


def moved_since_the_frame_before(files, box):
    """For each frame, whether the picture inside the box has changed since the frame before it."""
    moved = [False]
    before = Image.open(files[0]).convert('L').crop(box).reduce(4)
    for file in files[1:]:
        frame = Image.open(file).convert('L').crop(box).reduce(4)
        moved.append(ImageStat.Stat(ImageChops.difference(frame, before)).mean[0] > GRAIN)
        before = frame
    return moved


def without_flickers(moved):
    """The same, with every run of changed frames too short to be a movement taken as still."""
    lasting = [False] * len(moved)
    run = 0
    for frame, has_moved in enumerate(moved):
        run = run + 1 if has_moved else 0
        if run >= FRAMES_THAT_MAKE_A_MOVEMENT:
            lasting[frame - run + 1:frame + 1] = [True] * run
    return lasting


def the_part_that_moves(files, box):
    moved = without_flickers(moved_since_the_frame_before(files, box))
    first = moved.index(True)
    last = len(moved) - 1 - moved[::-1].index(True)
    begin = max(0, first - round(STILL_BEFORE * FPS))
    end = min(len(files), last + 1 + round(STILL_AFTER * FPS))
    return files[begin:end]


for name, (folder, box) in CLIPS.items():
    files = the_part_that_moves(sorted(glob.glob(f'{folder}/*.png')), box)
    height = round(WIDTH * (box[3] - box[1]) / (box[2] - box[0]))
    frames = [Image.open(f).convert('RGB').crop(box).resize((WIDTH, height), Image.LANCZOS) for f in files]
    path = f'{OUT}/{name}.webp'
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=round(1000 / FPS), loop=0,
                   quality=72, method=4)
    print(f'{name}: {len(frames)} frames, {len(frames) / FPS:.1f} s, {WIDTH}x{height}, {os.path.getsize(path) / 1e6:.2f} MB')
