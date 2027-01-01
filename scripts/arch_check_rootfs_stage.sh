#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
wsl.exe -d Ubuntu -- bash -c "M=~/rmx3630-arch/rootfs/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko; ls -la \"\$M\" 2>&1; sha256sum \"\$M\" 2>&1; echo ---load---; grep -n 'power_on\|mfgsys' ~/rmx3630-arch/rootfs/usr/local/sbin/rmx3630-load-gpu 2>&1; echo ---telnet---; grep -n 'nc -lk\|telnet' ~/rmx3630-arch/rootfs/usr/bin/rmx3630-systemd-wrapper 2>&1 | head" 2>&1
echo "=== phone ==="
$R 'M=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko; sha256sum $M; ls -la /lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/; echo ---telnet---; grep -n "nc -lk\|telnet" /usr/bin/rmx3630-systemd-wrapper | head; echo ---load---; grep -n "power_on\|mfgsys" /usr/local/sbin/rmx3630-load-gpu'
