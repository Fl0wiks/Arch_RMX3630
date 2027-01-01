#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
timeout 20 $R 'runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/screen.png; echo grim_rc=$?; ls -la /tmp/screen.png 2>&1'
timeout 20 $R 'cat /tmp/screen.png' > "$HOME/rmx3630-arch/work/screen.png" 2>/dev/null
ls -la "$HOME/rmx3630-arch/work/screen.png"
file "$HOME/rmx3630-arch/work/screen.png"
