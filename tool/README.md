# How the clips in the README were made

These scripts record the example app on an Android phone while a scripted
finger plays, and cut the recordings into the small animated pictures in
`doc/`.

1. Run the example app on a phone connected over adb.
2. `python3 tool/record.py tab_bar` records one scene. The finger paths are in
   `tool/scenes.py`; their coordinates are for a 1440 x 3120 screen.
3. `swift tool/frames.swift tab_bar.mp4 tab_bar_frames 30` writes the frames.
4. `python3 tool/make_clips.py` crops them and writes the WebP files.

Turning on "Show taps" in the phone's developer options makes the finger
visible in the recording.
