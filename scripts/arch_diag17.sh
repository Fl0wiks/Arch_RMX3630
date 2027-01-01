#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'cd /proc/device-tree/soc/mali@13000000 && for n in compatible interrupt-names interrupts reg ged-supply operating-points-v2; do echo "== $n"; od -An -tx1 -v "$n"; done; echo; echo "== strings"; for n in compatible interrupt-names; do echo "-- $n"; tr "\0" " " < "$n"; echo; done'
