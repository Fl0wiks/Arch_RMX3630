#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ps aux | grep -E "phosh|phoc|squeek" | grep -v grep; echo ---; su -s /bin/sh user -c "XDG_RUNTIME_DIR=/run/user/10000 WAYLAND_DISPLAY=wayland-0 grim /tmp/screen.png" 2>&1; echo grim_rc=$?; ls -la /tmp/screen.png 2>&1; file /tmp/screen.png 2>&1'
cat > /tmp/dummy 2>/dev/null || true
$R 'cat /tmp/screen.png' > "$HOME/rmx3630-arch/work/screen.png" 2>/dev/null || true
ls -la "$HOME/rmx3630-arch/work/screen.png" 2>/dev/null || true
