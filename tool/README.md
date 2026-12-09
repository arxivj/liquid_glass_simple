# How the clips in the README were made

These scripts record the example app on an Android phone while a scripted
finger plays, and cut the recordings into the small animated pictures in
`doc/`.

1. Run the example app on a phone connected over adb.
2. `python3 tool/record.py glass` records one scene. The finger paths are in
   `tool/scenes.py`; their coordinates are for a 1440 x 3120 screen. Each
   scene starts on the page its heading in that file names.

   `python3 tool/record.py tab_bar --by-hand 20` records for 20 seconds and
   leaves the phone to you. The tab bar was recorded this way, on the Shelf
   page.
3. `swift tool/frames.swift tab_bar.mp4 tab_bar_frames 30` writes the frames.
4. `python3 tool/make_clips.py` crops them and writes the WebP files. What
   is still at the start and the end of a recording is cut away, so it does
   not matter when the finger began.

Turning on "Show taps" in the phone's developer options makes the finger
visible in the recording.
