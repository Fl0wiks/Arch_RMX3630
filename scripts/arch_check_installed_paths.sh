#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== phosh/phoc binaries ==="
ls -la "$R/usr/bin/phosh" "$R/usr/bin/phoc" "$R/usr/lib/phosh/phosh" "$R/usr/libexec/phosh" 2>&1
echo "=== phosh package files (bin/libexec) ==="
find "$R/usr" -maxdepth 4 -name 'phosh' -o -maxdepth 4 -name 'phoc' 2>/dev/null | head
echo "=== squeekboard/nm-applet/pulseaudio/pactl ==="
ls -la "$R/usr/bin/squeekboard" "$R/usr/bin/nm-applet" "$R/usr/bin/pulseaudio" "$R/usr/bin/pactl" 2>&1
echo "=== gsd-media-keys ==="
ls -la "$R/usr/lib/gsd-media-keys" "$R/usr/libexec/gsd-media-keys" "$R/usr/lib/gnome-settings-daemon/gsd-media-keys" 2>&1
echo "=== modetest ==="
ls -la "$R/usr/bin/modetest" 2>&1
echo "=== sshd units ==="
ls -la "$R/usr/lib/systemd/system/sshd"* 2>&1
echo "--- sshd.service ---"
cat "$R/usr/lib/systemd/system/sshd.service" 2>/dev/null
echo "--- sshdgenkeys ---"
cat "$R/usr/lib/systemd/system/sshdgenkeys.service" 2>/dev/null
echo "=== sshd_config head ==="
head -20 "$R/etc/ssh/sshd_config"
echo "=== resolved unit ==="
ls -la "$R/usr/lib/systemd/system/systemd-resolved.service" 2>&1
echo "=== default.target ==="
ls -la "$R/etc/systemd/system/default.target" 2>&1
echo "=== modules dir ==="
ls -la "$R/usr/lib/modules" 2>&1
echo "=== feedbackd group ==="
grep feedbackd "$R/etc/group" 2>&1
echo "=== busybox nc help ==="
export LD_LIBRARY_PATH="$HOME/rmx3630-arch/tools/root/usr/lib/x86_64-linux-gnu"
export PROOT_NO_SECCOMP=1
"$HOME/rmx3630-arch/tools/root/usr/bin/proot" -0 -r "$R" -q "$HOME/rmx3630-arch/tools/root/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/busybox nc --help 2>&1 | head -12
echo "=== busybox applets nc ==="
"$HOME/rmx3630-arch/tools/root/usr/bin/proot" -0 -r "$R" -q "$HOME/rmx3630-arch/tools/root/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/busybox --list 2>&1 | grep -E '^(nc|telnetd|httpd)$'
