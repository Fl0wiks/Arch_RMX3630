#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
KVER=5.10.209-android12-9-o-gae960139474e
echo "=== users ==="
grep -E '^(user|root|alarm):' "$R/etc/passwd"
grep -E '^(user|root|alarm):' "$R/etc/shadow" | cut -d: -f1,2 | sed 's/:.*/:<hash>/'
grep -E '^(wheel|video|audio|input|render|storage|network|rfkill|users):' "$R/etc/group"
echo "=== sudoers ==="
grep -E '^%wheel' "$R/etc/sudoers"
echo "=== systemd wants ==="
ls -la "$R/etc/systemd/system/multi-user.target.wants/" "$R/etc/systemd/system/graphical.target.wants/"
ls -la "$R/etc/systemd/system/default.target"
echo "=== overlay files ==="
ls -la "$R/etc/systemd/system/rmx3630-"* "$R/usr/local/sbin/rmx3630-"* "$R/usr/bin/rmx3630-systemd-wrapper" "$R/usr/local/bin/rmx3630-phosh-session"
echo "=== firmware ==="
echo "vendor/firmware: $(ls "$R/vendor/firmware" | wc -l) files"
ls "$R/vendor/firmware" | grep -E 'WIFI|WMT|soc2|soc_fm|BT_FW|fm_cust' | head -20
ls -la "$R/odm/firmware/" "$R/etc/wifi/" "$R/odm/etc/wifi/"
echo "=== modules ==="
for d in "$R/usr/lib/modules/$KVER/extra/"*; do echo "$(basename "$d"): $(ls "$d" | wc -l)"; done
echo "=== modules.dep checks ==="
grep -E 'panfrost|gpu-sched|wlan_drv|mt6789-mt6366|rmx3630_battery|rmx3630_charge_limit' "$R/usr/lib/modules/$KVER/modules.dep" | head -10
echo "=== perms ==="
ls -ld "$R" "$R/etc" "$R/usr" "$R/usr/share" "$R/tmp" "$R/var/tmp" "$R/root" "$R/proc" "$R/sys"
echo "setuid files:"
find "$R" -perm -4000 -type f 2>/dev/null | sed "s|$R||" | sort | head -20
echo "=== configs ==="
cat "$R/etc/hostname" "$R/etc/locale.conf"
ls -la "$R/etc/resolv.conf" "$R/etc/localtime" "$R/etc/machine-id" "$R"/etc/ssh/ssh_host_* 2>&1
grep -E 'DisableSandbox|DownloadUser' "$R/etc/pacman.conf"
cat "$R/etc/ssh/sshd_config.d/99-rmx3630-ssh.conf"
echo "=== cache ==="
ls "$R/var/cache/pacman/pkg" | wc -l
echo "=== pacman check ==="
export LD_LIBRARY_PATH="$base/tools/root/usr/lib/x86_64-linux-gnu"
export PROOT_NO_SECCOMP=1
"$base/tools/root/usr/bin/proot" -0 -r "$R" -q "$base/tools/root/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/pacman -Dk 2>&1 | tail -2
"$base/tools/root/usr/bin/proot" -0 -r "$R" -q "$base/tools/root/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/pacman -Q 2>&1 | wc -l
