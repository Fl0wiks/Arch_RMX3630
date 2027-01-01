#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=6 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
timeout 20 $SSH root@192.168.0.105 'printf "file:/// 107 GB (root)\n" > /home/user/.config/gtk-3.0/bookmarks
cp /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
chown user:user /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
chmod 600 /home/user/.config/gtk-3.0/bookmarks /home/user/.config/gtk-4.0/bookmarks
cat /home/user/.config/gtk-3.0/bookmarks
pkill -x nautilus 2>/dev/null || true
sleep 1
echo done' 2>&1 | tail -5
