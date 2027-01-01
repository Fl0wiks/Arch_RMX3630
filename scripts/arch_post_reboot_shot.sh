#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---failed---; systemctl --failed --no-pager; echo ---services---; systemctl is-active rmx3630-gpu rmx3630-phosh-direct rmx3630-wifi rmx3630-audio rmx3630-pulse-sink 2>&1; echo ---panfrost-dmesg---; dmesg | grep -iE "panfrost|mali|drm.*error|oops|panic" | tail -20; echo ---egl---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/screen.png; echo grim_rc=$?; ls -la /tmp/screen.png'
timeout 20 $R 'cat /tmp/screen.png' > "$HOME/rmx3630-arch/work/screen2.png" 2>/dev/null
ls -la "$HOME/rmx3630-arch/work/screen2.png"
cp "$HOME/rmx3630-arch/work/screen2.png" /mnt/a/LinuxRMX3630/work/screen2.png
