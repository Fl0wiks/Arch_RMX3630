#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'set -e
mkdir -p /home/user/.config/gtk-3.0 /home/user/.config/gtk-4.0
printf "file:/// rmx3630-arch (107 GB)\n" > /home/user/.config/gtk-3.0/bookmarks
cp /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
chown -R user:user /home/user/.config/gtk-3.0 /home/user/.config/gtk-4.0
chmod 600 /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
cat /home/user/.config/gtk-3.0/bookmarks
echo "== dbus env of session"
tr "\0" "\n" < /proc/1371/environ | grep -E "DBUS_SESSION_BUS_ADDRESS|XDG_RUNTIME_DIR|WAYLAND_DISPLAY"
echo "== gvfs monitor"
ps -eo pid,user,args | grep -E "gvfs-udisks2|nautilus" | grep -v grep || echo none
echo "== done"' 2>&1
