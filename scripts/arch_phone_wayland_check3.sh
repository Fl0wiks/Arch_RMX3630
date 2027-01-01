#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == user ls; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 ls -la /run/user/10000/ 2>&1; echo == user stat; runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 stat /run/user/10000/wayland-0 2>&1; echo == mountinfo; grep -E "run|user" /proc/1374/mountinfo | head -20; echo == journal; journalctl -b --no-pager -o short-precise 2>/dev/null | grep -i -E "wayland|tmpfiles|runtime dir|phosh-direct|phoc|logind" | tail -40; echo == phoc-start; ps -o pid,lstart,args -p 1374,1371,1457; echo == svc; systemctl status rmx3630-phosh-direct --no-pager -l 2>&1 | head -15' 2>&1 | head -90
