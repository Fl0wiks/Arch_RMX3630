#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'for c in platform-soc_sound mt6789mt6366 mt6789-mt6366; do echo "== $c"; alsaucm -c "$c" get _verbs 2>&1 | head -5; done; echo ---pulse-log---; journalctl -u rmx3630-phosh-direct --no-pager 2>&1 | grep -iE "ucm|profile|alsa_card|pulseaudio" | tail -15'
