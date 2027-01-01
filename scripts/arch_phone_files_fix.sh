#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'set -e
cat > /etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules <<"RULE"
# Hide the tiny stock Android partitions from udisks/GNOME Files.
SUBSYSTEM=="block", KERNEL=="sdc4|sdc9|sdc10|sdc18|sdc19|sdc20", ENV{UDISKS_IGNORE}="1"
RULE
chmod 0644 /etc/udev/rules.d/99-rmx3630-hide-stock-volumes.rules
udevadm control --reload-rules
for d in sdc4 sdc9 sdc10 sdc18 sdc19 sdc20; do udevadm trigger --action=change --sysname-match=$d; done
udevadm settle
echo "== udev props"
for d in sdc4 sdc9 sdc10 sdc18 sdc19 sdc20 sdc71; do echo -n "$d: "; udevadm info --query=property --name=/dev/$d | grep UDISKS_IGNORE || echo "(none)"; done
systemctl restart udisks2
sleep 1
echo "== udisks HintIgnore"
for d in sdc4 sdc9 sdc10 sdc18 sdc19 sdc20 sdc71; do echo -n "$d: "; busctl --system get-property org.freedesktop.UDisks2 /org/freedesktop/UDisks2/block_devices/$d org.freedesktop.UDisks2.Block HintIgnore 2>&1; done
pkill -f gvfs-udisks2-volume-monitor || true
sleep 1
mkdir -p /home/user/.config/gtk-3.0 /home/user/.config/gtk-4.0
printf "file:/// rmx3630-arch (107 GB)\n" > /home/user/.config/gtk-3.0/bookmarks
cp /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
chown -R user:user /home/user/.config/gtk-3.0 /home/user/.config/gtk-4.0
chmod 600 /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
echo "== dbus env of session"
tr "\0" "\n" < /proc/1371/environ | grep -E "DBUS_SESSION_BUS_ADDRESS|XDG_RUNTIME_DIR|WAYLAND_DISPLAY"
echo "== done"' 2>&1
