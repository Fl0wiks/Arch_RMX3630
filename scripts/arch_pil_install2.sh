#!/usr/bin/env bash
python3 -m pip install --user --break-system-packages --quiet pillow 2>&1 | tail -2
python3 - <<'PY'
from PIL import Image
im = Image.open('/mnt/a/LinuxRMX3630/work/screen_pin.png')
print(im.size)
# crop keypad bottom row area and save
im.crop((0, 1250, 1080, 1600)).save('/mnt/a/LinuxRMX3630/work/crop_keypad.png')
PY
ls -la /mnt/a/LinuxRMX3630/work/crop_keypad.png
