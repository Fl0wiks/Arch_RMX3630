#!/usr/bin/env bash
which convert magick ffmpeg 2>&1
python3 -m pip --version 2>&1 | head -1
python3 -m pip install --user --quiet pillow 2>&1 | tail -3
python3 -c "from PIL import Image; im=Image.open('/mnt/a/LinuxRMX3630/work/screen_pin.png'); print(im.size)" 2>&1
