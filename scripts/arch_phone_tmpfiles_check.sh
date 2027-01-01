#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'echo == tmpfiles run/user; grep -rn "run/user\|/run " /usr/lib/tmpfiles.d/ /etc/tmpfiles.d/ 2>/dev/null | head -20; echo == clean log; journalctl -b -u systemd-tmpfiles-clean.service --no-pager -o short-precise 2>&1 | tail -20; echo == timesync; ls -la /var/lib/systemd/timesync/ 2>&1; cat /var/lib/systemd/timesync/clock 2>&1; echo; echo == timedate; timedatectl 2>&1 | head -10; echo == hwclock; ls -la /dev/rtc* 2>&1' 2>&1 | head -60
