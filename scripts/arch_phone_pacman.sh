#!/usr/bin/env bash
base="$HOME/rmx3630-arch/work"
ap="$base/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SSH="ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=8 -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH root@192.168.0.105 'set -o pipefail; pacman -Sy --noconfirm --needed gnome-console wireless-regdb 2>&1 | tail -40; echo rc=$?' 2>&1 | tail -60
