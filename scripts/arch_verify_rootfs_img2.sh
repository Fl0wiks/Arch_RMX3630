#!/usr/bin/env bash
set -uo pipefail
img="$HOME/rmx3630-arch/out/rootfs.img"
echo "=== image ==="
ls -la "$img"
sha256sum "$img"
echo "=== e2fsck ==="
e2fsck -fn "$img" 2>&1 | tail -4
echo "=== superblock ==="
dumpe2fs -h "$img" 2>/dev/null | grep -E 'Filesystem volume name|Inode count|Free inodes|Block count|Free blocks|Filesystem features|Filesystem state'
echo "=== counts ==="
echo -n "usr/bin entries: "; debugfs -R 'ls -l /usr/bin' "$img" 2>/dev/null | grep -c '^ *[0-9]'
echo -n "usr/lib entries: "; debugfs -R 'ls -l /usr/lib' "$img" 2>/dev/null | grep -c '^ *[0-9]'
echo "=== key paths ==="
for f in /usr/bin/sudo /usr/bin/su /usr/bin/passwd /usr/bin/pkexec /usr/lib/dbus-daemon-launch-helper /usr/lib/utempter/utempter /usr/bin/wall /usr/bin/write /usr/lib/ssh/ssh-keysign /usr/bin/unix_chkpwd /home/user /home/user/.bashrc /var/log/journal /var/lib/private /var/lib/colord /var/lib/geoclue /etc/shadow /etc/gshadow /etc/sudoers /sbin/rmx3630-systemd-wrapper /usr/bin/rmx3630-systemd-wrapper /usr/local/bin/rmx3630-phosh-session /usr/local/sbin/rmx3630-load-audio /etc/resolv.conf /etc/os-release /etc/localtime /etc/hostname /etc/locale.conf /etc/fstab /etc/pacman.conf /etc/pacman.d/mirrorlist /etc/phosh/rmx3630-phoc.ini /etc/NetworkManager/conf.d/99-rmx3630-usb-unmanaged.conf /etc/polkit-1/rules.d/49-rmx3630-network.rules /etc/udev/rules.d/99-rmx3630-device-permissions.rules /etc/libinput/local-overrides.quirks /etc/systemd/system/upower.service.d/50-rmx3630.conf /etc/ssh/sshd_config.d/99-rmx3630-ssh.conf /etc/systemd/system/default.target /etc/systemd/system/graphical.target.wants/rmx3630-phosh-direct.service /etc/systemd/system/graphical.target.wants/rmx3630-pulse-sink.service /etc/systemd/system/multi-user.target.wants/rmx3630-wifi.service /etc/systemd/system/multi-user.target.wants/rmx3630-audio.service /etc/systemd/system/multi-user.target.wants/NetworkManager.service /etc/systemd/system/multi-user.target.wants/sshd.service /etc/systemd/system/multi-user.target.wants/systemd-resolved.service /usr/share/alsa/ucm2/mt6789mt6366/HiFi.conf /usr/share/alsa/ucm2/conf.d/mt6789-mt6366/mt6789-mt6366.conf /vendor/firmware/WIFI_RAM_CODE_soc2_2_1d_1.bin /odm/firmware/sipa.bin /etc/wifi/wifi.cfg /etc/ld.so.preload /etc/machine-id /etc/ssh/ssh_host_rsa_key /var/lib/pacman/db.lck /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/modules.dep /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-audio/scp.ko /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-battery/rmx3630_battery.ko /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-charge-limit/rmx3630_charge_limit.ko; do
    out=$(debugfs -R "stat $f" "$img" 2>&1)
    if echo "$out" | grep -q 'File not found'; then
        echo "MISSING $f"
    else
        mode=$(echo "$out" | grep -oE 'Mode: *[0-7]+' | head -1 | awk '{print $2}')
        uid=$(echo "$out" | grep -oE 'User: *[0-9]+' | head -1 | awk '{print $2}')
        gid=$(echo "$out" | grep -oE 'Group: *[0-9]+' | head -1 | awk '{print $2}')
        typ=$(echo "$out" | grep -oE 'Type: [a-z]+' | head -1 | awk '{print $2}')
        link=$(echo "$out" | grep -oE 'Fast link dest: ".*"' | head -1)
        echo "OK $f type=$typ mode=$mode uid=$uid gid=$gid $link"
    fi
done
echo "=== modules extra dirs ==="
debugfs -R 'ls -l /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra' "$img" 2>/dev/null | grep -E 'rmx3630'
echo "=== done ==="
