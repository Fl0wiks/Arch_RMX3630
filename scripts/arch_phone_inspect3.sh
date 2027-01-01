#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == runtime; ls -la /run/user/10000/; echo == ps; ps -eo pid,user,args | grep -E "phosh|phoc|dbus|nautilus|gvfs|udisks|squeek|nm-applet|pulse" | grep -v grep; echo == hostname; cat /etc/hostname; echo == desktop; grep -E "^(Name|Exec|NoDisplay|TryExec)=" /usr/share/applications/org.gnome.Console.desktop | head -8; echo == nautilus-strings; strings /usr/bin/nautilus | grep -E "gtk-3.0|gtk-4.0|bookmarks$|/bookmarks" | head -20; echo == gvfs-strings; for f in /usr/lib/gvfs/gvfs-udisks2-volume-monitor /usr/lib/gvfs/gvfsd; do strings $f 2>/dev/null | grep -i "HintIgnore\|UDISKS_IGNORE" | head -3; done; echo == nautilus-ver; nautilus --version 2>&1 | head -3' 2>&1
