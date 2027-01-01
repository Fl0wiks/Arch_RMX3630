#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---uptime---; uptime; echo ---failed---; systemctl --failed --no-pager; echo ---services---; systemctl is-active rmx3630-audio rmx3630-battery rmx3630-charge-limit rmx3630-gpu rmx3630-input rmx3630-softpower rmx3630-pulse-sink rmx3630-phosh-direct rmx3630-wifi NetworkManager sshd 2>&1; echo ---gpu---; cat /run/rmx3630-gpu.log; cat /proc/gpufreqv2/mfgsys_power_control; echo ---drm---; cat /sys/class/drm/renderD128/dev; echo ---egl---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 eglinfo -B 2>&1 | grep -iE "renderer|vendor" | head -6; echo ---shot---; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 timeout 8 grim /tmp/screen3.png; ls -la /tmp/screen3.png; echo ---df---; df -h / | tail -1'
timeout 20 $R 'cat /tmp/screen3.png' > "$HOME/rmx3630-arch/work/screen3.png" 2>/dev/null
cp "$HOME/rmx3630-arch/work/screen3.png" /mnt/a/LinuxRMX3630/work/screen3.png
ls -la "$HOME/rmx3630-arch/work/screen3.png"
