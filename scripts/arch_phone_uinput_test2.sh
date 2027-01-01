#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'timeout 5 python3 /tmp/touch.py swipe 540 2000 400; sleep 0.5; echo swipe_done; timeout 8 python3 /tmp/uinput_type.py "3630"; echo type_rc=$?; sleep 0.5; journalctl -b --no-pager 2>/dev/null | grep -i -E "uinput|rmx3630-typer|libinput.*keyboard|new device" | tail -10' 2>&1 | tail -20
