#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'loginctl unlock-sessions 2>&1; echo rc=$?; loginctl list-sessions --no-pager 2>&1 | head; echo == phosh procs; ps -eo pid,user,args | grep -E "phosh|lock" | grep -v grep | head' 2>&1 | tail -20
