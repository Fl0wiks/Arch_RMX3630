#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---dmesg-window---; dmesg | awk "/\[ *4[0-9][0-9]\.|\[ *5[0-9][0-9]\.|\[ *6[0-9][0-9]\./" | grep -iE "panfrost|drm|gpu|mali|suspend|resume|pm|wdt|error|fail|timeout|oops|bug" | head -60; echo ---last-dmesg---; dmesg | tail -40; echo ---dsi---; cat /sys/class/drm/card0-DSI-1/enabled /sys/class/drm/card0-DSI-1/dpms /sys/class/drm/card0-DSI-1/status 2>&1; echo ---backlight---; ls /sys/class/backlight/ 2>&1; cat /sys/class/backlight/*/brightness /sys/class/backlight/*/actual_brightness 2>&1'
