#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'for r in 44100 48000; do echo "== rate $r"; timeout 2 aplay -D hw:0,0 -f S16_LE -r $r -c 2 -t raw /dev/zero 2>&1 | head -8; echo rc=$?; done'
