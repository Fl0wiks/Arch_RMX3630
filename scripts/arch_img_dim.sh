#!/usr/bin/env bash
file /mnt/a/LinuxRMX3630/work/screen_pin.png /mnt/a/LinuxRMX3630/work/screen_kbd.png /mnt/a/LinuxRMX3630/work/screen3.png 2>&1
python3 - <<'PY'
from PIL import Image
for f in ['screen_pin.png','screen_kbd.png']:
    im = Image.open('/mnt/a/LinuxRMX3630/work/'+f)
    print(f, im.size)
PY
